-- Title: Skill Helper
-- Author: JerichoHM
-- Maintainer: LownIgnitus
-- Version: 5.0.51
-- Desc: A simple addon for tracking and using skills

-- WoW passes every file listed in the TOC the addon's folder name and one
-- private table (ns) shared by all of those files.
local addonName, ns = ...

local y = -19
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

-- Skills Table
local skills = {}

-- Frames Table
local bars = {}

function shDrawBar(name, iconID, rank, rankModifier, maxRank, numSpells, skillLine, SKILLCAP, y)
	local name2, iconID2
	-- The gathering professions overwrite name with their journal spell's
	-- name below, so keep the profession's own name for the bars table key
	-- and the bar text. shCleanUp matches bars to professions by this name.
	local profName = name
	--name, iconLink, rank, rankModifier, maxRank, numSpells, skillLine, twwCap, y
--	print("Profession: " .. name .. ", skillLine: " .. skillLine .. ", iconID: " .. iconID)
	if shSettings.options.shRev == false then
		-- Skill Bar XbPoint
		barx = 6
		-- Skill Button 1 X Point
		btnax = 0
		-- Skill Button 2 X Point
		btnbx = 0
	else
		if shSettings.options.shNewLayout == true then
			-- Skill Bar X Point
			barx = 42
			-- Skill Button 1 X Point
			btnax = -197
			-- Skill Button 2 X Point
			btnbx = 0
		else
			-- Skill Bar X Point
			barx = 6
			-- Skill Button 1 X Point
			btnax = -197
			-- Skill Button 2 X Point
			btnbx = 0
		end
	end

	if shSettings.options.shNewLayout == false then
		y = y + 17
	end

	local bar = bars[name]
	if not bar then --if bar doesn't exist
		-- The Skill bar
		bar = CreateFrame("StatusBar", nil, ns.barFrame, "BackdropTemplate")
		bar:SetFrameStrata("BACKGROUND")
		bar:SetPoint("TOPLEFT", ns.barFrame, "TOPLEFT", barx, y)
		bar:SetSize(160,18)
		bar:SetBackdrop(ns.barBG)
		bar:SetBackdropColor(shSettings.colors.baser, shSettings.colors.baseg, shSettings.colors.baseb, shSettings.colors.half)
		bar:SetStatusBarTexture("Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar")
		bar:SetStatusBarColor(shSettings.colors.baser, shSettings.colors.baseg, shSettings.colors.baseb, shSettings.colors.full)
		bar:SetMinMaxValues(0,1)
		bar:SetValue((rank + rankModifier)/maxRank)
		bar:SetScript("OnEnter", function(self) shMouseOverEnter(); end)
		bar:SetScript("OnLeave", function(self) shMouseOverLeave(); end)

		-- The text on the Skill Bar
		local barTxt = bar:CreateFontString(nil, "ARTWORK");
		isValid = barTxt:SetFont("Fonts\\FRIZQT__.TTF", 10);
		barTxt:SetPoint("CENTER", bar, "CENTER", 0, 1);
		bar.text = barTxt

		-- Text formatting for the text on the Skill Bar
		bar.text:SetFormattedText("|cFFFFFF00%s: |cFFFFFFFF%s+%s/%s", name, rank, rankModifier, maxRank)

		-- The first button on the skills action bar
		local barBtn1 = CreateFrame("Button", barBtn1, bar, "SecureActionButtonTemplate");
		barBtn1:SetPoint("TOPLEFT", bar, "TOPRIGHT", btnax, 0);
		barBtn1:SetSize(18,18);
		barBtn1:SetMouseClickEnabled(true);
		barBtn1:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight");
		if skillLine == 356 or skillLine == 186 or skillLine == 393 or skillLine == 182 then
			if numSpells == 2 then
				--Is Fishing or Mining or Skinning or Herbalism swap spell 1 and 2
				name2 = name
				iconID2 = iconID			
				name, iconID = shGetButton(skillLine, numSpells)
			else
				--nothing
			end
		end
		barBtn1:SetNormalTexture(iconID)
		barBtn1:SetScript("OnEnter", function(self)	GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:ClearLines();	 GameTooltip:AddLine(name); GameTooltip:Show(); shMouseOverEnter(); end)
		barBtn1:SetScript("OnLeave", function(self) GameTooltip:Hide(); shMouseOverLeave(); end)
		local state
		barBtn1:SetScript("OnClick", function(self)  
			if state == "close" or state == nil then 
				state = C_TradeSkillUI.OpenTradeSkill(skillLine)
			else
				state = "close"
				C_TradeSkillUI.CloseTradeSkill()
			end
		end);
		bar.btn1 = barBtn1

		-- The second button on the skills action bar if applicable
		if numSpells == 2 then
--			print("Button 2" .. name)
			-- Alchemy, Blacksmithing, Leatherworking, or Tailoring
			if skillLine == 171 or skillLine == 164 or skillLine == 165 or skillLine == 197 then
				print("Spell 2 found for " .. name .. ", please report this.")
			elseif skillLine == 202 then
				--Engineering Do nothing
			else
				local barBtn2 = CreateFrame("Button", barBtn2, barBtn1, "SecureActionButtonTemplate");
				barBtn2:SetPoint("TOPLEFT", barBtn1, "TOPRIGHT", btnbx, 0);
				barBtn2:SetSize(18,18);
				barBtn2:SetMouseClickEnabled(true);
				barBtn2:RegisterForClicks("AnyUp", "AnyDown");
				if skillLine == 356 or skillLine == 186 or skillLine == 393 or skillLine == 182 then
					--is Fishing nothing
				else
					name2, iconID2 = shGetButton(skillLine, numSpells)
				end
--				print("name2 " ..name2.. ", iconID2 " ..iconID2)
				barBtn2:SetNormalTexture(iconID2)
				barBtn2:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight");
				barBtn2:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:ClearLines(); GameTooltip:AddLine(name2); GameTooltip:Show(); shMouseOverEnter(); end)
				barBtn2:SetScript("OnLeave", function(self) GameTooltip:Hide(); shMouseOverLeave(); end)
				barBtn2:SetAttribute("type1", "spell");
				barBtn2:SetAttribute("spell", name2);
				bar.btn2 = barBtn2
			end
		end

		-- Add to the array
		bars[profName] = bar
	else --if bar exists
		bar:ClearAllPoints()
	end

	-- if the rank is in trainable range and not skill cap then turn bar red
	bar:SetPoint("TOPLEFT", ns.frame, "TOPLEFT", barx, y-4)
	bar:SetValue((rank + rankModifier)/maxRank)

	if	rank >= maxRank - 25 and maxRank < SKILLCAP then
		bar:SetStatusBarColor(shSettings.colors.trainr, shSettings.colors.trainb, shSettings.colors.traing, shSettings.colors.full)
		bar:SetBackdropColor(shSettings.colors.trainr, shSettings.colors.trainb, shSettings.colors.traing, shSettings.colors.half)
		
		bar.text:SetFormattedText("|cFFFF0000%s: |cFFFFFFFF%s+%s/%s", profName, rank, rankModifier, maxRank)
	elseif rank == maxRank then -- set maxed skill level bar royal blue
		bar:SetStatusBarColor(shSettings.colors.maxr, shSettings.colors.maxg, shSettings.colors.maxb, shSettings.colors.full)
		bar:SetBackdropColor(shSettings.colors.maxr, shSettings.colors.maxg, shSettings.colors.maxb, shSettings.colors.half)
		
		bar.text:SetFormattedText("|cFF00FF00%s: |cFFFFFFFF%s+%s/%s", profName, rank, rankModifier, maxRank)
	else -- otherwise keep bar green
		bar:SetStatusBarColor(shSettings.colors.baser, shSettings.colors.baseg, shSettings.colors.baseb, shSettings.colors.full)
		bar:SetBackdropColor(shSettings.colors.baser, shSettings.colors.baseg, shSettings.colors.baseb, shSettings.colors.half)
		
		bar.text:SetFormattedText("|cFFFFFF00%s: |cFFFFFFFF%s+%s/%s", profName, rank, rankModifier, maxRank)
	end

	ns.frame:SetHeight((y - 27)* -1)
	ns.barFrame:SetHeight((y - 27)* -1)
end

function shUpdateData()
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

--	table.foreach(profs, print)
	for k, v in pairs(profs) do
		-- Fetch the details for each Profession
		-- name, icon, skillLevel, maxSkillLevel, numAbilities, spelloffset, skillLine, skillModifier, specializationIndex, specializationOffset
		local name, iconLink, rank, maxRank, numSpells, spelloffset, skillLine, rankModifier, specializationIndex, specializationOffset = GetProfessionInfo(v)
		-- Pick the cap only once skillLine holds this profession's ID.
		local skillCap
		if skillLine == 794 then
			skillCap = ns.skillCaps.archCap
		else
			skillCap = ns.skillCaps.twwCap
		end
--		print(name .. ", " .. iconLink .. ", " .. rank .. ", " .. maxRank .. ", " .. numSpells .. ", " .. spelloffset .. ", " .. skillLine .. ", " .. rankModifier .. ", " .. specializationIndex .. ", " .. specializationOffset)
		shDrawBar(name, iconLink, rank, rankModifier, maxRank, numSpells, skillLine, skillCap, y)
		y = y - 18

		tinsert( skills, name)
	end
	shCleanUp()

	y = -19
end

function shCleanUp()
	local match = false
	local clnBar

	for k, v in pairs(bars) do -- cycle bar names
		for i, v in ipairs(skills) do -- cycle skill nams
			if k == v then -- if the names match set true
				match = true
				break
			else -- otherwise false
				match = false
			end
		end

		-- store bar to local variable
		clnBar = bars[k]

		if match == false then -- If bar and skill don't match hide bar and set to false
			clnBar:Hide()
			match = false
		elseif match == true then -- If bar and skill match show
			clnBar:Show()
		end
	end

	while ((# skills) > 0) do -- cycle through number of skills
		tremove( skills, 1 ) -- remove skills from the table
	end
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

function shGetButton(skillLine, spellNum)
	local iconName, iconID
	if skillLine == 794 then -- Archaeology
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._794.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._794.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 171 then -- Alchemy
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._171.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._171.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 164 then -- Blacksmithing
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._164.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._164.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 185 then -- Cooking
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._185.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._185.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 333 then -- Enchanting
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._333.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._333.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 202 then -- Engineering
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._202.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._202.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 356 then -- Fishing
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._356.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._356.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 182 then -- Herbalism
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._182.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._182.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 773 then -- Inscription
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._773.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._773.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 755 then -- Jewelcrafting
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._755.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._755.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 165 then -- Leatherworking
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._165.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._165.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 186 then -- Mining
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._186.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._186.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 393 then -- Skinning
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._393.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._393.Spells.ID)
			return iconName, iconID
		end
	elseif skillLine == 197 then -- Tailoring
		if spellNum == 2 then
			iconName = C_Spell.GetSpellName(ns.skillNames._197.Spells.ID)
			iconID, _ = C_Spell.GetSpellTexture(ns.skillNames._197.Spells.ID)
			return iconName, iconID
		end
	end
end

-- ns.frame Hide on Pet Battle
PetBattleFrame:HookScript("OnShow",function() ns.frame:Hide(); end);
PetBattleFrame:HookScript("OnHide",function() if shSettings.options.shHidden == false then ns.frame:Show(); end end);