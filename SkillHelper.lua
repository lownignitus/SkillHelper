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

function shMainFrame()
	-- ns.frame Core UI
	ns.frame = CreateFrame("Frame", "shFrame", UIParent, "BackdropTemplate")
	ns.frame:SetPoint("CENTER", UIParent, "CENTER")
	ns.frame:SetFrameStrata("BACKGROUND")
	ns.frame:SetBackdrop(ns.frameBG)
	if shSettings.options.shNewLayout == true then
		ns.frame:SetSize(208, 36)
	else
		ns.frame:SetSize(170, 28)
	end

	--Mouse Enabling, Movement constraints, and Movment functions
	ns.frame:SetMovable(true)
	ns.frame:SetClampedToScreen(true)
	ns.frame:EnableMouse(true)
	ns.frame:RegisterForDrag("LeftButton")
	ns.frame:SetScript("OnDragStart", ns.frame.StartMoving)
	ns.frame:SetScript("OnDragStop", ns.frame.StopMovingOrSizing)

	-- Mouse Over Functionality
	ns.frame:SetScript("OnEnter", function(self) shMouseOverEnter(); end)
	ns.frame:SetScript("OnLeave", function(self) shMouseOverLeave(); end)

	-- ns.frame New layout UI
	if shSettings.options.shNewLayout == true then
		-- Title
		ns.frame.title = ns.frame:CreateFontString("shFrameTitle", "BACKGROUND")
		ns.frame.title:SetFont("Fonts\\FRIZQT__.TTF", 12)
		ns.frame.title:SetSize(125, 16)
		ns.frame.title:SetPoint("TOPLEFT", ns.frame, "TOPLEFT", 10, -3)		
		shFrameTitle:SetText(C_AddOns.GetAddOnMetadata(addonName, "Title") .. " " .. C_AddOns.GetAddOnMetadata(addonName, "Version"))
		shFrameTitle:SetScript("OnEnter", function(self) shMouseOverEnter(); end)
		shFrameTitle:SetScript("OnLeave", function(self) shMouseOverLeave(); end)

		-- Buttons (Options|Profs|Links|Lock|Close)
		-- Close Button
		local shFrameCloseButton = CreateFrame("Button", "shFrameCloseBtn", ns.frame, "UIPanelCloseButton")
		shFrameCloseButton:SetFrameStrata("LOW")
		shFrameCloseButton:SetSize(18, 18)
		shFrameCloseButton:SetPoint("TOPRIGHT", ns.frame, "TOPRIGHT", -2, -2)

		shFrameCloseButton:SetScript("OnClick", function(self) shToggle(); end)
		shFrameCloseButton:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT"); 
												GameTooltip:ClearLines(); 
												GameTooltip:AddLine("Close");
												GameTooltip:AddLine("Click to Hide Skill Helper.");
												GameTooltip:Show();
												shMouseOverEnter(); end)
		shFrameCloseButton:SetScript("OnLeave", function(self) GameTooltip:Hide();
												shMouseOverLeave(); end)

		-- Lock Button
		local shFrameLockButton = CreateFrame("CheckButton", "shFrameLockButton", ns.frame)
		shFrameLockButton:SetFrameStrata("LOW")
		shFrameLockButton:SetSize(18, 18)
		shFrameLockButton:SetPoint("TOPRIGHT", ns.frame, "TOPRIGHT", -14, -3)

		shFrameLockButton:SetScript("OnClick", function(self) shLocker(); end)
		shFrameLockButton:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT");
												GameTooltip:ClearLines();
												GameTooltip:AddLine("Lock");
												GameTooltip:AddLine("Click to lock Skill Helper.");
												GameTooltip:Show();
												shMouseOverEnter(); end)
		shFrameLockButton:SetScript("OnLeave", function(self) GameTooltip:Hide();
												shMouseOverLeave(); end)

		shFrameLockButton:SetNormalTexture("Interface\\Buttons\\LockButton-Locked-Up")
		shFrameLockButton:SetPushedTexture("Interface\\Buttons\\LockButton-Unlocked-Down")
		shFrameLockButton:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
		shFrameLockButton:SetCheckedTexture("Interface\\Buttons\\LockButton-Unlocked-Up")

		-- Prof Open Button
		local shFrameProfsButton = CreateFrame("Button", "shFrameProfsButton", ns.frame)
		shFrameProfsButton:SetFrameStrata("LOW")
		shFrameProfsButton:SetSize(18, 19)
		shFrameProfsButton:SetPoint("TOPRIGHT", ns.frame, "TOPRIGHT", -26, 1) -- -42, 1

		shFrameProfsButton:SetScript("OnClick", function(self) ToggleProfessionsBook(); end)
		shFrameProfsButton:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT");
												GameTooltip:ClearLines();
												GameTooltip:AddLine("Professions Pane");
												GameTooltip:AddLine("Click to Open the Professions Pane.");
												GameTooltip:Show();
												shMouseOverEnter(); end)
		shFrameProfsButton:SetScript("OnLeave", function(self) GameTooltip:Hide();
												shMouseOverLeave(); end)

		shFrameProfsButton:SetNormalTexture("Interface\\Buttons\\UI-MicroButton-Spellbook-Up")
		shFrameProfsButton:SetPushedTexture("Interface\\Buttons\\UI-MicroButton-Spellbook-Down")
		shFrameProfsButton:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")

		-- Options Open Button
		local shFrameOptionsButton = CreateFrame("Button", "shFrameOptionsButton", ns.frame)
		shFrameOptionsButton:SetFrameStrata("LOW")
		shFrameOptionsButton:SetSize(12, 12)
		shFrameOptionsButton:SetPoint("TOPRIGHT", ns.frame, "TOPRIGHT", -42, -6) -- -59, -6

		shFrameOptionsButton:SetScript("OnClick", function(self) shOption(); end)
		shFrameOptionsButton:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT");
													GameTooltip:ClearLines();
													GameTooltip:AddLine("Skill Helper Options");
													GameTooltip:AddLine("Click to Open Skill Helper Options Pane.");
													GameTooltip:Show();
													shMouseOverEnter(); end)
		shFrameOptionsButton:SetScript("OnLeave", function(self) GameTooltip:Hide();
													shMouseOverLeave(); end)

		shFrameOptionsButton:SetNormalTexture("Interface\\ICONS\\INV_Eng_GearspringParts")
		shFrameOptionsButton:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")
	end

	-- ns.barFrame
	ns.barFrame = CreateFrame("Frame", "shBarFrame", ns.frame)
	ns.barFrame:SetSize(200, 26)
	if shSettings.options.shNewLayout == true then
		ns.barFrame:SetPoint("TOPLEFT", ns.frame, "TOPLEFT", 20, -3)
	else
		ns.barFrame:SetPoint("TOPLEFT", ns.frame, "TOPLEFT", 3, -3)
	end
	
	-- Display Main frame
	ns.frame:Show()
end

function ns.eventFrame:SKILL_LINES_CHANGED()
	shUpdateData()
end

-- Registered only while an update is waiting on combat to end.
function ns.eventFrame:PLAYER_REGEN_ENABLED()
	ns.eventFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
	shUpdateData()
end

function shInitialize()
	ns.frame:SetScale(shSettings.options.shscale)

	if shSettings.options.shLock == true then
		ns.frame:EnableMouse(true)
		if shSettings.options.shNewLayout == true then
			shFrameLockButton:SetChecked(true)
		end
	else
		ns.frame:EnableMouse(false)
		if shSettings.options.shNewLayout == true then
			shFrameLockButton:SetChecked(false)
		end
	end
			
	if shSettings.options.shHidden == false then
		ns.frame:Show()
	else
		ns.frame:Hide()
	end			
	
	if shSettings.options.shMouseOver == true then
		shMouseOverOpt:SetChecked(true)
		ns.frame:SetAlpha(shSettings.options.shalpha)
	else
		shMouseOverOpt:SetChecked(false)
	end

	if shSettings.options.shPrim1 == true then
		shPrim1Opt:SetChecked(false)
	else
		shPrim1Opt:SetChecked(true)
	end

	if shSettings.options.shPrim2 == true then
		shPrim2Opt:SetChecked(false)
	else
		shPrim2Opt:SetChecked(true)
	end

	if shSettings.options.shArch == true then
		shArchOpt:SetChecked(false)
	else
		shArchOpt:SetChecked(true)
	end

	if shSettings.options.shFish == true then
		shFishOpt:SetChecked(false)
	else
		shFishOpt:SetChecked(true)
	end

	if shSettings.options.shCook == true then
		shCookOpt:SetChecked(false)
	else
		shCookOpt:SetChecked(true)
	end

	if shSettings.options.shRev == false then
		shRevOpt:SetChecked(false)
	else
		shRevOpt:SetChecked(true)
	end

	if shSettings.options.shNewLayout == true then
		shLayoutOpt:SetChecked(true)
	else
		shLayoutOpt:SetChecked(false)
	end

	shUpdateData()
end

function shMouseOverEnter()
	if shSettings.options.shMouseOver == true then
		ns.frame:SetAlpha(1);
	end
end

function shMouseOverLeave()
	if shSettings.options.shMouseOver == true then
		ns.frame:SetAlpha(shSettings.options.shalpha);
	end
end

-- ns.frame Hide on Pet Battle
PetBattleFrame:HookScript("OnShow",function() ns.frame:Hide(); end);
PetBattleFrame:HookScript("OnHide",function() if shSettings.options.shHidden == false then ns.frame:Show(); end end);