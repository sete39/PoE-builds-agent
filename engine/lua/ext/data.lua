-- Game data lookups (read-only): gem detail, supports for a skill, unique variants, the mod pool of a
-- base, ascendancy nodes. Everything comes from PoB's own data and helpers (calcLib, describeStats,
-- Item, GemTooltip) so it matches what Path of Building shows. Works without a loaded build: the
-- engine runs these in a `_data_<game>` session when --game is given.
local ctx = ...
local commands = ctx.commands
local cleanText = ctx.cleanText

local function D()
	local b = ctx.build()
	return (b and b.data) or data
end

-- `quality` picks the gem-quality wording of a stat ("+3 to radius", not "Base radius is 0.3 metres").
local function describe(stats, scope, quality)
	local fn = D().describeStats or data.describeStats
	return fn(stats, scope, quality)
end

local function lower(s) return tostring(s or ""):lower() end

local function sortedKeys(t)
	local keys = {}
	for k in pairs(t or {}) do keys[#keys + 1] = k end
	table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
	return keys
end

local function copyScalars(t)
	local res = {}
	for k, v in pairs(t or {}) do
		local tv = type(v)
		if type(k) == "string" and (tv == "number" or tv == "string" or tv == "boolean") then res[k] = v end
	end
	return res
end

local function skillTypeNames(list)
	local names = {}
	if not list then return names end
	local inv = {}
	for name, id in pairs(SkillType or {}) do inv[id] = name end
	for _, id in ipairs(list) do names[#names + 1] = inv[id] or tostring(id) end
	return names
end

local function typeSetNames(set)
	local inv, names = {}, {}
	for name, id in pairs(SkillType or {}) do inv[id] = name end
	for id, v in pairs(set or {}) do if v then names[#names + 1] = inv[id] or tostring(id) end end
	table.sort(names)
	return names
end

---------------------------------------------------------------------------
-- Gems
---------------------------------------------------------------------------
local function findGem(name)
	local gems = D().gems
	local q = lower(name)
	local byBase = D().gemForBaseName
	if byBase then
		local id = byBase[q] or byBase[q .. " support"]
		if id and gems[id] then return gems[id] end
	end
	local cands = {}
	for _, gem in pairs(gems) do
		local n = lower(gem.name)
		if n == q or n == q .. " support" or lower(gem.grantedEffect and gem.grantedEffect.name) == q then return gem end
		if n:find(q, 1, true) then cands[#cands + 1] = gem.name end
	end
	table.sort(cands)
	if #cands == 1 then
		for _, gem in pairs(gems) do if gem.name == cands[1] then return gem end end
	end
	local shown = {}
	for i = 1, math.min(#cands, 15) do shown[i] = cands[i] end
	error(("no gem named '%s'%s"):format(name, #cands > 0 and ("; did you mean: " .. table.concat(shown, ", ")) or ""))
end

local function isPoe2Effect(ge) return ge.statSets ~= nil end

local function maxLevel(ge)
	local m = 0
	for l in pairs(ge.levels or {}) do if type(l) == "number" and l > m then m = l end end
	return m
end

local function levelSpan(ge)
	local ks = {}
	for l in pairs(ge.levels or {}) do if type(l) == "number" then ks[#ks + 1] = l end end
	table.sort(ks)
	if #ks == 0 then return "none" end
	if ks[#ks] - ks[1] + 1 == #ks then return ks[1] == ks[#ks] and tostring(ks[1]) or (ks[1] .. "-" .. ks[#ks]) end
	return table.concat(ks, ",")
end

local function levelExists(ge, level)
	if not ge.levels[level] then return false end
	for _, set in ipairs(ge.statSets or {}) do
		local n = 0
		for _ in pairs(set.levels or {}) do n = n + 1 end
		if n > 1 and not set.levels[level] then return false end
	end
	return true
end

local function gemRequirements(gem, ge, level)
	local lv = ge.levels[level] or {}
	local reqLevel = lv.levelRequirement or 1
	local req = { level = reqLevel }
	for _, attr in ipairs({ "Str", "Dex", "Int" }) do
		local multi = gem["req" .. attr] or 0
		local v
		if isPoe2Effect(gem.grantedEffect) then
			v = calcLib.getGemStatRequirement(reqLevel, multi, ge.support)
		else
			v = calcLib.getGemStatRequirement(reqLevel, ge.support, multi)
		end
		if v and v > 0 then req[attr:lower()] = v end
	end
	return req
end

local function gemAttribute(gem)
	local best, bestV = nil, 0
	for _, attr in ipairs({ "Str", "Dex", "Int" }) do
		local v = gem["req" .. attr] or 0
		if v > bestV then best, bestV = attr:lower(), v end
	end
	if not best and gem.grantedEffect and gem.grantedEffect.color then
		best = ({ "str", "dex", "int" })[gem.grantedEffect.color]
	end
	local colour = ({ str = "red", dex = "green", int = "blue" })[best or ""] or "white"
	return best, colour
end

-- Cost / reservation / timing fields of one granted effect at a level.
local function levelFields(ge, level)
	local lv = ge.levels[level] or {}
	local f = setmetatable(copyScalars(lv), { __jsontype = "object" })
	f.levelRequirement = nil
	f.PvPDamageMultiplier = nil
	local res = {}
	if lv.cost then
		for _, c in ipairs(D().costs or data.costs or {}) do
			local v = lv.cost[c.Resource]
			if v and v ~= 0 then res[#res + 1] = { resource = c.Resource, amount = v / (c.Divisor or 1),
				text = (c.ResourceString or "{0}"):gsub("{0}", ("%g"):format(round(v / (c.Divisor or 1), 2))) } end
		end
	end
	if #res > 0 then f.cost = res end
	local reservation = {}
	for _, r in ipairs({ { "manaReservationFlat", "%g Mana" }, { "manaReservationPercent", "%g%% Mana" },
		{ "lifeReservationFlat", "%g Life" }, { "lifeReservationPercent", "%g%% Life" },
		{ "spiritReservationFlat", "%g Spirit" }, { "spiritReservationPercent", "%g%% Spirit" } }) do
		if lv[r[1]] then reservation[#reservation + 1] = r[2]:format(lv[r[1]]) end
	end
	if #reservation > 0 then f[ge.support and "reservation_override" or "reservation"] = table.concat(reservation, ", ") end
	if lv.attackSpeedMultiplier then f.attack_speed_pct_of_base = lv.attackSpeedMultiplier + 100; f.attackSpeedMultiplier = nil end
	if lv.baseMultiplier then f.attack_damage_pct_of_base = lv.baseMultiplier * 100; f.baseMultiplier = nil end
	if lv.manaMultiplier then f.cost_and_reservation_multiplier_pct = lv.manaMultiplier + 100; f.manaMultiplier = nil end
	if lv.damageEffectiveness then f.damage_effectiveness_pct = lv.damageEffectiveness * 100; f.damageEffectiveness = nil end
	if lv.critChance then f.crit_chance_pct = lv.critChance; f.critChance = nil end
	if lv.attackTime then f.attack_time_sec = lv.attackTime / 1000; f.attackTime = nil end
	if not ge.support and ge.castTime then f.cast_time_sec = ge.castTime end
	return f
end

-- Stats with no tooltip line and no PoB handler: game mechanics the gem has that PoB neither shows
-- nor calculates (e.g. Spectral Throw's spectral_throw_forget_hit_list_time_override, which lets a
-- projectile hit the same enemy again). Stat ids only; the meaning must come from a source.
-- Animation, aiming, targeting and display stats: no effect on damage or defence.
local cosmeticPatterns = { "visual", "^display_", "display_statset", "^console_", "^quality_display_",
	"cursor", "contact_", "aiming", "animation", "^check_for_targets", "^has_modular_projectiles",
	"while_performing_action", "action_distance", "^cannot_cancel", "^melee_defer", "step_distance",
	"pathing", "collide_with", "^base_is_projectile$", "^is_area_damage$", "effect_index", "^totemified_",
	"^skill_can_add_multiple_charges_per_action$", "enabled_while_mounted", "offset_distance", "turn_angle",
	"^projectiles_fire_at_ground$", "custom_range", "hide_", "^generic_ongoing_trigger", "^triggered_by_generic_ongoing_trigger", "^base_deal_no_damage$", "^skill_desired_amount_override$" }
local function isCosmeticStat(stat)
	for _, pat in ipairs(cosmeticPatterns) do if stat:find(pat) then return true end end
	return false
end

local function hiddenStats(stats, scope, statMap)
	local out = {}
	for stat, value in pairs(stats) do
		if not ((statMap and statMap[stat]) or D().skillStatMap[stat] or isCosmeticStat(stat)) then
			local ok, desc = pcall(describe, { [stat] = value }, scope)
			if ok and (desc == nil or #desc == 0) then out[#out + 1] = stat .. "=" .. tostring(value) end
		end
	end
	table.sort(out)
	return #out > 0 and out or nil
end

-- Stat lines (as PoB renders them) of one granted effect for a skill instance.
local function effectStatSets(ge, inst)
	local sets = {}
	local function render(stats, scope, statMap)
		local lines, unmodelled = {}, {}
		local descriptions, lineMap = describe(stats, scope)
		for _, line in ipairs(descriptions) do
			local stat = lineMap[line]
			lines[#lines + 1] = cleanText(line)
			if not ((statMap and statMap[stat]) or D().skillStatMap[stat] or isCosmeticStat(stat)) then unmodelled[#unmodelled + 1] = cleanText(line) end
		end
		return lines, unmodelled
	end
	if ge.statSets then
		for i, set in ipairs(ge.statSets) do
			local stats = calcLib.buildSkillInstanceStats(inst, ge, set, false)
			local lines, unmodelled = render(stats, set.statDescriptionScope, set.statMap)
			local hidden = hiddenStats(stats, set.statDescriptionScope, set.statMap)
			local sl = set.levels[inst.level] or set.levels[1] or {}
			local entry = { label = set.label ~= "" and set.label or nil, lines = lines,
				unmodelled = #unmodelled > 0 and unmodelled or nil, hidden_unmodelled = hidden }
			if sl.critChance then entry.crit_chance_pct = sl.critChance end
			if sl.baseMultiplier then entry.attack_damage_pct_of_base = sl.baseMultiplier * 100 end
			if sl.damageEffectiveness then entry.damage_effectiveness_pct = sl.damageEffectiveness * 100 end
			sets[i] = entry
		end
	else
		local stats = calcLib.buildSkillInstanceStats(inst, ge)
		local lines, unmodelled = render(stats, ge.statDescriptionScope, ge.statMap)
		sets[1] = { lines = lines, unmodelled = #unmodelled > 0 and unmodelled or nil,
			hidden_unmodelled = hiddenStats(stats, ge.statDescriptionScope, ge.statMap) }
	end
	return sets
end

local function qualityEffects(ge, quality)
	local res = {}
	local q = quality > 0 and quality or 20
	local function add(list, kind)
		for _, st in ipairs(list or {}) do
			local stat, per = st[1], st[2]
			local scope = ge.statDescriptionScope
			if ge.statSets then
				local set = ge.statSets[((st[3] and st[3][1]) or 0) + 1] or ge.statSets[1]
				scope = set.statDescriptionScope
			end
			local value = math.modf(per * q)
			local lines = {}
			if value ~= 0 then
				for _, l in ipairs((describe({ [stat] = value }, scope, true))) do lines[#lines + 1] = cleanText(l) end
				for _, set in ipairs(#lines == 0 and ge.statSets or {}) do
					for _, l in ipairs((describe({ [stat] = value }, set.statDescriptionScope, true))) do lines[#lines + 1] = cleanText(l) end
					if #lines > 0 then break end
				end
			end
			res[#res + 1] = { stat = stat, per_quality = per, kind = kind, at_quality = q, lines = lines }
		end
	end
	add(ge.qualityStats, "quality")
	add(ge.altQualityStats, "gemling_quality")
	return res
end

local function effectsOf(gem)
	local list = { gem.grantedEffect }
	if gem.secondaryGrantedEffect then list[#list + 1] = gem.secondaryGrantedEffect end
	for _, e in ipairs(gem.additionalGrantedEffects or {}) do list[#list + 1] = e end
	return list
end

local function effectDetail(gem, ge, level, quality, primary)
	local inst = { level = level, quality = quality, gemData = gem, nameSpec = gem.name, enabled = true }
	local d = { name = ge.name, id = ge.id, support = ge.support and true or false,
		skill_types = skillTypeNames(ge.skillTypes and sortedKeys(ge.skillTypes)) }
	if ge.skillTypes then d.skill_types = typeSetNames(ge.skillTypes) end
	if ge.support then
		d.require_skill_types = skillTypeNames(ge.requireSkillTypes)
		d.add_skill_types = skillTypeNames(ge.addSkillTypes)
		d.exclude_skill_types = skillTypeNames(ge.excludeSkillTypes)
	end
	d.description = ge.description and cleanText(ge.description) or nil
	if levelExists(ge, level) then
		d.at_level = levelFields(ge, level)
		d.stat_sets = effectStatSets(ge, inst)
	else
		d.note = ("no level %d data for this effect (levels %s)"):format(level, levelSpan(ge))
	end
	if primary or ge.qualityStats or ge.altQualityStats then d.quality_effects = qualityEffects(ge, quality) end
	return d
end

-- PoB's own gem tooltip text, captured from GemTooltip.AddGemTooltip through a recording tooltip.
local gemTooltip
local function tooltipLines(gem, level, quality)
	if gemTooltip == nil then
		local ok, mod = pcall(function()
			if LoadModule then
				local ok2, m = pcall(LoadModule, "Classes/GemTooltip")
				if ok2 and type(m) == "table" then return m end
			end
			return require("Classes.GemTooltip")
		end)
		gemTooltip = ok and mod or false
	end
	if not gemTooltip then return nil end
	local lines = {}
	local rec = setmetatable({}, { __index = function(_, k)
		if type(k) ~= "string" or not k:match("^%u") then return nil end
		return function(_, ...)
			local a = { ... }
			if k == "AddLine" and type(a[2]) == "string" then
				for l in (cleanText(a[2]) .. "\n"):gmatch("([^\n]*)\n") do
					l = l:gsub("^%s+", ""):gsub("%s+$", "")
					if l ~= "" then lines[#lines + 1] = l end
				end
			elseif k == "AddSeparator" and lines[#lines] ~= "" then
				lines[#lines + 1] = ""
			end
		end
	end })
	local inst = { level = level, quality = quality, gemData = gem, nameSpec = gem.name, enabled = true, count = 1 }
	local ok = pcall(gemTooltip.AddGemTooltip, rec, ctx.build(), inst)
	if not ok then return nil end
	while lines[#lines] == "" do lines[#lines] = nil end
	return lines
end

local function gemVariants(gem)
	local res = {}
	local ge = gem.grantedEffect
	local family = {}
	for _, f in ipairs(ge.gemFamily or {}) do family[f] = true end
	for id, g in pairs(D().gems) do
		if g ~= gem then
			local kind
			if gem.gameId and g.gameId == gem.gameId then kind = (id == gem.gameId) and "base" or "transfigured"
			elseif g.secondaryGrantedEffectId and g.secondaryGrantedEffectId == gem.grantedEffectId then kind = "vaal"
			elseif gem.secondaryGrantedEffectId and gem.secondaryGrantedEffectId == g.grantedEffectId and gem.vaalGem then kind = "base"
			elseif g.grantedEffect and g.grantedEffect.plusVersionOf == gem.grantedEffectId then kind = "awakened"
			elseif ge.plusVersionOf and ge.plusVersionOf == g.grantedEffectId then kind = "base"
			else
				for _, f in ipairs((g.grantedEffect and g.grantedEffect.gemFamily) or {}) do
					if family[f] then kind = "family"; break end
				end
			end
			if kind then
				res[#res + 1] = { name = g.name, kind = kind, legacy = (g.grantedEffect and g.grantedEffect.legacy) or nil }
			end
		end
	end
	table.sort(res, function(a, b) return a.name < b.name end)
	return res
end

function commands.data_gem(args)
	local gem = findGem(assert(args.name, "args.name required"))
	local ge = gem.grantedEffect
	local quality = tonumber(args.quality) or 0
	local level = tonumber(args.level)
	if not level then
		level = gem.naturalMaxLevel
		if not (level and ge.levels[level]) then level = maxLevel(ge) end
	end
	if not ge.levels[level] then
		error(("%s has no level %d in PoB data (levels %s)"):format(gem.name, level, levelSpan(ge)))
	end
	local attr, colour = gemAttribute(gem)
	local res = {
		name = gem.name, id = gem.variantId or gem.grantedEffectId, game = ctx.gameName(),
		support = ge.support and true or false, gem_type = gem.gemType,
		tags = sortedKeys(gem.tags), tag_string = gem.tagString, attribute = attr, colour = colour,
		tier = gem.Tier, legacy = ge.legacy or nil, transfigured = (gem.gameId and gem.id ~= gem.gameId and D().gems[gem.gameId] ~= nil) or nil,
		natural_max_level = gem.naturalMaxLevel, max_level_in_data = maxLevel(ge),
		level = level, quality = quality, requirements = gemRequirements(gem, ge, level),
		weapon_requirements = gem.weaponRequirements,
		effects = {}, variants = gemVariants(gem),
	}
	for i, e in ipairs(effectsOf(gem)) do res.effects[i] = effectDetail(gem, e, level, quality, i == 1) end
	if not args.no_tooltip then res.tooltip = tooltipLines(gem, level, quality) end
	if args.levels then
		res.levels = {}
		for _, l in ipairs(args.levels) do
			l = tonumber(l)
			if not levelExists(ge, l) then
				res.levels[#res.levels + 1] = { level = l, missing = true,
					note = ("no level %d in PoB data (levels %s)"):format(l, levelSpan(ge)) }
			else
				local row = { level = l, requirements = gemRequirements(gem, ge, l), effects = {} }
				for i, e in ipairs(effectsOf(gem)) do
					if levelExists(e, l) then
						local inst = { level = l, quality = quality, gemData = gem, nameSpec = gem.name, enabled = true }
						local lines = {}
						for _, set in ipairs(effectStatSets(e, inst)) do
							for _, ln in ipairs(set.lines) do lines[#lines + 1] = set.label and (set.label .. ": " .. ln) or ln end
						end
						row.effects[i] = { name = e.name, at_level = levelFields(e, l), lines = lines }
					else
						row.effects[i] = { name = e.name, missing = true }
					end
				end
				res.levels[#res.levels + 1] = row
			end
		end
	end
	return res
end

---------------------------------------------------------------------------
-- Supports for a skill
---------------------------------------------------------------------------
local function staticActiveSkill(gem)
	local ge = gem.grantedEffect
	local actor = { weaponData1 = {}, weaponData2 = {}, itemList = {} }
	actor.enemy = { player = actor }
	local types = {}
	for k, v in pairs(ge.skillTypes or {}) do types[k] = v end
	return { activeEffect = { grantedEffect = ge, gemData = gem, level = 20, quality = 0 },
		skillTypes = types, minionSkillTypes = ge.minionSkillTypes, actor = actor }
end

local function supportEntry(g)
	local ge = g.grantedEffect
	return { name = g.name, tags = g.tagString, adds_types = skillTypeNames(ge.addSkillTypes),
		legacy = ge.legacy or nil, imbued_only = ge.imbuedOnly or nil, exceptional = (g.tagString and g.tagString:match("Exceptional") and true) or nil,
		tier = g.Tier }
end

local function findGroupFor(gem)
	local b = ctx.build()
	if not (b and b.calcsTab and b.calcsTab.mainOutput and b.skillsTab) then return nil end
	for gi, sg in ipairs(b.skillsTab.socketGroupList or {}) do
		for ai, as in ipairs(sg.displaySkillList or {}) do
			local age = as.activeEffect and as.activeEffect.grantedEffect
			if age and (age == gem.grantedEffect or lower(age.name) == lower(gem.grantedEffect.name)) then
				return gi, ai, sg, as
			end
		end
	end
end

local function dpsOf(out)
	if out.Minion and (out.Minion.CombinedDPS or 0) > 0 then return out.Minion.CombinedDPS, "Minion.CombinedDPS" end
	return out.CombinedDPS or out.TotalDPS or 0, "CombinedDPS"
end

function commands.data_supports_for(args)
	local gem = findGem(assert(args.skill, "args.skill required"))
	if gem.grantedEffect.support then error(gem.name .. " is a support gem; give an active skill") end
	local gi, ai, sg, liveSkill = findGroupFor(gem)
	local active = (not args.static and liveSkill) or staticActiveSkill(gem)
	local inGroup = {}
	if sg then
		for _, g in ipairs(sg.gemList or {}) do if g.gemData then inGroup[g.gemData] = true end end
	end
	local list = {}
	for _, g in pairs(D().gems) do
		local ge = g.grantedEffect
		if ge and ge.support and not ge.hideFromGemList and not inGroup[g] and (args.legacy or not ge.legacy)
			and (args.imbued or not ge.imbuedOnly)
			and calcLib.canGrantedEffectSupportActiveSkill(ge, active) then
			list[#list + 1] = g
		end
	end
	table.sort(list, function(a, b) return a.name < b.name end)
	local res = { skill = gem.name, game = ctx.gameName(), skill_types = typeSetNames(active.skillTypes),
		minion_skill_types = active.minionSkillTypes and typeSetNames(active.minionSkillTypes) or nil,
		matching = (liveSkill and not args.static) and "socket group (types include those added by its supports)" or "gem data",
		count = #list }
	if sg and not args.static then
		res.socket_group = { index = gi, label = sg.label, slot = sg.slot,
			already_supported_by = (function()
				local t = {}
				for g in pairs(inGroup) do if g.grantedEffect.support then t[#t + 1] = g.name end end
				table.sort(t); return t
			end)() }
	end
	local top = tonumber(args.top)
	if sg and not args.no_rank and not args.static then
		local b = ctx.build()
		local oldMain, oldActive = b.mainSocketGroup, sg.mainActiveSkill
		local oldDisplayGems, oldDisplaySkills = sg.displayGemList, sg.displaySkillList
		local nGems = #sg.gemList
		local quality = (b.skillsTab and b.skillsTab.defaultGemQuality) or 0
		local ranked, field, baseDps = {}, nil, nil
		local ok, err = pcall(function()
			b.mainSocketGroup = gi
			sg.mainActiveSkill = ai
			local calcFunc, base = b.calcsTab.calcs.getMiscCalculator(b)
			baseDps, field = dpsOf(base)
			for _, g in ipairs(list) do
				sg.gemList[nGems + 1] = { level = g.naturalMaxLevel or maxLevel(g.grantedEffect), quality = quality,
					count = 1, enabled = true, enableGlobal1 = true, enableGlobal2 = true, gemId = g.id,
					nameSpec = g.name, skillId = g.grantedEffectId, gemData = g }
				local out = calcFunc(nil, false)
				sg.gemList[nGems + 1] = nil
				local dps = dpsOf(out)
				local e = supportEntry(g)
				e.dps = dps
				e.gain_pct = baseDps > 0 and math.floor((dps - baseDps) / baseDps * 1000 + 0.5) / 10 or nil
				ranked[#ranked + 1] = e
			end
		end)
		for i = #sg.gemList, nGems + 1, -1 do sg.gemList[i] = nil end
		b.mainSocketGroup, sg.mainActiveSkill = oldMain, oldActive
		sg.displayGemList, sg.displaySkillList = oldDisplayGems, oldDisplaySkills
		if not ok then error("ranking failed (build restored): " .. tostring(err)) end
		table.sort(ranked, function(x, y)
			if (x.dps or 0) ~= (y.dps or 0) then return (x.dps or 0) > (y.dps or 0) end
			return x.name < y.name
		end)
		res.ranked_by = field
		res.base_dps = baseDps
		res.gem_quality_assumed = quality
		res.note = "Each support is added alone to the skill's socket group at its max natural level; the build is not changed."
		res.supports = {}
		for i, e in ipairs(ranked) do
			if top and i > top then break end
			res.supports[i] = e
		end
	else
		res.supports = {}
		for i, g in ipairs(list) do
			if top and i > top then break end
			res.supports[i] = supportEntry(g)
		end
		if not sg and not args.static then
			res.note = "Not ranked: load a build with this skill in a socket group (and omit --game) to rank by DPS."
		end
	end
	return res
end

---------------------------------------------------------------------------
-- Uniques
---------------------------------------------------------------------------
local function idList(set, names)
	if not set then return nil end
	local ids = {}
	for id, v in pairs(set) do if v then ids[#ids + 1] = id end end
	table.sort(ids)
	local res = {}
	for _, id in ipairs(ids) do res[#res + 1] = (names and names[id]) or tostring(id) end
	return res, ids
end

local function isLegacyName(n) return n and (n:match("^Pre %d") or n:match("[Ll]egacy")) and true or false end

local function uniqueDetail(item)
	local variants, versions = item.variantList, item.versionList
	local legacyVariant, legacyVersion = {}, {}
	for i, n in ipairs(variants or {}) do legacyVariant[i] = isLegacyName(n) end
	for i, n in ipairs(versions or {}) do legacyVersion[i] = isLegacyName(n) end
	local currentVersion = versions and #versions or nil
	local lines = {}
	local function addLines(list, kind)
		for _, ml in ipairs(list or {}) do
			local vnames, vids = idList(ml.variantList, variants)
			local vernames, verids = idList(ml.versionList, versions)
			local legacyOnly = false
			if vids and #vids > 0 then
				legacyOnly = true
				for _, id in ipairs(vids) do if not legacyVariant[id] then legacyOnly = false end end
			end
			if not legacyOnly and verids and #verids > 0 then
				legacyOnly = true
				for _, id in ipairs(verids) do if not legacyVersion[id] then legacyOnly = false end end
			end
			lines[#lines + 1] = { text = cleanText(ml.line), kind = kind, variants = vnames, versions = vernames,
				legacy_only = legacyOnly or nil, crafted = ml.crafted or nil, enchant = ml.enchant or nil,
				_v = ml.variantList, _ver = ml.versionList }
		end
	end
	addLines(item.enchantModLines, "enchant")
	addLines(item.implicitModLines, "implicit")
	addLines(item.explicitModLines, "explicit")
	local function linesFor(v)
		local out = {}
		for _, l in ipairs(lines) do
			if (not l._v or not v or l._v[v]) and (not l._ver or not currentVersion or l._ver[currentVersion]) then
				out[#out + 1] = (l.kind == "explicit" and "" or ("(" .. l.kind .. ") ")) .. l.text
			end
		end
		return out
	end
	local perVariant = {}
	if variants and #variants > 0 then
		for i, n in ipairs(variants) do
			perVariant[i] = { index = i, name = n, legacy = legacyVariant[i], current = (not legacyVariant[i]) or nil,
				lines = linesFor(i) }
		end
	else
		perVariant[1] = { index = 1, name = "Only variant", lines = linesFor(nil) }
	end
	for _, l in ipairs(lines) do l._v = nil; l._ver = nil end
	local source = item.source
	local noLonger = source and source:lower():find("no longer obtainable", 1, true) and true or false
	local hasLegacy = false
	for _, v in ipairs(legacyVariant) do if v then hasLegacy = true end end
	for _, v in ipairs(legacyVersion) do if v then hasLegacy = true end end
	local versionInfo
	if versions then
		versionInfo = {}
		for i, n in ipairs(versions) do versionInfo[i] = { index = i, name = n, legacy = legacyVersion[i] } end
	end
	local req = item.requirements or {}
	return {
		name = item.title or item.name, base = item.baseName, type = item.type,
		league = item.league, source = source, level_requirement = (req.level and req.level > 0) and req.level or nil,
		limit = item.limit, radius = item.jewelRadiusLabel,
		variants = perVariant, versions = versionInfo,
		version_note = versions and "Per-variant lines are for the current version (last in `versions`); every line lists its versions." or nil,
		lines = lines,
		legacy = { has_legacy_variants = hasLegacy, no_longer_obtainable = noLonger,
			note = "Variants named 'Pre x.y.z' exist only on items dropped before that patch (Standard league)." },
	}
end

function commands.data_unique(args)
	local q = lower(assert(args.name, "args.name required"))
	local exact, partial = {}, {}
	for _, item in pairs(main.uniqueDB.list) do
		local title = lower(item.title or item.name)
		if title == q or lower(item.name) == q then exact[#exact + 1] = item
		elseif title:find(q, 1, true) then partial[#partial + 1] = item end
	end
	local pick = #exact > 0 and exact or (#partial == 1 and partial or nil)
	if not pick then
		local names = {}
		for _, it in ipairs(partial) do names[#names + 1] = it.title or it.name end
		table.sort(names)
		while #names > 20 do table.remove(names) end
		error(("no unique named '%s'%s"):format(args.name, #names > 0 and ("; matches: " .. table.concat(names, " | ")) or ""))
	end
	table.sort(pick, function(a, b) return a.name < b.name end)
	local res = {}
	for i, item in ipairs(pick) do res[i] = uniqueDetail(item) end
	return { game = ctx.gameName(), matches = res }
end

---------------------------------------------------------------------------
-- Mod pool of a base
---------------------------------------------------------------------------
local function findBase(name)
	-- PoB keys bases by display name up to 0.25 and by metadata id from 0.26 (with b.name).
	local bases = D().itemBases
	if bases[name] then return bases[name].name or name, bases[name] end
	local q, cands, byName = lower(name), {}, {}
	for key, b in pairs(bases) do
		local n = b.name or key
		if lower(n) == q then return n, b end
		if lower(n):find(q, 1, true) and not byName[n] then cands[#cands + 1] = n; byName[n] = b end
	end
	table.sort(cands)
	if #cands == 1 then return cands[1], byName[cands[1]] end
	while #cands > 20 do table.remove(cands) end
	error(("no base named '%s'%s"):format(name, #cands > 0 and ("; matches: " .. table.concat(cands, " | ")) or ""))
end

local function modLines(mod)
	local t = {}
	for i = 1, #mod do t[i] = cleanText(mod[i]) end
	return t
end

function commands.data_mods(args)
	local baseName, base = findBase(assert(args.base, "args.base required"))
	local ilvl = tonumber(args.ilvl) or 100
	local raw = { "Rarity: RARE", "Probe", baseName, "Item Level: " .. ilvl }
	for _, inf in ipairs(args.influences or {}) do raw[#raw + 1] = inf .. " Item" end
	local item = ctx.newItem(table.concat(raw, "\n"))
	assert(item and item.base and item.affixes, "PoB could not build an item on base " .. baseName)
	local influenceTags, applied = {}, {}
	for _, info in ipairs((itemLib and itemLib.influenceInfo and itemLib.influenceInfo.all) or {}) do
		if item[info.key] then
			applied[#applied + 1] = info.display
			if base.influenceTags and base.influenceTags[info.key] then influenceTags[base.influenceTags[info.key]] = true end
		end
	end
	if #(args.influences or {}) > 0 and #applied < #args.influences then
		error("influence not applied on this base (PoB supports influence for " .. ctx.gameName() .. ": "
			.. ((itemLib and itemLib.influenceInfo) and "Shaper, Elder, Warlord, Hunter, Crusader, Redeemer, Searing Exarch, Eater of Worlds" or "none") .. ")")
	end
	-- Which mod file a mod comes from (PoE1 merges several into itemMods.Item; the craftable pool is Explicit).
	local sourceOf = {}
	local im = D().itemMods or {}
	for _, key in ipairs({ "Explicit", "Delve", "Synthesis", "Scourge", "Eldritch", "Mercenary", "Corrupted", "ItemExclusive" }) do
		for id in pairs(im[key] or {}) do sourceOf[id] = sourceOf[id] or key end
	end
	-- Only the merged `Item` table mixes sources; jewels, flasks etc. have their own tables.
	local filterSource = im.Explicit ~= nil and item.affixes == im.Item and not args.all_sources
	local want = lower(args.type or "all")
	local search = args.search and lower(args.search)
	local eligible = {}
	local maxWeight = 0
	for modId, mod in pairs(item.affixes) do
		if (mod.type == "Prefix" or mod.type == "Suffix") and mod.weightKey
			and not (item.CheckIfModIsDelve and item:CheckIfModIsDelve(mod))
			and not (filterSource and sourceOf[modId] ~= "Explicit") then
			local w = item:GetModSpawnWeight(mod) or 0
			if w > 0 then
				eligible[#eligible + 1] = { id = modId, mod = mod, weight = w }
				if w > maxWeight then maxWeight = w end
			end
		end
	end
	-- Tiers are not in PoB data: derive them per (affix type, stat set) by level, highest level = T1.
	local series = {}
	for _, e in ipairs(eligible) do
		local key = e.mod.type .. "|" .. table.concat(e.mod.statOrder or {}, ",") .. "|" .. tostring(e.mod.group)
		e.key = key
		series[key] = series[key] or {}
		table.insert(series[key], e)
	end
	for _, list in pairs(series) do
		table.sort(list, function(a, b) return (a.mod.level or 0) > (b.mod.level or 0) end)
		for i, e in ipairs(list) do e.tier = i; e.tiers = #list end
	end
	local families, famIndex = {}, {}
	for _, e in ipairs(eligible) do
		local m = e.mod
		local text = table.concat(modLines(m), " / ")
		local okType = want == "all" or lower(m.type) == want
		local okLevel = (m.level or 0) <= ilvl
		local okSearch = not search or lower(text):find(search, 1, true) or lower(m.group):find(search, 1, true)
			or lower(table.concat(m.modTags or {}, " ")):find(search, 1, true)
		if okType and okLevel and okSearch then
			local fam = famIndex[e.key]
			if not fam then
				local influenced = false
				for _, k in ipairs(m.weightKey) do if influenceTags[k] then influenced = true end end
				fam = { type = m.type, group = m.group, tags = m.modTags, influence = influenced or nil,
					elevated = (m.affix and m.affix:match("^Elevated") and true) or nil,
					source = (sourceOf[e.id] and sourceOf[e.id] ~= "Explicit") and sourceOf[e.id] or nil, tiers = {} }
				famIndex[e.key] = fam
				families[#families + 1] = fam
				fam._order = (m.statOrder and m.statOrder[1]) or 0
			end
			table.insert(fam.tiers, { tier = e.tier, of = e.tiers, affix = m.affix, text = text,
				level = m.level, weight = e.weight, id = e.id })
		end
	end
	for _, fam in ipairs(families) do
		table.sort(fam.tiers, function(a, b) return a.tier < b.tier end)
		fam.best_available = fam.tiers[1] and fam.tiers[1].text
	end
	table.sort(families, function(a, b)
		if a.type ~= b.type then return a.type == "Prefix" end
		if a._order ~= b._order then return a._order < b._order end
		return tostring(a.group) < tostring(b.group)
	end)
	for _, fam in ipairs(families) do fam._order = nil end
	local res = { game = ctx.gameName(), base = baseName, item_type = item.type, sub_type = base.subType,
		item_level = ilvl, influences = applied, type = want, families = families, family_count = #families,
		notes = { "Tier is derived (not in PoB data): per affix type and stat, ordered by required level, T1 = highest, counted over every tier this base can roll." } }
	if filterSource then
		res.notes[#res.notes + 1] = "Only the normal crafting pool (ModExplicit); --all-sources adds delve, synthesis, eldritch, mercenary and other mod files."
	end
	if maxWeight <= 1 then
		res.notes[#res.notes + 1] = "PoB's mod data for this game has no real spawn weights (only 1 = can roll, 0 = cannot); weights here only show eligibility."
	end
	if args.craft then
		if D().masterMods then
			local exclude = {}
			local crafts = {}
			for _, craft in ipairs(D().masterMods) do
				if craft.types and craft.types[item.type] and not exclude[craft.group]
					and (want == "all" or lower(craft.type) == want) then
					local text = table.concat(modLines(craft), " / ")
					if not search or lower(text):find(search, 1, true) then
						crafts[#crafts + 1] = { type = craft.type, text = text, level = craft.level, group = craft.group,
							tags = craft.modTags }
					end
				end
			end
			res.crafts = crafts
		else
			res.crafts = {}
			res.notes[#res.notes + 1] = "PoB has no bench craft data for this game."
		end
		local essences = {}
		for _, ess in pairs(D().essences or {}) do
			local modId = ess.mods and ess.mods[item.type]
			local mod = modId and item.affixes[modId]
			if mod then
				local text = table.concat(modLines(mod), " / ")
				if (want == "all" or lower(mod.type) == want)
					and (not search or lower(text):find(search, 1, true) or lower(ess.name):find(search, 1, true)) then
					essences[#essences + 1] = { essence = ess.name, tier = ess.tier, tier_level = ess.tierLevel,
						type = mod.type, text = text, level = mod.level }
				end
			end
		end
		table.sort(essences, function(a, b) return a.essence < b.essence end)
		res.essences = essences
	end
	return res
end

---------------------------------------------------------------------------
-- Ascendancy
---------------------------------------------------------------------------
function commands.data_ascendancy(args)
	local b = ctx.build()
	local spec = assert(b and b.spec, "no passive tree available")
	local tree = spec.tree
	local q = lower(assert(args.name, "args.name required"))
	local names, match = {}, nil
	for _, node in pairs(tree.nodes) do
		local a = node.ascendancyName
		if a and not names[a] then
			names[a] = true
			if lower(a) == q then match = a end
		end
	end
	if not match then
		for a in pairs(names) do if lower(a):find(q, 1, true) then match = match and false or a end end
	end
	if not match then
		error(("no ascendancy named '%s'; known: %s"):format(args.name, table.concat(sortedKeys(names), ", ")))
	end
	local className
	for _, cls in pairs(tree.classes or {}) do
		for _, asc in pairs(cls.classes or {}) do
			if asc.name == match or asc.id == match then className = cls.name end
		end
	end
	local notables, small, smallLines, start = {}, 0, {}, nil
	local bloodline = false
	for id, node in pairs(tree.nodes) do
		if node.ascendancyName == match and not node.isProxy then
			if node.isBloodline then bloodline = true end
			-- Tree data wraps long lines over several `sd` entries; PoB's parser marks the continuations
			-- as `combined`, so join them back.
			local stats, bad = {}, {}
			for i, l in ipairs(node.sd or {}) do
				local m = node.mods and node.mods[i]
				if m and m.combined and #stats > 0 then
					stats[#stats] = stats[#stats] .. " " .. cleanText(l)
				else
					stats[#stats + 1] = cleanText(l)
					bad[#stats] = m and (not m.list or m.extra) or nil
				end
			end
			local unmodelled = {}
			for i, line in ipairs(stats) do if bad[i] then unmodelled[#unmodelled + 1] = line end end
			if node.isAscendancyStart or node.type == "AscendClassStart" then
				start = { id = id, name = node.dn }
			elseif node.isNotable or node.type == "Notable" or node.type == "Keystone" then
				notables[#notables + 1] = { id = id, name = node.dn or node.name, stats = stats,
					unmodelled = #unmodelled > 0 and unmodelled or nil,
					multiple_choice = node.isMultipleChoice or node.isMultipleChoiceOption or nil }
			else
				small = small + 1
				local key = table.concat(stats, " / ")
				if key ~= "" then smallLines[key] = (smallLines[key] or 0) + 1 end
			end
		end
	end
	table.sort(notables, function(a, b) return a.name < b.name end)
	local smallSummary = {}
	for text, n in pairs(smallLines) do smallSummary[#smallSummary + 1] = { stats = text, count = n } end
	table.sort(smallSummary, function(a, b) if a.count ~= b.count then return a.count > b.count end return a.stats < b.stats end)
	return { game = ctx.gameName(), ascendancy = match, class = className, bloodline = bloodline or nil,
		tree_version = spec.treeVersion, notables = notables,
		note = "`unmodelled` lists lines PoB's mod parser does not recognise; PoB may still special-case some of them.", notable_count = #notables,
		small_nodes = { count = small, stats = smallSummary } }
end
