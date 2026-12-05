--[[
poe-agent bridge: drive Path of Building (PoE1 or PoE2 fork) headlessly.

Run with the PoB `src/` directory as the working directory:
    cd <pob>/src && luajit <repo>/engine/lua/bridge.lua

Protocol: one JSON object per line on stdin, one JSON object per line on stdout.
  request : {"id": 1, "cmd": "load_xml", "args": {...}}
  response: {"id": 1, "ok": true, "result": {...}}  |  {"id": 1, "ok": false, "error": "..."}
All PoB console output goes to stderr so stdout stays clean for the protocol.

Commands: ping, load_xml, info, stats, config_list, set_config, set_main_skill,
          save_xml, lua (advanced: run a Lua snippet with `build` in scope).
]]

local realStdout = io.stdout
local function emit(s) realStdout:write(s, "\n"); realStdout:flush() end

-- Everything PoB prints goes to stderr.
print = function(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
	io.stderr:write(table.concat(parts, "\t"), "\n")
end

package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path

---------------------------------------------------------------------------
-- Source rewriting: PoB ships a patched LuaJIT that accepts a few syntax
-- extensions. Stock LuaJIT does not, so rewrite the known patterns on load.
---------------------------------------------------------------------------
local function rewrite(src)
	-- `(expr)?.:method()` / `(expr)?:method()`  ->  `(expr):method()`
	src = src:gsub("%)%?%.:", "):"):gsub("%)%?:", "):")
	-- Compound assignment on a simple lvalue at statement start:  a.b[c] += x  ->  a.b[c] = a.b[c] + x
	src = src:gsub("\n(%s*)([%w_%.%[%]\"']+)%s*([%+%-%*/])=%s*([^\n]+)", function(ind, lv, op, rhs)
		return "\n" .. ind .. lv .. " = " .. lv .. " " .. op .. " (" .. rhs .. ")"
	end)
	src = src:gsub("\n(%s*)([%w_%.%[%]\"']+)%s*%.%.=%s*([^\n]+)", function(ind, lv, rhs)
		return "\n" .. ind .. lv .. " = " .. lv .. " .. (" .. rhs .. ")"
	end)
	return src
end

local function readFile(path)
	local f = io.open(path, "rb")
	if not f then return nil end
	local s = f:read("*a"); f:close()
	return s
end

local function loadPatched(path, mode)
	local src = readFile(path)
	if not src then return nil, "cannot open " .. path end
	if src:sub(1, 3) == "\239\187\191" then src = src:sub(4) end -- BOM
	if src:sub(1, 1) == "#" then src = "--" .. src end           -- shebang-ish first line
	local fn, err = loadstring(src, "@" .. path)
	if not fn then
		fn, err = loadstring(rewrite(src), "@" .. path)
	end
	return fn, err
end

local l_loadfile = loadfile
loadfile = function(path, ...)
	if path and path:match("%.lua$") then return loadPatched(path) end
	return l_loadfile(path, ...)
end
dofile = function(path)
	local fn, err = loadfile(path)
	if not fn then error(err, 2) end
	return fn()
end
-- Lua-file searcher that uses the patched loader (placed before the default one).
table.insert(package.loaders, 2, function(name)
	local fname = name:gsub("%.", "/")
	for pattern in package.path:gmatch("[^;]+") do
		local path = pattern:gsub("%?", fname)
		local f = io.open(path, "rb")
		if f then
			f:close()
			local fn, err = loadPatched(path)
			if not fn then error(err) end
			return fn
		end
	end
	return nil
end)

---------------------------------------------------------------------------
-- Boot PoB
---------------------------------------------------------------------------
local bootOk, bootErr = pcall(dofile, "HeadlessWrapper.lua")
local json = require("dkjson")

local function prompt()
	return __mainObject__ and __mainObject__.promptMsg
end

if not bootOk or prompt() then
	emit(json.encode({ id = 0, ok = false, error = "boot failed: " .. tostring(bootErr or prompt()) }))
	os.exit(1)
end

local function gameName()
	-- PoB-PoE2 sets a distinct title/version table; fall back to tree version naming.
	if launch and launch.versionNumber and tostring(launch.versionNumber):match("^0%.") then return "poe2" end
	return "poe1"
end

emit(json.encode({ id = 0, ok = true, result = { ready = true, game = gameName(),
	pob_version = launch and launch.versionNumber or "?" } }))

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function frame()
	runCallback("OnFrame")
	local p = prompt()
	if p then
		__mainObject__.promptMsg = nil
		error("PoB error: " .. tostring(p))
	end
end

local function requireBuild()
	if not build or not build.calcsTab or not build.calcsTab.mainOutput then
		error("no build loaded; call load_xml first")
	end
end

local function cleanText(s)
	if type(s) ~= "string" then return s end
	return (s:gsub("%^x%x%x%x%x%x%x", ""):gsub("%^%d", ""))
end

local function numericOutput(out, fields)
	local res = {}
	if fields and #fields > 0 then
		for _, k in ipairs(fields) do
			local v = out[k]
			if type(v) == "number" or type(v) == "boolean" or type(v) == "string" then res[k] = v end
		end
	else
		for k, v in pairs(out) do
			if type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge then res[k] = v
			elseif type(v) == "boolean" then res[k] = v end
		end
	end
	return res
end

-- Stats most build decisions need; anything else is available via `fields` or `all`.
local KEY_STATS = {
	"FullDPS", "TotalDPS", "CombinedDPS", "TotalDotDPS", "BleedDPS", "IgniteDPS", "PoisonDPS",
	"ImpaleDPS", "CullingDPS", "AverageHit", "Speed", "CritChance", "CritMultiplier", "HitChance",
	"Life", "LifeUnreserved", "EnergyShield", "Mana", "ManaUnreserved", "Spirit", "Ward", "Armour", "Evasion",
	"TotalEHP", "PhysicalMaximumHitTaken", "FireMaximumHitTaken", "ColdMaximumHitTaken",
	"LightningMaximumHitTaken", "ChaosMaximumHitTaken",
	"FireResist", "ColdResist", "LightningResist", "ChaosResist",
	"FireResistOverCap", "ColdResistOverCap", "LightningResistOverCap",
	"BlockChance", "SpellBlockChance", "SpellSuppressionChance", "EffectiveSpellSuppressionChance",
	"AttackDodgeChance", "SpellDodgeChance", "MeleeEvadeChance", "ProjectileEvadeChance",
	"LifeRegenRecovery", "EnergyShieldRegenRecovery", "ManaRegenRecovery", "LifeLeechGainRate",
	"NetLifeRegen", "NetManaRegen", "ManaPerSecondCost", "LifePerSecondCost", "ManaCost",
	"MovementSpeedMod", "EffectiveMovementSpeedMod", "Str", "Dex", "Int", "ReqStr", "ReqDex", "ReqInt",
	"PowerChargesMax", "FrenzyChargesMax", "EnduranceChargesMax", "StunAvoidChance",
}

local function mainSkillInfo()
	local sg = build.skillsTab and build.skillsTab.socketGroupList and build.skillsTab.socketGroupList[build.mainSocketGroup]
	if not sg then return nil end
	local active = sg.displaySkillList and sg.displaySkillList[sg.mainActiveSkill or 1]
	local name = active and active.activeEffect and active.activeEffect.grantedEffect and active.activeEffect.grantedEffect.name
	return { group_index = build.mainSocketGroup, label = sg.label, skill = name, slot = sg.slot }
end

local function socketGroups()
	local res = {}
	for i, sg in ipairs(build.skillsTab.socketGroupList or {}) do
		local gems = {}
		for _, g in ipairs(sg.gemList or {}) do
			gems[#gems + 1] = { name = g.nameSpec or (g.grantedEffect and g.grantedEffect.name),
				level = g.level, quality = g.quality, enabled = g.enabled ~= false }
		end
		res[#res + 1] = { index = i, label = sg.label, slot = sg.slot, enabled = sg.enabled ~= false,
			main = (i == build.mainSocketGroup), gems = gems }
	end
	return res
end

local function equippedItems()
	local res = {}
	local itemsTab = build.itemsTab
	if not itemsTab then return res end
	for slotName, slot in pairs(itemsTab.slots or {}) do
		local id = slot.selItemId
		local item = id and id ~= 0 and itemsTab.items[id]
		if item then
			res[#res + 1] = { slot = slotName, name = item.name, rarity = item.rarity, base = item.baseName,
				id = id, ignored_lines = (function()
					local n = 0
					for _, l in ipairs(item.explicitModLines or {}) do if l.extra then n = n + 1 end end
					return n
				end)() }
		end
	end
	table.sort(res, function(a, b) return a.slot < b.slot end)
	return res
end

-- Config options that are set to something other than their default, with labels.
local function configList()
	local cfg = build.configTab
	local res = {}
	for _, opt in ipairs(cfg.varList or {}) do
		local var = opt.var
		if var and cfg.input[var] ~= nil then
			local v = cfg.input[var]
			local default = cfg:GetDefaultState(var, type(v))
			if v ~= default then
				res[#res + 1] = { var = var, value = v, default = default, label = cleanText(opt.label),
					section = opt.section, type = opt.type }
			end
		end
	end
	return res
end

local function recalc()
	build.buildFlag = true
	frame()
	frame()
end

---------------------------------------------------------------------------
-- Commands
---------------------------------------------------------------------------
local commands = {}

function commands.ping() return { pong = true } end

function commands.load_xml(args)
	assert(args.xml, "args.xml required")
	loadBuildFromXML(args.xml, args.name or "agent")
	frame()
	requireBuild()
	return { loaded = true, main_skill = mainSkillInfo() }
end

function commands.info()
	requireBuild()
	local spec = build.spec
	return {
		class = spec and spec.curClassName, ascendancy = spec and spec.curAscendClassName,
		level = build.characterLevel, target_version = build.targetVersion,
		tree_version = spec and spec.treeVersion,
		allocated_nodes = spec and (function() local n = 0 for _ in pairs(spec.allocNodes or {}) do n = n + 1 end return n end)(),
		main_skill = mainSkillInfo(), socket_groups = socketGroups(), items = equippedItems(),
		config = configList(),
	}
end

function commands.stats(args)
	requireBuild()
	args = args or {}
	local out = build.calcsTab.mainOutput
	local fields = args.all and {} or (args.fields or KEY_STATS)
	local res = numericOutput(out, fields)
	if out.Minion and args.minion ~= false then
		res.Minion = numericOutput(out.Minion, (not args.all) and { "TotalDPS", "CombinedDPS", "Life", "Speed" } or {})
	end
	return res
end

function commands.config_list() requireBuild(); return configList() end

function commands.set_config(args)
	requireBuild()
	assert(type(args.values) == "table", "args.values (object) required")
	for var, v in pairs(args.values) do
		if v == json.null then v = nil end
		build.configTab.input[var] = v
	end
	build.configTab:BuildModList()
	recalc()
	return { applied = true }
end

function commands.set_main_skill(args)
	requireBuild()
	local idx = tonumber(args.group_index)
	assert(idx and build.skillsTab.socketGroupList[idx], "valid group_index required")
	build.mainSocketGroup = idx
	if args.active_index then build.skillsTab.socketGroupList[idx].mainActiveSkill = tonumber(args.active_index) end
	recalc()
	return { main_skill = mainSkillInfo() }
end

function commands.save_xml()
	requireBuild()
	return { xml = build:SaveDB("agent") }
end

function commands.lua(args)
	assert(args.code, "args.code required")
	local fn, err = loadstring(args.code, "=agent")
	if not fn then error(err) end
	local env = setmetatable({ build = build, json = json }, { __index = _G })
	setfenv(fn, env)
	local r = fn()
	if type(r) == "table" then
		local ok, s = pcall(json.encode, r)
		if ok then return json.decode(s) end
		return tostring(r)
	end
	return r
end

---------------------------------------------------------------------------
-- Main loop
---------------------------------------------------------------------------
for line in io.stdin:lines() do
	if line:match("%S") then
		local req, _, perr = json.decode(line)
		if not req then
			emit(json.encode({ id = json.null, ok = false, error = "bad json: " .. tostring(perr) }))
		else
			local handler = commands[req.cmd]
			if not handler then
				emit(json.encode({ id = req.id, ok = false, error = "unknown cmd: " .. tostring(req.cmd) }))
			else
				local ok, res = xpcall(function() return handler(req.args or {}) end, debug.traceback)
				if ok then
					emit(json.encode({ id = req.id, ok = true, result = res }, { exception = function() return json.null end }))
				else
					emit(json.encode({ id = req.id, ok = false, error = tostring(res) }))
				end
			end
		end
	end
end
