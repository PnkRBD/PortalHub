local _, PH = ...

local MOST_RECENTS = 10
local QUESTION_MARK = 134400

-- every tab file puts itself in here
PH.Tabs = {}

function PH.Throttle(delay, Action)
	local waiting = false

	local function Run()
		waiting = false
		Action()
	end

	return function()
		if waiting then return end

		waiting = true
		C_Timer.After(delay, Run)
	end
end

-- the id back if you know it, nothing if you don't
function PH.KnownSpell(spellID)
	return spellID and C_SpellBook.IsSpellKnown(spellID) and spellID or nil
end

-- some dungeons got a second teleport later, some have one per faction
function PH.PortalSpell(portal)
	if portal.hordeSpellID and UnitFactionGroup('player') == 'Horde' then return portal.hordeSpellID end
	if not portal.spellIDs then return portal.spellID end

	local inClient
	for _, spellID in ipairs(portal.spellIDs) do
		if C_SpellBook.IsSpellKnown(spellID) then return spellID end
		if not inClient and C_Spell.GetSpellName(spellID) then inClient = spellID end
	end
	return inClient
end

-- the list can be ahead of the game, so drop what this client doesn't have yet
function PH.AvailablePortals(portals)
	return tFilter(portals, function(portal)
		local spellID = PH.PortalSpell(portal)
		return spellID and C_Spell.GetSpellName(spellID)
	end, true)
end

-- every portal once, seasons repeat what the expansions already have
function PH.AllPortals()
	local all, seen = {}, {}
	for _, group in ipairs(PH.PortalGroups) do
		for _, portal in ipairs(PH.AvailablePortals(group.portals)) do
			local spellID = PH.PortalSpell(portal)
			if not seen[spellID] then
				seen[spellID] = true
				all[#all + 1] = portal
			end
		end
	end
	return all
end

-- newest season this client knows goes on top, older ones right under it
function PH.AddSeasons()
	local current = 1
	while PH.Seasons[current].gateSpellID and not C_Spell.GetSpellName(PH.Seasons[current].gateSpellID) do
		current = current + 1
	end

	for index = current, #PH.Seasons do
		local season = PH.Seasons[index]
		local name = index == current and 'Current Season' or season.name
		table.insert(PH.PortalGroups, index - current + 1, { name = name, portals = season.portals })
	end
end

-- starred ones first, then by name
function PH.FilterAndSort(entries, text)
	local wanted = text:lower()
	local favorites = PortalHubDB.favorites
	local found = tFilter(entries, function(entry) return entry.name:lower():find(wanted, 1, true) end, true)
	table.sort(found, function(first, second)
		if favorites[first.star] ~= favorites[second.star] then return favorites[first.star] == true end
		return first.name < second.name
	end)
	return found
end

function PH.EntryIcon(entry)
	if entry.action == 'spell' then return C_Spell.GetSpellTexture(entry.id) end
	return C_Item.GetItemIconByID(entry.id) or QUESTION_MARK
end

function PH.ToggleFavorite(id)
	PortalHubDB.favorites[id] = not PortalHubDB.favorites[id] or nil
end

function PH.RecordUse(entry, id)
	if PH.NewEntries[id] then PortalHubDB.usedNew[id] = true end

	local recents = PortalHubDB.recents
	for index = #recents, 1, -1 do
		if recents[index].id == id then table.remove(recents, index) end
	end
	table.insert(recents, 1, { id = id, name = entry.name, action = entry.action, tab = entry.tab })
	recents[MOST_RECENTS + 1] = nil
end

-- two people in the group can have the same name, the realm tells them apart
function PH.FullName(unit)
	local name, realm = UnitName(unit)
	return realm and realm ~= '' and name .. '-' .. realm or name
end

function PH.OwnKey()
	local mapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
	local dungeon = mapID and C_ChallengeMode.GetMapUIInfo(mapID)
	if dungeon then return C_MythicPlus.GetOwnedKeystoneLevel(), dungeon end
end
