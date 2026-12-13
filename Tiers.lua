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

-- The words that mark a trainer recipe in its source text, as
-- "Profession Trainer: Dragon Isles Alchemy (80)". English only: the game
-- has no global string for this label, so on another language's client
-- no recipe matches and the yellow badge stays off.
local TRAINER_TEXT = "Profession Trainer"

-- Saves the trainer recipes not yet learned in the open profession
-- window, for each of the profession's tiers, with the skill each needs:
-- the number in parentheses after the trainer's name. Only for the
-- player's own professions, not a linked, guild or NPC crafting list.
-- Each tier's list is replaced whole, so recipes learned elsewhere drop
-- off. The window lists every recipe whatever its filters
-- (GetAllRecipeIDs).
local function saveTrainable()
	local ui = C_TradeSkillUI
	if not ui.IsTradeSkillReady() or ui.IsTradeSkillLinked() or ui.IsTradeSkillGuild() or ui.IsNPCCrafting() then
		return
	end
	local base = ui.GetBaseProfessionInfo()
	if not base or not base.professionID then
		return
	end
	local tierIDs = getTierIDs(base.professionID)
	if #tierIDs == 0 then
		return
	end
	local found = {}
	for _, id in ipairs(tierIDs) do
		found[id] = {}
	end
	for _, recipeID in ipairs(ui.GetAllRecipeIDs()) do
		local recipe = ui.GetRecipeInfo(recipeID)
		if recipe and not recipe.learned then
			local source = ui.GetRecipeSourceText(recipeID)
			local at = source and source:find(TRAINER_TEXT, 1, true)
			if at then
				local level = tonumber(source:match("%((%d+)%)", at)) or 1
				for _, id in ipairs(tierIDs) do
					if ui.IsRecipeInSkillLine(recipeID, id) then
						found[id][recipeID] = level
						break
					end
				end
			end
		end
	end
	for id, recipes in pairs(found) do
		shSettings.trainable[id] = next(recipes) and recipes or nil
	end
	ns.updateData()
end

-- The window's recipe list updates many times as it opens and while it
-- is used, so the save waits for a quiet half second.
local savePending = false
function ns.queueTrainable()
	if savePending or not shSettings then
		return
	end
	savePending = true
	C_Timer.After(0.5, function()
		savePending = false
		saveTrainable()
	end)
end

-- A learned recipe leaves its tier's list at once.
function ns.recipeLearned(recipeID)
	if not shSettings then
		return
	end
	for id, recipes in pairs(shSettings.trainable) do
		if recipes[recipeID] then
			recipes[recipeID] = nil
			if next(recipes) == nil then
				shSettings.trainable[id] = nil
			end
			ns.updateData()
			return
		end
	end
end

-- Whether a trained tier has a saved trainer recipe at or below its
-- skill, so there is something to train now.
function ns.canTrain(tier)
	local recipes = tier and tier.trained and shSettings.trainable[tier.id]
	if not recipes then
		return false
	end
	for _, level in pairs(recipes) do
		if level <= tier.rank then
			return true
		end
	end
	return false
end

-- The Shattrath side whose trainers the player can use, and whether it
-- is known: the Aldor or the Scryers, whichever the player stands higher
-- with. With neither faction met, the Aldor, unknown. Faction IDs 932
-- The Aldor and 934 The Scryers.
local ALDOR, SCRYERS = 932, 934
local function shattrathSide()
	local aldor = C_Reputation.GetFactionDataByID(ALDOR)
	local scryers = C_Reputation.GetFactionDataByID(SCRYERS)
	if scryers and (not aldor or scryers.currentStanding > aldor.currentStanding) then
		return "scryer", true
	end
	return "aldor", aldor ~= nil
end

-- Returns the continent and world position of a point on a map, x and y
-- from 0 to 1, or nil where the map has no place in the world. Read as
-- .x and .y, which a plain table and a Vector2D both have.
local function worldPos(map, x, y)
	local continent, pos = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(x, y))
	if continent and pos then
		return continent, pos.x, pos.y
	end
end

-- Returns the player's continent and world position, or nil, as inside
-- an instance, where the map has no position.
local function playerWorldPos()
	local map = C_Map.GetBestMapForUnit("player")
	local position = map and C_Map.GetPlayerMapPosition(map, "player")
	if position then
		return worldPos(map, position.x, position.y)
	end
end

-- Returns the trainer for one of a profession's tiers, and true when it
-- is a Shattrath side's trainer and the player's side isn't known. tiers
-- is the profession's tiers, newest first, so a tier's slot, counted
-- from the oldest, is its place from the end. The trainers are those
-- ns.trainers (Trainers.lua) lists for the player's faction and
-- Shattrath side, and those learned in game that the player's faction
-- has opened, alike: the nearest on the player's continent wins. With
-- none there, or no position, the first listed, then the first learned.
-- nil when there is none.
function ns.getTrainer(professionID, tiers, tier)
	local slot
	for i, t in ipairs(tiers) do
		if t.id == tier.id then
			slot = #tiers - i + 1
			break
		end
	end
	if not slot then
		return
	end
	local faction = UnitFactionGroup("player")
	local side, sideKnown = shattrathSide()

	local candidates = {}
	local list = ns.trainers[professionID] and ns.trainers[professionID][slot]
	for _, trainer in ipairs(list or {}) do
		if (not trainer.faction or trainer.faction == faction)
				and (not trainer.side or trainer.side == side) then
			tinsert(candidates, trainer)
		end
	end
	for _, trainer in pairs(shTrainers.trainers) do
		if trainer.profession == professionID and trainer.slots[slot]
				and trainer.factions[faction] then
			tinsert(candidates, trainer)
		end
	end

	local best = candidates[1]
	local continent, px, py = playerWorldPos()
	if continent then
		local bestDistance
		for _, trainer in ipairs(candidates) do
			local c, x, y = worldPos(trainer.map, trainer.x / 100, trainer.y / 100)
			if c == continent then
				local distance = (x - px) ^ 2 + (y - py) ^ 2
				if not bestDistance or distance < bestDistance then
					best, bestDistance = trainer, distance
				end
			end
		end
	end
	if best then
		return best, best.side ~= nil and not sideKnown
	end
end

-- How near, in map percent, a trainer seen in game must be to a listed
-- trainer for the same tier to count as that trainer.
local NEAR = 2

-- Returns every profession's tiers by the name of their skill line in
-- the client's language, such as "Dragon Isles Alchemy", which is also
-- the skill a trainer's recipes require, as { profession, slot, name }.
-- The slot is counted from the oldest, as ns.trainers.
local function getTiersByName()
	local professions = {}
	for _, id in ipairs(C_TradeSkillUI.GetAllProfessionTradeSkillLines()) do
		local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(id)
		if info and info.parentProfessionID then
			professions[info.parentProfessionID] = true
		end
	end
	for professionID in pairs(ns.tierIDs) do
		professions[professionID] = true
	end
	local byName = {}
	for professionID in pairs(professions) do
		local ids = getTierIDs(professionID)
		for i, id in ipairs(ids) do
			local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(id)
			if info and info.professionName and info.professionName ~= "" then
				byName[info.professionName] = {
					profession = professionID,
					slot = #ids - i + 1,
					name = info.professionName,
				}
			end
		end
	end
	return byName
end

-- Returns true when ns.trainers lists a trainer for a profession's tier
-- slot on map, within NEAR of x, y.
local function isListed(professionID, slot, map, x, y)
	local list = ns.trainers[professionID] and ns.trainers[professionID][slot]
	for _, trainer in ipairs(list or {}) do
		if trainer.map == map then
			local dx, dy = trainer.x - x, trainer.y - y
			if dx * dx + dy * dy <= NEAR * NEAR then
				return true
			end
		end
	end
	return false
end

-- Learns where a profession trainer is, when its window opens: the tiers
-- its recipes require, the creature ID from its GUID, its name, and the
-- player's map and place beside it. Saved in shTrainers by creature ID,
-- for tiers ns.trainers doesn't already list there, with the factions
-- that have opened it. A trainer with nothing left to teach lists no
-- recipes, so it isn't learned. Not inside instances, where the map has
-- no position.
function ns.learnTrainer()
	if not shTrainers or not IsTradeskillTrainer() then
		return
	end
	local guid = UnitGUID("npc")
	local npcID = guid and tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)"))
	local map = C_Map.GetBestMapForUnit("player")
	local position = map and C_Map.GetPlayerMapPosition(map, "player")
	if not npcID or not position then
		return
	end
	local px, py = position:GetXY()
	local x = math.floor(px * 1000 + 0.5) / 10
	local y = math.floor(py * 1000 + 0.5) / 10

	-- The tiers the trainer's recipes require that aren't listed here.
	local byName = getTiersByName()
	local profession
	local tiers = {}
	for i = 1, GetNumTrainerServices() do
		local tier = byName[GetTrainerServiceSkillReq(i) or ""]
		if tier and not tiers[tier.slot] and not isListed(tier.profession, tier.slot, map, x, y) then
			profession = tier.profession
			tiers[tier.slot] = tier.name
		end
	end
	if not profession then
		return
	end

	local trainer = shTrainers.trainers[npcID]
	if not trainer then
		trainer = { profession = profession, slots = {}, factions = {} }
		shTrainers.trainers[npcID] = trainer
	end
	trainer.name = UnitName("npc")
	trainer.map, trainer.x, trainer.y = map, x, y
	trainer.factions[UnitFactionGroup("player")] = true
	local names = {}
	for slot, name in pairs(tiers) do
		if not trainer.slots[slot] then
			trainer.slots[slot] = true
			tinsert(names, name)
		end
	end
	if #names > 0 then
		local mapInfo = C_Map.GetMapInfo(map)
		ns.print(format("Learned %s, %s, for %s.", trainer.name or "a trainer",
			mapInfo and mapInfo.name or "", table.concat(names, ", ")))
	end
end
