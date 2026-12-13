-- Title: Skill Helper
-- Author: JerichoHM, LownIgnitus
-- Desc: Reads the professions shown in the window and hands them to the
-- layout, with the tooltip, tier menu and profession opening every layout
-- shares

local addonName, ns = ...

-- The layouts, by the layout setting's value. Each file that draws a
-- layout adds a table with show(), which shows the layout's parts of the
-- window, hide(), which hides them, draw(entries), which draws the
-- professions ns.updateData read, in order, and setFade(amount), which
-- fades its parts by the mouseover fade's amount, from 0 (shown) to 1
-- (faded).
ns.layouts = {}
-- The layout last drawn, so a change of layout hides the others first,
-- and the fade knows which layout to fade. nil until the first draw.
ns.activeLayout = nil

-- The colors both layouts draw with, iLvLr's palette: the skill's fill,
-- the fill at max, the red "!" and the yellow "!", each r, g, b from 0
-- to 1. The colorblind set is the Okabe-Ito palette, as iLvLr's.
local STANDARD = {
	fill  = { 0.243, 0.878, 0.243 }, -- #3ee03e green
	max   = { 0.000, 0.800, 1.000 }, -- #00ccff light blue
	alert = { 1.000, 0.290, 0.290 }, -- #ff4a4a red
	train = { 1.000, 0.820, 0.000 }, -- #ffd100 yellow
}
local COLORBLIND = {
	fill  = { 0.337, 0.706, 0.914 }, -- #56B4E9 sky blue
	max   = { 0.800, 0.475, 0.655 }, -- #CC79A7 reddish purple
	alert = { 0.835, 0.369, 0.000 }, -- #D55E00 vermillion
	train = { 0.941, 0.894, 0.259 }, -- #F0E442 yellow
}

-- The colors to draw with: the colorblind set while the game's
-- colorblind mode (Options > Accessibility > Colors, CVar colorblindMode)
-- is on. Core.lua redraws when that setting changes.
function ns.palette()
	if C_CVar.GetCVarBool("colorblindMode") then
		return COLORBLIND
	end
	return STANDARD
end

-- The badges as text, for the tooltip, the tier menu and the options
-- page: each atlas 14 high, keeping its shape. The red and yellow "!" are
-- QuestNormal tinted like the badges; text can't turn the atlas gray
-- first, so their colors may look a little warmer. The pin is
-- friends-icon-pinned. Each is built on first use, once the atlas data
-- is surely loaded. color is r, g, b from 0 to 1, or nil for the atlas's
-- own colors; markup takes 0 to 255. Kept by palette, so a change of
-- colorblind mode builds the other set.
local MARKUP_HEIGHT = 14
local cache = {}
local function getMarkup(key, atlas, color)
	local palette = ns.palette()
	cache[palette] = cache[palette] or {}
	local markups = cache[palette]
	if not markups[key] then
		local info = C_Texture.GetAtlasInfo(atlas)
		local width = math.floor(info.width * MARKUP_HEIGHT / info.height + 0.5)
		if color then
			local r = math.floor(color[1] * 255 + 0.5)
			local g = math.floor(color[2] * 255 + 0.5)
			local b = math.floor(color[3] * 255 + 0.5)
			markups[key] = CreateAtlasMarkup(atlas, width, MARKUP_HEIGHT, 0, 0, r, g, b)
		else
			markups[key] = CreateAtlasMarkup(atlas, width, MARKUP_HEIGHT)
		end
	end
	return markups[key]
end

function ns.alertMarkup()
	return getMarkup("alert", "QuestNormal", ns.palette().alert)
end

function ns.trainMarkup()
	return getMarkup("train", "QuestNormal", ns.palette().train)
end

function ns.pinMarkup()
	return getMarkup("pin", "friends-icon-pinned")
end

-- Shows a layout's alert badge for a profession: red when the newest
-- tier isn't trained, yellow when there is a recipe to train, hidden
-- otherwise. tex is the badge's texture, the QuestNormal "!", made gray
-- and tinted. Returns whether it shows.
function ns.setAlert(tex, info)
	local color
	if info.newTierName then
		color = ns.palette().alert
	elseif info.canTrain then
		color = ns.palette().train
	else
		return false
	end
	tex:SetDesaturated(true)
	tex:SetVertexColor(color[1], color[2], color[3])
	return true
end

-- Shows a profession's tooltip on owner: the profession, the tier shown
-- with its level, after the pin when it is pinned, whether it is pinned
-- or Auto, a red line after the "!" when the newest tier isn't trained,
-- and a yellow one after the yellow "!" when there is a recipe to train.
-- info is the profession's entry from ns.updateData.
function ns.professionTooltip(owner, info)
	GameTooltip:SetOwner(owner, "ANCHOR_TOP")
	GameTooltip:ClearLines()
	GameTooltip:AddLine(info.profName)
	local level = info.levelText
	if info.tierName then
		level = info.tierName .. ": " .. level
	end
	if info.pinned then
		level = ns.pinMarkup() .. " " .. level
	end
	GameTooltip:AddLine(level, 1, 1, 1)
	if info.tierName then
		GameTooltip:AddLine(info.pinned and "Pinned" or "Auto: the highest tier learned", 0.7, 0.7, 0.7)
	end
	if info.newTierName then
		GameTooltip:AddLine(ns.alertMarkup() .. " " .. info.newTierName .. " is not trained", unpack(ns.palette().alert))
	end
	if info.canTrain then
		GameTooltip:AddLine(ns.trainMarkup() .. " Recipes to train for " .. info.tierName, unpack(ns.palette().train))
	end
	GameTooltip:Show()
end

-- Opens a profession's tier menu on owner: Auto first, then every tier
-- newest first with its level, untrained tiers marked with the red "!".
-- Picking an entry pins that tier, or unpins for Auto, and redraws. In
-- combat the pin saves and the redraw waits for combat to end, as
-- ns.updateData does. A profession without tiers, such as Archaeology,
-- has no menu. info is the profession's entry from ns.updateData.
function ns.openTierMenu(owner, info)
	local skillLine = info.skillLine
	local tiers = ns.getTiers(skillLine)
	if #tiers == 0 then
		return
	end
	local auto = ns.getAutoTier(tiers)

	-- A radio's data is the tier ID it pins, or 0 for Auto. The selected
	-- radio is the tier the bar shows, so a pin that no longer matches a
	-- tier shows Auto selected, as the bar does.
	local function isSelected(id)
		local shown, pinned = ns.getShownTier(skillLine, tiers)
		return (pinned and shown.id or 0) == id
	end
	local function setSelected(id)
		if id == 0 then
			shSettings.tiers[skillLine] = nil
		else
			shSettings.tiers[skillLine] = id
		end
		ns.updateData()
		return MenuResponse.Close
	end

	MenuUtil.CreateContextMenu(owner, function(_, root)
		root:CreateTitle(info.profName)
		local autoText = "Auto"
		if auto then
			autoText = "Auto (" .. auto.name .. ")"
		end
		root:CreateRadio(autoText, isSelected, setSelected, 0)
		root:CreateDivider()
		for _, tier in ipairs(tiers) do
			local text
			if tier.trained then
				text = format("%s: %d/%d", tier.name, tier.rank + tier.modifier, tier.max)
			else
				text = tier.name .. " " .. ns.alertMarkup()
			end
			root:CreateRadio(text, isSelected, setSelected, tier.id)
		end

		-- A waypoint to the nearest trainer of the tier the bar shows,
		-- when one is listed or learned for the player's faction.
		local shown = ns.getShownTier(skillLine, tiers)
		local trainer, sideUnknown
		if shown then
			trainer, sideUnknown = ns.getTrainer(skillLine, tiers, shown)
		end
		if trainer then
			root:CreateDivider()
			root:CreateButton("Waypoint to the " .. shown.name .. " trainer", function()
				ns.setTrainerWaypoint(trainer, info.profName, sideUnknown)
			end)
		end
	end)
end

-- The waypoint ns.setTrainerWaypoint last set, as map and x, y from 0
-- to 1, so arriving clears only our own.
local trainerWaypoint

-- Sets the map's waypoint on a trainer from ns.getTrainer and tracks it,
-- as the world map's own waypoint does (Blizzard_WorldMap.lua), so the
-- game shows its arrow and distance. profName names a trainer listed
-- without a name. sideUnknown adds that a Shattrath trainer serves only
-- the Aldor, when the player's side isn't known.
function ns.setTrainerWaypoint(trainer, profName, sideUnknown)
	local map = C_Map.GetMapInfo(trainer.map)
	local city = map and map.name or ""
	if not C_Map.CanSetUserWaypointOnMap(trainer.map) then
		ns.print("Can't set a waypoint in " .. city .. ".")
		return
	end
	local point = UiMapPoint.CreateFromCoordinates(trainer.map, trainer.x / 100, trainer.y / 100)
	C_Map.SetUserWaypoint(point)
	C_SuperTrack.SetSuperTrackedUserWaypoint(true)
	trainerWaypoint = { map = trainer.map, x = trainer.x / 100, y = trainer.y / 100 }
	local name = trainer.name or ("the " .. profName .. " trainer")
	if sideUnknown then
		name = name .. " (Aldor only)"
	end
	ns.print("Waypoint: " .. name .. ", " .. city)
end

-- Clears the map's waypoint on arrival, when it is still the trainer
-- waypoint we set. The game reports arrival at the map's waypoint but
-- never clears it (SuperTrackedFrame.lua); a waypoint the player set
-- since is left alone.
function ns.clearTrainerWaypoint()
	local ours = trainerWaypoint
	trainerWaypoint = nil
	local current = ours and C_Map.GetUserWaypoint()
	if not current or current.uiMapID ~= ours.map then
		return
	end
	-- The game returns the position as a plain table, without
	-- Vector2D's methods (seen in game).
	local x, y = current.position.x, current.position.y
	if math.abs(x - ours.x) < 0.001 and math.abs(y - ours.y) < 0.001 then
		C_Map.ClearUserWaypoint()
	end
end

-- The tier the last profession button click asked the window for,
-- { skillLine, tierID }, until the window's next SetTab.
local pendingTier

-- Hooks the professions frame once it exists. hooksecurefunc runs our
-- function after Blizzard's and leaves Blizzard's untouched.
local frameHooked = false
local function hookProfessionsFrame()
	if frameHooked then
		return
	end
	frameHooked = true

	-- The filter's reset button (the X) shows when the filters differ
	-- from the defaults, the newest learned tier among them, but the
	-- frame only rechecks it on a change of profession, not of tier
	-- (Blizzard_ProfessionsFrame.lua:236-241). Opening on another tier
	-- would leave the X from the last tier, so recheck it each time the
	-- frame takes a tier.
	hooksecurefunc(ProfessionsFrame, "SetProfessionInfo", function(frame)
		frame.CraftingPage.RecipeList.FilterDropdown:ValidateResetState()
	end)

	-- The first time the window opens in a session, its recipes tab has
	-- no saved filters yet, so SetTab applies the default ones, which
	-- select the newest learned tier and undo the request
	-- (Blizzard_ProfessionsFrame.lua:165, 495; Blizzard_Professions.lua:
	-- 1166, 1210). Select the asked-for tier again after SetTab, with the
	-- event the window's own filter menu sends (Blizzard_Professions.lua:
	-- 1300). Later opens keep the tier, so this does nothing then.
	hooksecurefunc(ProfessionsFrame, "SetTab", function()
		local pending = pendingTier
		pendingTier = nil
		if not pending then
			return
		end
		local base = C_TradeSkillUI.GetBaseProfessionInfo()
		local child = C_TradeSkillUI.GetChildProfessionInfo()
		if base and base.professionID == pending.skillLine and child and child.professionID ~= pending.tierID then
			local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(pending.tierID)
			EventRegistry:TriggerEvent("Professions.SelectSkillLine", info)
		end
	end)
end

-- Opens a profession's window on the bar's tier: the pinned tier, or
-- Auto's, the highest tier learned. The window's expansion choice, in
-- its filter menu, is the profession's child skill line, and the window
-- keeps the last one chosen, so always set it. This opens it already
-- set, the way Blizzard opens a recipe link on its tier: leave the frame
-- a request, then open the profession, and the frame applies the request
-- when the profession's data arrives (ProfessionsUtil.lua,
-- OpenProfessionFrameToRecipe). An untrained tier isn't among the
-- window's expansions, so an untrained pin opens on Auto's tier. A
-- profession without tiers opens as the game chooses.
-- Closes the profession window when it shows this profession, or opens
-- it on the bar's tier. Asks the game rather than remembering, because
-- the window also closes with its X button or Escape. ProfessionsFrame
-- is nil until Blizzard_Professions loads.
function ns.toggleProfession(skillLine)
	local base = C_TradeSkillUI.GetBaseProfessionInfo()
	if ProfessionsFrame and ProfessionsFrame:IsShown() and base and base.professionID == skillLine then
		C_TradeSkillUI.CloseTradeSkill()
	else
		ns.openProfession(skillLine)
	end
end

function ns.openProfession(skillLine)
	local tiers = ns.getTiers(skillLine)
	local tier = ns.getShownTier(skillLine, tiers)
	if not (tier and tier.trained) then
		tier = ns.getAutoTier(tiers)
	end
	pendingTier = nil
	if tier and ProfessionsFrame_LoadUI() then
		hookProfessionsFrame()
		pendingTier = { skillLine = skillLine, tierID = tier.id }
		ProfessionsFrame:SetOpenRecipeResponse(tier.id)
	end
	C_TradeSkillUI.OpenTradeSkill(skillLine)
end

function ns.updateData()
	-- The bars carry secure action buttons, which can't be created, moved
	-- or shown in combat. Defer the whole update until combat ends.
	if InCombatLockdown() then
		ns.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
		return
	end
	
	-- Capture the SkillIndes for the players Professions
	local prof1, prof2, archaeology, fishing, cooking = GetProfessions()

	local profs = {}

	if shSettings.options.shPrim1 == true then
		-- Build an array of primary professions
		tinsert(profs, prof1)
	end	

	if shSettings.options.shPrim2 == true then
		-- Build an array of primary professions
		tinsert(profs, prof2)
	end

	if shSettings.options.shArch == true then
		-- Build an array of primary professions
		tinsert(profs, archaeology)
	end

	if shSettings.options.shFish == true then
		-- Build an array of primary professions
		tinsert(profs, fishing)
	end

	if shSettings.options.shCook == true then
		-- Build an array of primary professions
		tinsert(profs, cooking)
	end

	-- One entry per profession, in the window's order, for the layout
	local entries = {}
	for k, v in pairs(profs) do
		-- Fetch the details for each Profession
		-- name, icon, skillLevel, maxSkillLevel, numAbilities, spelloffset, skillLine, skillModifier, specializationIndex, specializationOffset
		local name, iconLink, rank, maxRank, numSpells, spelloffset, skillLine, rankModifier, specializationIndex, specializationOffset = GetProfessionInfo(v)
		-- The bar shows the pinned tier, or Auto's, the highest tier
		-- learned. A profession without tiers, such as Archaeology, keeps
		-- GetProfessionInfo's levels and has no tier name.
		local tiers = ns.getTiers(skillLine)
		local tier, pinned = ns.getShownTier(skillLine, tiers)
		local tierName
		if tier then
			rank, rankModifier, maxRank, tierName = tier.rank, tier.modifier, tier.max, tier.name
		end
		-- The red alert shows when the newest tier isn't trained, and
		-- the yellow one when the tier shown has a trainer recipe to
		-- learn at its skill. Both are kept: the badge shows red over
		-- yellow (ns.setAlert), and the tooltip has a line for each.
		local newest = tiers[1]
		local newTierName
		if newest and not newest.trained then
			newTierName = newest.name
		end
		local canTrain = ns.canTrain(tier)
		-- The profession's extra spell, cast by a small icon in the Modern
		-- layout: the spell Legacy's second button casts, by the same
		-- rules. Herbalism, Mining, Skinning and Fishing cast the
		-- profession's own spell, by its name, with its icon; the others
		-- cast their Spells entry in Data.lua (ns.getButton). Engineering
		-- and the crafting professions without an extra spell have none.
		-- The ring shows the profession's icon, except for those four,
		-- whose ring opens their journal and so shows the journal's icon
		-- (their Spells entry), as Legacy's first button.
		local spellName, spellIcon
		local ringIcon = iconLink
		if numSpells == 2 then
			if skillLine == 356 or skillLine == 186 or skillLine == 393 or skillLine == 182 then
				spellName, spellIcon = name, iconLink
				local _, journalIcon = ns.getButton(skillLine, numSpells)
				ringIcon = journalIcon or iconLink
			elseif skillLine ~= 202 and skillLine ~= 171 and skillLine ~= 164 and skillLine ~= 165 and skillLine ~= 197 then
				spellName, spellIcon = ns.getButton(skillLine, numSpells)
			end
		end
		local levelText = "not trained"
		if maxRank > 0 then
			levelText = format("%s+%s/%s", rank, rankModifier, maxRank)
		end
		-- tierName is the expansion tier shown, such as "Dragon Isles", or
		-- nil for a profession without tiers. newTierName is the newest
		-- tier's name when it isn't trained, which shows the alert, or
		-- nil. pinned is true when the player pinned the tier. A pinned
		-- tier may be untrained, with a max of 0. ringIcon is the Modern
		-- ring's icon. spellName and spellIcon are the extra spell's, or
		-- nil without one.
		tinsert(entries, {
			profName = name,
			icon = iconLink,
			rank = rank,
			modifier = rankModifier,
			max = maxRank,
			levelText = levelText,
			numSpells = numSpells,
			skillLine = skillLine,
			tierName = tierName,
			newTierName = newTierName,
			pinned = pinned == true,
			canTrain = canTrain,
			ringIcon = ringIcon,
			spellName = spellName,
			spellIcon = spellIcon,
		})
	end
	local layout = ns.layouts[shSettings.options.layout] or ns.layouts.legacy
	-- On a change of layout, hide the others first. The first draw hides
	-- every other layout, since the window is built with Legacy's
	-- backdrop and title bar.
	if layout ~= ns.activeLayout then
		for _, other in pairs(ns.layouts) do
			if other ~= layout then
				other.hide()
			end
		end
		layout.show()
		ns.activeLayout = layout
	end
	layout.draw(entries)
	-- Draw the new layout at the current fade, new rings included.
	ns.applyFade()
end

-- Returns the name and icon of a profession's extra spell, the Spells
-- entry in ns.skillNames, or nothing when spellNum isn't 2 or the
-- profession has no extra spell.
function ns.getButton(skillLine, spellNum)
	if spellNum ~= 2 then return end
	local profession = ns.skillNames["_" .. skillLine]
	local spell = profession and profession.Spells
	if not spell then return end
	-- The parentheses keep only GetSpellTexture's first return, the icon.
	return C_Spell.GetSpellName(spell.ID), (C_Spell.GetSpellTexture(spell.ID))
end
