local _, PH = ...

-- newest first. gateSpellID is any new teleport from that season, if the client
-- doesn't know the spell the season isn't out there yet
PH.Seasons = {
	{
		name = 'Season 2',
		gateSpellID = 1286812,
		portals = {
			{ name = 'Altar of Fangs', spellID = 1286812 },
			{ name = 'Murder Row', spellID = 1286809 },
			{ name = 'Den of Nalorakk', spellID = 1286807 },
			{ name = 'The Blinding Vale', spellID = 1286801 },
			{ name = 'Voidscar Arena', spellID = 1286804 },
			{ name = "Kings' Rest", spellID = 1286831 },
			{ name = 'Temple of Sethraliss', spellID = 1286828 },
			{ name = 'Ruby Life Pools', spellID = 393256 },
		},
	},
	{
		name = 'Season 1',
		portals = {
			{ name = "Magisters' Terrace", spellID = 1254572 },
			{ name = 'Maisara Caverns', spellID = 1254559 },
			{ name = 'Nexus-Point Xenas', spellID = 1254563 },
			{ name = 'Windrunner Spire', spellID = 1254400 },
			{ name = "Algeth'ar Academy", spellID = 393273 },
			{ name = 'Pit of Saron', spellID = 1254555 },
			{ name = 'Seat of the Triumvirate', spellID = 1254551 },
			{ name = 'Skyreach', spellIDs = { 159898, 1254557 } },
		},
	},
}

-- the drop-down shows them in this order, the seasons get added on top at login
-- keys are the challenge maps, some dungeons are cut in two for those
PH.PortalGroups = {
	{
		name = 'Midnight',
		portals = {
			{ name = 'Windrunner Spire', spellID = 1254400, keys = { 557 } },
			{ name = 'Maisara Caverns', spellID = 1254559, keys = { 560 } },
			{ name = "Magisters' Terrace", spellID = 1254572, keys = { 558 } },
			{ name = 'Nexus-Point Xenas', spellID = 1254563, keys = { 559 } },
			{ name = 'Murder Row', spellID = 1286809, keys = { 587 } },
			{ name = 'Den of Nalorakk', spellID = 1286807, keys = { 586 } },
			{ name = 'The Blinding Vale', spellID = 1286801, keys = { 584 } },
			{ name = 'Voidscar Arena', spellID = 1286804, keys = { 585 } },
			{ name = 'Altar of Fangs', spellID = 1286812, keys = { 588 } },
		},
	},
	{
		name = 'War Within',
		portals = {
			{ name = 'City of Threads', spellID = 445416, keys = { 502 } },
			{ name = 'Ara-Kara, City of Echoes', spellID = 445417, keys = { 503 } },
			{ name = 'Stonevault', spellID = 445269, keys = { 501 } },
			{ name = 'Dawnbreaker', spellID = 445414, keys = { 505 } },
			{ name = 'The Rookery', spellID = 445443, keys = { 500 } },
			{ name = 'Darkflame Cleft', spellID = 445441, keys = { 504 } },
			{ name = 'Cinderbrew Meadery', spellID = 445440, keys = { 506 } },
			{ name = 'Priory of the Sacred Flame', spellID = 445444, keys = { 499 } },
			{ name = 'Operation: Floodgate', spellID = 1216786, keys = { 525 } },
			{ name = "Eco-Dome Al'dani", spellID = 1237215, keys = { 542 } },
		},
	},
	{
		name = 'Dragonflight',
		portals = {
			{ name = 'Ruby Life Pools', spellID = 393256, keys = { 399 } },
			{ name = 'Nokhud Offensive', spellID = 393262, keys = { 400 } },
			{ name = 'Azure Vault', spellID = 393279, keys = { 401 } },
			{ name = "Algeth'ar Academy", spellID = 393273, keys = { 402 } },
			{ name = 'Uldaman', spellID = 393222, keys = { 403 } },
			{ name = 'Neltharus', spellID = 393276, keys = { 404 } },
			{ name = 'Brackenhide Hollow', spellID = 393267, keys = { 405 } },
			{ name = 'Halls of Infusion', spellID = 393283, keys = { 406 } },
			{ name = 'Dawn of the Infinite', spellID = 424197, keys = { 463, 464 } },
		},
	},
	{
		name = 'Shadowlands',
		portals = {
			{ name = 'The Necrotic Wake', spellID = 354462, keys = { 376 } },
			{ name = 'Plaguefall', spellID = 354463, keys = { 379 } },
			{ name = 'Mists of Tirna Scithe', spellID = 354464, keys = { 375 } },
			{ name = 'Halls of Atonement', spellID = 354465, keys = { 378 } },
			{ name = 'Spires of Ascension', spellID = 354466, keys = { 381 } },
			{ name = 'Theater of Pain', spellID = 354467, keys = { 382 } },
			{ name = 'De Other Side', spellID = 354468, keys = { 377 } },
			{ name = 'Sanguine Depths', spellID = 354469, keys = { 380 } },
			{ name = 'Tazavesh, the Veiled Market', spellID = 367416, keys = { 391, 392 } },
		},
	},
	{
		name = 'Battle for Azeroth',
		portals = {
			{ name = "Atal'Dazar", spellID = 424187, keys = { 244 } },
			{ name = 'Freehold', spellID = 410071, keys = { 245 } },
			{ name = 'Waycrest Manor', spellID = 424167, keys = { 248 } },
			{ name = 'The Underrot', spellID = 410074, keys = { 251 } },
			{ name = 'Mechagon', spellID = 373274, keys = { 369, 370 } },
			{ name = 'Siege of Boralus', spellID = 445418, hordeSpellID = 464256, keys = { 353 } },
			{ name = 'The MOTHERLODE!!', spellID = 467553, hordeSpellID = 467555, keys = { 247 } },
			{ name = "Kings' Rest", spellID = 1286831, keys = { 249 } },
			{ name = 'Temple of Sethraliss', spellID = 1286828, keys = { 250 } },
		},
	},
	{
		name = 'Legion',
		portals = {
			{ name = 'Darkheart Thicket', spellID = 424163, keys = { 198 } },
			{ name = 'Black Rook Hold', spellID = 424153, keys = { 199 } },
			{ name = 'Halls of Valor', spellID = 393764, keys = { 200 } },
			{ name = "Neltharion's Lair", spellID = 410078, keys = { 206 } },
			{ name = 'Court of Stars', spellID = 393766, keys = { 210 } },
			{ name = 'Karazhan', spellID = 373262, keys = { 227, 234 } },
			{ name = 'Seat of the Triumvirate', spellIDs = { 252631, 1254551 }, keys = { 239, 583 } },
		},
	},
	{
		name = 'Warlords of Draenor',
		portals = {
			{ name = 'Everbloom', spellID = 159901, keys = { 168 } },
			{ name = 'Bloodmaul Slag Mines', spellID = 159895, keys = { 163 } },
			{ name = 'Auchindoun', spellID = 159897, keys = { 164 } },
			{ name = 'Skyreach', spellIDs = { 159898, 1254557 }, keys = { 161 } },
			{ name = 'Upper Blackrock Spire', spellID = 159902, keys = { 167 } },
			{ name = 'Grimrail Depot', spellID = 159900, keys = { 166 } },
			{ name = 'Iron Docks', spellID = 159896, keys = { 169 } },
			{ name = 'Shadowmoon Burial Grounds', spellID = 159899, keys = { 165 } },
		},
	},
	{
		name = 'Mists of Pandaria',
		portals = {
			{ name = 'Siege of Niuzao', spellID = 131228, keys = { 59 } },
			{ name = 'Scholomance', spellID = 131232, keys = { 76 } },
			{ name = 'Scarlet Monastery', spellID = 131229, keys = { 78 } },
			{ name = 'Scarlet Halls', spellID = 131231, keys = { 77 } },
			{ name = 'Gate of the Setting Sun', spellID = 131225, keys = { 57 } },
			{ name = "Mogu'Shan Palace", spellID = 131222, keys = { 60 } },
			{ name = 'Shado-Pan Monastery', spellID = 131206, keys = { 58 } },
			{ name = 'Stormstout Brewery', spellID = 131205, keys = { 56 } },
			{ name = 'Temple of the Jade Serpent', spellID = 131204, keys = { 2 } },
		},
	},
	{
		name = 'Cataclysm',
		portals = {
			{ name = 'Vortex Pinnacle', spellID = 410080, keys = { 438 } },
			{ name = 'Throne of the Tides', spellID = 424142, keys = { 456 } },
			{ name = 'Grim Batol', spellID = 445424, keys = { 507 } },
		},
	},
	{
		name = 'Wrath of the Lich King',
		portals = {
			{ name = 'Pit of Saron', spellID = 1254555, keys = { 556 } },
		},
	},
	{
		name = 'Raids',
		portals = {
			{ name = 'Liberation of Undermine', spellID = 1226482 },
			{ name = 'Manaforge Omega', spellID = 1239155 },
			{ name = 'Vault of the Incarnates', spellID = 432254 },
			{ name = 'Aberrus, the Shadowed Crucible', spellID = 432257 },
			{ name = "Amirdrassil, the Dream's Hope", spellID = 432258 },
			{ name = 'Castle Nathria', spellID = 373190 },
			{ name = 'Sanctum of Domination', spellID = 373191 },
			{ name = 'Sepulcher of the First Ones', spellID = 373192 },
		},
	},
}
