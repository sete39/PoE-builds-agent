-- Build-quality checks that PoB itself doesn't make. Wraps `validate` (adds issues) and
-- `audit` (adds `underbuilt`). Everything here reads PoB's own data and outputs; thresholds
-- that need judgement are left to the skill (knowledge/<game>/gear.md), not hard-coded.
local ctx = ...
local commands = ctx.commands
local function B() return ctx.build() end

local function gemName(g)
	return (g.gemData and g.gemData.name) or (g.grantedEffect and g.grantedEffect.name) or g.nameSpec or "?"
end

-- Value of a named stat for a granted effect at a level (PoB stores stats positionally).
local function statAt(grantedEffect, statName, level)
	if not (grantedEffect and grantedEffect.stats and grantedEffect.levels) then return nil end
	local row = grantedEffect.levels[level]
	if not row then return nil end
	for i, s in ipairs(grantedEffect.stats) do
		if s == statName then return row[i] end
	end
	return nil
end

local function levelReq(g)
	local ge = g.gemData and g.gemData.grantedEffect
	local row = ge and ge.levels and ge.levels[g.level]
	return row and row.levelRequirement
end

local function isActive(g)
	local ge = g.gemData and g.gemData.grantedEffect
	return ge and not ge.support
end

-- Trigger supports (Cast when Damage Taken, Cast on Crit, ...): PoB applies the linked skills'
-- buffs/curses even when the trigger can't fire them in game.
local function triggerIssues(add)
	for gi, sg in ipairs(B().skillsTab.socketGroupList or {}) do
		if sg.enabled ~= false then
			for _, sup in ipairs(sg.gemList or {}) do
				local ge = sup.gemData and sup.gemData.grantedEffect
				if sup.enabled ~= false and ge and ge.support and ge.isTrigger then
					local maxReq = statAt(ge, "local_support_gem_max_skill_level_requirement_to_support", sup.level)
					local supporting = sup.supportEffect and sup.supportEffect.isSupporting
					for _, a in ipairs(sg.gemList) do
						if a ~= sup and a.enabled ~= false and isActive(a) then
							local where = string.format("group %d (%s)", gi, (sg.label and sg.label ~= "") and sg.label or (sg.slot or "no slot"))
							-- Curses, buffs, warcries: people link these expecting them to be up automatically,
							-- and PoB counts them as up either way (measured: Elemental Weakness 20 under CwDT 1
							-- gives the same DPS as self-cast). Damage spells are often deliberately self-cast.
							local types = a.gemData.grantedEffect.skillTypes or {}
							local reliedOn = SkillType and (types[SkillType.Hex] or types[SkillType.Mark] or types[SkillType.Buff] or types[SkillType.Warcry] or types[SkillType.Aura])
							local sev = reliedOn and "high" or "medium"
							local tail = reliedOn and " PoB still counts its effect as if it were always up; either self-cast it and say so, or fix the link."
								or " In game it must be self-cast; if the link is meant to auto-cast it, it doesn't."
							if supporting and not supporting[a] then
								add(sev, string.format("%s: %s can't be triggered by %s (not a skill type it supports).%s", where, gemName(a), gemName(sup), tail))
							elseif maxReq then
								local req = levelReq(a)
								if req and req > maxReq then
									add(sev, string.format("%s: %s level %d needs character level %d; %s level %d only triggers gems requiring level %d or lower, so it won't trigger.%s", where, gemName(a), a.level, req, gemName(sup), sup.level, maxReq, tail))
								end
							end
						end
					end
				end
			end
		end
	end
end

local validate = commands.validate
function commands.validate(args)
	local res = validate(args)
	local o = B().calcsTab.mainOutput
	local function add(sev, msg) res.issues[#res.issues + 1] = { severity = sev, message = msg } end
	-- Replace the bridge's net-regen check with cost vs recovery (NetManaRegen excludes skill costs).
	local kept = {}
	for _, i in ipairs(res.issues) do
		if not i.message:match("^Mana not sustained") then kept[#kept + 1] = i end
	end
	res.issues = kept
	local cost = o.ManaPerSecondCost or 0
	if cost > 0 then
		local regen = o.ManaRegenRecovery or o.ManaRegen or 0
		local leech = o.ManaLeechGainRate or 0
		if cost > regen + leech then
			add("medium", string.format("Main skill costs %.0f mana/s; regen %.0f/s + leech/on-hit %.0f/s don't sustain it (mana cost %s per use). Fix it, or say how it's covered (mana flask, pauses between casts)",
				cost, regen, leech, tostring(o.ManaCost or "?")))
		end
	end
	local lifeCost = o.LifePerSecondCost or 0
	if lifeCost > 0 and lifeCost > (o.LifeRegenRecovery or 0) + (o.LifeLeechGainRate or 0) then
		add("medium", string.format("Main skill costs %.0f life/s, more than life regen + leech", lifeCost))
	end
	-- Stage checks: passive points over the level's budget, gems above the character level.
	local okP, errP = pcall(function()
		local b = B()
		local level = b.characterLevel or 100
		if ctx.pointsBudget then
			local budget = ctx.pointsBudget(b)
			local used = (b.spec.allocMode ~= nil and ctx.normalPoints) and ctx.normalPoints(b.spec) or res.points_used
			if used and budget and used > budget then
				add("high", string.format("%d passive points allocated; a level %d character has %d (PoB's quest + level budget)", used, level, budget))
			end
		end
		if ctx.gameName() ~= "poe2" then
			local expected = level >= 75 and 8 or level >= 68 and 6 or level >= 55 and 4 or level >= 33 and 2 or 0
			if (res.ascendancy_points_used or 0) > expected then
				add("medium", string.format("%d ascendancy points at level %d; labs usually give %d by then", res.ascendancy_points_used, level, expected))
			end
		end
		local high, seen = {}, {}
		for gi, sg in ipairs(b.skillsTab.socketGroupList or {}) do
			if sg.enabled ~= false and not sg.source then
				for _, g in ipairs(sg.gemList or {}) do
					local req = g.enabled ~= false and levelReq(g)
					local key = gemName(g) .. g.level
					if req and req > level and not seen[key] then
						seen[key] = true
						high[#high + 1] = string.format("%s %d (needs %d, group %d)", gemName(g), g.level, req, gi)
					end
				end
			end
		end
		if #high > 0 then
			add("medium", string.format("%d gem(s) above what a level %d character can use: %s", #high, level, table.concat(high, "; ")))
		end
	end)
	if not okP then add("pob", "stage check failed: " .. tostring(errP)) end
	local ok, err = pcall(triggerIssues, add)
	if not ok then add("pob", "trigger check failed: " .. tostring(err)) end
	return res
end

-- Gear completeness: empty slots, jewel sockets, flasks, anoint, weapon numbers.
local function underbuilt()
	local build = B()
	local items = build.itemsTab
	local res = { empty_slots = {}, empty_jewel_sockets = 0, jewel_sockets_allocated = 0, flasks = 0, flask_slots = 0 }
	local gear = { "Weapon 1", "Weapon 2", "Helmet", "Body Armour", "Gloves", "Boots", "Amulet", "Ring 1", "Ring 2", "Belt" }
	if ctx.gameName and ctx.gameName() == "poe2" then gear[#gear + 1] = "Ring 3" end
	for _, name in ipairs(gear) do
		local slot = items.slots[name]
		if slot and slot.selItemId == 0 and not (name == "Ring 3") then
			local skip = false
			if name == "Weapon 2" then
				local w1 = items.items[items.slots["Weapon 1"] and items.slots["Weapon 1"].selItemId or 0]
				local two = w1 and w1.base and w1.base.type and (w1.base.type:match("Two Hand") or w1.base.type:match("Bow")
					or w1.base.type:match("Staff") or w1.base.type:match("Crossbow") or w1.base.type:match("Quarterstaff"))
				skip = two and true or false
			end
			if not skip then res.empty_slots[#res.empty_slots + 1] = name end
		end
	end
	for name, slot in pairs(items.slots) do
		if name:match("^Flask %d") then
			res.flask_slots = res.flask_slots + 1
			if slot.selItemId ~= 0 then
				res.flasks = res.flasks + 1
				if slot.active then res.flasks_active = (res.flasks_active or 0) + 1 end
			end
		end
	end
	for nodeId, node in pairs(build.spec.allocNodes or {}) do
		if node.isJewelSocket and not node.ascendancyName then
			res.jewel_sockets_allocated = res.jewel_sockets_allocated + 1
			local itemId = build.spec.jewels and build.spec.jewels[nodeId]
			if not itemId or itemId == 0 then res.empty_jewel_sockets = res.empty_jewel_sockets + 1 end
		end
	end
	-- Anoint (PoE1 amulet "Allocates X").
	local amu = items.items[items.slots["Amulet"] and items.slots["Amulet"].selItemId or 0]
	if amu then
		local anoint
		for _, list in ipairs({ amu.enchantModLines or {}, amu.explicitModLines or {}, amu.implicitModLines or {} }) do
			for _, l in ipairs(list) do
				if l.line and l.line:match("^Allocates ") then anoint = l.line end
			end
		end
		res.anoint = anoint or false
	end
	-- Weapon numbers (attack builds judge these against knowledge/<game>/gear.md).
	local w1 = items.items[items.slots["Weapon 1"] and items.slots["Weapon 1"].selItemId or 0]
	if w1 and w1.weaponData and w1.weaponData[1] then
		local wd = w1.weaponData[1]
		res.weapon = { name = ctx.cleanText(w1.name or ""), base = w1.baseName, item_level = w1.itemLevel,
			physical_dps = wd.PhysicalDPS, elemental_dps = wd.ElementalDPS, chaos_dps = wd.ChaosDPS,
			total_dps = wd.TotalDPS, aps = wd.AttackRate, crit = wd.CritChance }
	end
	local info = ctx.mainSkillInfo and ctx.mainSkillInfo() or {}
	local ms = build.calcsTab.mainEnv and build.calcsTab.mainEnv.player and build.calcsTab.mainEnv.player.mainSkill
	res.main_skill_is_attack = (ms and ms.skillFlags and ms.skillFlags.attack) and true or false
	res.main_skill = info.name or info.skill
	local flags = {}
	if #res.empty_slots > 0 then flags[#flags + 1] = "empty gear slots: " .. table.concat(res.empty_slots, ", ") end
	if res.empty_jewel_sockets > 0 then flags[#flags + 1] = string.format("%d allocated jewel socket(s) empty", res.empty_jewel_sockets) end
	if res.flask_slots > 0 and res.flasks == 0 then flags[#flags + 1] = "no flasks equipped" end
	res.flasks_active = res.flasks_active or 0
	if res.anoint == false then flags[#flags + 1] = "amulet has no anoint" end
	if res.main_skill_is_attack and not res.weapon then flags[#flags + 1] = "attack main skill without a weapon in Weapon 1" end
	res.flags = flags
	return res
end

-- Gem lines and hidden stats in the main socket group that PoB does not calculate (same test as
-- PoB's red "unsupported" tooltip lines). Multi-hit, overlap and hit-limit mechanics often show up
-- here: PoB's DPS is then one hit per use, and the real number needs a sourced adjustment.
local function mainSkillUnmodelled()
	local b = B()
	local group = b.skillsTab.socketGroupList[b.mainSocketGroup]
	if not group then return nil end
	local out = { group = b.mainSocketGroup, gems = {} }
	for _, g in ipairs(group.gemList or {}) do
		if g.enabled ~= false and g.gemData then
			local ok, d = pcall(commands.data_gem, { name = g.gemData.name, level = g.level, quality = g.quality, no_tooltip = true })
			if ok and d then
				local lines, hidden = {}, {}
				for _, e in ipairs(d.effects or {}) do
					for _, set in ipairs(e.stat_sets or {}) do
						for _, l in ipairs(set.unmodelled or {}) do lines[#lines + 1] = (set.label and (set.label .. ": ") or "") .. l end
						for _, h in ipairs(set.hidden_unmodelled or {}) do hidden[#hidden + 1] = (set.label and (set.label .. ": ") or "") .. h end
					end
				end
				if #lines > 0 or #hidden > 0 then
					out.gems[#out.gems + 1] = { name = d.name, unmodelled_lines = #lines > 0 and lines or nil,
						hidden_unmodelled_stats = #hidden > 0 and hidden or nil }
				end
			end
		end
	end
	if #out.gems == 0 then return nil end
	out.note = "No PoB stat handler for these lines/stats, so PoB probably does not calculate them (it can special-case a skill elsewhere). Multi-hit, overlap or hit-limit mechanics here mean PoB's DPS counts one hit per use: find what the mechanic does (gem text, poe2db/poedb, official notes) and state any adjusted number as an estimate with its source."
	return out
end

-- Skill-specific config options (PoB's "Skill Options" shown only for skills in the build) that
-- belong to the main socket group's skills and are still at their default. Some skills only reach
-- their real damage with these set (PoE2 Twister: Whirlwind stages and elements picked up), so a
-- default-config number can be far under what the skill does. Yes/no options are measured: the
-- DPS change from turning each one on alone. Count options are listed for the agent to set.
local function mainSkillOptionsAtDefault()
	local b = B()
	local group = b.skillsTab.socketGroupList[b.mainSocketGroup]
	if not group then return nil end
	local names = {}
	for _, sk in ipairs(group.displaySkillList or {}) do
		local ge = sk.activeEffect and sk.activeEffect.grantedEffect
		if ge and ge.name then names[ge.name] = true end
	end
	for _, g in ipairs(group.gemList or {}) do
		if g.enabled ~= false and g.gemData and g.gemData.name then names[g.gemData.name] = true end
	end
	-- Skills elsewhere in the build can feed the main skill (Whirling Slash's Whirlwinds feed
	-- Twister); their options are listed only when they change the main skill's DPS.
	local others = {}
	for _, grp in ipairs(b.skillsTab.socketGroupList) do
		if grp ~= group and grp.enabled ~= false then
			for _, sk in ipairs(grp.displaySkillList or {}) do
				local ge = sk.activeEffect and sk.activeEffect.grantedEffect
				if ge and ge.name and not names[ge.name] then others[ge.name] = true end
			end
		end
	end
	local function matchIn(set, cond)
		if type(cond) == "string" then return set[cond] end
		if type(cond) == "table" then for _, c in ipairs(cond) do if set[c] then return true end end end
		return false
	end
	local list = package.loaded["Modules.ConfigOptions"] or require("Modules.ConfigOptions")
	local input = b.configTab.input
	local function dps()
		local out = b.calcsTab.mainOutput or {}
		local m = out.Minion and (out.Minion.CombinedDPS or 0) or 0
		return math.max(out.CombinedDPS or 0, m)
	end
	local base = dps()
	local res = {}
	for _, opt in ipairs(list) do
		local own = opt.var and opt.type and opt.ifSkill and matchIn(names, opt.ifSkill)
		local other = not own and opt.var and opt.type and opt.ifSkill and matchIn(others, opt.ifSkill)
		if (own or other) and (input[opt.var] == nil or input[opt.var] == false or input[opt.var] == 0) then
			local e = { var = opt.var, label = (tostring(opt.label or ""):gsub("%^x%x%x%x%x%x%x", ""):gsub("%^%d", "")), type = opt.type,
				tooltip = type(opt.tooltip) == "string" and (opt.tooltip:gsub("%^x%x%x%x%x%x%x", ""):gsub("%^%d", "")) or nil,
				from_other_group = other or nil }
			local test = opt.type == "check" and true or (opt.type == "count" and 1) or nil
			if test ~= nil then
				local prev = input[opt.var]
				local ok = pcall(commands.set_config, { values = { [opt.var] = test } })
				local after = ok and dps() or nil
				input[opt.var] = prev
				pcall(commands.set_config, { values = {} })
				if opt.type == "check" then e.dps_if_on = after else e.dps_if_1 = after end
			end
			local changed = (e.dps_if_on or e.dps_if_1) and math.abs((e.dps_if_on or e.dps_if_1) - base) > 1e-6 * math.max(1, base)
			if own or changed then res[#res + 1] = e end
		end
	end
	if #res == 0 then return nil end
	return { dps_now = base, options = res,
		note = "Skill options for the main skill still at PoB's default. Some skills need them to show their real damage; set the ones the build really achieves (say why), or report the number as a floor. dps_if_on is each yes/no option turned on alone, dps_if_1 a count option set to 1 alone (counts can go higher). from_other_group: the option belongs to another skill in the build that feeds the main skill." }
end

local audit = commands.audit
function commands.audit(args)
	local res = audit(args)
	local ok, ub = pcall(underbuilt)
	res.underbuilt = ok and ub or { error = tostring(ub) }
	local ok2, um = pcall(mainSkillUnmodelled)
	res.main_skill_unmodelled = ok2 and um or { error = tostring(um) }
	local ok3, so = pcall(mainSkillOptionsAtDefault)
	res.main_skill_options_at_default = ok3 and so or { error = tostring(so) }
	return res
end

-- Switch a flask/charm/tincture slot on or off (PoB's checkbox). Engine-added flasks start off.
function commands.set_flask(args)
	ctx.requireBuild()
	local b = B()
	local name = assert(args.slot, "slot required (e.g. \"Flask 1\")")
	local slot = assert(b.itemsTab.slots[name], "no such slot: " .. tostring(name))
	assert(name:match("^Flask") or name:match("^Charm") or name:match("^Tincture"), "not a flask, charm or tincture slot: " .. name)
	assert(slot.selItemId ~= 0, "nothing equipped in " .. name)
	local on = args.active ~= false
	slot.active = on
	if b.itemsTab.activeItemSet[name] then b.itemsTab.activeItemSet[name].active = on end
	b.itemsTab:AddUndoState()
	b.buildFlag = true
	ctx.recalc()
	local item = b.itemsTab.items[slot.selItemId]
	return { slot = name, active = on, item = item and ctx.cleanText(item.name or "") or nil,
		_summary = string.format("%s %s: %s", on and "Activated" or "Deactivated", name, item and ctx.cleanText(item.name or "") or "?") }
end

function commands.underbuilt()
	ctx.requireBuild()
	return underbuilt()
end
