-- Title: Skill Helper
-- Author: JerichoHM, LownIgnitus
-- Desc: Loads the saved settings, builds the UI on ADDON_LOADED and handles events

-- WoW passes every file listed in the TOC the addon's folder name and one
-- private table (ns) shared by all of those files.
local addonName, ns = ...

-- RegisterEvent table
ns.eventFrame = CreateFrame("Frame");
ns.eventFrame:RegisterEvent("ADDON_LOADED");
ns.eventFrame:RegisterEvent("SKILL_LINES_CHANGED")
ns.eventFrame:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
ns.eventFrame:RegisterEvent("NEW_RECIPE_LEARNED")
ns.eventFrame:RegisterEvent("CVAR_UPDATE")
ns.eventFrame:RegisterEvent("TRAINER_SHOW")
ns.eventFrame:RegisterEvent("TRAINER_UPDATE")
ns.eventFrame:RegisterEvent("NAVIGATION_DESTINATION_REACHED")
ns.eventFrame:SetScript("OnEvent", function(self, event, ...)
	ns.eventFrame[event](self, ...);
end);

function ns.eventFrame:ADDON_LOADED(AddOn)
--	print(AddOn)
	if AddOn ~= addonName then
		return -- not Skill Helper
	end

	-- Unregister ADDON_LOADED, reduce cpu lag
	ns.eventFrame:UnregisterEvent("ADDON_LOADED")
	
	-- Before 7.0 the layout was shNewLayout, true for the new layout and
	-- false for the old one. Both are now Legacy. A saved shNewLayout marks
	-- a character from before 7.0, so it keeps Legacy even if a later
	-- default changes. ns.svCheck then removes shNewLayout, which has no
	-- default.
	if shSettings and shSettings.options and shSettings.options.shNewLayout ~= nil then
		shSettings.options.layout = "legacy"
	end
	shSettings = ns.svCheck(ns.defaults, shSettings)
	-- The trainers learned in game (Tiers.lua), saved for every character
	-- of the account, by creature ID.
	shTrainers = shTrainers or {}
	shTrainers.trainers = shTrainers.trainers or {}

-- Initialize Main Frame
	ns.mainFrame()

--	print("Unregister")
	ns.optionsInit();
	ns.initialize();
end

function ns.eventFrame:SKILL_LINES_CHANGED()
	ns.updateData()
end

-- A profession window opened or its recipes changed: save its trainer
-- recipes (Tiers.lua).
function ns.eventFrame:TRADE_SKILL_LIST_UPDATE()
	ns.queueTrainable()
end

function ns.eventFrame:NEW_RECIPE_LEARNED(recipeID)
	ns.recipeLearned(recipeID)
end

-- A game setting changed; name is its CVar. Both layouts switch palettes
-- with the game's colorblind mode (Bars.lua).
function ns.eventFrame:CVAR_UPDATE(name)
	if name == "colorblindMode" and shSettings then
		ns.updateData()
	end
end

-- A trainer's window opened, or its list changed: learn where a
-- profession trainer is (Tiers.lua). The window opens before its
-- recipes load, so the list is read again when they arrive; a trainer
-- already learned isn't announced twice.
function ns.eventFrame:TRAINER_SHOW()
	ns.learnTrainer()
end

function ns.eventFrame:TRAINER_UPDATE()
	ns.learnTrainer()
end

-- The tracked destination was reached. isWaypoint is true when it is
-- the map's waypoint, the pin the game itself never clears
-- (SuperTrackedFrame.lua); seen in game, it can fire twice. Clears the
-- trainer waypoint's pin (Bars.lua).
function ns.eventFrame:NAVIGATION_DESTINATION_REACHED(isWaypoint)
	if isWaypoint then
		ns.clearTrainerWaypoint()
	end
end

-- Registered only while an update is waiting on combat to end.
function ns.eventFrame:PLAYER_REGEN_ENABLED()
	ns.eventFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
	ns.updateData()
end
