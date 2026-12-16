-- Levelling planner and DPS breakdown. Both commands are READ-ONLY.
--
-- level_plan: orders the build's own passive tree (the endgame target) for levelling with a greedy
-- heuristic, then reports stages. Every number comes from PoB's misc calculator
-- (calcFunc({ removeNodes = target nodes not yet taken })). Character level and, with gems_at_level,
-- gem levels are changed in memory around those calls (the whatif_config / whatif_gem pattern) and
-- restored; restoration is proven (calcFunc({}) equals the base output, saved XML byte-identical).
--
-- dps_breakdown: PoB's Full DPS list (SkillDPS), the main skill's CombinedDPS components and, for
-- builds with a second weapon set, the same numbers measured with each set active (the set flag is
-- flipped in memory, a fresh misc calculator measures it, the flag is restored and proven).
--
-- Needs ctx.whatif (ext/whatif.lua) and ctx.points (ext/state.lua); load after both.
local ctx = ...
local C = ctx.commands
local W = assert(ctx.whatif, "analysis.lua needs ext/whatif.lua loaded first")
local P = assert(ctx.points, "analysis.lua needs ext/state.lua loaded first")

local function B() return ctx.build() end
local function isPoe2() return ctx.gameName() == "poe2" end
local function finite(v) return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge end
local function object(t) return setmetatable(t or {}, { __jsontype = "object" }) end
local function array(t) return setmetatable(t or {}, { __jsontype = "array" }) end

---------------------------------------------------------------------------
-- Shared: in-memory character level / gem levels with guaranteed restore
---------------------------------------------------------------------------
local STAGE_KEYS = {
	"Life", "EnergyShield", "Mana", "Spirit", "TotalEHP", "FireResist", "ColdResist", "LightningResist",
	"ChaosResist", "CombinedDPS", "FullDPS", "TotalDPS", "TotalDotDPS", "Str", "Dex", "Int",
}
-- Used for scoring candidates (smaller pick per calc call).
local SCORE_KEYS = { "FullDPS", "CombinedDPS", "TotalEHP" }

local function gemName(g)
	return ctx.cleanText((g.gemData and g.gemData.name) or (g.grantedEffect and g.grantedEffect.name) or g.nameSpec or "?")
end

-- Highest level <= gem.level whose level requirement the character level meets
-- (SkillsTab:ProcessGemLevel's "characterLevel" loop, started at the gem's own level).
-- Returns nil when even level 1 needs a higher character level (the gem can't be socketed yet).
local function cappedGemLevel(g, charLevel)
	local levels = g.gemData and g.gemData.grantedEffect and g.gemData.grantedEffect.levels
	if not levels or not g.level then return g.level end
	for l = g.level, 1, -1 do
		local row = levels[l]
		if row and (row.levelRequirement or 0) <= charLevel then return l end
	end
	return nil
end

-- SkillsTab:ProcessGemLevel with defaultGemLevel = "characterLevel" (same code in both forks).
local function pobGemLevelFor(gemData, charLevel)
	local ge = gemData and gemData.grantedEffect
	if not ge or not ge.levels then return nil end
	local maxGemLevel = gemData.naturalMaxLevel or #ge.levels
	if not ge.levels[maxGemLevel] then maxGemLevel = #ge.levels end
	for l = maxGemLevel, 1, -1 do
		if ge.levels[l] and (ge.levels[l].levelRequirement or 0) <= charLevel then return l end
	end
	return 1
end

local function allGems()
	local res = {}
	for gi, sg in ipairs(B().skillsTab.socketGroupList or {}) do
		for ii, g in ipairs(sg.gemList or {}) do res[#res + 1] = { group = gi, index = ii, gem = g, sg = sg } end
	end
	return res
end

local pendingRestore -- restore() of the sandbox in use, run by C.level_plan if anything errors

-- Returns setLevel(level, gemsAtLevel) and restore(). restore() puts characterLevel and every gem
-- level back and rebuilds the config mod list (the enemy level follows the character level there).
local function levelSandbox()
	local b = B()
	local origLevel = b.characterLevel
	local gems = allGems()
	local origGem, origEnabled = {}, {}
	for i, e in ipairs(gems) do origGem[i] = e.gem.level; origEnabled[i] = e.gem.enabled end
	local cur, curGems
	local function setLevel(level, gemsAtLevel)
		if cur == level and curGems == gemsAtLevel then return end
		b.characterLevel = level
		b.configTab:BuildModList()
		for i, e in ipairs(gems) do
			local hasData = e.gem.gemData and origGem[i]
			local capped = origGem[i]
			if gemsAtLevel and hasData then capped = cappedGemLevel({ gemData = e.gem.gemData, level = origGem[i] }, level) end
			if capped == nil and hasData then
				-- not socketable yet at this level: disabled for the stage
				e.gem.level, e.gem.enabled = origGem[i], false
			else
				e.gem.level, e.gem.enabled = capped, origEnabled[i]
			end
		end
		cur, curGems = level, gemsAtLevel
	end
	local function restore()
		b.characterLevel = origLevel
		for i, e in ipairs(gems) do e.gem.level = origGem[i]; e.gem.enabled = origEnabled[i] end
		b.configTab:BuildModList()
	end
	pendingRestore = restore
	return setLevel, restore
end

---------------------------------------------------------------------------
-- level_plan
---------------------------------------------------------------------------
local function isStart(node) return node.type == "ClassStart" or node.type == "AscendClassStart" end

-- Points as PassiveSpec:CountAllocNodes counts them (and Build.lua's PoE2 rule: normal points do
-- not include the points matched across both weapon sets).
local function countPoints(set, target, poe2)
	local used, asc, ws1, ws2 = 0, 0, 0, 0
	for id in pairs(set) do
		local n = target[id]
		if n and not isStart(n) and n.isFreeAllocate == nil then
			if n.ascendancyName then
				if not n.isMultipleChoiceOption then asc = asc + 1 end
			else
				used = used + 1
			end
		end
		if n and n.allocMode == 1 then ws1 = ws1 + 1 elseif n and n.allocMode == 2 then ws2 = ws2 + 1 end
	end
	if poe2 then used = used - math.min(ws1, ws2) end
	return used, asc
end

local function sortedIds(t)
	local ids = {}
	for id in pairs(t) do ids[#ids + 1] = id end
	table.sort(ids)
	return ids
end

local function stageRef(n)
	local r = W.nodeRef(n)
	if n.ascendancyName then r.ascendancy = true end
	if n.allocMode and n.allocMode > 0 then r.weapon_set = n.allocMode end
	return r
end

local function dpsOf(o, useFull)
	if useFull then return o.FullDPS or 0 end
	return (o.CombinedDPS or 0) + (o.MinionDPS or 0)
end
local function pct(from, to)
	if math.abs(from or 0) < 1e-12 then return 0 end
	return (to - from) / math.abs(from) * 100
end
local function scoreOf(metric, cur, out, useFull)
	local d = pct(dpsOf(cur, useFull), dpsOf(out, useFull))
	local e = pct(cur.TotalEHP or 0, out.TotalEHP or 0)
	if metric == "dps" then return d, d, e elseif metric == "ehp" then return e, d, e end
	return d + e, d, e
end

local function levelPlan(args)
	local t0 = os.clock()
	local run, base, useFull = W.calculator()
	local xmlBefore = W.snapshotXml()
	local b = B()
	local spec = b.spec
	local poe2 = isPoe2()
	local metric = args.metric or "both"
	if metric ~= "dps" and metric ~= "ehp" and metric ~= "both" then error("metric must be dps, ehp or both") end
	local depth = tonumber(args.depth) or 4
	local gemsAtLevel = args.gems_at_level and true or false
	local buildLevel = b.characterLevel or 100

	-- Target tree = the build's allocated nodes (node objects from spec.allocNodes: removeNodes is keyed by them)
	local target, start, regularIds, ascIds = {}, {}, {}, {}
	for id, node in pairs(spec.allocNodes) do
		target[id] = node
		if isStart(node) then start[id] = true
		elseif node.ascendancyName then ascIds[#ascIds + 1] = id
		else regularIds[#regularIds + 1] = id end
	end
	table.sort(regularIds); table.sort(ascIds)
	local targetIds = sortedIds(target)

	-- PoB's points budget per level (state.lua: Build.lua's act table and EstimatePlayerProgress loop)
	local acts, maxActs, extraFor, actSource = P.actTable(b)
	local extra = b.calcsTab.mainOutput.ExtraPoints or 0
	local maxAt100 = 99 + acts[maxActs].questPoints + extra
	local pointsAt = {}
	for lvl = 1, 100 do pointsAt[lvl] = 0 end
	for p = 0, maxAt100 do
		local est = P.estimateLevel(p, acts, maxActs, extraFor, extra)
		for lvl = est, 100 do if p > pointsAt[lvl] then pointsAt[lvl] = p end end
	end
	local function levelForPoints(p)
		for lvl = 1, 100 do if pointsAt[lvl] >= p then return lvl end end
		return 100
	end
	local LAB_LEVELS = { 33, 55, 68, 75 }
	local function ascAt(level)
		if poe2 then return nil end
		return P.ascendancyExpected(level)
	end

	local setLevel, restore = levelSandbox()
	local calls = 0
	local function eval(set, level, keys)
		setLevel(level, gemsAtLevel)
		local remove = {}
		for _, id in ipairs(targetIds) do if not set[id] then remove[target[id]] = true end end
		calls = calls + 1
		return W.pick(run({ removeNodes = remove }), keys)
	end

	-- Multi-source BFS from `set` over target nodes only (same traversal rules as whatif's pathWith /
	-- PassiveSpec:BuildAllDependsAndPaths). Returns candidates { id, path = ids from set outward }.
	local function frontier(set, wantAsc, maxDepth)
		local dist, prev, queue, head = {}, {}, {}, 1
		for _, id in ipairs(targetIds) do if set[id] then dist[id] = 0; queue[#queue + 1] = id end end
		while head <= #queue do
			local id = queue[head]; head = head + 1
			local node = spec.nodes[id] or target[id]
			local d = dist[id]
			if d < maxDepth then
				local linked = {}
				for _, o in ipairs(node.linked or {}) do linked[#linked + 1] = o end
				table.sort(linked, function(x, y) return x.id < y.id end)
				for _, other in ipairs(linked) do
					local oid = other.id
					if target[oid] and not set[oid] and dist[oid] == nil then
						-- PoE2 (PassiveSpec:CanPathThroughAllocMode): a node can hang off a normal node, or off a
						-- node of its own weapon set; a normal node never hangs off a weapon-set node.
						local nodeMode, otherMode = target[id].allocMode or 0, target[oid].allocMode or 0
						local canTraverse = node.type ~= "Mastery" and other.type ~= "ClassStart" and other.type ~= "AscendClassStart"
							and (node.ascendancyName == other.ascendancyName or (d == 0 and not other.ascendancyName))
							and (nodeMode == 0 or (otherMode > 0 and nodeMode == otherMode))
						if canTraverse then
							dist[oid] = d + 1; prev[oid] = id
							queue[#queue + 1] = oid
						end
					end
				end
			end
		end
		local cands = {}
		for _, id in ipairs(targetIds) do
			local n = target[id]
			if dist[id] and dist[id] > 0 and ((n.ascendancyName ~= nil) == wantAsc) then
				local path, cur = {}, id
				while cur and not set[cur] do table.insert(path, 1, cur); cur = prev[cur] end
				cands[#cands + 1] = { id = id, path = path }
			end
		end
		return cands
	end

	local taken, steps, regOrder, ascOrder = {}, {}, {}, {}
	for id in pairs(start) do taken[id] = true end

	local function withPath(set, path)
		local s = {}
		for id in pairs(set) do s[id] = true end
		for _, id in ipairs(path) do s[id] = true end
		return s
	end

	-- One greedy step among `cands`; budget (asc points) limits path cost when given.
	local function pickBest(cands, level, wantAsc, budget)
		local cur = eval(taken, level, SCORE_KEYS)
		local used0, asc0 = countPoints(taken, target, poe2)
		local best
		for _, c in ipairs(cands) do
			local s = withPath(taken, c.path)
			local used1, asc1 = countPoints(s, target, poe2)
			local cost = wantAsc and (asc1 - asc0) or (used1 - used0)
			if not budget or cost <= budget then
				local out = eval(s, level, SCORE_KEYS)
				local score, d, e = scoreOf(metric, cur, out, useFull)
				local per = score / math.max(cost, 1)
				local better = not best or per > best.per + 1e-12
					or (math.abs(per - best.per) <= 1e-12 and (#c.path < #best.path or (#c.path == #best.path and c.id < best.id)))
				if better then
					best = { id = c.id, path = c.path, per = per, score = score, dps_pct = d, ehp_pct = e, cost = cost }
				end
			end
		end
		return best
	end

	local function take(best, kind, level)
		local nodes = {}
		for _, id in ipairs(best.path) do
			taken[id] = true
			nodes[#nodes + 1] = stageRef(target[id])
			if kind == "ascendancy" then ascOrder[#ascOrder + 1] = id else regOrder[#regOrder + 1] = id end
		end
		local used, asc = countPoints(taken, target, poe2)
		steps[#steps + 1] = { step = #steps + 1, kind = kind, target = stageRef(target[best.id]), nodes = nodes,
			cost = best.cost, gain = best.score, gain_per_point = best.per, dps_pct = best.dps_pct, ehp_pct = best.ehp_pct,
			points_used = used, ascendancy_points_used = asc, level_estimate = level }
	end

	local function remaining(ids)
		for _, id in ipairs(ids) do if not taken[id] then return true end end
		return false
	end

	-- Ascendancy lab: take ascendancy paths until `toPoints` ascendancy points are used.
	local function doLab(toPoints, level)
		while remaining(ascIds) do
			local _, asc = countPoints(taken, target, poe2)
			local budget = toPoints and (toPoints - asc) or nil
			if budget and budget <= 0 then break end
			local cands = frontier(taken, true, math.huge)
			if #cands == 0 then break end
			local best = pickBest(cands, level, true, budget) or pickBest(cands, level, true, nil)
			if not best then break end
			take(best, "ascendancy", level)
		end
	end

	local ok, err = pcall(function()
		local lab = 1
		-- Regular tree, with PoE1 labs at PoB's lab-hint levels.
		while remaining(regularIds) do
			local used = countPoints(taken, target, poe2)
			local level = math.min(levelForPoints(used), buildLevel)
			while not poe2 and lab <= #LAB_LEVELS and LAB_LEVELS[lab] <= buildLevel and used >= pointsAt[LAB_LEVELS[lab]] do
				doLab(ascAt(LAB_LEVELS[lab]), LAB_LEVELS[lab])
				lab = lab + 1
			end
			local cands = frontier(taken, false, depth)
			if #cands == 0 then cands = frontier(taken, false, math.huge) end
			local ascBefore, labBefore = #ascOrder, lab
			if #cands == 0 and remaining(ascIds) then
				-- regular nodes reachable only through ascendancy nodes: take the next lab first
				if not poe2 and lab <= #LAB_LEVELS then
					doLab(ascAt(LAB_LEVELS[lab]), LAB_LEVELS[lab]); lab = lab + 1
				else
					doLab(nil, buildLevel)
				end
				cands = frontier(taken, false, math.huge)
				if #cands == 0 and (#ascOrder > ascBefore or lab > labBefore) then cands = nil end -- progress: loop again
			end
			if cands and #cands == 0 then break end
			if cands then take(pickBest(cands, level, false, nil), "path", level) end
		end
		-- Remaining ascendancy points: PoE1 labs not reached yet; PoE2 has no level data (all at the end).
		doLab(nil, buildLevel)
	end)
	if not ok then restore(); error(err, 0) end
	local greedySeconds = os.clock() - t0

	-- Nodes the walk could not reach through the target tree (radius-jewel allocations, unlinked nodes)
	local leftover = {}
	for _, id in ipairs(targetIds) do
		if not taken[id] then
			leftover[#leftover + 1] = stageRef(target[id])
			if target[id].ascendancyName then ascOrder[#ascOrder + 1] = id else regOrder[#regOrder + 1] = id end
			taken[id] = true
		end
	end

	-- Stage levels: every 10 levels, PoB's act table entries, PoE1 lab levels, and the build's level.
	local levelSet, why = {}, {}
	local function addLevel(l, reason)
		l = math.floor(l)
		if l < 1 or l > buildLevel then return end
		levelSet[l] = true
		why[l] = why[l] or {}
		if reason then table.insert(why[l], reason) end
	end
	if type(args.levels) == "table" and #args.levels > 0 then
		for _, l in ipairs(args.levels) do addLevel(tonumber(l), "requested") end
	else
		for l = 10, buildLevel - 1, 10 do addLevel(l, "every 10 levels") end
		for i = 2, maxActs do
			addLevel(acts[i].level, ("PoB act table entry %d: %d quest points"):format(i, acts[i].questPoints))
		end
		if not poe2 then
			for i, l in ipairs(LAB_LEVELS) do addLevel(l, ("PoB lab hint: %d ascendancy points"):format(i * 2)) end
		end
	end
	addLevel(buildLevel, "build level (full target tree)")
	local levels = sortedIds(levelSet)

	-- Stage pass: one calc per stage.
	local stages, prevSet = {}, {}
	for id in pairs(start) do prevSet[id] = true end
	local ok2, err2 = pcall(function()
		for _, level in ipairs(levels) do
			local set = {}
			for id in pairs(start) do set[id] = true end
			local final = level >= buildLevel
			local budget, ascBudget = pointsAt[level], ascAt(level) or 0
			for _, id in ipairs(regOrder) do
				set[id] = true
				if not final and countPoints(set, target, poe2) > budget then set[id] = nil; break end
			end
			if final or not poe2 then
				for _, id in ipairs(ascOrder) do
					set[id] = true
					local _, asc = countPoints(set, target, poe2)
					if not final and asc > ascBudget then set[id] = nil; break end
				end
			end
			local added = {}
			for _, id in ipairs(regOrder) do if set[id] and not prevSet[id] then added[#added + 1] = stageRef(target[id]) end end
			for _, id in ipairs(ascOrder) do if set[id] and not prevSet[id] then added[#added + 1] = stageRef(target[id]) end end
			local used, asc = countPoints(set, target, poe2)
			local st = { level = level, points_available = pointsAt[level], points_used = used,
				ascendancy_points_available = ascAt(level), ascendancy_points_used = asc,
				nodes_added = array(added), stats = eval(set, level, STAGE_KEYS), why = array(why[level] or {}) }
			if final and used > pointsAt[level] then st.over_budget = used - pointsAt[level] end
			stages[#stages + 1] = st
			prevSet = set
		end
	end)
	restore()
	if not ok2 then error(err2, 0) end

	-- Gem availability (PoB gem data; no calculation)
	local gems = {}
	for _, e in ipairs(allGems()) do
		local g, gd = e.gem, e.gem.gemData
		local ge = gd and gd.grantedEffect
		local entry = { group = e.group, index = e.index, name = gemName(g), level = g.level, quality = g.quality,
			enabled = g.enabled ~= false, support = ge and ge.support and true or false }
		if ge and ge.levels then
			local first = ge.levels[1] and ge.levels[1].levelRequirement
			entry.first_socketable_at = first and math.max(first, 1) or nil
			entry.level_requirement_raw = first
			entry.natural_max_level = gd.naturalMaxLevel
			entry.tier = gd.Tier -- PoE2: uncut gem tier (PoB has no character level for it)
			entry.max_level_at_build_level = pobGemLevelFor(gd, buildLevel)
			local row = ge.levels[g.level]
			entry.current_level_requirement = row and row.levelRequirement or nil
			if gemsAtLevel then
				local caps = {}
				for _, st in ipairs(stages) do
					local c = cappedGemLevel(g, st.level)
					if c == nil then caps[#caps + 1] = { level = st.level, gem_level = g.level, available = false }
					elseif c ~= g.level then caps[#caps + 1] = { level = st.level, gem_level = c } end
				end
				entry.capped_at_stages = array(caps)
			end
		else
			entry.no_gem_data = true
		end
		gems[#gems + 1] = entry
	end

	local finalStats = stages[#stages] and stages[#stages].stats
	local result = {
		game = ctx.gameName(), class = spec.curClassName, ascendancy = spec.curAscendClassName,
		build_level = buildLevel, metric = metric, depth = depth, gems_at_level = gemsAtLevel,
		dps_stat = useFull and "FullDPS" or "CombinedDPS (+ minion CombinedDPS)",
		target_nodes = #regularIds, target_ascendancy_nodes = #ascIds,
		points_source = actSource, points_at_build_level = pointsAt[buildLevel],
		steps = array(steps), allocation_order = array(regOrder), ascendancy_order = array(ascOrder),
		unreachable = array(leftover), stages = array(stages), gems = array(gems),
		ascendancy_timing = poe2
			and "PoB-PoE2 has no ascendancy level data (its lab hint text is PoE1's Labyrinth copy), so ascendancy nodes are taken after the regular tree and appear only in the final stage"
			or "PoB's lab hints (Build.lua labSuggest): 2/4/6/8 ascendancy points at levels 33/55/68/75",
		gems_note = poe2 and "PoB-PoE2 gives every support gem levelRequirement 0 and only a Tier, so supports are available from level 1 here and never capped; skill gems use their per-level requirements" or nil,
		final_stage_matches_build = finalStats and W.sameStats(finalStats, W.pick(base, STAGE_KEYS)) or false,
		calc_calls = calls, greedy_seconds = greedySeconds, seconds = os.clock() - t0,
		method = "greedy over the target tree: each step evaluates every target node within `depth` steps of the taken set "
			.. "(path through target nodes only) with calcFunc({ removeNodes = target nodes not taken }) and takes the best "
			.. "score per point; stages are one calcFunc per level with the character level (and with gems_at_level the gem "
			.. "levels) set in memory and restored",
	}
	-- Proof after the final BuildModList (restore() above)
	pendingRestore = nil
	result.restored = W.restoredProof(run, base, xmlBefore)
	return result
end

function C.level_plan(args)
	pendingRestore = nil
	local ok, res = pcall(levelPlan, args)
	if not ok then
		if pendingRestore then pendingRestore(); pendingRestore = nil end
		error(res, 0)
	end
	return res
end

---------------------------------------------------------------------------
-- dps_breakdown
---------------------------------------------------------------------------
-- CombinedDPS parts as CalcOffence names them (only those present in the output are reported).
local COMPONENT_KEYS = {
	"TotalDPS", "AverageDamage", "ImpaleDPS", "MirageDPS", "TotalDot", "TotalPoisonDPS", "PoisonDPS",
	"IgniteDPS", "TotalIgniteDPS", "BurningGroundDPS", "BleedDPS", "TotalBleedDPS", "CorruptingBloodDPS",
	"CausticGroundDPS", "DecayDPS", "TotalDotDPS", "CullingDPS", "ReservationDPS", "CullMultiplier",
	"ReservationDpsMultiplier", "WithDotDPS", "WithImpaleDPS", "WithPoisonDPS", "WithIgniteDPS", "WithBleedDPS",
	"CombinedDPS", "FullDPS", "FullDotDPS",
}

local function groupSkills(sg)
	local names = {}
	for _, s in ipairs(sg.displaySkillList or {}) do
		local ge = s.activeEffect and s.activeEffect.grantedEffect
		if ge and ge.name then names[#names + 1] = ctx.cleanText(ge.name) end
	end
	return names
end

-- One measurement: `out` is a calculator output for the build with weapon set `set` active.
local function measure(out, set)
	local b = B()
	local skills = {}
	for _, s in ipairs(out.SkillDPS or {}) do
		skills[#skills + 1] = { name = ctx.cleanText(s.name), dps = s.dps, count = s.count or 1,
			source = (s.source and s.source ~= "") and ctx.cleanText(s.source) or nil,
			trigger = s.trigger, skill_part = s.skillPart and ctx.cleanText(s.skillPart) or nil }
	end
	local groups = {}
	for i, sg in ipairs(b.skillsTab.socketGroupList or {}) do
		local slot = sg.slot and b.itemsTab.slots[sg.slot]
		local ws = slot and slot.weaponSet
		-- CalcSetup: group.slotEnabled = not slot or not slot.weaponSet or slot.weaponSet == active set
		local slotEnabled = not ws or ws == set
		groups[#groups + 1] = { index = i, label = (sg.label and sg.label ~= "") and sg.label or nil, slot = sg.slot,
			weapon_set = ws, enabled = sg.enabled ~= false, slot_enabled = slotEnabled,
			include_in_full_dps = sg.includeInFullDPS and true or false, main = i == b.mainSocketGroup or nil,
			skills = array(groupSkills(sg)) }
	end
	local comps = object()
	for _, k in ipairs(COMPONENT_KEYS) do if finite(out[k]) then comps[k] = out[k] end end
	if out.Minion then
		local m = object()
		for _, k in ipairs({ "TotalDPS", "CombinedDPS", "TotalDotDPS", "BleedDPS", "IgniteDPS", "PoisonDPS", "ImpaleDPS" }) do
			if finite(out.Minion[k]) then m[k] = out.Minion[k] end
		end
		comps.Minion = m
	end
	return { weapon_set = set, full_dps = out.FullDPS or 0, skill_dps = array(skills), groups = array(groups), main_skill = comps }
end

function C.dps_breakdown(args)
	local t0 = os.clock()
	local run, base, useFull = W.calculator()
	local xmlBefore = W.snapshotXml()
	local b = B()
	local active = P.activeWeaponSet(b)
	local main = b.skillsTab.socketGroupList[b.mainSocketGroup]
	local mainSlot = main and main.slot and b.itemsTab.slots[main.slot]
	local mainSet = mainSlot and mainSlot.weaponSet
	local ms = b.calcsTab.mainEnv and b.calcsTab.mainEnv.player and b.calcsTab.mainEnv.player.mainSkill
	-- Is there a second weapon set to measure? (an item or skill group bound to set 2, or PoE2 set-2 passives)
	local hasSet2 = false
	for _, slot in pairs(b.itemsTab.slots) do
		if slot.weaponSet == 2 and slot.selItemId and slot.selItemId ~= 0 then hasSet2 = true end
	end
	for _, sg in ipairs(b.skillsTab.socketGroupList or {}) do
		local slot = sg.slot and b.itemsTab.slots[sg.slot]
		if slot and slot.weaponSet == 2 then hasSet2 = true end
	end
	for _, n in pairs(b.spec.allocNodes) do if n.allocMode == 2 then hasSet2 = true end end

	local res = {
		game = ctx.gameName(), active_weapon_set = active, full_dps_used = useFull,
		main_skill = ctx.mainSkillInfo(), main_skill_weapon_set = mainSet,
		show_average = ms and ms.skillData and ms.skillData.showAverage and true or false,
		current = measure(base, active),
		base_matches_main = W.commonEqual(W.pick(base), W.pick(b.calcsTab.mainOutput)),
	}
	if hasSet2 then
		local sets = { [active] = res.current }
		local other = active == 1 and 2 or 1
		local itemSet = b.itemsTab.activeItemSet
		local saved, savedMain = P.itemSetWeaponSet(itemSet), b.mainSocketGroup
		local ok, out = pcall(function()
			-- Same main-group move as set_weapon_set: PoB 0.25+ derives the calculated weapon set
			-- from the main socket group, so it must follow the switch here too.
			b.mainSocketGroup = P.mainGroupForSet(b, active, other)
			P.setItemSetWeaponSet(itemSet, other)
			local _, base2 = b.calcsTab.calcs.getMiscCalculator(b)
			return base2
		end)
		P.setItemSetWeaponSet(itemSet, saved)
		b.mainSocketGroup = savedMain
		if not ok then error(out, 0) end
		sets[other] = measure(out, other)
		for s = 1, 2 do
			local m = sets[s]
			m.measured = s == active and "active set (calculator base)" or "set flag flipped in memory, fresh PoB misc calculator, flag restored"
			if mainSet and mainSet ~= s then
				m.main_skill_on_inactive_set = true
				m.warning = ("The main skill group is bound to weapon set %d. PoB%s still calculates it as the main skill while set %d is active, so CombinedDPS here is for a skill that is not usable on this set."):format(
					mainSet, isPoe2() and "-PoE2 0.23.1" or "", s)
				if main.includeInFullDPS then
					m.warning = m.warning .. " Its group is also counted in FullDPS for this set (calcFullDPS includes the main group even when its slot is disabled)."
				end
			end
		end
		res.weapon_sets = array({ sets[1], sets[2] })
	else
		res.weapon_sets = nil
		res.weapon_sets_note = "no item, skill group or passive is bound to weapon set 2; nothing to compare"
	end
	res.restored = W.restoredProof(run, base, xmlBefore)
	res.seconds = os.clock() - t0
	res.method = "PoB's own outputs: SkillDPS / FullDPS from calcs.calcFullDPS, CombinedDPS parts from CalcOffence, via the misc calculator"
	return res
end
