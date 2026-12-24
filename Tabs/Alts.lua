local _, PH = ...

local function MyName() return UnitName('player') .. '-' .. GetRealmName() end

local function SaveMyKey()
	local _, class = UnitClass('player')
	local score = C_PlayerInfo.GetPlayerMythicPlusRatingSummary('player')
	local level, dungeon = PH.OwnKey()
	PortalHubDB.altKeys[MyName()] = {
		name = UnitName('player'),
		realm = GetRealmName(),
		class = class,
		rating = score and score.currentSeasonScore or 0,
		keyLevel = level,
		keyName = dungeon,
		keyReset = level and GetServerTime() + C_DateAndTime.GetSecondsUntilWeeklyReset(),
	}
end

local SaveSoon = PH.Throttle(1, SaveMyKey)
local watcher = CreateFrame('Frame')

watcher:SetScript('OnEvent', function(_, event)
	-- bags change all day long, only save when the key did
	if event == 'BAG_UPDATE_DELAYED' then
		local saved = PortalHubDB.altKeys[MyName()]
		local level, dungeon = PH.OwnKey()
		if saved and saved.keyLevel == level and saved.keyName == dungeon then return end
	end
	SaveSoon()
end)

function PH.WatchMyKey()
	watcher:UnregisterAllEvents()
	if PortalHubDB.hiddenTabs.Group then return end

	FrameUtil.RegisterFrameForEvents(watcher, { 'CHALLENGE_MODE_COMPLETED', 'CHALLENGE_MODE_MAPS_UPDATE', 'BAG_UPDATE_DELAYED' })
	C_MythicPlus.RequestMapInfo()
	C_Timer.After(2, SaveSoon)
end

local function HigherKey(first, second)
	local firstLevel, secondLevel = first.level or 0, second.level or 0
	if firstLevel ~= secondLevel then return firstLevel > secondLevel end
	if first.rating ~= second.rating then return first.rating > second.rating end
	return first.name < second.name
end

function PH.AltEntries()
	SaveMyKey()

	local entries = {}
	local now, myName, myRealm = GetServerTime(), MyName(), GetRealmName()
	for id, alt in pairs(PortalHubDB.altKeys) do
		local hasKey = alt.keyLevel and now < alt.keyReset
		entries[#entries + 1] = {
			id = id,
			name = alt.realm == myRealm and alt.name or id,
			note = id == myName and '|cff888888(you)|r' or nil,
			classColor = RAID_CLASS_COLORS[alt.class],
			rating = alt.rating,
			level = hasKey and alt.keyLevel or nil,
			dungeon = alt.keyName,
			spellID = hasKey and PH.DungeonSpell(alt.keyName) or nil,
			Remove = id ~= myName and function()
				PortalHubDB.altKeys[id] = nil
				PH.Tabs.Group.Refresh()
			end or nil,
		}
	end
	table.sort(entries, HigherKey)
	return entries
end
