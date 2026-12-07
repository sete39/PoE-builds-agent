-- Build a PoB-PoE2 build from a prep.py spec. Run inside the bridge (build, json, commands in scope).
local specPath = ...
local f = assert(io.open(specPath, "r")); local spec = json.decode(f:read("*a")); f:close()
local report = { guide = spec.guide, profile = spec.profile, warnings = {}, items = {}, groups = {} }
local function warn(s) report.warnings[#report.warnings + 1] = s end

commands.new_build({ game = "poe2" })
local spec2 = build.spec
local tree = spec2.tree
local entry = tree.internalAscendNameMap and tree.internalAscendNameMap[spec.ascendancy]
if not entry then error("unknown ascendancy internalId " .. tostring(spec.ascendancy)) end

-- passives
local hashList, weaponSets = {}, {}
for _, nv in ipairs(spec.nodes) do
	local id, set = tonumber(nv[1]), tonumber(nv[2]) or 0
	hashList[#hashList + 1] = id
	if set > 0 then weaponSets[id] = set end
	if not tree.nodes[id] then warn("node not in tree: " .. id) end
end
spec2:ImportFromNodeList(nil, entry.classId, entry.ascendClassId, 0, hashList, weaponSets, {}, {})
-- Attribute choices: 0/1/2 = Str/Dex/Int. Some planners store 0 for every node (a Monk with
-- all-Strength attributes, for example): treat an all-zero set as "not chosen".
local attrCount, attrNonZero = 0, 0
for _, choice in pairs(spec.attributes or {}) do
	attrCount = attrCount + 1
	if tonumber(choice) ~= 0 then attrNonZero = attrNonZero + 1 end
end
if attrCount > 3 and attrNonZero == 0 then
	report.attribute_choices_ignored = "all " .. attrCount .. " choices were 0"
else
	for idStr, choice in pairs(spec.attributes or {}) do
		local id = tonumber(idStr)
		if spec2.allocNodes[id] then spec2:SwitchAttributeNode(id, tonumber(choice) + 1) end
	end
end
spec2:BuildAllDependsAndPaths()
build.characterLevel = spec.level or 90
if build.characterLevelAutoMode ~= nil then build.characterLevelAutoMode = false end

-- items
local describe = data.describeStats
local droppedStats = {}
local function lines(stats)
	if not stats or next(stats) == nil then return {} end
	for k, v in pairs(stats) do
		local ok, o = pcall(describe, { [k] = v }, "stat_descriptions")
		if not ok or not o or #o == 0 then droppedStats[#droppedStats + 1] = k .. "=" .. tostring(v) end
	end
	local ok, out = pcall(describe, stats, "stat_descriptions")
	if not ok then warn("describe failed: " .. tostring(out)); return {} end
	local res = {}
	for _, l in ipairs(out) do for sub in tostring(l):gmatch("[^\n]+") do
		local nid = sub:match("^Allocates (%d+)$")
		if nid and tree.nodes[tonumber(nid)] then sub = "Allocates " .. tree.nodes[tonumber(nid)].dn end
		res[#res + 1] = sub
	end end
	return res
end
local function uniqueName(base, explicitLines)
	local best, bestScore = nil, -1
	for _, u in pairs(main.uniqueDB.list) do
		if u.baseName == base then
			local score = 0
			local text = table.concat((function() local t = {} for _, ml in ipairs(u.explicitModLines or {}) do t[#t + 1] = ml.line end return t end)(), "\n"):lower()
			for _, l in ipairs(explicitLines) do
				local key = l:lower():gsub("[%d%.%+%-%%()]", ""):gsub("%s+", " ")
				local t2 = text:gsub("[%d%.%+%-%%()]", ""):gsub("%s+", " ")
				if t2:find(key, 1, true) then score = score + 1 end
			end
			if score > bestScore then best, bestScore = u.title, score end
		end
	end
	return best
end
local slotsMissing = {}
for _, it in ipairs(spec.items) do
	local exp = lines(it.explicit)
	local imp = lines(it.implicit)
	local t = { "Rarity: " .. (it.rarity or "rare"):upper() }
	local name = "Converted " .. it.slot
	if it.rarity == "unique" then
		name = uniqueName(it.base, exp)
		if not name then warn("unique not found for base " .. it.base .. " in " .. it.slot); name = "Unknown Unique" end
	end
	if it.rarity == "rare" or it.rarity == "unique" then t[#t + 1] = name end
	t[#t + 1] = it.base
	if (it.quality or 0) > 0 then t[#t + 1] = "Quality: +" .. it.quality .. "%" end
	local pre = {}
	for _, l in ipairs(lines(it.enchant)) do pre[#pre + 1] = "{enchant}" .. l end
	for _, l in ipairs(lines(it.rune)) do pre[#pre + 1] = "{rune}" .. l end
	for _, l in ipairs(imp) do pre[#pre + 1] = "{implicit}" .. l end
	t[#t + 1] = "Implicits: " .. #pre
	for _, l in ipairs(pre) do t[#t + 1] = l end
	for _, l in ipairs(exp) do t[#t + 1] = l end
	for _, l in ipairs(lines(it.fractured)) do t[#t + 1] = "{fractured}" .. l end
	for _, l in ipairs(lines(it.desecrated)) do t[#t + 1] = "{desecrated}" .. l end
	for _, l in ipairs(lines(it.crafted)) do t[#t + 1] = "{crafted}" .. l end
	local text = table.concat(t, "\n")
	if not build.itemsTab.slots[it.slot] then
		warn("no slot " .. it.slot)
	else
		local ok, r = pcall(commands.add_item, { text = text, slot = it.slot })
		if ok then
			report.items[#report.items + 1] = { slot = it.slot, name = r.name, unsupported = r.unsupported_lines }
		else
			warn("item failed in " .. it.slot .. ": " .. tostring(r))
			report.items[#report.items + 1] = { slot = it.slot, failed = tostring(r), text = text }
		end
	end
end

-- skills
local gemsById = data.gems
local byGameId, byName = {}, {}
for id, g2 in pairs(gemsById) do
	if g2.gameId then byGameId[g2.gameId:gsub("/Gem/", "/Gems/")] = g2 end
	byGameId[id] = byGameId[id] or g2
	if g2.name then byName[g2.name:lower()] = g2 end
end
local function roman(n) return n:gsub(" Two$", " II"):gsub(" Three$", " III"):gsub(" One$", " I") end
for gi, gems in ipairs(spec.groups) do
	local group = { label = "", enabled = true, gemList = {} }
	for _, gm in ipairs(gems) do
		local gid = gm.id:gsub("/Gem/", "/Gems/")
		local gd = byGameId[gid] or (gm.name and (byName[gm.name:lower()] or byName[roman(gm.name):lower()] or byName[(gm.name .. " I"):lower()]))
		if gd then
			local key; for k, v in pairs(gemsById) do if v == gd then key = k break end end
			group.gemList[#group.gemList + 1] = { nameSpec = gd.name, gemId = key, level = gm.level, quality = gm.quality,
				enabled = true, count = 1, enableGlobal1 = true, enableGlobal2 = true }
		else
			warn("gem not found: " .. tostring(gm.id) .. " (" .. tostring(gm.name) .. ")")
		end
	end
	if #group.gemList > 0 then
		table.insert(build.skillsTab.socketGroupList, group)
		build.skillsTab:ProcessSocketGroup(group)
	end
end
build.buildFlag = true
build.modFlag = true
-- Attribute nodes the planner left without a choice: give them to the attribute short of its
-- requirement (largest gap first, 5 per node as PoE2 attribute nodes give), the rest to the
-- attribute with the highest requirement. Recorded in the report as an assumption.
do
	local open = {}
	for id, node in pairs(spec2.allocNodes) do
		local tn = tree.nodes[id]
		if tn and tn.isAttribute and not spec2.hashOverrides[id] then open[#open + 1] = id end
	end
	table.sort(open)
	if #open > 0 then
		commands.set_config({ values = {} })
		local o = build.calcsTab.mainOutput or {}
		local attrs = { "Str", "Dex", "Int" }
		local gap, req = {}, {}
		for i, a in ipairs(attrs) do
			req[i] = o["Req" .. a] or 0
			gap[i] = math.max(0, req[i] - (o[a] or 0))
		end
		local chosen = { 0, 0, 0 }
		for _, id in ipairs(open) do
			local bi, bg = nil, 0
			for i = 1, 3 do if gap[i] > bg then bi, bg = i, gap[i] end end
			if not bi then
				bi = 1
				for i = 2, 3 do if req[i] > req[bi] then bi = i end end
			end
			spec2:SwitchAttributeNode(id, bi)
			gap[bi] = math.max(0, gap[bi] - 5)
			chosen[bi] = chosen[bi] + 1
		end
		spec2:BuildAllDependsAndPaths()
		commands.set_config({ values = {} })
		report.attributes_assumed = { nodes = #open, str = chosen[1], dex = chosen[2], int = chosen[3] }
	end
end
-- Level: raise it until the allocated passive points fit the level's budget.
do
	for _ = 1, 10 do
		local ok, v = pcall(commands.validate, {})
		if not ok then break end
		local used, lvl, budget
		for _, i in ipairs(v.issues or {}) do
			local u, l, b2 = tostring(i.message):match("^(%d+) passive points allocated; a level (%d+) character has (%d+)")
			if u then used, lvl, budget = tonumber(u), tonumber(l), tonumber(b2) end
		end
		if not used or build.characterLevel >= 100 then break end
		report.level_raised_from = report.level_raised_from or build.characterLevel
		commands.set_level({ level = math.min(100, build.characterLevel + (used - budget)) })
	end
	report.level = build.characterLevel
end

-- choose the main skill: an override (active skill name), else the slug match, else the highest DPS
local slug = spec.guide:lower()
local best, bestDps, named = nil, -1, nil
for i, grp in ipairs(build.skillsTab.socketGroupList) do
	commands.set_main_skill({ group_index = i, active_index = 1 })
	local nAct = math.max(1, #(grp.displaySkillList or {}))
	local n = {} for _, g in ipairs(grp.gemList) do n[#n + 1] = g.nameSpec end
	local acts = {}
	for a = 1, nAct do
		if a > 1 then commands.set_main_skill({ group_index = i, active_index = a }) end
		local out = build.calcsTab.mainOutput or {}
		local mdps = out.Minion and (out.Minion.CombinedDPS or out.Minion.TotalDPS) or 0
		local dps = math.max(out.CombinedDPS or out.TotalDPS or 0, mdps)
		local sk = grp.displaySkillList and grp.displaySkillList[a]
		local aname = sk and sk.activeEffect and sk.activeEffect.grantedEffect and sk.activeEffect.grantedEffect.name or (n[1] or "")
		acts[#acts + 1] = { name = aname, dps = dps, minion = mdps > 0 and mdps or nil }
		local key = { i, a, dps }
		if spec.main_skill then
			if not named and aname:lower() == spec.main_skill:lower() then named = key end
		else
			local sl = aname:lower():gsub("[^%a]+", "-")
			if not named and dps > 0 and #sl > 2 and slug:find(sl, 1, true) then named = key end
		end
		if dps > bestDps then best, bestDps = key, dps end
	end
	report.groups[i] = { names = n, actives = acts }
end
report.main_by = named and (spec.main_skill and "override" or "slug") or "max_dps"
local pick = named or best or { 1, 1, 0 }
commands.set_main_skill({ group_index = pick[1], active_index = pick[2] })
report.main_active = report.groups[pick[1]] and report.groups[pick[1]].actives[pick[2]]
local best = pick[1]
report.main_group = best
report.class = spec2.curClassName; report.ascendancy = spec2.curAscendClassName
report.alloc_count = 0; for _ in pairs(spec2.allocNodes) do report.alloc_count = report.alloc_count + 1 end
report.dropped_stats = droppedStats
local dropped = {}
for _, nv in ipairs(spec.nodes) do
	local id = tonumber(nv[1])
	if not spec2.allocNodes[id] then local n = tree.nodes[id]; dropped[#dropped + 1] = (n and n.dn or "?") .. " (" .. id .. ")" end
end
report.dropped_nodes = dropped
report.spec_nodes = #spec.nodes
report.jewel_sockets_in_planner = #(spec.jewel_sockets or {})
return report
