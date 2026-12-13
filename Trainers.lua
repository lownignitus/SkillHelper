-- Title: Skill Helper
-- Author: JerichoHM, LownIgnitus
-- Desc: Where each profession's expansion tiers are trained, for the
-- tier menu's waypoint

local addonName, ns = ...

-- Profession trainers, by profession (the skillLine GetProfessionInfo
-- returns) and tier slot: the tier's place counted from the oldest, 1
-- Classic to 12 Midnight, so the table needs no tier IDs and reads the
-- same in every language. Battle for Azeroth is slot 8 for both
-- factions: Kul Tiran for the Alliance, Zandalari for the Horde. Each
-- trainer is its uiMapID, its x and y in percent on that map (as /way
-- uses), its name, and the faction it serves, when only one. side marks
-- the Shattrath trainers only the Aldor or only the Scryers use. The
-- first trainer a player can use is the one the waypoint goes to.
--
-- Compiled 2026-12-10 from guide sites and wikis; not every spot has
-- been checked in game, and some coordinates are whole numbers. Map IDs
-- checked in game 2026-12-12. Classic and Cataclysm list only Stormwind
-- and Orgrimmar, the capitals confirmed to teach both. Tiers with no
-- trainer listed have no waypoint. Sources, by city:
--   Boralus: a BfA engineering guide, thegamer.com, warcraft.wiki.gg,
--     wow-professions.com, wowhead.com
--   Dalaran (Broken Isles): warcraft.wiki.gg
--   Dalaran (Northrend): warcraft.wiki.gg
--   Dazar'alor: a BfA engineering guide, thegamer.com,
--     warcraft.wiki.gg, wow-professions.com, wowhead.com
--   Dornogal: method.gg, warcraft.wiki.gg
--   Halfhill (Valley of the Four Winds): warcraft.wiki.gg
--   Orgrimmar: warcraft.wiki.gg
--   Oribos: thegamer.com, warcraft.wiki.gg, wowhead.com
--   Shattrath City: warcraft.wiki.gg
--   Shrine of Seven Stars / Two Moons: warcraft.wiki.gg
--   Silvermoon City (Midnight): method.gg
--   Stormshield / Warspear (Ashran): warcraft.wiki.gg
--   Stormwind City: warcraft.wiki.gg
--   Valdrakken: gamepur.com, thegamer.com, warcraft.wiki.gg
local A, H = "Alliance", "Horde"
ns.trainers = {
	[171] = { -- Alchemy
		[1] = { -- Classic
			{ map = 84, x = 55.6, y = 85.9, name = "Lilyssia Nightbreeze", faction = A },
			{ map = 85, x = 55.66, y = 45.78, name = "Yelmak", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 45.6, y = 20.3, name = "Lorokeem" },
			{ map = 111, x = 39.2, y = 29.3, name = "Alchemist Kanhu", side = "aldor" },
			{ map = 111, x = 38.6, y = 71.6, name = "Aelthin", side = "scryer" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 42.5, y = 32.1, name = "Linzy Blackbolt" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 55.6, y = 85.9, name = "Lilyssia Nightbreeze", faction = A },
			{ map = 85, x = 55.66, y = 45.78, name = "Yelmak", faction = H },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 74, y = 6, name = "Elric Whalgrene", faction = A },
			{ map = 1165, x = 42, y = 38, name = "Clever Kumali", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 39.2, y = 40.4, name = "Elixirist Au'pyr" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 36, y = 71, name = "Conflago" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 47.4, y = 70.6, name = "Tarig" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 46.98, y = 52.07, name = "Camberon" },
		},
	},
	[164] = { -- Blacksmithing
		[1] = { -- Classic
			{ map = 84, x = 63.8, y = 37.2, name = "Therum Deepforge", faction = A },
			{ map = 85, x = 75.6, y = 34.6, name = "Saru Steelfury", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 69.2, y = 44.8, name = "Kradu Grimblade" },
			{ map = 111, x = 37.5, y = 30.4, name = "Onodo" },
			{ map = 111, x = 43.4, y = 64.9, name = "Barien" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 45.5, y = 28, name = "Alard Schmied" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 63.8, y = 37.2, name = "Therum Deepforge", faction = A },
			{ map = 85, x = 75.6, y = 34.6, name = "Saru Steelfury", faction = H },
		},
		[5] = { -- Pandaria
			{ map = 393, x = 71.6, y = 50.6, name = "Cullen Hammerbrow", faction = A },
			{ map = 392, x = 25.8, y = 45.7, name = "Jorunga Stonehoof", faction = H },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 73, y = 8, name = "Grix \"Ironfists\" Barlow", faction = A },
			{ map = 1165, x = 43, y = 38, name = "Forgemaster Zak'aal", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 40, y = 31, name = "Smith Au'berk" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 37.2, y = 47.2, name = "Metalshaper Kuroko" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 49.1, y = 63.5, name = "Darean" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 43.87, y = 51.77, name = "Bemarrin" },
		},
	},
	[333] = { -- Enchanting
		[1] = { -- Classic
			{ map = 84, x = 53, y = 74.3, name = "Lucan Cordell", faction = A },
			{ map = 85, x = 53.4, y = 49.5, name = "Godan", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 36.4, y = 44, name = "Zurii", side = "aldor" },
			{ map = 111, x = 55.5, y = 74.5, name = "Enchantress Andiala", side = "scryer" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 39.1, y = 40.5, name = "Enchanter Nalthanis" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 53, y = 74.3, name = "Lucan Cordell", faction = A },
			{ map = 85, x = 53.4, y = 49.5, name = "Godan", faction = H },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 74, y = 11, name = "Emily Fairweather", faction = A },
			{ map = 1165, x = 47, y = 35, name = "Enchantress Quinni", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 48, y = 29, name = "Imbuer Au'vresh" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 30, y = 61, name = "Soragosa" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 52.5, y = 71.2, name = "Nagad" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 47.9, y = 53.76, name = "Dolothos" },
		},
	},
	[202] = { -- Engineering
		[1] = { -- Classic
			{ map = 84, x = 63.2, y = 31.5, name = "Lilliam Sparkspindle", faction = A },
			{ map = 85, x = 56.8, y = 56.4, name = "Roxxik", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 38.1, y = 32, name = "Technician Mihila", side = "aldor" },
			{ map = 111, x = 44.1, y = 65, name = "Engineer Sinbei", side = "scryer" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 39, y = 27, name = "Timofey Oshenko" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 63.2, y = 31.5, name = "Lilliam Sparkspindle", faction = A },
			{ map = 85, x = 56.8, y = 56.4, name = "Roxxik", faction = H },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 77.64, y = 14.32, name = "Layla Evenkeel", faction = A },
			{ map = 1165, x = 45, y = 40.6, name = "Shuga Blastcaps", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 36.1, y = 44.6, name = "Machinist Au'gur" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 42, y = 48, name = "Clinkyclick Shatterboom" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 49.1, y = 56.1, name = "Thermalseer Arhdas" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 43.36, y = 54.35, name = "Danwe" },
		},
	},
	[182] = { -- Herbalism
		[1] = { -- Classic
			{ map = 84, x = 54.5, y = 84, name = "Tannysa", faction = A },
			{ map = 85, x = 54.9, y = 50.5, name = "Muraga", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 38.1, y = 30, name = "Jijia", side = "aldor" },
			{ map = 111, x = 38.4, y = 71.3, name = "Botanist Alaenra", side = "scryer" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 43.7, y = 34.8, name = "Dorothy Egan" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 54.5, y = 84, name = "Tannysa", faction = A },
			{ map = 85, x = 54.9, y = 50.5, name = "Muraga", faction = H },
		},
		[6] = { -- Draenor
			{ map = 622, x = 37.6, y = 70, name = "Jie Wildblossom", faction = A },
			{ map = 624, x = 62.2, y = 30.6, name = "Anthony Allain", faction = H },
		},
		[7] = { -- Legion
			{ map = 627, x = 42.6, y = 34.2, name = "Lianna Tai" },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 71.5, y = 4.9, name = "Declan Senal", faction = A },
			{ map = 1165, x = 42.2, y = 35.6, name = "Jahden Fla", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 39.8, y = 38.6, name = "Selector Au'mar" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 37, y = 67, name = "Agrikus" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 45.2, y = 69.6, name = "Akdan" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 48.24, y = 51.5, name = "Botanist Nathera" },
		},
	},
	[773] = { -- Inscription
		[1] = { -- Classic
			{ map = 84, x = 49.8, y = 74.7, name = "Catarina Stanford", faction = A },
			{ map = 85, x = 55, y = 56, name = "Nerog", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 36.5, y = 44.4, name = "Recorder Lidio", side = "aldor" },
			{ map = 111, x = 56.6, y = 74.6, name = "Scribe Lanloer", side = "scryer" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 42.4, y = 37.5, name = "Professor Pallin" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 49.8, y = 74.7, name = "Catarina Stanford", faction = A },
			{ map = 85, x = 55, y = 56, name = "Nerog", faction = H },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 73.4, y = 6.33, name = "Zooey Inksprocket", faction = A },
			{ map = 1165, x = 42.3, y = 39.6, name = "Chronicler Grazzul", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 35.5, y = 35.8, name = "Scribe Au'tehshi" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 38, y = 73, name = "Talendara" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 48.6, y = 71.2, name = "Brrigan" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 46.81, y = 51.73, name = "Zantasia" },
		},
	},
	[755] = { -- Jewelcrafting
		[1] = { -- Classic
			{ map = 84, x = 63.6, y = 61.6, name = "Theresa Denman", faction = A },
			{ map = 85, x = 72.5, y = 34.3, name = "Lugrah", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 35.7, y = 20.5, name = "Hamanar", side = "aldor" },
			{ map = 111, x = 58.1, y = 75, name = "Kirembri Silvermane", side = "scryer" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 40.5, y = 35.2, name = "Timothy Jones" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 63.6, y = 61.6, name = "Theresa Denman", faction = A },
			{ map = 85, x = 72.5, y = 34.3, name = "Lugrah", faction = H },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 74, y = 10, name = "Samuel D. Colton III", faction = A },
			{ map = 1165, x = 46, y = 37, name = "Seshuli", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 36, y = 42.8, name = "Appraiser Au'vesk" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 40, y = 61, name = "Tuluradormi" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 49.7, y = 71.2, name = "Makir" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 48.13, y = 55, name = "Amin" },
		},
	},
	[165] = { -- Leatherworking
		[1] = { -- Classic
			{ map = 84, x = 71, y = 62, name = "Simon Tanner", faction = A },
			{ map = 85, x = 62, y = 45, name = "Karolek", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 67, y = 68, name = "Darmari" },
			{ map = 111, x = 37.6, y = 28.6, name = "Korim", side = "aldor" },
			{ map = 111, x = 41.8, y = 63.8, name = "Daenril", side = "scryer" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 36, y = 29, name = "Namha Moonwater" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 71, y = 62, name = "Simon Tanner", faction = A },
			{ map = 85, x = 62, y = 45, name = "Karolek", faction = H },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 75.5, y = 12.6, name = "Cassandra Brennor", faction = A },
			{ map = 1165, x = 44, y = 34.6, name = "Xanjo", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 42.6, y = 25.4, name = "Tanner Au'qil" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 28.8, y = 61.6, name = "Hideshaper Koruz" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 54.6, y = 58, name = "Marbb" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 43.21, y = 55.79, name = "Talmar" },
		},
	},
	[186] = { -- Mining
		[1] = { -- Classic
			{ map = 84, x = 59.2, y = 37.7, name = "Gelman Stonehand", faction = A },
			{ map = 85, x = 73.1, y = 26.5, name = "Makaru", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 36, y = 48.5, name = "Fono" },
			{ map = 111, x = 58.8, y = 75.2, name = "Hanlir" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 41.5, y = 26, name = "Jedidiah Handers" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 59.2, y = 37.7, name = "Gelman Stonehand", faction = A },
			{ map = 85, x = 73.1, y = 26.5, name = "Makaru", faction = H },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 75, y = 7, name = "Myra Cabot", faction = A },
			{ map = 1165, x = 43, y = 38, name = "Secott the Goldsmith", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 39.9, y = 32, name = "Excavationist Au'fer" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 39, y = 51, name = "Sekita the Burrower" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 52.5, y = 52.7 },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 42.68, y = 52.84, name = "Belil" },
		},
	},
	[393] = { -- Skinning
		[1] = { -- Classic
			{ map = 84, x = 72, y = 62, name = "Maris Granger", faction = A },
			{ map = 85, x = 61, y = 54.6, name = "Thuwd", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 63.6, y = 66, name = "Seymour" },
			{ map = 111, x = 37.6, y = 27.8, name = "Dremm", side = "aldor" },
			{ map = 111, x = 40.8, y = 63.4, name = "Irduil", side = "scryer" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 35.7, y = 28.8, name = "Derik Marks" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 72, y = 62, name = "Maris Granger", faction = A },
			{ map = 85, x = 61, y = 54.6, name = "Thuwd", faction = H },
		},
		[6] = { -- Draenor
			{ map = 622, x = 51.8, y = 42.6, name = "Rangari Laandon", faction = A },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 75, y = 13, name = "Camilla Darksky", faction = A },
			{ map = 1165, x = 43, y = 34, name = "Rana the Cutta", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 42, y = 27, name = "Flayer Au'khem" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 28, y = 60, name = "Ralathor the Rugged" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 54.6, y = 58, name = "Ginnad" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 43.27, y = 55.59, name = "Tyn" },
		},
	},
	[197] = { -- Tailoring
		[1] = { -- Classic
			{ map = 84, x = 53.2, y = 81.4, name = "Georgio Bolero", faction = A },
			{ map = 85, x = 63.5, y = 50, name = "Magar", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 37.7, y = 27, name = "Weaver Aoa", side = "aldor" },
			{ map = 111, x = 41.4, y = 63.5, name = "Miralisse", side = "scryer" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 36.5, y = 33.5, name = "Charles Worth" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 53.2, y = 81.4, name = "Georgio Bolero", faction = A },
			{ map = 85, x = 63.5, y = 50, name = "Magar", faction = H },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 76, y = 11, name = "Daniel Brineweaver", faction = A },
			{ map = 1165, x = 44, y = 33, name = "Pin'jin the Patient", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 43.2, y = 31.5, name = "Stitcher Au'phes" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 32, y = 67, name = "Threadfinder Pax" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 54.8, y = 63.6, name = "Kotag" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 48.2, y = 54.01, name = "Galana" },
		},
	},
	[185] = { -- Cooking
		[1] = { -- Classic
			{ map = 84, x = 77.2, y = 53.2, name = "Stephen Ryback", faction = A },
			{ map = 85, x = 56.2, y = 51.6, name = "Arugi", faction = H },
		},
		[2] = { -- Outland
			{ map = 111, x = 63.5, y = 68.6, name = "Jack Trapper" },
		},
		[3] = { -- Northrend
			{ map = 125, x = 41.5, y = 64.6, name = "Katherine Lee", faction = A },
			{ map = 125, x = 70, y = 39, name = "Awilo Lon'gomba", faction = H },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 77.2, y = 53.2, name = "Stephen Ryback", faction = A },
			{ map = 85, x = 56.2, y = 51.6, name = "Arugi", faction = H },
		},
		[5] = { -- Pandaria
			{ map = 376, x = 53.6, y = 51.2, name = "Sungshin Ironpaw" },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 71.2, y = 10.8, name = "\"Cap'n\" Byron Mehlsack", faction = A },
			{ map = 1165, x = 29.6, y = 46.4, name = "T'sarah the Royal Chef", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 46.2, y = 25.6, name = "Chef Au'krut" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 44.3, y = 45.6, name = "Athodas" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 56.37, y = 69.88, name = "Sylann" },
		},
	},
	[356] = { -- Fishing
		[1] = { -- Classic
			{ map = 84, x = 55.1, y = 69.5, name = "Arnold Leland", faction = A },
			{ map = 85, x = 66.6, y = 41.6, name = "Lumak", faction = H },
		},
		[3] = { -- Northrend
			{ map = 125, x = 52.8, y = 64.9, name = "Marcia Chase" },
		},
		[4] = { -- Cataclysm
			{ map = 84, x = 55.1, y = 69.5, name = "Arnold Leland", faction = A },
			{ map = 85, x = 66.6, y = 41.6, name = "Lumak", faction = H },
		},
		[6] = { -- Draenor
			{ map = 622, x = 55.6, y = 77.8, name = "Austin Windmill", faction = A },
			{ map = 624, x = 69.6, y = 16.6, name = "Brix Rocketcast", faction = H },
		},
		[7] = { -- Legion
			{ map = 627, x = 52.6, y = 65.6, name = "Marcia Chase" },
		},
		[8] = { -- Battle for Azeroth
			{ map = 1161, x = 74.2, y = 5.7, name = "Alan Goyle", faction = A },
			{ map = 1165, x = 50.6, y = 23.2, name = "Silent Tali", faction = H },
		},
		[9] = { -- Shadowlands
			{ map = 1670, x = 47.6, y = 24, name = "Retriever Au'prin" },
		},
		[10] = { -- Dragon Isles
			{ map = 2112, x = 44, y = 74, name = "Toklo" },
		},
		[11] = { -- Khaz Algar
			{ map = 2339, x = 50.5, y = 27.2, name = "Drokar" },
		},
		[12] = { -- Midnight
			{ map = 2393, x = 44.69, y = 60.49, name = "Drathen" },
		},
	},
}
