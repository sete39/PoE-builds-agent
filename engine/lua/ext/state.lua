-- Build-state extension: masteries, cluster-jewel subgraphs, tree specs / item sets / skill sets /
-- config sets, PoE2 weapon sets, points budget from PoB's own act table.
--
-- Commands (read-only): mastery_options, list_sets, cluster_data.
-- Commands (mutating, listed in changelog::UI_COMMANDS): set_mastery, use_set, new_set, rename_set,
--   delete_set, set_weapon_set, set_group_slot.
-- Wraps: alloc_nodes (mastery effects, weapon sets), view (extra fields), tree_layout (class start
-- nodes, mastery choices, proxy flags). The wrapped originals stay in bridge.lua.
local ctx = ...
local C = ctx.commands
local cleanText = ctx.cleanText

local function B() return ctx.build() end
local function isPoe2() return ctx.gameName() == "poe2" end
local function round(v) return v and math.floor(v + 0.5) end
local function object(t) return setmetatable(t or {}, { __jsontype = "object" }) end
local function array(t) return setmetatable(t or {}, { __jsontype = "array" }) end

-- PoB 2.69 constructs objects as new("X"):X(...); PoB-PoE2 0.23 as new("X", ...).
local function newObj(class, ...)
	local ok, obj = pcall(new, class, ...)
	if ok and obj then return obj end
	local o = new(class)
	return o[class](o, ...)
end

---------------------------------------------------------------------------
-- Masteries (PoE1)
---------------------------------------------------------------------------
-- Regular passive points as PoB shows them: PoE2 doesn't charge the points matched across both
-- weapon sets (Build.lua: used − min(set 1, set 2)).
local function normalPoints(spec)
	local used, _, _, _, ws1, ws2 = spec:CountAllocNodes()
	if spec.allocMode ~= nil then used = used - math.min(ws1 or 0, ws2 or 0) end
	return used
end

local function isMastery(node)
	return node and node.type == "Mastery" and node.masteryEffects and #node.masteryEffects > 0
end

local function effectStats(id)
	local e = B().spec.tree.masteryEffects[id]
	return e and e.sd
end

-- The node's effect choices; `taken_by` marks effects already chosen on another mastery
-- (PoB's popup hides those: an effect can be chosen once per tree).
local function masteryChoices(node)
	local spec = B().spec
	local res = {}
	for _, e in ipairs(node.masteryEffects or {}) do
		local takenBy = isValueInTable(spec.masterySelections, e.effect)
		res[#res + 1] = { id = e.effect, stats = e.stats or effectStats(e.effect),
			selected = spec.masterySelections[node.id] == e.effect or nil,
			taken_by = (takenBy and takenBy ~= node.id) and takenBy or nil }
	end
	return res
end

local function choicesText(node)
	local parts = {}
	for _, c in ipairs(masteryChoices(node)) do
		if not c.taken_by then parts[#parts + 1] = c.id .. " = " .. table.concat(c.stats or {}, " / ") end
	end
	return table.concat(parts, "; ")
end

-- Mirrors TreeTab:SaveMasteryPopup: set the selection, then allocate (or just swap the effect).
local function applyMastery(node, effectId)
	local spec = B().spec
	local valid = false
	for _, c in ipairs(masteryChoices(node)) do
		if c.id == effectId then
			if c.taken_by then error(("effect %d is already chosen on mastery %d"):format(effectId, c.taken_by), 0) end
			valid = true
		end
	end
	if not valid then error(("%d is not an effect of %s; choices: %s"):format(effectId, node.dn, choicesText(node)), 0) end
	if not node.alloc and not node.path then error("no path from allocated tree (allocate a notable in its group first)", 0) end
	local effect = spec.tree.masteryEffects[effectId]
	spec.masterySelections[node.id] = effectId
	node.sd = effect.sd
	node.allMasteryOptions = false
	node.reminderText = { "Tip: Right click to select a different effect" }
	spec.tree:ProcessStats(node)
	if not node.alloc then spec:AllocNode(node) else spec:BuildAllDependsAndPaths() end
end

local function masteryLabel(node, effectId)
	return (node.dn or "Mastery") .. ": " .. table.concat(effectStats(effectId) or {}, " / ")
end

function C.mastery_options(args)
	ctx.requireBuild()
	local node = ctx.resolveNode(assert(args.node, "args.node (mastery id or name) required"))
	if not node then error("node not found: " .. tostring(args.node)) end
	if not isMastery(node) then error((node.dn or tostring(node.id)) .. " is not a mastery with effect choices") end
	return { id = node.id, name = node.dn, allocated = node.alloc or false,
		reachable = (node.alloc or node.path ~= nil) and true or false,
		selected = B().spec.masterySelections[node.id], effects = masteryChoices(node) }
end

function C.set_mastery(args)
	ctx.requireBuild()
	local node = ctx.resolveNode(assert(args.node, "args.node required"))
	if not isMastery(node) then error(tostring(args.node) .. " is not a mastery with effect choices") end
	local eff = assert(tonumber(args.effect), "args.effect (effect id, see mastery_options) required")
	local before = B().spec.masterySelections[node.id]
	applyMastery(node, eff)
	B().spec:AddUndoState()
	ctx.recalc()
	local used = normalPoints(B().spec)
	local verb = before and before ~= eff and "Changed mastery " or "Allocated mastery "
	return { id = node.id, name = node.dn, effect = { id = eff, stats = effectStats(eff) }, points_used = used,
		_summary = verb .. masteryLabel(node, eff) }
end

-- alloc_nodes: masteries need an effect (args.effect for a single mastery, or
-- args.mastery_effects = { [nodeId] = effectId }); args.weapon_set = 1|2 allocates to a PoE2 weapon set.
local baseAlloc = C.alloc_nodes
function C.alloc_nodes(args)
	ctx.requireBuild()
	local spec = B().spec
	local effects = {}
	for k, v in pairs(args.mastery_effects or {}) do effects[tonumber(k)] = tonumber(v) end
	local plain, masteries = {}, {}
	for _, ref in ipairs(args.nodes or {}) do
		local node = ctx.resolveNode(ref)
		if isMastery(node) then masteries[#masteries + 1] = { ref = ref, node = node } else plain[#plain + 1] = ref end
	end
	if args.effect ~= nil then
		if #masteries ~= 1 then error("effect needs exactly one mastery among the nodes (use mastery_effects for several)") end
		effects[masteries[1].node.id] = tonumber(args.effect)
	end
	local ws = args.weapon_set ~= nil and tonumber(args.weapon_set) or nil
	if ws then
		if spec.allocMode == nil then error("weapon-set passives need PoE2 (this PoB has no weapon-set allocation)") end
		if ws ~= 0 and ws ~= 1 and ws ~= 2 then error("weapon_set must be 1 or 2 (0 = normal)") end
	end
	local prevMode = spec.allocMode
	if ws then spec.allocMode = ws end
	local ok, res = pcall(baseAlloc, { nodes = plain })
	if ws then spec.allocMode = prevMode end
	if not ok then error(res, 0) end
	-- Masteries after the plain nodes: they hang off notables allocated in the same call.
	for _, m in ipairs(masteries) do
		local eff = effects[m.node.id]
		if not eff then
			res.failed[#res.failed + 1] = { ref = m.ref, reason = "mastery needs an effect choice: pass effect=<id> (CLI: --effect <id>) or use set_mastery; choices: " .. choicesText(m.node) }
		else
			local ok2, err = pcall(applyMastery, m.node, eff)
			if ok2 then
				res.allocated[#res.allocated + 1] = { id = m.node.id, name = masteryLabel(m.node, eff), effect = eff }
			else
				res.failed[#res.failed + 1] = { ref = m.ref, reason = tostring(err) }
			end
		end
	end
	if #masteries > 0 then
		spec:AddUndoState()
		ctx.recalc()
	end
	res.points_used = normalPoints(spec)
	res.weapon_set = ws
	return res
end

local baseDealloc = C.dealloc_nodes
function C.dealloc_nodes(args)
	local res = baseDealloc(args)
	res.points_used = normalPoints(B().spec)
	return res
end

---------------------------------------------------------------------------
-- Cluster jewels (PoE1): generated subgraph nodes
---------------------------------------------------------------------------
local function clusterData()
	local build = B()
	local spec = build.spec
	local nodes, edges, groups, seen = {}, {}, object(), {}
	for sgId, sg in pairs(spec.subGraphs or {}) do
		local socket = sg.parentSocket
		local itemId = spec.jewels[socket.id]
		local item = itemId and itemId ~= 0 and build.itemsTab.items[itemId]
		groups[tostring(sgId)] = { x = round(sg.group.x), y = round(sg.group.y), socket = socket.id,
			slot = "Jewel " .. socket.id, jewel = item and cleanText(item.name) or nil }
		for _, n in ipairs(sg.nodes) do
			if n.x and n.y then
				nodes[#nodes + 1] = { id = n.id, x = round(n.x), y = round(n.y), n = cleanText(n.dn),
					t = ctx.NODE_TYPE[n.type] or "n", sd = n.sd, g = sgId, o = n.o, socket = socket.id,
					alloc = n.alloc or nil, jewel = n.type == "Socket" or nil,
					path_cost = (not n.alloc and n.path) and #n.path or nil }
				for _, other in ipairs(n.linked or {}) do
					local a, b = n.id, other.id
					if a > b then a, b = b, a end
					local key = a .. ":" .. b
					if not seen[key] and n.type ~= "Mastery" and other.type ~= "Mastery" then
						seen[key] = true
						local arc = other.group == n.group and other.o == n.o and (n.o or 0) > 0
						edges[#edges + 1] = { a, b, arc and 1 or 0 }
					end
				end
			end
		end
	end
	table.sort(nodes, function(x, y) return x.id < y.id end)
	return { cluster_nodes = array(nodes), cluster_edges = array(edges), cluster_groups = groups }
end

function C.cluster_data()
	ctx.requireBuild()
	return clusterData()
end

---------------------------------------------------------------------------
-- Tree specs, item sets, skill sets, config sets
---------------------------------------------------------------------------
-- `index` is the 1-based position in PoB's list (what PoB shows); `id` is PoB's internal set id.
local KINDS = {}

KINDS.spec = {
	label = "Tree",
	order = function(b) return b.treeTab.specList end,
	count = function(b) return #b.treeTab.specList end,
	active = function(b) return b.treeTab.activeSpec end,
	get = function(b, i) return b.treeTab.specList[i] end,
	entry = function(b, i, s)
		local used, asc = s:CountAllocNodes()
		return { index = i, id = i, title = s.title or "Default", class = s.curClassName,
			ascendancy = s.curAscendClassName, points_used = used, ascendancy_points_used = asc,
			tree_version = s.treeVersion }
	end,
	use = function(b, i) b.treeTab:SetActiveSpec(i) end,
	copy = function(b, title)
		local tt = b.treeTab
		local src = tt.specList[tt.activeSpec]
		tt:CopyTree(tt.activeSpec, title or ((src.title or "Default") .. " (Copy)"))
		return #tt.specList
	end,
	rename = function(b, i, title) b.treeTab.specList[i].title = title end,
	delete = function(b, i)
		-- Mirrors PassiveSpecListControl:OnSelDelete.
		local tt = b.treeTab
		table.remove(tt.specList, i)
		if i == tt.activeSpec then
			tt:SetActiveSpec(math.max(1, i - 1))
		else
			tt.activeSpec = isValueInArray(tt.specList, b.spec)
		end
	end,
}

-- Item, skill and config sets share one shape: tab[orderKey] lists set ids, tab[setsKey] maps id → set.
local function idSets(tabKey, orderKey, setsKey, activeKey, service, extra)
	local function tab(b) return b[tabKey] end
	local svcs = setmetatable({}, { __mode = "k" })
	local function svc(b)
		local t = tab(b)
		svcs[t] = svcs[t] or newObj(service, t)
		return svcs[t]
	end
	local k = {}
	k.count = function(b) return #tab(b)[orderKey] end
	k.active = function(b) return isValueInArray(tab(b)[orderKey], tab(b)[activeKey]) end
	k.get = function(b, i) local id = tab(b)[orderKey][i]; return id and tab(b)[setsKey][id] end
	k.entry = function(b, i, s)
		local e = { index = i, id = tab(b)[orderKey][i], title = s.title or "Default" }
		if extra then extra(b, s, e) end
		return e
	end
	k.id = function(b, i) return tab(b)[orderKey][i] end
	k.svc = svc
	return k
end

KINDS.item_set = idSets("itemsTab", "itemSetOrderList", "itemSets", "activeItemSetId", "ItemSetService",
	function(_, s, e) e.weapon_set = tonumber(s.weaponSet) or (s.useSecondWeaponSet and 2 or 1) end)
KINDS.item_set.label = "Item set"
KINDS.item_set.use = function(b, i) b.itemsTab:SetActiveItemSet(KINDS.item_set.id(b, i)) end
KINDS.item_set.copy = function(b, title)
	KINDS.item_set.svc(b):CopyItemSet(b.itemsTab.activeItemSetId, title)
	return KINDS.item_set.active(b)
end
KINDS.item_set.rename = function(b, i, title) KINDS.item_set.svc(b):RenameItemSet(KINDS.item_set.id(b, i), title) end
KINDS.item_set.delete = function(b, i) KINDS.item_set.svc(b):DeleteItemSet(KINDS.item_set.id(b, i), i) end

KINDS.skill_set = idSets("skillsTab", "skillSetOrderList", "skillSets", "activeSkillSetId", "SkillsSetService",
	function(_, s, e) e.groups = #(s.socketGroupList or {}) end)
KINDS.skill_set.label = "Skill set"
KINDS.skill_set.use = function(b, i) b.skillsTab:SetActiveSkillSet(KINDS.skill_set.id(b, i)) end
KINDS.skill_set.copy = function(b, title)
	KINDS.skill_set.svc(b):CopySkillSet(b.skillsTab.activeSkillSetId, title)
	return KINDS.skill_set.active(b)
end
KINDS.skill_set.rename = function(b, i, title) KINDS.skill_set.svc(b):RenameSkillSet(KINDS.skill_set.id(b, i), title) end
KINDS.skill_set.delete = function(b, i) KINDS.skill_set.svc(b):DeleteSkillSet(KINDS.skill_set.id(b, i), i) end

KINDS.config_set = idSets("configTab", "configSetOrderList", "configSets", "activeConfigSetId", "ConfigSetService")
KINDS.config_set.label = "Config set"
KINDS.config_set.use = function(b, i) b.configTab:SetActiveConfigSet(KINDS.config_set.id(b, i)) end
KINDS.config_set.copy = function(b, title)
	KINDS.config_set.svc(b):CopyConfigSet(b.configTab.activeConfigSetId, title)
	return KINDS.config_set.active(b)
end
KINDS.config_set.rename = function(b, i, title) KINDS.config_set.svc(b):RenameConfigSet(KINDS.config_set.id(b, i), title) end
KINDS.config_set.delete = function(b, i) KINDS.config_set.svc(b):DeleteConfigSet(KINDS.config_set.id(b, i), i) end

local function kindOf(args)
	local k = KINDS[args.kind or ""]
	if not k then error("args.kind must be one of: spec, item_set, skill_set, config_set") end
	return k
end

local function listOf(b, k)
	local list = {}
	for i = 1, k.count(b) do
		local s = k.get(b, i)
		if s then list[#list + 1] = k.entry(b, i, s) end
	end
	return { active = k.active(b), list = array(list) }
end

local function allSets(b)
	return { tree_specs = listOf(b, KINDS.spec), item_sets = listOf(b, KINDS.item_set),
		skill_sets = listOf(b, KINDS.skill_set), config_sets = listOf(b, KINDS.config_set) }
end

local function indexArg(b, k, args)
	local i = tonumber(args.index)
	if not i or not k.get(b, i) then error(("args.index must be 1..%d (%s list position)"):format(k.count(b), k.label)) end
	return i
end

-- After a set switch the main socket group may point past the new list.
local function settle(b)
	local n = #(b.skillsTab.socketGroupList or {})
	if (b.mainSocketGroup or 1) > math.max(n, 1) then b.mainSocketGroup = 1 end
	b.spec:BuildAllDependsAndPaths()
	ctx.recalc()
end

local function titleOf(b, k, i) local s = k.get(b, i); return s and (s.title or "Default") or "?" end

function C.list_sets()
	ctx.requireBuild()
	return allSets(B())
end

function C.use_set(args)
	ctx.requireBuild()
	local b, k = B(), kindOf(args)
	local i = indexArg(b, k, args)
	local prev = k.active(b)
	local from = titleOf(b, k, prev)
	if i ~= prev then
		k.use(b, i)
		settle(b)
	end
	return { kind = args.kind, active = k.active(b), sets = listOf(b, k),
		_summary = i == prev and ("%s: %s (unchanged)"):format(k.label, from) or ("%s: %s → %s"):format(k.label, from, titleOf(b, k, i)) }
end

function C.new_set(args)
	ctx.requireBuild()
	local b, k = B(), kindOf(args)
	local title = args.title ~= nil and tostring(args.title) or nil
	if title and not title:match("%S") then error("title must not be blank") end
	local prev = k.active(b)
	-- PoB's copy helpers concatenate the source title, which may be nil ("Default")
	local i = k.copy(b, title or (titleOf(b, k, prev) .. " (Copy)"))
	if args.activate == false then
		if k.active(b) ~= prev then k.use(b, prev) end
	elseif k.active(b) ~= i then
		k.use(b, i)
	end
	settle(b)
	return { kind = args.kind, index = i, active = k.active(b), sets = listOf(b, k),
		_summary = ("%s: new %s '%s' (copy of '%s')"):format(k.label, k.label:lower(), titleOf(b, k, i), titleOf(b, k, prev)) }
end

function C.rename_set(args)
	ctx.requireBuild()
	local b, k = B(), kindOf(args)
	local i = indexArg(b, k, args)
	local title = tostring(assert(args.title, "args.title required"))
	if not title:match("%S") then error("title must not be blank") end
	local old = titleOf(b, k, i)
	k.rename(b, i, title)
	b.buildFlag = true
	return { kind = args.kind, index = i, sets = listOf(b, k), _summary = ("%s: renamed '%s' → '%s'"):format(k.label, old, title) }
end

function C.delete_set(args)
	ctx.requireBuild()
	local b, k = B(), kindOf(args)
	local i = indexArg(b, k, args)
	if k.count(b) <= 1 then error("cannot delete the only " .. k.label:lower()) end
	local old = titleOf(b, k, i)
	k.delete(b, i)
	settle(b)
	return { kind = args.kind, active = k.active(b), sets = listOf(b, k), _summary = ("%s: deleted '%s'"):format(k.label, old) }
end

---------------------------------------------------------------------------
-- Weapon sets (PoE2: items, passives and skills per set; PoE1: weapon swap items only)
---------------------------------------------------------------------------
-- PoB up to 0.24 keeps a boolean itemSet.useSecondWeaponSet; 0.25+ keeps itemSet.weaponSet (1-3).
local function itemSetWeaponSet(itemSet)
	if not itemSet then return 1 end
	return tonumber(itemSet.weaponSet) or (itemSet.useSecondWeaponSet and 2 or 1)
end

local function setItemSetWeaponSet(itemSet, set)
	if itemSet.weaponSet ~= nil then itemSet.weaponSet = set else itemSet.useSecondWeaponSet = set == 2 end
end

local function activeWeaponSet(b)
	return itemSetWeaponSet(b.itemsTab.activeItemSet)
end

local function slotWeaponSet(b, slotName)
	local slot = slotName and b.itemsTab.slots[slotName]
	return slot and slot.weaponSet
end

-- Main socket group after switching weapon set from -> set: a main group bound to the old set's
-- weapon slot moves to the first group bound to the new set's slot (otherwise unchanged).
local function mainGroupForSet(b, from, set)
	local main = b.skillsTab.socketGroupList[b.mainSocketGroup]
	if main and main.slot and slotWeaponSet(b, main.slot) == from then
		for index, sg in ipairs(b.skillsTab.socketGroupList) do
			if sg.slot and slotWeaponSet(b, sg.slot) == set then return index end
		end
	end
	return b.mainSocketGroup
end

-- Mirrors ItemsTab's weaponSwap1/weaponSwap2 buttons (including moving the main skill).
function C.set_weapon_set(args)
	ctx.requireBuild()
	local b = B()
	local set = tonumber(args.set)
	if set ~= 1 and set ~= 2 then error("args.set must be 1 or 2") end
	local from = activeWeaponSet(b)
	if from ~= set then
		setItemSetWeaponSet(b.itemsTab.activeItemSet, set)
		b.mainSocketGroup = mainGroupForSet(b, from, set)
		b.itemsTab:AddUndoState()
		ctx.recalc()
	end
	return { active = activeWeaponSet(b), main_skill = ctx.mainSkillInfo(),
		_summary = from == set and ("Weapon set %d (unchanged)"):format(set) or ("Weapon set %d → %d"):format(from, set) }
end

-- Bind a socket group to an item slot (PoE2: "Weapon 1 Swap"/"Weapon 2 Swap" = weapon set 2 skills).
function C.set_group_slot(args)
	ctx.requireBuild()
	local b = B()
	local idx = tonumber(args.group_index)
	local sg = idx and b.skillsTab.socketGroupList[idx]
	if not sg then error("valid group_index required") end
	local slot = args.slot
	if slot == "" or slot == ctx.json.null then slot = nil end
	if slot and not b.itemsTab.slots[slot] then error("unknown slot: " .. tostring(slot)) end
	local old = sg.slot
	sg.slot = slot
	b.skillsTab:ProcessSocketGroup(sg)
	b.skillsTab:AddUndoState()
	ctx.recalc()
	local name = (sg.label and sg.label ~= "" and sg.label) or ("group " .. idx)
	return { group_index = idx, slot = slot, weapon_set = slotWeaponSet(b, slot),
		_summary = ("Skill group %s: slot %s → %s"):format(name, old or "none", slot or "none") }
end

---------------------------------------------------------------------------
-- Points budget from PoB's own act / quest-point table (Build.lua EstimatePlayerProgress)
---------------------------------------------------------------------------
-- Fallback copy of PoB 2.69's file-local `acts` (Modules/Build.lua), used only if the upvalue moved.
local POE1_ACTS = { { level = 1, questPoints = 0 }, { level = 12, questPoints = 2 }, { level = 22, questPoints = 4 },
	{ level = 32, questPoints = 6 }, { level = 40, questPoints = 7 }, { level = 44, questPoints = 9 },
	{ level = 50, questPoints = 12 }, { level = 54, questPoints = 15 }, { level = 60, questPoints = 18 },
	{ level = 64, questPoints = 20 }, { level = 67, questPoints = 23 } }

local function upvalue(fn, name)
	if type(fn) ~= "function" then return nil end
	for i = 1, 30 do
		local n, v = debug.getupvalue(fn, i)
		if not n then return nil end
		if n == name then return v end
	end
end

-- acts, maxActs, extraFor(act, extra), source
local function actTable(b)
	if b.acts and b.maxActs then
		return b.acts, b.maxActs, function(_, extra) return extra end, "Build.acts"
	end
	local acts = upvalue(b.EstimatePlayerProgress, "acts")
	local actExtra = upvalue(b.EstimatePlayerProgress, "actExtra")
	if type(acts) == "table" and acts[1] then
		return acts, #acts, actExtra or function(act, extra) return act > 2 and extra or 0 end, "Build.lua acts"
	end
	return POE1_ACTS, #POE1_ACTS, function(act, extra) return act > 2 and extra or 0 end, "copy of PoB 2.69 acts"
end

-- PoB's level estimate for `points` regular passives (same loop as EstimatePlayerProgress).
local function estimateLevel(points, acts, maxActs, extraFor, extra)
	local act, level = 0, 1
	repeat
		act = act + 1
		level = math.min(math.max(points + 1 - acts[act].questPoints - extraFor(act, extra), acts[act].level), 100)
	until act == maxActs or level <= acts[act + 1].level
	return level
end

local function pointsBudget(b)
	local acts, maxActs, extraFor, source = actTable(b)
	local extra = b.calcsTab.mainOutput.ExtraPoints or 0
	local maxAt100 = 99 + acts[maxActs].questPoints + extra
	local level = b.characterLevel or 100
	local best = 0
	for p = 0, maxAt100 do
		if estimateLevel(p, acts, maxActs, extraFor, extra) <= level then best = p end
	end
	return best, maxAt100, source
end

ctx.pointsBudget, ctx.normalPoints = pointsBudget, normalPoints  -- shared with ext/quality.lua

-- PoB's ascendancy maximum is a constant 8; its level hints for labs (Build.lua `labSuggest`) give
-- what a character of this level has usually earned. PoE2's copy of that text is PoE1's, so none.
local function ascendancyExpected(level)
	if isPoe2() then return nil end
	return level >= 75 and 8 or level >= 68 and 6 or level >= 55 and 4 or level >= 33 and 2 or 0
end

---------------------------------------------------------------------------
-- view: extra fields
---------------------------------------------------------------------------
local baseView = C.view
function C.view(args)
	local v = baseView(args)
	local b = B()
	local spec = b.spec
	-- Points (PoB's own budget for the level; PoE2: normal points exclude the matched weapon-set points)
	local _, _, _, _, ws1, ws2 = spec:CountAllocNodes()
	local pmax, pmax100, source = pointsBudget(b)
	v.points_max, v.points_max_at_100, v.points_source = pmax, pmax100, source
	v.ascendancy_points_max = 8
	v.ascendancy_points_expected = ascendancyExpected(b.characterLevel or 100)
	if spec.allocMode ~= nil then
		ws1, ws2 = ws1 or 0, ws2 or 0
		v.points_used = normalPoints(spec)
		local nodes = { ["1"] = {}, ["2"] = {} }
		for id, n in pairs(spec.allocNodes) do
			if n.allocMode == 1 or n.allocMode == 2 then table.insert(nodes[tostring(n.allocMode)], id) end
		end
		table.sort(nodes["1"]); table.sort(nodes["2"])
		v.weapon_sets = { active = activeWeaponSet(b), passives = true,
			nodes = object({ ["1"] = array(nodes["1"]), ["2"] = array(nodes["2"]) }),
			points_used = array({ ws1, ws2 }),
			points_max = (b.maxWeaponSets or 0) + (b.calcsTab.mainOutput.PassivePointsToWeaponSetPoints or 0),
			alloc_mode = spec.allocMode }
	else
		v.weapon_sets = { active = activeWeaponSet(b), passives = false }
	end
	-- Weapon set of items and skill groups bound to weapon slots
	for _, it in ipairs(v.items or {}) do
		local ws = slotWeaponSet(b, it.slot)
		if ws then it.weapon_set = ws; it.active = ws == v.weapon_sets.active end
	end
	for _, g in ipairs(v.skills or {}) do
		g.weapon_set = slotWeaponSet(b, g.slot)
		-- false while bound to the inactive weapon set (PoB still calculates the main skill group)
		local sg = b.skillsTab.socketGroupList[g.index]
		g.slot_enabled = not (sg and sg.slotEnabled == false)
	end
	-- Masteries with their chosen effect
	local masteries = {}
	for id, effectId in pairs(spec.masterySelections or {}) do
		local n = spec.nodes[id]
		if n and n.alloc then
			masteries[#masteries + 1] = { id = id, name = n.dn, effect = effectId, stats = effectStats(effectId) }
		end
	end
	table.sort(masteries, function(x, y) return x.id < y.id end)
	v.masteries = array(masteries)
	-- Cluster jewel subgraphs, sets
	for k, val in pairs(clusterData()) do v[k] = val end
	for k, val in pairs(allSets(b)) do v[k] = val end
	return v
end

---------------------------------------------------------------------------
-- tree_layout: class start nodes (PoE2), mastery choices, proxy flags (static per tree version)
---------------------------------------------------------------------------
local baseTree = C.tree_layout
function C.tree_layout(args)
	local res = baseTree(args)
	local t = B().spec.tree
	for _, n in ipairs(res.nodes) do
		local node = t.nodes[n.id]
		if node then
			if node.classesStart then
				-- PoE2: one start node serves two classes; list their indices
				local cls = {}
				for _, name in ipairs(node.classesStart) do
					local ci = t.classNameMap[name]
					if ci then cls[#cls + 1] = ci end
				end
				table.sort(cls)
				n.cls = array(cls)
			end
			if node.isProxy or (node.group and node.group.isProxy) then n.proxy = true end
			if isMastery(node) then
				local me = {}
				for _, e in ipairs(node.masteryEffects) do me[#me + 1] = { id = e.effect, sd = e.stats or effectStats(e.effect) } end
				n.me = me
			end
		end
	end
	for _, c in ipairs(res.classes or {}) do
		local cl = t.classes[c.index]
		c.start_node = cl and cl.startNodeId
	end
	return res
end

-- Shared with later extensions (ext/analysis.lua): PoB's act table, level estimate, lab hints.
ctx.points = { actTable = actTable, estimateLevel = estimateLevel, ascendancyExpected = ascendancyExpected,
	activeWeaponSet = activeWeaponSet, slotWeaponSet = slotWeaponSet,
	itemSetWeaponSet = itemSetWeaponSet, setItemSetWeaponSet = setItemSetWeaponSet,
	mainGroupForSet = mainGroupForSet }
