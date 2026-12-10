-- Title: Skill Helper
-- Author: JerichoHM, LownIgnitus
-- Desc: Reads each profession's expansion tiers from the game

local addonName, ns = ...

-- Returns a profession's expansion tiers in the order the game lists
-- them, newest first as far as seen in game. professionID is the
-- skillLine GetProfessionInfo returns, such as 171 for Alchemy. Each
-- tier is { id, name, rank, modifier, max, trained }. An untrained tier
-- reads 0/0, so trained means max is above 0. A profession without
-- tiers, such as Archaeology, returns an empty list. Works with the
-- profession window closed.
function ns.getTiers(professionID)
	local tiers = {}
	for _, id in ipairs(C_TradeSkillUI.GetAllProfessionTradeSkillLines()) do
		local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(id)
		if info and info.parentProfessionID == professionID then
			tinsert(tiers, {
				id = id,
				name = info.expansionName,
				rank = info.skillLevel,
				modifier = info.skillModifier,
				max = info.maxSkillLevel,
				trained = info.maxSkillLevel > 0,
			})
		end
	end
	return tiers
end

-- Returns the tier Auto shows, the highest tier learned: the first
-- trained tier in the list, or nil when none is trained.
function ns.getAutoTier(tiers)
	for _, tier in ipairs(tiers) do
		if tier.trained then return tier end
	end
end

-- /shelper tiers: prints each profession's tiers, to check ns.getTiers
-- against the game. The first line of each profession is what
-- GetProfessionInfo reports; "Auto" marks the tier ns.getAutoTier picks,
-- which should be the same one.
function ns.printTiers()
	local profs = { GetProfessions() }
	-- GetProfessions returns nil for an empty slot, so walk all five.
	for i = 1, 5 do
		local index = profs[i]
		if index then
			local name, _, rank, max, _, _, skillLine, modifier, _, _, tierName = GetProfessionInfo(index)
			ns.print(format("%s (%d): %s %d+%d/%d", name, skillLine, tostring(tierName), rank, modifier, max))
			local tiers = ns.getTiers(skillLine)
			local auto = ns.getAutoTier(tiers)
			if #tiers == 0 then
				print("  no tiers")
			end
			for _, tier in ipairs(tiers) do
				local note = ""
				if tier == auto then
					note = " |cff00ff00Auto|r"
				elseif not tier.trained then
					note = " |cffff0000not trained|r"
				end
				print(format("  %d %s: %d+%d/%d%s", tier.id, tier.name, tier.rank, tier.modifier, tier.max, note))
			end
		end
	end
end
