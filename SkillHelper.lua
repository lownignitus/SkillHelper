-- Title: Skill Helper
-- Author: JerichoHM
-- Maintainer: LownIgnitus
-- Version: 5.0.51
-- Desc: A simple addon for tracking and using skills

-- WoW passes every file listed in the TOC the addon's folder name and one
-- private table (ns) shared by all of those files.
local addonName, ns = ...

local imgFolder = "Interface\\ICONS\\"

-- RegisterEvent table
ns.eventFrame = CreateFrame("Frame");
ns.eventFrame:RegisterEvent("ADDON_LOADED");
ns.eventFrame:RegisterEvent("SKILL_LINES_CHANGED")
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
	
	shSettings = ns.svCheck(ns.defaults, shSettings)

-- Initialize Main Frame
	shMainFrame()

--	print("Unregister")
	shOptionsInit();
	shInitialize();
end

function ns.eventFrame:SKILL_LINES_CHANGED()
	shUpdateData()
end

-- Registered only while an update is waiting on combat to end.
function ns.eventFrame:PLAYER_REGEN_ENABLED()
	ns.eventFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
	shUpdateData()
end
