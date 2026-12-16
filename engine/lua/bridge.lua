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

-- Everything PoB prints goes to stderr. The last line is kept: on a startup error
-- HeadlessWrapper prints the message and returns early.
local lastPrinted
print = function(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
	lastPrinted = table.concat(parts, "\t")
	io.stderr:write(lastPrinted, "\n")
end

package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path

---------------------------------------------------------------------------
-- Overlay loading: PoB ships a patched LuaJIT with syntax extensions (+=, continue, ?.).
-- `poe-agent pob setup` transpiles affected files to standard Lua into an overlay
-- directory (POE_AGENT_OVERLAY, mirroring the PoB checkout root). Load those first.
---------------------------------------------------------------------------
local overlay = os.getenv("POE_AGENT_OVERLAY")

local function overlayPath(path)
	if not overlay or not path then return nil end
	local rel = path:gsub("^%./", "")
	if rel:sub(1, 1) == "/" or rel:match("^%a:[/\\]") then return nil end
	if rel:sub(1, 3) == "../" then rel = rel:sub(4) else rel = "src/" .. rel end
	local full = overlay .. "/" .. rel
	local f = io.open(full, "rb")
	if f then f:close(); return full end
	return nil
end

local l_loadfile = loadfile
loadfile = function(path, ...)
	return l_loadfile(overlayPath(path) or path, ...)
end
dofile = function(path)
	local fn, err = loadfile(path)
	if not fn then error(err, 2) end
	return fn()
end
-- Searcher that prefers overlay copies of modules found on package.path.
table.insert(package.loaders, 2, function(name)
	local fname = name:gsub("%.", "/")
	for pattern in package.path:gmatch("[^;]+") do
		local path = pattern:gsub("%?", fname)
		local ov = overlayPath(path)
		if ov then
			local fn, err = l_loadfile(ov)
			if not fn then error(err) end
			return fn
		end
	end
	return nil
end)

---------------------------------------------------------------------------
-- Boot PoB
---------------------------------------------------------------------------
-- HeadlessWrapper waits on io.read("*l") after a startup error; our stdin is the command
-- pipe, so that would hang forever. Neutralise it for the duration of boot.
local realRead = io.read
io.read = function() return nil end
local bootOk, bootErr = pcall(dofile, "HeadlessWrapper.lua")
io.read = realRead
local json = require("dkjson")

local function prompt()
	local m = __mainObject__ or mainObject
	return m and m.promptMsg
end

-- `build` is set only after a clean start (PoE2's HeadlessWrapper keeps mainObject local,
-- so its promptMsg is invisible here).
if not bootOk or prompt() or type(build) ~= "table" then
	emit(json.encode({ id = 0, ok = false, error = "boot failed: " .. tostring(bootErr or prompt() or lastPrinted or "unknown error") }))
	os.exit(1)
end

-- Real Inflate/Deflate. PoB's headless stubs return "", which breaks anything that reads
-- compressed data at runtime (timeless jewel lookup tables crash on load). Uses the system zlib
-- through LuaJIT's FFI; if zlib can't be loaded the stubs stay and timeless jewels stay broken.
do
	local okFfi, ffi = pcall(require, "ffi")
	local z
	if okFfi then
		pcall(ffi.cdef, [[
			typedef struct { const unsigned char *next_in; unsigned avail_in; unsigned long total_in;
				unsigned char *next_out; unsigned avail_out; unsigned long total_out;
				const char *msg; void *state; void *zalloc; void *zfree; void *opaque;
				int data_type; unsigned long adler; unsigned long reserved; } pa_z_stream;
			const char *zlibVersion(void);
			int inflateInit2_(pa_z_stream *s, int windowBits, const char *version, int size);
			int inflate(pa_z_stream *s, int flush);
			int inflateEnd(pa_z_stream *s);
			int deflateInit2_(pa_z_stream *s, int level, int method, int windowBits, int memLevel, int strategy, const char *version, int size);
			int deflate(pa_z_stream *s, int flush);
			int deflateEnd(pa_z_stream *s);
		]])
		for _, name in ipairs({ "z", "libz.so.1", "libz.1.dylib", "zlib1" }) do
			local ok, lib = pcall(ffi.load, name)
			if ok then z = lib break end
		end
	end
	if z then
		local CHUNK = 262144
		local function run(init, step, finish, data, flushAll)
			local strm = ffi.new("pa_z_stream")
			if init(strm) ~= 0 then return nil, "zlib init failed" end
			local input = ffi.cast("const unsigned char *", data)
			strm.next_in, strm.avail_in = input, #data
			local out, buf = {}, ffi.new("unsigned char[?]", CHUNK)
			local ret
			repeat
				strm.next_out, strm.avail_out = buf, CHUNK
				ret = step(strm, flushAll)
				if ret ~= 0 and ret ~= 1 then finish(strm); return nil, "zlib error " .. ret end
				out[#out + 1] = ffi.string(buf, CHUNK - strm.avail_out)
			until ret == 1 or (strm.avail_in == 0 and strm.avail_out ~= 0)
			finish(strm)
			return table.concat(out)
		end
		function Inflate(data)
			if type(data) ~= "string" or data == "" then return nil, "no data" end
			-- 15 + 32: zlib or gzip header, detected automatically (as SimpleGraphic does)
			return run(function(s) return z.inflateInit2_(s, 47, z.zlibVersion(), ffi.sizeof("pa_z_stream")) end,
				z.inflate, z.inflateEnd, data, 0)
		end
		function Deflate(data, isGzip)
			if type(data) ~= "string" then return nil, "no data" end
			return run(function(s) return z.deflateInit2_(s, 9, 8, isGzip and 31 or 15, 8, 0, z.zlibVersion(), ffi.sizeof("pa_z_stream")) end,
				z.deflate, z.deflateEnd, data, 4)
		end
	end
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
local function configVarList()
	return package.loaded["Modules.ConfigOptions"] or require("Modules.ConfigOptions")
end

-- The value PoB itself uses when an option is at its default. Lists keep a concrete default
-- (e.g. enemyIsBoss = "Pinnacle": unset would mean "No" in the calc); other types are unset.
local function configResetValue(var)
	for _, opt in ipairs(configVarList()) do
		if opt.var == var then
			if opt.type == "list" and opt.list then
				local d = build.configTab:GetDefaultState(var, type(opt.list[1] and opt.list[1].val))
				if d ~= nil then return d end
				local item = opt.list[opt.defaultIndex or 1]
				return item and item.val
			end
			return nil
		end
	end
	return nil
end

local function configList()
	local cfg = build.configTab
	local res, section, seen = {}, nil, {}
	for _, opt in ipairs(configVarList()) do
		if opt.section then section = opt.section end
		local var = opt.var
		if var and not seen[var] and cfg.input[var] ~= nil then
			seen[var] = true
			local v = cfg.input[var]
			local default = cfg:GetDefaultState(var, type(v))
			if v ~= default then
				res[#res + 1] = { var = var, value = v, default = default, label = cleanText(opt.label),
					section = section, type = opt.type }
			end
		end
	end
	return res
end

-- PoB 2.69+ constructs objects as new("Item"):Item(raw); older forks (PoB-PoE2 0.23) as
-- new("Item", raw). The new style rejects the extra argument before doing anything.
local function newItem(raw)
	local ok, obj = pcall(new, "Item", raw)
	if ok then return obj end
	return new("Item"):Item(raw)
end

-- Custom modifiers: PoB 2.69+ keeps them as blocks per config set (customModsList); older
-- forks (PoB-PoE2 0.23) as one text field, configTab.input.customMods.
local function customModBlocks()
	local cfg = build.configTab
	local set = cfg.configSets and cfg.configSets[cfg.activeConfigSetId]
	if set and set.customModsList then
		local res = {}
		for _, b in ipairs(set.customModsList) do
			if b.text and b.text:match("%S") then
				res[#res + 1] = { title = b.title, enabled = b.enabled ~= false, text = b.text }
			end
		end
		return res, set.customModsList
	end
	local t = cfg.input.customMods
	if t and t:match("%S") then return { { title = "Custom", enabled = true, text = t } }, nil end
	return {}, nil
end

-- Turn all custom mods off (returns a function that restores them).
local function disableCustomMods()
	local cfg = build.configTab
	local _, list = customModBlocks()
	if list then
		local saved = {}
		for i, b in ipairs(list) do saved[i] = b.enabled; b.enabled = false end
		return function() for i, b in ipairs(list) do b.enabled = saved[i] end end
	end
	local t = cfg.input.customMods
	cfg.input.customMods = nil
	return function() cfg.input.customMods = t end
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

function commands.new_build(args)
	newBuild()
	frame()
	if args and args.class then commands.set_class(args) end
	return { created = true, class = build.spec.curClassName, ascendancy = build.spec.curAscendClassName,
		tree_version = build.spec.treeVersion }
end

function commands.set_class(args)
	requireBuild()
	local tree = build.spec.tree
	local classId = args.class and tree.classNameMap[args.class]
	if args.class and not classId then
		local names = {}
		for name in pairs(tree.classNameMap) do names[#names + 1] = name end
		error("unknown class '" .. tostring(args.class) .. "'; valid: " .. table.concat(names, ", "))
	end
	if classId then build.spec:SelectClass(classId) end
	if args.ascendancy then
		local entry = tree.ascendNameMap[args.ascendancy]
		if not entry or entry.classId ~= build.spec.curClassId then
			local names = {}
			for _, a in pairs(build.spec.curClass.classes or {}) do names[#names + 1] = a.name end
			error("ascendancy '" .. tostring(args.ascendancy) .. "' not valid for " .. tostring(build.spec.curClassName) .. "; valid: " .. table.concat(names, ", "))
		end
		build.spec:SelectAscendClass(entry.ascendClassId)
	end
	build.spec:BuildAllDependsAndPaths()
	recalc()
	return { class = build.spec.curClassName, ascendancy = build.spec.curAscendClassName }
end

function commands.info()
	requireBuild()
	local spec = build.spec
	return {
		pob_latest_tree = latestTreeVersion,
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
	-- PoB has no "ResistMax" output; the cap is the resist plus what's missing to reach it.
	for _, el in ipairs({ "Fire", "Cold", "Lightning", "Chaos" }) do
		local r, miss = out[el .. "Resist"], out["Missing" .. el .. "Resist"]
		if type(r) == "number" and type(miss) == "number" then res[el .. "ResistMax"] = r + miss end
	end
	if out.Minion and args.minion ~= false then
		res.Minion = numericOutput(out.Minion, (not args.all) and { "TotalDPS", "CombinedDPS", "Life", "Speed" } or {})
	end
	return res
end

function commands.config_list() requireBuild(); return configList() end

function commands.set_config(args)
	requireBuild()
	assert(type(args.values) == "table" or type(args.reset) == "table", "args.values (object) or args.reset (list) required")
	args.values = args.values or {}
	for var, v in pairs(args.values) do
		if v == json.null then v = nil end
		build.configTab.input[var] = v
	end
	-- JSON nulls never reach args.values (dkjson decodes them to nil), so resets come as a list.
	for _, var in ipairs(args.reset or {}) do build.configTab.input[var] = configResetValue(var) end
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
	local env = setmetatable({ build = build, json = json, commands = commands }, { __index = _G })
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
-- Build editing primitives (used by create/improve workflows)
---------------------------------------------------------------------------
local function findNodes(query, limit)
	local res, q = {}, query:lower()
	for id, node in pairs(build.spec.nodes) do
		local name = node.dn or node.name
		local hit = name and name:lower():find(q, 1, true)
		if not hit and node.sd then
			for _, line in ipairs(node.sd) do
				if line:lower():find(q, 1, true) then hit = true; break end
			end
		end
		if hit and not node.isProxy then
			res[#res + 1] = { id = id, name = name, type = node.type, allocated = node.alloc and true or false,
				path_cost = node.pathDist, ascendancy = node.ascendancyName, stats = node.sd }
		end
	end
	table.sort(res, function(a, b)
		local ta = (a.type == "Keystone" and 0) or (a.type == "Notable" and 1) or 2
		local tb = (b.type == "Keystone" and 0) or (b.type == "Notable" and 1) or 2
		if ta ~= tb then return ta < tb end
		return (a.path_cost or 999) < (b.path_cost or 999)
	end)
	while #res > (limit or 25) do table.remove(res) end
	return res
end

local function resolveNode(ref)
	local id = tonumber(ref)
	if id and build.spec.nodes[id] then return build.spec.nodes[id] end
	local q = tostring(ref):lower()
	local best
	for _, node in pairs(build.spec.nodes) do
		local name = (node.dn or node.name or ""):lower()
		if name == q and not node.isProxy then
			if not best or (node.pathDist or 999) < (best.pathDist or 999) then best = node end
		end
	end
	return best
end

function commands.find_nodes(args)
	requireBuild()
	return findNodes(assert(args.query, "args.query required"), args.limit)
end

function commands.alloc_nodes(args)
	requireBuild()
	local done, failed = {}, {}
	for _, ref in ipairs(args.nodes or {}) do
		local node = resolveNode(ref)
		if node and node.path then
			build.spec:AllocNode(node)
			build.spec:BuildAllDependsAndPaths()
			done[#done + 1] = { id = node.id, name = node.dn }
		else
			local reason = not node and "not found"
				or node.type == "Mastery" and "mastery not reachable: allocate a notable in its group first"
				or "no path from allocated tree"
			failed[#failed + 1] = { ref = ref, reason = reason }
		end
	end
	build.spec:AddUndoState()
	recalc()
	local used = build.spec:CountAllocNodes()
	return { allocated = done, failed = failed, points_used = used }
end

function commands.dealloc_nodes(args)
	requireBuild()
	local done, failed = {}, {}
	for _, ref in ipairs(args.nodes or {}) do
		local node = resolveNode(ref)
		if node and node.alloc then
			build.spec:DeallocNode(node)
			build.spec:BuildAllDependsAndPaths()
			done[#done + 1] = { id = node.id, name = node.dn }
		else
			failed[#failed + 1] = { ref = ref, reason = node and "not allocated" or "not found" }
		end
	end
	recalc()
	return { deallocated = done, failed = failed, points_used = (build.spec:CountAllocNodes()) }
end

function commands.add_item(args)
	requireBuild()
	local item = newItem((assert(args.text, "args.text (item text as copied in game) required")))
	if not item.base then error("PoB could not parse the item base") end
	item:NormaliseQuality()
	local slot = args.slot and build.itemsTab.slots[args.slot]
	if args.slot and not slot then error("unknown slot: " .. tostring(args.slot)) end
	build.itemsTab:AddItem(item, args.slot ~= nil)
	if slot then
		slot:SetSelItemId(item.id)
	end
	build.itemsTab:PopulateSlots()
	build.itemsTab:AddUndoState()
	recalc()
	local unsupported = {}
	for k, v in pairs(item) do
		if type(k) == "string" and k:match("ModLines$") and type(v) == "table" then
			for _, l in ipairs(v) do if l.extra then unsupported[#unsupported + 1] = l.line end end
		end
	end
	return { id = item.id, name = item.name, slot = args.slot, unsupported_lines = unsupported }
end

function commands.unequip(args)
	requireBuild()
	local slot = build.itemsTab.slots[assert(args.slot, "args.slot required")]
	if not slot then error("unknown slot: " .. tostring(args.slot)) end
	slot:SetSelItemId(0)
	build.itemsTab:PopulateSlots()
	recalc()
	return { unequipped = args.slot }
end

function commands.add_skill_group(args)
	requireBuild()
	-- text format, one gem per line: "Gem Name 20/20 1" (level/quality count); optional "Slot: X", "Label: Y"
	local before = #build.skillsTab.socketGroupList
	-- PoB wants "Name 20/20 1" (trailing count); accept "Name 20/20" too.
	local text = assert(args.text, "args.text required"):gsub("[^\n]+", function(l)
		-- PoB names supports without the in-game " Support" suffix.
		l = l:gsub(" Support( %d+/%d+)", "%1")
		if l:match("%d+/%d+%s*%a*%s*$") then return (l:gsub("%s*$", "")) .. " 1" end
		return l
	end)
	build.skillsTab:PasteSocketGroup(text)
	if #build.skillsTab.socketGroupList == before then error("no gems parsed; format is 'Gem Name 20/20 1' per line") end
	local idx = #build.skillsTab.socketGroupList
	build.skillsTab:ProcessSocketGroup(build.skillsTab.socketGroupList[idx])
	if args.main then build.mainSocketGroup = idx end
	recalc()
	return { group_index = idx, groups = socketGroups() }
end

function commands.remove_skill_group(args)
	requireBuild()
	local idx = tonumber(args.group_index)
	assert(idx and build.skillsTab.socketGroupList[idx], "valid group_index required")
	table.remove(build.skillsTab.socketGroupList, idx)
	if build.mainSocketGroup >= idx then build.mainSocketGroup = math.max(1, build.mainSocketGroup - 1) end
	recalc()
	return { groups = socketGroups() }
end

function commands.set_level(args)
	requireBuild()
	build.characterLevel = assert(tonumber(args.level), "args.level required")
	build.characterLevelAutoMode = false
	build.configTab:BuildModList()
	recalc()
	return { level = build.characterLevel }
end

function commands.search_data(args)
	local q = assert(args.query, "args.query required"):lower()
	local kind = args.kind or "any"
	local res, limit = {}, args.limit or 20
	local function add(entry) if #res < limit then res[#res + 1] = entry end end
	if kind == "any" or kind == "unique" then
		for name, item in pairs(main.uniqueDB.list) do
			if name:lower():find(q, 1, true) then
				add({ kind = "unique", name = name, base = item.baseName, raw = args.full and item.raw or nil })
			end
		end
	end
	if kind == "any" or kind == "gem" then
		for _, gem in pairs(((build and build.data) or data).gems or {}) do
			if gem.name and gem.name:lower():find(q, 1, true) then
				add({ kind = "gem", name = gem.name, tags = gem.tagString, req_level = gem.reqLevel,
					description = args.full and gem.grantedEffect and gem.grantedEffect.description or nil })
			end
		end
	end
	if kind == "any" or kind == "base" then
		local seen = {}
		for key, base in pairs(((build and build.data) or data).itemBases or {}) do
			local name = base.name or key  -- PoB 0.26+ keys PoE2 bases by metadata id
			if not seen[name] and name:lower():find(q, 1, true) then
				seen[name] = true
				add({ kind = "base", name = name, type = base.type, req = base.req })
			end
		end
	end
	return res
end

---------------------------------------------------------------------------
-- Reality check: audit, validate
---------------------------------------------------------------------------
local AUDIT_KEYS = { "FullDPS", "CombinedDPS", "TotalDPS", "TotalDotDPS", "TotalEHP", "Life", "EnergyShield",
	"PhysicalMaximumHitTaken", "FireMaximumHitTaken", "ColdMaximumHitTaken", "LightningMaximumHitTaken",
	"ChaosMaximumHitTaken" }

local function snap()
	local out, res = build.calcsTab.mainOutput, {}
	for _, k in ipairs(AUDIT_KEYS) do
		local v = out[k]
		if type(v) == "number" and v == v and v ~= math.huge then res[k] = v end
	end
	if out.Minion then res.MinionDPS = out.Minion.CombinedDPS or out.Minion.TotalDPS end
	return res
end

local function delta(base, now)
	local d = setmetatable({}, { __jsontype = "object" })
	for k, v in pairs(base) do
		local n = now[k]
		if n and v ~= 0 and math.abs(n - v) / math.abs(v) > 0.005 then
			d[k] = { from = v, to = n, pct = math.floor((n - v) / math.abs(v) * 1000 + 0.5) / 10 }
		end
	end
	return d
end

local function unsupportedLines()
	local res = {}
	for _, it in ipairs(equippedItems()) do
		local item = build.itemsTab.items[it.id]
		for k, v in pairs(item) do
			if type(k) == "string" and k:match("ModLines$") and type(v) == "table" then
				for _, l in ipairs(v) do
					if l.extra then res[#res + 1] = { slot = it.slot, item = it.name, line = l.line } end
				end
			end
		end
	end
	return res
end

function commands.audit(args)
	requireBuild()
	local base = snap()
	local entries = {}
	local cfg = build.configTab
	-- 1. Every non-default config option: reset it alone and measure.
	for _, c in ipairs(configList()) do
		cfg.input[c.var] = configResetValue(c.var)
		cfg:BuildModList(); recalc()
		entries[#entries + 1] = { kind = "config", var = c.var, label = c.label, value = c.value,
			effect_when_reset = delta(base, snap()) }
		cfg.input[c.var] = c.value
	end
	cfg:BuildModList(); recalc()
	-- 2. Active flasks (and tinctures / charms where present).
	local flaskSlots = {}
	for name, slot in pairs(build.itemsTab.slots) do
		if (name:match("^Flask") or name:match("^Charm") or name:match("^Tincture")) and slot.active and slot.selItemId ~= 0 then
			flaskSlots[#flaskSlots + 1] = name
		end
	end
	table.sort(flaskSlots)
	if #flaskSlots > 0 then
		local function setActive(state)
			for _, name in ipairs(flaskSlots) do
				local slot = build.itemsTab.slots[name]
				slot.active = state
				if build.itemsTab.activeItemSet[name] then build.itemsTab.activeItemSet[name].active = state end
			end
		end
		setActive(false); recalc()
		entries[#entries + 1] = { kind = "flasks", slots = flaskSlots, effect_when_reset = delta(base, snap()) }
		setActive(true); recalc()
	end
	-- 2b. Custom modifiers: the classic way to make PoB say anything.
	local customs = customModBlocks()
	local anyOn = false
	for _, b in ipairs(customs) do if b.enabled then anyOn = true end end
	if anyOn then
		local restore = disableCustomMods()
		cfg:BuildModList(); recalc()
		entries[#entries + 1] = { kind = "custom_mods", blocks = customs, effect_when_reset = delta(base, snap()) }
		restore()
		cfg:BuildModList(); recalc()
	end
	-- 3. Boss presets (realistic targets).
	local bossOpt
	for _, opt in ipairs(configVarList()) do if opt.var == "enemyIsBoss" then bossOpt = opt end end
	local bosses = {}
	if bossOpt and bossOpt.list then
		local orig = cfg.input.enemyIsBoss
		for _, item in ipairs(bossOpt.list) do
			cfg.input.enemyIsBoss = item.val
			cfg:BuildModList(); recalc()
			local s = snap()
			bosses[#bosses + 1] = { value = item.val, label = cleanText(item.label),
				FullDPS = s.FullDPS, CombinedDPS = s.CombinedDPS, TotalDPS = s.TotalDPS }
		end
		cfg.input.enemyIsBoss = orig
		cfg:BuildModList(); recalc()
	end
	-- 4. Full DPS composition.
	local fullDps = {}
	for i, sg in ipairs(build.skillsTab.socketGroupList or {}) do
		if sg.includeInFullDPS then
			local count = 1
			for _, g in ipairs(sg.gemList or {}) do if (g.count or 1) > count then count = g.count end end
			fullDps[#fullDps + 1] = { index = i, label = sg.label, slot = sg.slot, count = count }
		end
	end
	local out = build.calcsTab.mainOutput
	local fullDpsSkills = {}
	for _, sk in ipairs(out.SkillDPS or {}) do
		fullDpsSkills[#fullDpsSkills + 1] = { name = sk.name, dps = sk.dps, count = sk.count, source = sk.source }
	end
	return {
		baseline = base,
		assumptions = entries,
		boss_presets = bosses,
		full_dps_groups = fullDps,
		full_dps_skills = fullDpsSkills,
		custom_mods = customModBlocks(),
		unsupported_item_lines = unsupportedLines(),
		pob_warnings = commands.warnings(),
	}
end

function commands.warnings()
	requireBuild()
	local res = {}
	local w = build.controls and build.controls.warnings and build.controls.warnings.lines
	for _, l in ipairs(w or {}) do res[#res + 1] = cleanText(l) end
	return res
end

function commands.validate()
	requireBuild()
	local o = build.calcsTab.mainOutput
	local issues = {}
	local function add(sev, msg) issues[#issues + 1] = { severity = sev, message = msg } end
	for _, el in ipairs({ "Fire", "Cold", "Lightning" }) do
		local r = o[el .. "Resist"]
		local max = (r and o["Missing" .. el .. "Resist"]) and (r + o["Missing" .. el .. "Resist"]) or 75
		if r and r < max then add("high", string.format("%s resistance %d%% below its max %d%%", el, r, max)) end
	end
	if o.ChaosResist and o.ChaosResist < 0 then add("medium", string.format("Chaos resistance is negative (%d%%)", o.ChaosResist)) end
	for _, a in ipairs({ "Str", "Dex", "Int" }) do
		if o["Req" .. a] and o[a] and o[a] < o["Req" .. a] then
			add("high", string.format("%s %d below requirement %d", a, o[a], o["Req" .. a]))
		end
	end
	if o.ManaUnreserved and o.ManaUnreserved < 0 then add("high", "Mana reservation exceeds mana") end
	if o.LifeUnreserved and o.LifeUnreserved < 1 then add("high", "Life fully reserved") end
	if o.SpiritUnreserved and o.SpiritUnreserved < 0 then add("high", "Spirit reservation exceeds Spirit") end
	if o.NetManaRegen and o.ManaPerSecondCost and o.ManaPerSecondCost > 0 and o.NetManaRegen < 0 then
		add("medium", string.format("Mana not sustained while using main skill (net %.1f/s)", o.NetManaRegen))
	end
	local used, ascUsed = build.spec:CountAllocNodes()
	for _, w in ipairs(commands.warnings()) do add("pob", w) end
	for _, u in ipairs(unsupportedLines()) do add("unsupported", u.slot .. ": " .. u.line) end
	return { issues = issues, points_used = used, ascendancy_points_used = ascUsed, level = build.characterLevel }
end


---------------------------------------------------------------------------
-- UI data: static tree layout, one-call build view, full config option list
---------------------------------------------------------------------------
local NODE_TYPE = { Normal = "n", Notable = "N", Keystone = "K", Mastery = "M", Socket = "J",
	ClassStart = "C", AscendClassStart = "A" }

-- Static passive tree geometry for the loaded build's tree version (cache per version on the client).
function commands.tree_layout()
	requireBuild()
	local t = build.spec.tree
	local nodes, edges, groups, seen = {}, {}, {}, {}
	for id, node in pairs(t.nodes) do
		if node.x and node.y then
			local gid = node.g or (node.group and node.group.id)
			if node.group and gid and not groups[tostring(gid)] then
				groups[tostring(gid)] = { x = node.group.x, y = node.group.y }
			end
			nodes[#nodes + 1] = {
				id = id, x = math.floor(node.x + 0.5), y = math.floor(node.y + 0.5),
				n = cleanText(node.dn or node.name), t = NODE_TYPE[node.type] or "n",
				sd = node.sd, g = gid, o = node.o, asc = node.ascendancyName,
				cls = node.classStartIndex, jewel = node.isJewelSocket or nil,
				pts = node.passivePointsGranted and node.passivePointsGranted > 0 and node.passivePointsGranted or nil,
			}
			for _, otherId in ipairs(node.linkedId or {}) do
				local other = t.nodes[otherId] or { id = otherId }
				local a, b = id, otherId
				if a > b then a, b = b, a end
				local key = a .. ":" .. b
				if not seen[key] and node.type ~= "Mastery" and other.type ~= "Mastery"
					and node.ascendancyName == other.ascendancyName
					and not (node.type == "ClassStart" and other.ascendancyName) then
					seen[key] = true
					-- same group + same orbit => drawn as an arc around the group centre
					local arc = (node.g == other.g and node.o == other.o and (node.o or 0) > 0) or nil
					edges[#edges + 1] = { a, b, arc and 1 or 0 }
				end
			end
		end
	end
	table.sort(nodes, function(x, y) return x.id < y.id end)
	return { tree_version = build.spec.treeVersion, bounds = { t.min_x, t.min_y, t.max_x, t.max_y },
		orbit_radii = t.orbitRadii, groups = groups, nodes = nodes, edges = edges,
		classes = (function()
			local res = {}
			for i, c in pairs(t.classes or {}) do
				local asc = {}
				for _, a in ipairs(c.classes or {}) do asc[#asc + 1] = a.name end
				res[#res + 1] = { index = i, name = c.name, ascendancies = asc }
			end
			table.sort(res, function(a, b) return a.index < b.index end)
			return res
		end)() }
end

-- Every config option PoB offers, with current value, default and choices.
function commands.config_options()
	requireBuild()
	local cfg = build.configTab
	local res, section, seen = {}, nil, {}
	for _, opt in ipairs(configVarList()) do
		if opt.section then section = opt.section end
		local var = opt.var
		if var and not seen[var] and opt.type then
			seen[var] = true
			local v = cfg.input[var]
			local default = cfg:GetDefaultState(var, opt.type == "check" and "boolean" or (opt.type == "list" and type(v)) or "number")
			local choices
			if opt.list then
				choices = {}
				for _, c in ipairs(opt.list) do choices[#choices + 1] = { val = c.val, label = cleanText(c.label) } end
			end
			res[#res + 1] = { var = var, label = cleanText(opt.label), section = section, type = opt.type,
				value = v, default = opt.defaultState ~= nil and opt.defaultState or default, choices = choices,
				tooltip = type(opt.tooltip) == "string" and cleanText(opt.tooltip) or nil,
				set = v ~= nil and v ~= default or nil }
		end
	end
	return res
end

-- Item mod lines in PoB's display order, by the line table PoB parsed them into.
local MOD_TABLES = { { "enchantModLines", "enchant" }, { "runeModLines", "rune" }, { "scourgeModLines", "scourge" },
	{ "implicitModLines", "implicit" }, { "explicitModLines", "explicit" }, { "crucibleModLines", "crucible" } }
-- PoB's per-line flags (Item.lua lineFlags, both forks).
local MOD_FLAGS = { "crafted", "fractured", "desecrated", "mutated", "synthesis", "eater", "exarch", "custom",
	"enchant", "implicit", "rune", "scourge", "crucible", "unscalable", "prefix", "suffix", "vestigial", "unveiled" }

-- One kind per line: the table PoB put it in, refined by its strongest flag.
local function modKind(base, l)
	if base == "explicit" then
		return l.fractured and "fractured" or l.desecrated and "desecrated" or l.mutated and "mutated"
			or l.crafted and "crafted" or l.custom and "custom" or "explicit"
	elseif base == "implicit" then
		return l.synthesis and "synthesised" or l.eater and "eater" or l.exarch and "exarch"
			or l.crafted and "crafted-implicit" or l.custom and "custom" or "implicit"
	end
	return base
end

local function itemDetail(slotName, item, id)
	local mods = {}
	for _, tk in ipairs(MOD_TABLES) do
		for _, l in ipairs(item[tk[1]] or {}) do
			local flags = {}
			for _, f in ipairs(MOD_FLAGS) do if l[f] then flags[#flags + 1] = f end end
			local active = true
			if item.CheckModLineVariant then pcall(function() active = item:CheckModLineVariant(l) end) end
			mods[#mods + 1] = { line = cleanText(l.line), kind = modKind(tk[2], l),
				crafted = l.crafted or nil, unsupported = l.extra and true or nil,
				anoint = (tk[2] == "enchant" and type(l.line) == "string" and l.line:match("^Allocates ")) and true or nil,
				flags = #flags > 0 and flags or nil, inactive = (not active) or nil }
		end
	end
	local raw
	pcall(function() raw = item:BuildRaw() end)
	return { slot = slotName, id = id, name = cleanText(item.name), rarity = item.rarity, base = item.baseName,
		type = item.type, mods = mods, raw = raw, corrupted = item.corrupted or nil }
end

-- Everything the build UI shows, in one call.
function commands.view(args)
	requireBuild()
	local spec = build.spec
	local alloc = {}
	for id in pairs(spec.allocNodes or {}) do alloc[#alloc + 1] = id end
	table.sort(alloc)
	local used, ascUsed = spec:CountAllocNodes()
	-- PoB's own maximum (Build.lua EstimatePlayerProgress) is for level 100; one point per level below.
	local extra = build.calcsTab.mainOutput.ExtraPoints or 0
	local maxAt100 = 99 + (build.maxWeaponSets or 23) + extra
	local items = {}
	for slotName, slot in pairs(build.itemsTab.slots or {}) do
		local id = slot.selItemId
		local item = id and id ~= 0 and build.itemsTab.items[id]
		if item then items[#items + 1] = itemDetail(slotName, item, id) end
	end
	table.sort(items, function(a, b) return a.slot < b.slot end)
	local skills = {}
	for i, sg in ipairs(build.skillsTab.socketGroupList or {}) do
		local gems = {}
		for gi, g in ipairs(sg.gemList or {}) do
			local gd = g.gemData
			local ge = g.grantedEffect or (gd and (gd.grantedEffect or (gd.grantedEffectList and gd.grantedEffectList[1])))
			gems[#gems + 1] = { index = gi, name = g.nameSpec or (ge and ge.name), level = g.level, quality = g.quality,
				enabled = g.enabled ~= false, support = (ge and ge.support) or (gd and gd.tags and gd.tags.support) or false,
				-- PoB couldn't match the gem (removed or renamed since the build was made): it does nothing
				unknown = (not gd and not g.grantedEffect) or nil,
				color = (ge and ge.color) or (gd and gd.grantedEffect and gd.grantedEffect.color) or nil }
		end
		local actives = {}
		for _, a in ipairs(sg.displaySkillList or {}) do
			actives[#actives + 1] = a.activeEffect and a.activeEffect.grantedEffect and a.activeEffect.grantedEffect.name
		end
		skills[#skills + 1] = { index = i, label = sg.label, slot = sg.slot, enabled = sg.enabled ~= false,
			main = (i == build.mainSocketGroup), main_active = sg.mainActiveSkill or 1, actives = actives,
			include_full_dps = sg.includeInFullDPS or false, gems = gems }
	end
	return {
		game = gameName(), pob_version = launch and launch.versionNumber or "?",
		class = spec.curClassName, ascendancy = spec.curAscendClassName, level = build.characterLevel,
		tree_version = spec.treeVersion, pob_latest_tree = latestTreeVersion,
		allocated = alloc, points_used = used, ascendancy_points_used = ascUsed,
		points_max = maxAt100 - (100 - (build.characterLevel or 100)), points_max_at_100 = maxAt100,
		ascendancy_points_max = 8, unsupported_item_lines = unsupportedLines(),
		main_skill = mainSkillInfo(), stats = commands.stats({}), skills = skills, items = items,
		config = configList(), warnings = commands.warnings(), custom_mods = customModBlocks(),
	}
end

local function gemAt(args)
	local sg = build.skillsTab.socketGroupList[tonumber(args.group_index)]
	assert(sg, "valid group_index required")
	return sg, args.gem_index and sg.gemList[tonumber(args.gem_index)]
end

-- Edit one gem: level, quality, enabled.
function commands.set_gem(args)
	requireBuild()
	local sg, g = gemAt(args)
	assert(g, "valid gem_index required")
	if args.name and args.name ~= "" then
		-- Swap the gem: resolve the new name through PoB's own lookup, restore on failure.
		local prev = { nameSpec = g.nameSpec, gemId = g.gemId, skillId = g.skillId }
		g.nameSpec = tostring(args.name):gsub(" Support$", "")
		g.gemId, g.skillId = nil, nil
		build.skillsTab:ProcessSocketGroup(sg)
		if not g.gemData then
			local err = g.errMsg
			g.nameSpec, g.gemId, g.skillId = prev.nameSpec, prev.gemId, prev.skillId
			build.skillsTab:ProcessSocketGroup(sg)
			error("unknown gem: " .. tostring(args.name) .. (err and (" (" .. tostring(err) .. ")") or ""))
		end
		if not args.level and g.gemData.naturalMaxLevel and g.level > g.gemData.naturalMaxLevel + 1 then
			g.level = g.gemData.naturalMaxLevel
		end
	end
	if args.level then g.level = tonumber(args.level) end
	if args.quality then g.quality = tonumber(args.quality) end
	if args.enabled ~= nil then g.enabled = args.enabled and true or false end
	build.skillsTab:ProcessSocketGroup(sg)
	build.skillsTab:AddUndoState()
	recalc()
	return { group_index = tonumber(args.group_index), gem = { name = g.nameSpec, level = g.level, quality = g.quality, enabled = g.enabled } }
end

-- Toggle a socket group, or its Full DPS inclusion.
function commands.set_group(args)
	requireBuild()
	local sg = gemAt(args)
	if args.enabled ~= nil then sg.enabled = args.enabled and true or false end
	if args.include_full_dps ~= nil then sg.includeInFullDPS = args.include_full_dps and true or false end
	build.skillsTab:AddUndoState()
	recalc()
	return { group_index = tonumber(args.group_index), enabled = sg.enabled, include_full_dps = sg.includeInFullDPS }
end

---------------------------------------------------------------------------
-- Extensions: feature modules in engine/lua/ext/*.lua (embedded in the engine, written to
-- <home>/ext/ and listed in POE_AGENT_EXT). Each file is a chunk receiving `ctx` and adding
-- functions to ctx.commands. Bridge helpers are local to this file, so they are passed in.
---------------------------------------------------------------------------
local ctx = {
	commands = commands, json = json, build = function() return build end,
	requireBuild = requireBuild, recalc = recalc, frame = frame, cleanText = cleanText,
	numericOutput = numericOutput, KEY_STATS = KEY_STATS, mainSkillInfo = mainSkillInfo,
	socketGroups = socketGroups, configVarList = configVarList, configList = configList,
	configResetValue = configResetValue, snap = snap, delta = delta, resolveNode = resolveNode,
	unsupportedLines = unsupportedLines, gameName = gameName, itemDetail = itemDetail,
	NODE_TYPE = NODE_TYPE, newItem = newItem, customModBlocks = customModBlocks,
}
for path in (os.getenv("POE_AGENT_EXT") or ""):gmatch("[^;]+") do
	local chunk, err = l_loadfile(path)
	if not chunk then error("extension " .. path .. ": " .. tostring(err)) end
	chunk(ctx)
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
