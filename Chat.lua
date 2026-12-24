local _, PH = ...

local KEY_WORDS = { ['!key'] = true, ['!keys'] = true }
local GROUP_CHATS = { PARTY = true, RAID = true, INSTANCE_CHAT = true }

local magePortals = {}
for _, city in ipairs(PH.MageCities) do
	if city.portalID then magePortals[city.portalID] = city.name end
end

local function GroupNames()
	local names = {}
	local unit = IsInRaid() and 'raid' or 'party'
	for number = 1, GetNumGroupMembers() do
		local name = PH.FullName(unit .. number)
		if name then names[name] = true end
	end
	return names
end

function PH.PrintKeys()
	local toParty = IsInGroup() and not C_ChatInfo.InChatMessagingLockdown()

	local function Say(text)
		if toParty then C_ChatInfo.SendChatMessage(text, 'PARTY') else print(text) end
	end

	local myName = UnitName('player')
	local level, dungeon = PH.OwnKey()
	Say('PortalHub - Party Keys:')
	Say(level and ('%s: +%d %s'):format(myName, level, dungeon) or myName .. ': No key')

	local inGroup = GroupNames()
	for name, key in pairs(PH.partyKeys) do
		if inGroup[name] and name ~= myName then Say(('%s: +%d %s'):format(name, key.level, key.dungeon)) end
	end
end

local watcher = CreateFrame('Frame')
watcher:SetScript('OnEvent', function(_, _, _, _, spellID)
	local city = magePortals[spellID]
	if not city or not IsInGroup() or C_ChatInfo.InChatMessagingLockdown() then return end
	C_ChatInfo.SendChatMessage('Portal: ' .. city, IsInRaid() and 'RAID' or 'PARTY')
end)

function PH.WatchMagePortals()
	watcher:UnregisterAllEvents()
	if PortalHubDB.announce and select(2, UnitClass('player')) == 'MAGE' then
		watcher:RegisterUnitEvent('UNIT_SPELLCAST_SUCCEEDED', 'player')
	end
end

hooksecurefunc(C_ChatInfo, 'SendChatMessage', function(text, chat)
	-- a frame later, so your own line shows up before the answer
	if GROUP_CHATS[chat] and KEY_WORDS[text:lower()] then C_Timer.After(0, PH.PrintKeys) end
end)

SLASH_PORTALHUBKEYS1 = '/keys'
SLASH_PORTALHUBKEYS2 = '/key'
SlashCmdList.PORTALHUBKEYS = PH.PrintKeys
