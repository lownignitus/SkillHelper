-- Title: Skill Helper
-- Author: JerichoHM, LownIgnitus
-- Desc: Saved settings defaults, the slash command and the toggles behind them

local addonName, ns = ...

SLASH_SKILLHELPER1, SLASH_SKILLHELPER2, SLASH_SKILLHELPER3, SLASH_SKILLHELPER4 = '/SHelper', '/shelper', '/Skillhelper', '/skillhelper'

-- Default saved settings. File scope so ns.reset can rebuild from them.
ns.defaults = {
	["colors"] = {
		["full"] = 1,
		["half"] = 0.5,
		["maxr"] = 62/255,
		["maxg"] = 105/255,
		["maxb"] = 1,
		["trainr"] = 0.7,
		["traing"] = 0,
		["trainb"] = 0,
		["baser"] = 0,
		["baseg"] = 0.7,
		["baseb"] = 0,
	},
	["options"] = {
		["shscale"] = 1,
		["shalpha"] = 0,
		["shLock"] = true,
		["shMouseOver"] = false,
		["shHidden"] = false,
		--["shlHidden"] = true,
		["shcHidden"] = true,
		["shPrim1"] = true,
		["shPrim2"] = true,
		["shArch"] = true,
		["shFish"] = true,
		["shCook"] = true,
		["shAid"] = true,
		["shRev"] = false,
		["shNewLayout"] = true,
	}
}

-- Copy every key of src into dst where dst lacks it or holds another
-- type, recursing into tables. Creates dst when it is not a table, so
-- ns.svCheck(ns.defaults, nil) returns a fresh deep copy of the defaults.
function ns.svCheck(src, dst)
	if type(src) ~= "table" then return {} end
	if type(dst) ~= "table" then dst = {} end
	for k, v in pairs(src) do
		if type(v) == "table" then
			dst[k] = ns.svCheck(v,dst[k])
		elseif type(v) ~= type(dst[k]) then
			dst[k] = v
		end
	end
	return dst
end

function SlashCmdList.SKILLHELPER(msg, Editbox)
	if msg == "toggle" then
		ns.toggle()
	elseif msg == "lock" then
		ns.locker()
	elseif msg == "layout" then
		ns.layoutToggle()
	elseif msg == "options" then
		ns.option()
	elseif msg == "info" then
		ns.info()
	elseif msg == "test" then
		ns.updateData()
	else
		ChatFrame1:AddMessage("|cff71C671Skill Helper Slash Commands|r")
		ChatFrame1:AddMessage("|cff71C671type /SHelper followed by:|r")
		ChatFrame1:AddMessage("|cff71C671  -- toggle to toggle the addon hidden state|r")
		ChatFrame1:AddMessage("|cff71C671  -- lock to toggle locking|r")
		ChatFrame1:AddMessage("|cff71C671  -- layout to switch between old and new layouts|r")
		ChatFrame1:AddMessage("|cff71C671  -- options to open addon options|r")
		ChatFrame1:AddMessage("|cff71C671  -- info to view current build information|r")
	end
end

function ns.toggle()
	-- true for it is hidden and false for it isn't hidden
	if shSettings.options.shHidden == false then
		ns.frame:Hide()
		ChatFrame1:AddMessage("Skill Helper |cffff0000hidden|r!")
		shSettings.options.shHidden = true
	elseif shSettings.options.shHidden == true then
		ns.frame:Show()
		ChatFrame1:AddMessage("Skill Helper |cff00ff00visible|r!")
		shSettings.options.shHidden = false
	end
end

function ns.prim1Toggle()
	-- true for bars displayed
	if shSettings.options.shPrim1 == true then
		shSettings.options.shPrim1 = false
		ChatFrame1:AddMessage("First Primary Bar |cffff0000hidden|r!")
		ns.optionChecks.shPrim1Opt:SetChecked(true)
		ns.updateData();
	elseif shSettings.options.shPrim1 == false then
		shSettings.options.shPrim1 = true
		ChatFrame1:AddMessage("First Primary Bar |cff00ff00visible|r!")
		ns.optionChecks.shPrim1Opt:SetChecked(false)
		ns.updateData();
	end
end

function ns.prim2Toggle()
	-- true for bars displayed
	if shSettings.options.shPrim2 == false then
		shSettings.options.shPrim2 = true
		ChatFrame1:AddMessage("Second Primary Bar |cff00ff00visible|r!")
		ns.optionChecks.shPrim2Opt:SetChecked(false)
		ns.updateData();
	elseif shSettings.options.shPrim2 == true then
		shSettings.options.shPrim2 = false
		ChatFrame1:AddMessage("Second Primary Bar |cffff0000hidden|r!")
		ns.optionChecks.shPrim2Opt:SetChecked(true)
		ns.updateData();
	end
end

function ns.archToggle()
	-- true for bars displayed
	if shSettings.options.shArch == false then
		shSettings.options.shArch = true
		ChatFrame1:AddMessage("Archaeology Bar |cff00ff00visible|r!")
		ns.optionChecks.shArchOpt:SetChecked(false)
		ns.updateData();
	elseif shSettings.options.shArch == true then
		shSettings.options.shArch = false
		ChatFrame1:AddMessage("Archaeology Bar |cffff0000hidden|r!")
		ns.optionChecks.shArchOpt:SetChecked(true)
		ns.updateData();
	end
end

function ns.fishToggle()
	-- true for bars displayed
	if shSettings.options.shFish == false then
		shSettings.options.shFish = true
		ChatFrame1:AddMessage("Fishing Bar |cff00ff00visible|r!")
		ns.optionChecks.shFishOpt:SetChecked(false)
		ns.updateData();
	elseif shSettings.options.shFish == true then
		shSettings.options.shFish = false
		ChatFrame1:AddMessage("Fishing Bar |cffff0000hidden|r!")
		ns.optionChecks.shFishOpt:SetChecked(true)
		ns.updateData();
	end
end

function ns.cookToggle()
	-- true for bars displayed
	if shSettings.options.shCook == false then
		shSettings.options.shCook = true
		ChatFrame1:AddMessage("Cooking Bar |cff00ff00visible|r!")
		ns.optionChecks.shCookOpt:SetChecked(false)
		ns.updateData();
	elseif shSettings.options.shCook == true then
		shSettings.options.shCook = false
		ChatFrame1:AddMessage("Cooking Bar |cffff0000hidden|r!")
		ns.optionChecks.shCookOpt:SetChecked(true)
		ns.updateData();
	end
end

function ns.revToggle()
	if shSettings.options.shRev == true then
		shSettings.options.shRev = false
		ChatFrame1:AddMessage("Skill Helper set to Left aligned.")
		ns.updateData();
	else
		shSettings.options.shRev = true
		ChatFrame1:AddMessage("Skill Helper set to Right aligned.")
		ns.updateData();
	end
end

function ns.layoutToggle()
	if shSettings.options.shNewLayout == true then
		shSettings.options.shNewLayout = false
		ChatFrame1:AddMessage("Skill Helper set to Old Layout. Your UI needs a Reload.")
	else
		shSettings.options.shNewLayout = true
		ChatFrame1:AddMessage("Skill Helper set to New Layout. Your UI needs a Reload.")
	end
end

function ns.locker()
	-- Remember shLock is backwards. true for unlocked and false for locked
	if shSettings.options.shLock == true then
		shSettings.options.shLock = false
		ns.lockButton:SetChecked(false)
		ns.frame:EnableMouse(false)
		ChatFrame1:AddMessage("Skill Helper |cffff0000locked|r!")
	elseif shSettings.options.shLock == false then
		shSettings.options.shLock = true
		ns.lockButton:SetChecked(true)
		ns.frame:EnableMouse(true)
		ChatFrame1:AddMessage("Skill Helper |cff00ff00unlocked|r!")
	end
end

function ns.reset()
	shSettings = ns.svCheck(ns.defaults, nil)
	ns.frame:ClearAllPoints()
	ns.frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
	ChatFrame1:AddMessage("Skill Helper reset. Reload your UI to apply every setting.")
end

function ns.info()
	ChatFrame1:AddMessage(C_AddOns.GetAddOnMetadata("SkillHelper", "Title") .. " " .. C_AddOns.GetAddOnMetadata("SkillHelper", "Version"))
	ChatFrame1:AddMessage("Author: " .. C_AddOns.GetAddOnMetadata("SkillHelper", "Author"))
end
