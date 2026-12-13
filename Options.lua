-- Title: Skill Helper
-- Author: JerichoHM, LownIgnitus
-- Desc: The options page, and the Addon Compartment entry that opens it

local addonName, ns = ...

-- The TOC is the only place the title, version and authors are kept.
local TITLE = C_AddOns.GetAddOnMetadata(addonName, "Title")
local VERSION = C_AddOns.GetAddOnMetadata(addonName, "Version")
local AUTHORS = C_AddOns.GetAddOnMetadata(addonName, "Author")

-- Mixin for SkillHelperOptionsTextTemplate (Options.xml). The Settings
-- list calls Init with the initializer each time it shows the line. XML
-- can only name a global mixin, so this is one of Skill Helper's few
-- globals.
SkillHelperOptionsTextMixin = {}

function SkillHelperOptionsTextMixin:Init(initializer)
	self.Text:SetText(initializer.data.text)
end

local function addHeader(layout, text)
	layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(text))
end

local function addText(layout, text)
	layout:AddInitializer(Settings.CreateElementInitializer("SkillHelperOptionsTextTemplate", { text = text }))
end

-- Shows a slider's value as a percentage, as 75% for 0.75.
local function sliderOptions(minValue, maxValue, step)
	local options = Settings.CreateSliderOptions(minValue, maxValue, step)
	options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
		return string.format("%d%%", math.floor(value * 100 + 0.5))
	end)
	return options
end

-- Builds the options page on the game's Settings list. Runs on
-- ADDON_LOADED after ns.svCheck and ns.mainFrame: each setting is bound
-- to a key in shSettings.options, which exists only once the client has
-- loaded the saved variables, and applies its changes to the window.
-- Every change applies at once, and the page's Defaults button resets
-- every setting on it.
function ns.optionsInit()
	local category, layout = Settings.RegisterVerticalLayoutCategory(TITLE)
	local options = shSettings.options
	local defaults = ns.defaults.options

	-- A setting that reads and writes shSettings.options[key] directly;
	-- onChange applies it.
	local function addSetting(key, varType, name, onChange)
		local setting = Settings.RegisterAddOnSetting(category, "SkillHelper_" .. key, key,
			options, varType, name, defaults[key])
		setting:SetValueChangedCallback(onChange)
		return setting
	end

	addHeader(layout, "About")
	addText(layout, "Version: " .. VERSION)
	addText(layout, "Authors: " .. AUTHORS)

	addHeader(layout, "Window")

	-- Legacy is the default, so players see no change until they pick
	-- Modern.
	-- A change of layout can change the faded alpha too.
	local layoutSetting = addSetting("layout", Settings.VarType.String, "Layout", function()
		ns.updateData()
		ns.applyAlpha()
	end)
	local function layoutOptions()
		local container = Settings.CreateControlTextContainer()
		container:Add("legacy", "Legacy", "Skill bars in a window with a title bar and buttons.")
		container:Add("modern", "Modern", "A row of round profession icons, each in a ring that fills with your skill. No window around them.")
		return container:GetData()
	end
	Settings.CreateDropdown(category, layoutSetting, layoutOptions,
		"How Skill Helper draws your professions.")

	-- Shown only while the layout is Modern. The Settings list checks the
	-- shown predicates again after every setting change, so it appears
	-- and disappears as the layout changes (Blizzard_SettingsPanel.lua
	-- OnSettingValueChanged).
	local orientationSetting = addSetting("orientation", Settings.VarType.String, "Orientation", ns.updateData)
	local function orientationOptions()
		local container = Settings.CreateControlTextContainer()
		container:Add("horizontal", "Horizontal", "The rings in a row, left to right.")
		container:Add("vertical", "Vertical", "The rings in a column, top to bottom.")
		return container:GetData()
	end
	local orientation = Settings.CreateDropdown(category, orientationSetting, orientationOptions,
		"Modern layout only. Lay the rings out in a row or a column.")
	orientation:AddShownPredicate(function()
		return options.layout == "modern"
	end)

	-- The labels name the directions for the current orientation. The
	-- list is built again each time the dropdown opens.
	local spellSetting = addSetting("spellPosition", Settings.VarType.String, "Spell icons", ns.updateData)
	local spellLabels = {
		horizontal = {
			after = "Above, shifted right",
			before = "Above, shifted left",
			oppositeAfter = "Below, shifted right",
			oppositeBefore = "Below, shifted left",
		},
		vertical = {
			after = "Right, shifted down",
			before = "Right, shifted up",
			oppositeAfter = "Left, shifted down",
			oppositeBefore = "Left, shifted up",
		},
	}
	local function spellOptions()
		local labels = spellLabels[options.orientation] or spellLabels.horizontal
		local container = Settings.CreateControlTextContainer()
		for _, value in ipairs({ "after", "before", "oppositeAfter", "oppositeBefore" }) do
			container:Add(value, labels[value])
		end
		return container:GetData()
	end
	local spellPosition = Settings.CreateDropdown(category, spellSetting, spellOptions,
		"Modern layout only. Where the small spell icons sit beside their rings.")
	spellPosition:AddShownPredicate(function()
		return options.layout == "modern"
	end)

	-- The book's labels, like the spell icons', follow the orientation.
	local bookSetting = addSetting("bookPosition", Settings.VarType.String, "Book position", ns.updateData)
	local bookLabels = {
		horizontal = { start = "Left", ["end"] = "Right" },
		vertical = { start = "Top", ["end"] = "Bottom" },
	}
	local function bookOptions()
		local labels = bookLabels[options.orientation] or bookLabels.horizontal
		local container = Settings.CreateControlTextContainer()
		container:Add("start", labels.start)
		container:Add("end", labels["end"])
		return container:GetData()
	end
	local bookPosition = Settings.CreateDropdown(category, bookSetting, bookOptions,
		"Modern layout only. Which end of the rings the professions book sits at. The rings fold toward it.")
	bookPosition:AddShownPredicate(function()
		return options.layout == "modern"
	end)

	-- The arrow beside the book changes this too, through ns.settings,
	-- so the page always matches.
	local collapsed = addSetting("collapsed", Settings.VarType.Boolean, "Collapse the rings", ns.updateData)
	local collapsedCheckbox = Settings.CreateCheckbox(category, collapsed,
		"Modern layout only. Fold the rings into the professions book, as the arrow beside it does. Not in combat.")
	collapsedCheckbox:AddShownPredicate(function()
		return options.layout == "modern"
	end)

	-- The saved setting is shHidden, true while the window is hidden, so
	-- the checkbox goes through a proxy that reads it the other way.
	local shown = Settings.RegisterProxySetting(category, "SkillHelper_shown",
		Settings.VarType.Boolean, "Show the window", not defaults.shHidden,
		function() return not options.shHidden end,
		function(value) options.shHidden = not value end)
	shown:SetValueChangedCallback(ns.applyShown)
	Settings.CreateCheckbox(category, shown,
		"Show or hide the window. Left-click Skill Helper in the addon list beside the minimap does the same.")

	local scale = addSetting("shscale", Settings.VarType.Number, "Scale", ns.applyScale)
	Settings.CreateSlider(category, scale, sliderOptions(0.5, 1.5, 0.05),
		"The window's size.")

	local mouseOver = addSetting("shMouseOver", Settings.VarType.Boolean, "Fade when the mouse is away", ns.applyAlpha)
	Settings.CreateCheckbox(category, mouseOver,
		"Fade the window while your mouse isn't over it, down to the minimum alpha.")

	local alpha = addSetting("shalpha", Settings.VarType.Number, "Minimum alpha", ns.applyAlpha)
	Settings.CreateSlider(category, alpha, sliderOptions(0, 1, 0.05),
		"How visible the faded window is, from 0% (hidden) to 100% (no fade). Modern fades its rings to this and its icons only down to half.")

	local reverse = addSetting("shRev", Settings.VarType.Boolean, "Reverse", ns.updateData)
	local reverseCheckbox = Settings.CreateCheckbox(category, reverse,
		"Legacy layout only. Put the buttons on the left of the bars instead of the right.")
	reverseCheckbox:AddShownPredicate(function()
		return options.layout ~= "modern"
	end)

	-- The labels are short: the Settings list cuts a checkbox label off
	-- at a fixed width.
	addHeader(layout, "Professions shown")

	local bars = {
		{ "shPrim1", "First profession" },
		{ "shPrim2", "Second profession" },
		{ "shArch", "Archaeology" },
		{ "shFish", "Fishing" },
		{ "shCook", "Cooking" },
	}
	for _, bar in ipairs(bars) do
		local setting = addSetting(bar[1], Settings.VarType.Boolean, bar[2], ns.updateData)
		Settings.CreateCheckbox(category, setting)
	end

	-- The badges' icons are built here, at login, from the atlas data.
	addHeader(layout, "Badges")
	addText(layout, ns.alertMarkup() .. "  The newest expansion's tier isn't trained yet.")
	addText(layout, ns.trainMarkup() .. "  A trainer has recipes for the tier shown at your skill. Opening a profession's window updates this.")
	addText(layout, ns.pinMarkup() .. "  You pinned the tier shown. Right-click a bar or ring to change it.")
	addText(layout, "Colors follow the game's Colorblind Mode (Accessibility, Colors).")

	addHeader(layout, "Moving the window")
	addText(layout, "Open Edit Mode (Esc, then Edit Mode) and drag the window.")
	addText(layout, "It shows in Edit Mode even while hidden.")

	addHeader(layout, "Slash commands")
	addText(layout, "/shelper toggle  shows or hides the window")
	addText(layout, "/shelper options  opens this page")
	addText(layout, "/shelper info  shows the version and authors")

	-- The trainers learned in game (Tiers.lua), saved for the account.
	-- Forgetting them, after asking, leaves the shipped list.
	addHeader(layout, "Trainers")
	addText(layout, "Opening a profession trainer's window teaches Skill Helper where it is.")
	addText(layout, "Learned trainers are shared by every character on this account.")
	addText(layout, "Right-click a bar or ring for a waypoint to the nearest trainer for its tier.")
	local function forgetTrainers()
		wipe(shTrainers.trainers)
		ns.print("Learned trainers forgotten.")
	end
	local function confirmForget()
		StaticPopup_ShowCustomGenericConfirmation({
			text = "Forget every trainer Skill Helper learned on this account?",
			callback = forgetTrainers,
			acceptText = ACCEPT,
			cancelText = CANCEL,
		})
	end
	layout:AddInitializer(CreateSettingsButtonInitializer("Forget learned trainers", "Forget",
		confirmForget, "Forget the trainers learned in game, for every character on this account. The trainers Skill Helper ships with stay.", true))

	-- Defaults covers the settings above; this resets what the page
	-- doesn't show, after asking, since tier choices take time to redo.
	addHeader(layout, "Reset")
	local function confirmReset()
		StaticPopup_ShowCustomGenericConfirmation({
			text = "Center the window and set every bar's tier back to Auto?",
			callback = ns.reset,
			acceptText = ACCEPT,
			cancelText = CANCEL,
		})
	end
	layout:AddInitializer(CreateSettingsButtonInitializer("Reset position and tiers", "Reset",
		confirmReset, "Center the window and set every bar's tier back to Auto. Your other settings are kept.", true))

	Settings.RegisterAddOnCategory(category)

	-- Kept for the slash commands and the addon list entry, which open
	-- this page and change these settings through it so the page always
	-- matches.
	ns.optionsCategory = category
	ns.settings = { shown = shown, collapsed = collapsed }
end

function ns.option()
	Settings.OpenToCategory(ns.optionsCategory:GetID())
end

-- Addon Compartment, the addon list button by the minimap. The TOC names
-- these three globals, and Blizzard calls each with the addon name first.
function SkillHelper_OnAddonCompartmentClick(addonName, buttonName)
	if buttonName == "RightButton" then
		ns.option()
	else
		ns.toggle()
	end
end

function SkillHelper_OnAddonCompartmentEnter(addonName, menuButton)
	GameTooltip:SetOwner(menuButton, "ANCHOR_LEFT")
	GameTooltip:SetText(C_AddOns.GetAddOnMetadata(addonName, "Title"))
	GameTooltip:AddLine("Left-Click to toggle the window", 1, 1, 1)
	GameTooltip:AddLine("Right-Click to open options", 1, 1, 1)
	GameTooltip:Show()
end

function SkillHelper_OnAddonCompartmentLeave(addonName, menuButton)
	GameTooltip:Hide()
end
