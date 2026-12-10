-- Title: Skill Helper
-- Author: JerichoHM, LownIgnitus
-- Desc: Profession data, skill caps and backdrop styles shared by the other files

local addonName, ns = ...

-- Profession data, keyed by "_" .. skillLine (the ID GetProfessionInfo returns)
ns.skillNames = { 
				["_165"] = {
					["enName"] = "Leatherworking",
					["Icon"] = "inv_misc_armorkit_17",
					["IconID"] = 133611,
				},
				["_164"] = {
					["enName"] = "Blacksmithing",
					["Icon"] = "trade_blacksmithing",
					["IconID"] = 136241,
				},
				["_171"] = {
					["enName"] = "Alchemy",
					["Icon"] = "trade_alchemy",
					["IconID"] = 136240,
				},
				["_182"] = {
					["enName"] = "Herbalism",
					["skill"] = "Herb Gathering",
					["Icon"] = "spell_nature_naturetouchgrow",
					["IconID"] = 136065,
					["Spells"] = {
						["Name"] = "Herbalism Journal",
						["ID"] = 193290,
						["Icon"] = "inv_misc_bag_18",
						["IconID"] = 133651,
					},
				},
				["_185"] = {
					["enName"] = "Cooking",
					["Icon"] = "inv_misc_food_15",
					["IconID"] = 133971,
					["Spells"] = {
						["Name"] = "Cooking Fire",
						["ID"] = 818,
						["Icon"] = "spell_fire_fire",
						["IconID"] = 135805,
					},
				},
				["_186"] = {
					["enName"] = "Mining",
					["Icon"] = "trade_mining",
					["IconID"] = 136248,
					["Spells"] = {
						["Name"] = "Mining Journal",
						["ID"] = 2656,
						["Icon"] = "spell_fire_flameblades",
						["IconID"] = 135811,
					},
				},
				["_197"] = {
					["enName"] = "Tailoring",
					["Icon"] = "trade_tailoring",
					["IconID"] = 136249,
				},
				["_202"] = {
					["enName"] = "Engineering",
					["Icon"] = "trade_engineering",
					["IconID"] = 136243,
				},
				["_333"] = {
					["enName"] = "Enchanting",
					["Icon"] = "trade_engraving",
					["IconID"] = 136244,
					["Spells"] = {
						["Name"] = "Disenchant",
						["ID"] = 13262,
						["Icon"] = "inv_enchant_disenchant",
						["IconID"] = 132853,
					},
				},
				["_356"] = {
					["enName"] = "Fishing",
					["Icon"] = "trade_fishing",
					["IconID"] = 136245,
					["Spells"] = {
						["Name"] = "Fishing Journal",
						["ID"] = 271990,
						["Icon"] = "achievement_profession_fishing_northrendangler",
						["IconID"] = 236574,
					},
				},
				["_393"] = {
					["enName"] = "Skinning",
					["Icon"] = "inv_misc_pelt_wolf_01",
					["IconID"] = 134366,
					["Spells"] = {
						["Name"] = "Skinning Journal",
						["ID"] = 194174,
						["Icon"] = "inv_misc_skinningknife",
						["IconID"] = 463557,
					},
				},
				["_755"] = {
					["enName"] = "Jewelcrafting",
					["Icon"] = "inv_misc_gem_01",
					["IconID"] = 134071,
					["Spells"] = {
						["Name"] = "Prospecting",
						["ID"] = 31252,
						["Icon"] = "inv_misc_gem_bloodgem_01",
						["IconID"] = 134081,
					},
				},
				["_773"] = {
					["enName"] = "Inscription",
					["Icon"] = "inv_inscription_tradeskill01",
					["IconID"] = 237171,
					["Spells"] = {
						["Name"] = "Milling",
						["ID"] = 51005,
						["Icon"] = "ability_miling",
						["IconID"] = 236229,
					},
				},
				["_794"] = {
					["enName"] = "Archaeology",
					["Icon"] = "trade_archaeology",
					["IconID"] = 441139,
					["Spells"] = {
						["Name"] = "Survey",
						["ID"] = 80451,
						["Icon"] = "inv_misc_shovel_01",
						["IconID"] = 134435,
					},
				}				
			}

-- Expansion tier skill lines of Cooking and Fishing, newest first, keyed
-- by profession (185 Cooking, 356 Fishing). The game's tier list,
-- C_TradeSkillUI.GetAllProfessionTradeSkillLines(), leaves these two
-- out, though it lists the tiers of every other profession. IDs from
-- warcraft.wiki.gg TradeSkillLineID, checked in game by name, parent
-- and expansion on 2026-12-10. Each new expansion adds one ID at the top
-- of each list. The BfA IDs are lower than Legion's, so keep this
-- order rather than sorting.
ns.tierIDs = {
	-- Midnight, Khaz Algar, Dragon Isles, Shadowlands, BfA, Legion,
	-- Draenor, Pandaria, Cataclysm, Northrend, Outland, Classic
	[185] = { 2908, 2873, 2824, 2752, 2541, 2542, 2543, 2544, 2545, 2546, 2547, 2548 },
	[356] = { 2911, 2876, 2826, 2754, 2585, 2586, 2587, 2588, 2589, 2590, 2591, 2592 },
}

ns.skillCaps = {
	["SKILLCAP"] = 0,
	["classicCap"] = 300,
	["bcNRCataMopCap"] = 75,
	["archCap"] = 150,
	["wodLegionCap"] = 150,
	["bfa"] = 175,
	["slFish"] = 200,
	["slGather"] = 150,
	["slAlch"] = 175,
	["slCraft"] = 100,
	["slCook"] = 75,
	["twwCap"] = 100,
}

ns.frameBG = { bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background.blp", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border.blp", tile = true, tileSize = 32, edgeSize = 16, insets = {left = 3, right = 3, top = 3, bottom = 3}}
ns.barBG = { bgFile = "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar", edgeFile = nil, tile = false, tileSize = 32, edgeSize = 0, insets = {left = 0, right = 0, top = 0, bottom = 0}}
