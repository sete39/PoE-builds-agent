-- What-if analysis, node power and weighted trade queries.
--
-- Everything here is READ-ONLY: changes are evaluated with PoB's own misc calculator
-- (CalcsTab:GetMiscCalculator -> calcFunc(override)) which builds a fresh calculation
-- environment per call and never touches build.calcsTab.mainOutput. Where PoB has no override
-- (gems, config) the change is applied in memory, measured with calcFunc, and restored field by
-- field; restoration is then proven (calcFunc({}) equals the base output again and the saved
-- build XML is byte-identical). No command here calls recalc(), and none is a UI command.
local ctx = ...
local C = ctx.commands
local json = ctx.json

local function B() return ctx.build() end
local function finite(v) return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge end
local function obj(t) return setmetatable(t or {}, { __jsontype = "object" }) end

-- Stats reported before/after for what-if commands.
local KEYS = {
	"FullDPS", "CombinedDPS", "TotalDPS", "TotalDotDPS", "AverageHit", "Speed", "CritChance",
	"TotalEHP", "Life", "EnergyShield", "Mana", "Spirit", "Ward", "Armour", "Evasion",
	"PhysicalMaximumHitTaken", "FireMaximumHitTaken", "ColdMaximumHitTaken", "LightningMaximumHitTaken",
	"ChaosMaximumHitTaken", "FireResist", "ColdResist", "LightningResist", "ChaosResist",
	"BlockChance", "SpellBlockChance", "SpellSuppressionChance", "EffectiveMovementSpeedMod",
	"LifeRegenRecovery", "ManaUnreserved", "Str", "Dex", "Int",
}
-- Smaller set kept per candidate in `power` (hundreds of candidates).
local POWER_KEYS = {
	"FullDPS", "CombinedDPS", "TotalEHP", "Life", "EnergyShield",
	"PhysicalMaximumHitTaken", "FireMaximumHitTaken", "ColdMaximumHitTaken", "LightningMaximumHitTaken",
	"ChaosMaximumHitTaken",
}

local function pick(out, keys)
	local r = obj()
	for _, k in ipairs(keys or KEYS) do
		if finite(out[k]) then r[k] = out[k] end
	end
	if out.Minion and finite(out.Minion.CombinedDPS) then r.MinionDPS = out.Minion.CombinedDPS end
	return r
end

local function sameStats(a, b)
	for k, v in pairs(a) do if b[k] ~= v then return false end end
	for k in pairs(b) do if a[k] == nil then return false end end
	return true
end

-- The misc calculator plus a wrapper that undoes PoB-PoE2's only side effect of addNodes
-- (CalcSetup sets node.allocMode = 0 on added nodes that had none).
local function calculator()
	ctx.requireBuild()
	local f, base = B().calcsTab:GetMiscCalculator()
	assert(f and base, "PoB misc calculator unavailable")
	local useFull = finite(base.FullDPS) and base.FullDPS > 0
	local function run(override)
		override = override or {}
		local touched = {}
		for node in pairs(override.addNodes or {}) do
			if type(node) == "table" and node.allocMode == nil then touched[#touched + 1] = node end
		end
		local ok, out = pcall(f, override, useFull)
		for _, node in ipairs(touched) do node.allocMode = nil end
		if not ok then error(out, 0) end
		return out
	end
	return run, base, useFull
end

-- Proof that the build was left exactly as found: XML snapshot + calculator base.
local function snapshotXml() return B():SaveDB("agent") end
local function restoredProof(run, base, xmlBefore)
	local now = run({})
	return {
		calc_matches_base = sameStats(pick(now), pick(base)),
		xml_identical = snapshotXml() == xmlBefore,
	}
end

-- MAIN-mode output has a few extra fields (FullDPS = 0 without Full DPS groups, flask/spec
-- bookkeeping); every stat both passes produce must be identical.
local function commonEqual(a, b)
	for k, v in pairs(a) do if b[k] ~= nil and b[k] ~= v then return false end end
	return true
end

local function slotOrError(itemsTab, name)
	local slot = itemsTab.slots[name]
	if slot then return slot end
	local names = {}
	for n, sl in pairs(itemsTab.slots) do
		if not n:find("Abyssal") and (not sl.nodeId or sl.selItemId ~= 0) then names[#names + 1] = n end
	end
	table.sort(names)
	error("unknown slot '" .. tostring(name) .. "'; valid: " .. table.concat(names, ", "), 0)
end

local function result(run, base, out, extra)
	local r = { before = pick(base), after = pick(out), full_dps_used = finite(base.FullDPS) and base.FullDPS > 0 or false,
		base_matches_main = commonEqual(pick(base), pick(B().calcsTab.mainOutput)) }
	for k, v in pairs(extra or {}) do r[k] = v end
	return r
end

---------------------------------------------------------------------------
-- Passive helpers
---------------------------------------------------------------------------
local function nodeRef(node)
	return { id = node.id, name = ctx.cleanText(node.dn or node.name), type = node.type }
end

-- PoB-PoE2's AllocNode switches attribute nodes on the path to spec.attributeIndex (Strength
-- by default). Evaluate the same choice with a switched copy instead of touching spec.hashOverrides.
local attrCache = setmetatable({}, { __mode = "k" })
local function asAllocated(spec, node)
	local cached = attrCache[node]
	if cached and cached.spec == spec and cached.index == (spec.attributeIndex or 1) then return cached.copy end
	if not node.isAttribute or not spec.SwitchAttributeNode or type(copyTableSafe) ~= "function" then return node end
	if spec.hashOverrides and spec.hashOverrides[node.id] then return node end
	local treeNode = spec.tree.nodes[node.id]
	if not treeNode then return node end
	local copy = copyTableSafe(treeNode, false, true)
	local opt = copy.options and copy.options[spec.attributeIndex or 1]
	if not opt then return node end
	spec:ReplaceNode(copy, opt)
	spec.tree:ProcessStats(copy)
	attrCache[node] = { spec = spec, index = spec.attributeIndex or 1, copy = copy }
	return copy
end

local function leapPath(node)
	for _, leap in ipairs(node.intuitiveLeapLikesAffecting or {}) do
		if leap.alloc then return { node } end
	end
	return nil
end

-- Shortest unallocated path to `target` treating `have` (id -> true) as allocated. Same rules as
-- PassiveSpec:BuildAllDependsAndPaths (0-1 BFS; no passing through masteries or class starts,
-- no crossing ascendancies). Returns nodes target-first, or nil when unreachable.
local function pathWith(spec, have, target)
	if have[target.id] then return {} end
	local dist, prev, dq, head, tail = {}, {}, {}, 1, 0
	for id in pairs(have) do
		local n = spec.nodes[id]
		if n then dist[n] = 0; tail = tail + 1; dq[tail] = n end
	end
	while head <= tail do
		local node = dq[head]; head = head + 1
		local d = dist[node]
		for _, other in ipairs(node.linked or {}) do
			local w = have[other.id] and 0 or 1
			local canTraverse = node.type ~= "Mastery" and other.type ~= "ClassStart" and other.type ~= "AscendClassStart"
				and (node.ascendancyName == other.ascendancyName or (d == 0 and not other.ascendancyName))
			if canTraverse and d + w < (dist[other] or math.huge) then
				dist[other] = d + w; prev[other] = node
				if w == 0 then head = head - 1; dq[head] = other else tail = tail + 1; dq[tail] = other end
			end
		end
	end
	if not dist[target] then return nil end
	local path, n = {}, target
	while n and not have[n.id] do path[#path + 1] = n; n = prev[n] end
	return path
end

-- Nodes (and their paths) to add for allocating `refs` in order, like alloc_nodes does.
local function planAlloc(spec, refs)
	local have, added, order, done, failed = {}, {}, {}, {}, {}
	for id in pairs(spec.allocNodes) do have[id] = true end
	for _, ref in ipairs(refs) do
		local node = ctx.resolveNode(ref)
		local reason = not node and "not found"
			or node.alloc and "already allocated"
			or node.type == "Mastery" and "masteries need an effect choice (not supported)"
			or not node.path and "no path from allocated tree"
		local path
		if not reason then
			path = leapPath(node) or (#order == 0 and node.path) or pathWith(spec, have, node)
			if not path then reason = "no path from allocated tree" end
		end
		if reason then
			failed[#failed + 1] = { ref = ref, reason = reason }
		else
			local ids = {}
			for _, p in ipairs(path) do
				if not have[p.id] then
					have[p.id] = true
					added[asAllocated(spec, p)] = true
					order[#order + 1] = p.id
				end
				ids[#ids + 1] = p.id
			end
			local r = nodeRef(node); r.path = ids
			done[#done + 1] = r
		end
	end
	return added, order, done, failed
end

---------------------------------------------------------------------------
-- what-if: alloc / dealloc / item / gem / config
---------------------------------------------------------------------------
function C.whatif_alloc(args)
	local run, base = calculator()
	local xmlBefore = snapshotXml()
	local spec = B().spec
	local added, order, done, failed = planAlloc(spec, args.nodes or {})
	if #order == 0 then error("nothing to allocate: " .. json.encode(failed)) end
	local out = run({ addNodes = added })
	return result(run, base, out, { nodes = done, failed = failed, added_node_ids = order, points = #order,
		method = "calcFunc({ addNodes = path nodes })", restored = restoredProof(run, base, xmlBefore) })
end

function C.whatif_dealloc(args)
	local run, base = calculator()
	local xmlBefore = snapshotXml()
	local remove, ids, done, failed = {}, {}, {}, {}
	for _, ref in ipairs(args.nodes or {}) do
		local node = ctx.resolveNode(ref)
		if node and node.alloc then
			-- DeallocNode removes the node and everything that depends on it.
			for _, dep in ipairs(node.depends or { node }) do
				if not remove[dep] then remove[dep] = true; ids[#ids + 1] = dep.id end
			end
			done[#done + 1] = nodeRef(node)
		else
			failed[#failed + 1] = { ref = ref, reason = node and "not allocated" or "not found" }
		end
	end
	if #ids == 0 then error("nothing to deallocate: " .. json.encode(failed)) end
	local out = run({ removeNodes = remove })
	return result(run, base, out, { nodes = done, failed = failed, removed_node_ids = ids, points = -#ids,
		method = "calcFunc({ removeNodes = node + dependents })", restored = restoredProof(run, base, xmlBefore) })
end

local SLOT_ORDER = { "Weapon 1", "Weapon 2", "Helmet", "Body Armour", "Gloves", "Boots", "Amulet", "Ring 1", "Ring 2",
	"Ring 3", "Belt", "Flask 1", "Flask 2", "Flask 3", "Flask 4", "Flask 5", "Charm 1", "Charm 2", "Charm 3" }

local function unsupportedLines(item)
	local res = {}
	for k, v in pairs(item) do
		if type(k) == "string" and k:match("ModLines$") and type(v) == "table" then
			for _, l in ipairs(v) do if l.extra then res[#res + 1] = l.line end end
		end
	end
	return res
end

function C.whatif_item(args)
	local run, base = calculator()
	local xmlBefore = snapshotXml()
	local itemsTab = B().itemsTab
	local item = ctx.newItem((assert(args.text, "args.text (item text) required")))
	if not item.base then error("PoB could not parse the item base") end
	item:NormaliseQuality()
	item:BuildModList()  -- quality changed after parsing; without this the weapon/armour is computed at the old quality
	local slotName = args.slot
	if slotName then
		slotOrError(itemsTab, slotName)
	else
		for _, name in ipairs(SLOT_ORDER) do
			if itemsTab.slots[name] and itemsTab:IsItemValidForSlot(item, name) then slotName = name; break end
		end
		if not slotName then error("no default slot for this item; pass --slot") end
	end
	local slot = itemsTab.slots[slotName]
	local notes = {}
	if slot.nodeId and (item.jewelData and (item.jewelData.conqueredBy or item.jewelData.impossibleEscapeKeystone)
		or (item.jewelRadiusIndex and item.rarity == "UNIQUE")) then
		notes[#notes + 1] = "radius/timeless jewels that transform tree nodes are evaluated without the transformation (PoB needs a cloned spec for that)"
	end
	local old = slot.selItemId and slot.selItemId ~= 0 and itemsTab.items[slot.selItemId]
	local out = run({ repSlotName = slotName, repItem = item })
	return result(run, base, out, { slot = slotName, item = ctx.cleanText(item.name), replaces = old and ctx.cleanText(old.name) or nil,
		unsupported_lines = unsupportedLines(item), notes = notes,
		method = "calcFunc({ repSlotName, repItem })", restored = restoredProof(run, base, xmlBefore) })
end

local function findGemData(name)
	-- PoB names supports without the in-game " Support" suffix; accept both.
	local q = name:lower():gsub(" support$", "")
	local loose
	for _, gd in pairs((B().data or data).gems or {}) do
		local n = (gd.name or ""):lower()
		if n == q then return gd end
		if n:gsub(" support$", "") == q then loose = loose or gd end
	end
	return loose
end

function C.whatif_gem(args)
	local run, base = calculator()
	local xmlBefore = snapshotXml()
	local sg = B().skillsTab.socketGroupList[tonumber(args.group_index)]
	assert(sg, "valid group_index required")
	local gem = sg.gemList[tonumber(args.gem_index)]
	assert(gem, "valid gem_index required")
	-- Same pattern as PoB's GemSelectControl:CalcOutputWithThisGem: mutate the gem instance,
	-- run calcFunc, put every field back.
	local saved = {}
	for k, v in pairs(gem) do saved[k] = v end
	local beforeGem = { name = gem.nameSpec, level = gem.level, quality = gem.quality, enabled = gem.enabled ~= false }
	local ok, out = pcall(function()
		if args.name then
			local gd = findGemData(args.name)
			if not gd then error("unknown gem: " .. tostring(args.name)) end
			gem.gemData = gd
			gem.nameSpec = gd.name
			gem.gemId = gd.id
			gem.skillId = gd.grantedEffectId
			gem.displayEffect = nil
			if not args.level then gem.level = gd.naturalMaxLevel or gem.level end
		end
		if args.level then gem.level = tonumber(args.level) end
		if args.quality then gem.quality = tonumber(args.quality) end
		if args.enabled ~= nil then gem.enabled = args.enabled and true or false end
		return run({})
	end)
	local afterGem = { name = gem.nameSpec, level = gem.level, quality = gem.quality, enabled = gem.enabled ~= false,
		gem_id = args.name and gem.gemId or nil }
	for k in pairs(gem) do if saved[k] == nil then gem[k] = nil end end
	for k, v in pairs(saved) do gem[k] = v end
	if not ok then error(out, 0) end
	return result(run, base, out, { group_index = tonumber(args.group_index), gem_before = beforeGem, gem_after = afterGem,
		method = "gem instance changed in memory, calcFunc({}), every field restored",
		restored = restoredProof(run, base, xmlBefore) })
end

function C.whatif_config(args)
	local run, base = calculator()
	local xmlBefore = snapshotXml()
	local cfg = B().configTab
	local values = args.values or {}
	local saved, changed = {}, {}
	local function apply(var, v)
		if saved[var] == nil then saved[var] = { v = cfg.input[var] } end
		cfg.input[var] = v
		changed[#changed + 1] = { var = var, from = saved[var].v, to = v }
	end
	local ok, out = pcall(function()
		for var, v in pairs(values) do apply(var, v) end
		for _, var in ipairs(args.reset or {}) do apply(var, ctx.configResetValue(var)) end
		cfg:BuildModList()
		return run({})
	end)
	for var, s in pairs(saved) do cfg.input[var] = s.v end
	cfg:BuildModList()
	if not ok then error(out, 0) end
	table.sort(changed, function(a, b) return a.var < b.var end)
	return result(run, base, out, { changed = changed,
		method = "config input changed in memory + BuildModList, calcFunc({}), input restored + BuildModList",
		restored = restoredProof(run, base, xmlBefore) })
end

---------------------------------------------------------------------------
-- power: rank unallocated nodes by the gain of allocating each with its path
---------------------------------------------------------------------------
local KIND = {
	notable = { Notable = true }, keystone = { Keystone = true },
	major = { Notable = true, Keystone = true }, all = { Notable = true, Keystone = true, Normal = true },
}

local function lockedByAscendancy(spec, node)
	if not node.unlockConstraint then return false end
	for _, id in ipairs(node.unlockConstraint.nodes or {}) do
		local n = spec.nodes[id]
		if n and n.ascendancyName and not n.alloc then return true end
	end
	return false
end

function C.whatif_power(args)
	local t0 = os.clock()
	local run, base, useFull = calculator()
	local build = B()
	local spec = build.spec
	local kind = KIND[args.kind or "major"] or error("kind must be notable, keystone, major or all")
	local maxCost = tonumber(args.max_cost)
	local granted = build.calcsTab.mainEnv and build.calcsTab.mainEnv.grantedPassives or {}
	local cands, skipped = {}, { mastery = 0, ascendancy = 0, multiple_choice = 0, over_cost = 0 }
	for id, node in pairs(spec.nodes) do
		if not node.alloc and node.path and node.modKey and node.modKey ~= "" and not granted[id] and not node.isProxy then
			if node.type == "Mastery" then skipped.mastery = skipped.mastery + 1
			elseif node.ascendancyName or lockedByAscendancy(spec, node) then skipped.ascendancy = skipped.ascendancy + 1
			elseif node.isMultipleChoiceOption then skipped.multiple_choice = skipped.multiple_choice + 1
			elseif kind[node.type] then
				local path = leapPath(node) or node.path
				if maxCost and #path > maxCost then skipped.over_cost = skipped.over_cost + 1
				else cands[#cands + 1] = { node = node, path = path } end
			end
		end
	end
	local cache, results = {}, {}
	for _, c in ipairs(cands) do
		local add, ids = {}, {}
		for _, p in ipairs(c.path) do add[asAllocated(spec, p)] = true; ids[#ids + 1] = p.id end
		-- single-node paths can share PoB's modKey cache (many small nodes are identical)
		local key = #c.path == 1 and not c.path[1].isAttribute and c.node.modKey or nil
		local out = key and cache[key]
		if not out then
			out = pick(run({ addNodes = add }), POWER_KEYS)
			if key then cache[key] = out end
		end
		local r = nodeRef(c.node)
		r.cost = #c.path; r.path = ids; r.after = out; r.stats = c.node.sd
		results[#results + 1] = r
	end
	return { base = pick(base, POWER_KEYS), dps_stat = useFull and "FullDPS" or "CombinedDPS (+ minion CombinedDPS)",
		candidates = results, evaluated = #results, calc_calls = #results, skipped = skipped,
		seconds = os.clock() - t0, game = ctx.gameName(),
		method = "calcFunc({ addNodes = node + its path }) per candidate (as CalcsTab:PowerBuilder's pathPower)" }
end

---------------------------------------------------------------------------
-- trade weights: PoB's own TradeQueryGenerator mod weighting, no network
---------------------------------------------------------------------------
local function statWeightList(spec)
	local res = {}
	for _, w in ipairs(spec or {}) do
		local entry
		for _, s in ipairs(data.powerStatList or {}) do
			if s.stat == w.stat then entry = copyTable(s, true) end
		end
		entry = entry or { stat = w.stat, label = w.stat }
		entry.weightMult = tonumber(w.weight) or 1
		res[#res + 1] = entry
	end
	if #res == 0 then
		res = { { stat = "FullDPS", label = "Full DPS", weightMult = 1.0 }, { stat = "TotalEHP", label = "Effective Hit Pool", weightMult = 0.5 } }
	end
	return res
end

local TRADE_TYPES = { securable = 1, available = 2, onlineleague = 3, online = 4, any = 5 }

function C.whatif_trade_weights(args)
	local t0 = os.clock()
	local run, base = calculator()
	local xmlBefore = snapshotXml()
	local build = B()
	local itemsTab = build.itemsTab
	local slot = slotOrError(itemsTab, assert(args.slot, "args.slot required"))
	-- PoB only downloads trade stats when Data/QueryMods.lua is missing; refuse instead.
	local f = io.open("Data/QueryMods.lua", "r")
	if not f then error("PoB's bundled Data/QueryMods.lua is missing; refusing to fetch trade stats from the network") end
	f:close()
	local tradeHelpers = require("Classes.TradeHelpers")
	local existing = slot.selItemId and slot.selItemId ~= 0 and itemsTab.items[slot.selItemId] or nil
	local catStr, category = tradeHelpers.getTradeCategory(slot.slotName, existing)
	if not category then error("slot " .. slot.slotName .. " is not supported by PoB's weighted trade search") end
	local isPoe2 = ctx.gameName() == "poe2"
	if catStr and (category == "Jewel" or (slot.slotName:find("Jewel") and not slot.slotName:find("Abyssal"))) then
		local jt = args.jewel_type or (isPoe2 and "Base" or "Base")
		category = jt .. "Jewel"
		if not isPoe2 then catStr = jt == "Abyss" and "jewel.abyss" or jt == "Base" and "jewel.base" or "jewel" end
	end
	local cls = common.classes.TradeQueryGenerator
	if not cls then LoadModule("Classes/TradeQueryGenerator"); cls = common.classes.TradeQueryGenerator end
	assert(cls, "PoB TradeQueryGenerator class not available")

	local testType = existing and existing.baseName or (isPoe2 and "Diamond" or "Unset Amulet")
	local testItem = ctx.newItem("Rarity: RARE\nStat Tester\n" .. testType)
	local statWeights = statWeightList(args.weights)
	local baseItemOutput = run({ repSlotName = slot.slotName, repItem = testItem })
	local options = {
		statWeights = statWeights, includeCorrupted = args.include_corrupted and true or false,
		includeMirrored = false, includeTalisman = false, includeScourge = false, maxPrice = tonumber(args.max_price), maxPriceType = args.currency or "divine",
		jewelType = args.jewel_type or "Base", requiredMods = {}, blockedMods = {},
	}
	-- A plain object borrowing the generator's methods; its constructor (InitMods) is never run.
	local gen = setmetatable({
		itemsTab = itemsTab,
		modData = require("Data/QueryMods"),
		modWeights = {}, alreadyWeightedMods = {},
		tradeTypeIndex = TRADE_TYPES[args.status or "securable"] or 1,
		calcContext = {
			itemCategoryQueryStr = catStr, itemCategory = category, special = {}, testItem = testItem,
			baseOutput = base, baseStatValue = cls.WeightedRatioOutputs(base, baseItemOutput, statWeights) * 1000,
			calcFunc = function(o) return run(o) end, options = options, slot = slot,
			requiredMods = {}, blockedMods = {},
		},
	}, { __index = cls })
	local captured, capturedErr
	gen.requesterCallback = function(_, q, err) captured, capturedErr = q, err end
	-- Network guard: nothing below may reach the internet.
	local savedDownload, savedClose = launch.DownloadPage, main.ClosePopup
	launch.DownloadPage = function() error("network access blocked in trade-query") end
	main.ClosePopup = function() end
	local ok, err = pcall(function()
		local co = coroutine.create(function() gen:ExecuteQuery() end)
		while coroutine.status(co) ~= "dead" do
			local okc, e = coroutine.resume(co)
			if not okc then error(e, 0) end
		end
		gen:FinishQuery()
	end)
	launch.DownloadPage, main.ClosePopup = savedDownload, savedClose
	if not ok then error(err, 0) end
	if capturedErr then error(capturedErr) end
	local query = type(captured) == "string" and json.decode(captured) or captured
	-- Human-readable weights, with the text of each trade stat.
	local text = {}
	for _, group in pairs(gen.modData) do
		if type(group) == "table" then
			for _, e in pairs(group) do
				if type(e) == "table" and e.tradeMod then text[e.tradeMod.id] = e.tradeMod.text end
			end
		end
	end
	local weights = {}
	for _, w in ipairs(gen.modWeights) do
		weights[#weights + 1] = { trade_id = w.tradeModId, text = text[w.tradeModId], weight = w.invert and -w.weight or w.weight,
			stat_gain = w.meanStatDiff }
	end
	local sw = {}
	for _, s in ipairs(statWeights) do sw[#sw + 1] = { stat = s.stat, weight = s.weightMult } end
	return {
		game = ctx.gameName(), slot = slot.slotName, category = category, category_query = catStr,
		current_item = existing and ctx.cleanText(existing.name) or nil,
		query = query, weights = weights, stat_weights = sw, seconds = os.clock() - t0,
		weight_source = "PoB TradeQueryGenerator:GenerateModWeights + FinishQuery (bundled Data/QueryMods.lua; each mod tested at "
			.. "the mid roll for this item category on a blank '" .. testType .. "' via calcFunc({ repSlotName, repItem }); "
			.. "weight = weighted stat gain per unit; min = half the current item's weighted gain)",
		restored = restoredProof(run, base, xmlBefore),
	}
end

-- Shared with later read-only extensions (ext/analysis.lua).
ctx.whatif = { calculator = calculator, pick = pick, sameStats = sameStats, restoredProof = restoredProof,
	snapshotXml = snapshotXml, commonEqual = commonEqual, nodeRef = nodeRef }
