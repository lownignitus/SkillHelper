-- Title: Skill Helper
-- Author: JerichoHM, LownIgnitus
-- Desc: Reads each profession's expansion tiers from the game

local addonName, ns = ...

-- Returns the skill line IDs of a profession's expansion tiers, newest
-- first. Cooking and Fishing come from ns.tierIDs (Data.lua), because
-- the game's tier list leaves them out; every other profession comes
-- from that list, in its own order, which is newest first as seen in
-- game. A profession without tiers, such as Archaeology, gets none.
local function getTierIDs(professionID)
	if ns.tierIDs[professionID] then
		return ns.tierIDs[professionID]
	end
	local ids = {}
	for _, id in ipairs(C_TradeSkillUI.GetAllProfessionTradeSkillLines()) do
		local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(id)
		if info and info.parentProfessionID == professionID then
			tinsert(ids, id)
		end
	end
	return ids
end

-- Returns a profession's expansion tiers, newest first. professionID is
-- the skillLine GetProfessionInfo returns, such as 171 for Alchemy. Each
-- tier is { id, name, rank, modifier, max, trained }. Levels come from
-- C_SkillInfo, the character's skill list, which is ready at login and
-- has no entry for an untrained tier; an untrained tier reads 0/0. The
-- levels C_TradeSkillUI gives read 0/0 for every tier until a
-- profession window has opened in the session, so only its names are
-- used here.
function ns.getTiers(professionID)
	local tiers = {}
	for _, id in ipairs(getTierIDs(professionID)) do
		local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(id)
		local skill = C_SkillInfo.GetSkillLineInfoByID(id)
		local trained = skill ~= nil and skill.maxRank > 0
		tinsert(tiers, {
			id = id,
			name = info and info.expansionName or "",
			rank = trained and skill.rank or 0,
			modifier = trained and skill.modifier or 0,
			max = trained and skill.maxRank or 0,
			trained = trained,
		})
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

-- Returns the tier a bar shows, and true when it is pinned: the tier
-- pinned in shSettings.tiers, which may be untrained, or Auto's tier.
-- A pinned ID missing from the profession's tiers, such as one faction's
-- BfA tier after a faction change, falls back to Auto. The pin stays
-- saved, so it applies again if the tier comes back.
function ns.getShownTier(professionID, tiers)
	local pinned = shSettings.tiers[professionID]
	if pinned then
		for _, tier in ipairs(tiers) do
			if tier.id == pinned then
				return tier, true
			end
		end
	end
	return ns.getAutoTier(tiers), false
end

-- /shelper tiers: prints each profession's tiers, to check ns.getTiers
-- against the game. The first line of each profession is what
-- GetProfessionInfo reports; "Auto" marks the tier ns.getAutoTier picks,
-- which should be the same one, and "Pinned" the tier pinned.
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
			local shown, pinned = ns.getShownTier(skillLine, tiers)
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
				if pinned and tier == shown then
					note = note .. " |cff00ccffPinned|r"
				end
				print(format("  %d %s: %d+%d/%d%s", tier.id, tier.name, tier.rank, tier.modifier, tier.max, note))
			end
		end
	end
end
