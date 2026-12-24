local _, PH = ...

local UI = PH.UI
local LibKeystone = LibStub('LibKeystone')

local ROLE_ORDER = { TANK = 1, HEALER = 2, DAMAGER = 3, NONE = 4 }
local GROUP_EVENTS = {
	'GROUP_ROSTER_UPDATE',
	'PLAYER_ROLES_ASSIGNED',
	'ROLE_CHANGED_INFORM',
	'UNIT_CONNECTION',
	'PARTY_MEMBER_ENABLE',
	'PARTY_MEMBER_DISABLE',
}

local Group = { label = 'M+', settingLabel = 'M+ (party & alt keys)' }
PH.Tabs.Group = Group
Group.OnToggle = PH.WatchMyKey

local portalByDungeon = {}
local partyKeys = {}
PH.partyKeys = partyKeys

local function FindPortal(dungeon)
	local wanted = dungeon:lower()
	local close
	for _, portal in ipairs(PH.AllPortals()) do
		local name = portal.name:lower()
		if name == wanted then return portal end
		-- our list says Stonevault, the key says The Stonevault
		if wanted:find(name, 1, true) or name:find(wanted, 1, true) then close = close or portal end
	end
	return close
end

function PH.DungeonSpell(dungeon)
	if portalByDungeon[dungeon] == nil then portalByDungeon[dungeon] = FindPortal(dungeon) or false end
	local portal = portalByDungeon[dungeon]
	return portal and PH.PortalSpell(portal) or nil
end

local AskForKeys = PH.Throttle(1, function()
	if IsInGroup() then LibKeystone.Request('PARTY') end
end)
Group.OnShow = AskForKeys

local roster = CreateFrame('Frame')
roster:RegisterEvent('GROUP_ROSTER_UPDATE')
roster:SetScript('OnEvent', AskForKeys)

LibKeystone.Register(PH, function(level, mapID, _, sender, channel)
	if channel ~= 'PARTY' then return end

	-- 0 is no key, -1 is somebody hiding theirs
	local dungeon = level > 0 and C_ChallengeMode.GetMapUIInfo(mapID)
	partyKeys[sender:match('^[^-]+')] = dungeon and { level = level, dungeon = dungeon } or nil
	if Group.RefreshSoon then Group.RefreshSoon() end
end)

local function GroupUnits()
	if not IsInGroup() then return { 'player' } end

	local units = {}
	if IsInRaid() then
		for number = 1, GetNumGroupMembers() do units[number] = 'raid' .. number end
	else
		units[1] = 'player'
		for number = 1, GetNumGroupMembers() - 1 do units[number + 1] = 'party' .. number end
	end
	return units
end

local function Rating(unit)
	local profile = RaiderIO and RaiderIO.GetProfile(unit)
	local keys = profile and profile.mythicKeystoneProfile
	if keys and keys.currentScore and keys.currentScore > 0 then return keys.currentScore end

	local score = C_PlayerInfo.GetPlayerMythicPlusRatingSummary(unit)
	return score and score.currentSeasonScore or 0
end

local function KeyOf(unit)
	if UnitIsUnit(unit, 'player') then return PH.OwnKey() end

	local key = partyKeys[UnitName(unit)]
	if key then return key.level, key.dungeon end
end

local function Note(unit)
	if not UnitIsConnected(unit) then return '|cffff4444offline|r' end
	if UnitIsDeadOrGhost(unit) then return '|cffff8800dead|r' end
end

local function TankFirst(first, second)
	local firstRole, secondRole = ROLE_ORDER[first.role], ROLE_ORDER[second.role]
	if firstRole ~= secondRole then return firstRole < secondRole end
	return first.name < second.name
end

local function PartyEntries()
	local entries = {}
	for _, unit in ipairs(GroupUnits()) do
		if UnitExists(unit) then
			local level, dungeon = KeyOf(unit)
			local _, class = UnitClass(unit)
			entries[#entries + 1] = {
				id = UnitGUID(unit),
				unit = unit,
				name = UnitName(unit),
				note = Note(unit),
				-- no class while they're still loading in
				classColor = RAID_CLASS_COLORS[class] or LIGHTGRAY_FONT_COLOR,
				role = UnitGroupRolesAssigned(unit),
				rating = Rating(unit),
				level = level,
				dungeon = dungeon,
				spellID = dungeon and PH.DungeonSpell(dungeon),
			}
		end
	end
	table.sort(entries, TankFirst)
	return entries
end

function Group.Build(page)
	local view = 'Party'
	local list = PH.CardList(page)
	list:SetPoint('TOPLEFT', 0, -38)
	list:SetPoint('BOTTOMRIGHT', 0, 16)
	local scoreHint = UI.Text(page, 10, UI.Colors.text.disabled, 'Install RaiderIO for full M+ data')
	scoreHint:SetPoint('BOTTOMLEFT', 0, 2)

	function Group.Refresh()
		scoreHint:SetShown(view == 'Party' and not RaiderIO)
		list:SetEntries(view == 'Party' and PartyEntries() or PH.AltEntries())
	end

	Group.RefreshSoon = PH.Throttle(0.3, function()
		if view == 'Party' and page:IsVisible() then Group.Refresh() end
	end)

	local watcher = CreateFrame('Frame', nil, page)
	watcher:SetScript('OnEvent', Group.RefreshSoon)
	watcher:SetScript('OnShow', function() FrameUtil.RegisterFrameForEvents(watcher, GROUP_EVENTS) end)
	watcher:SetScript('OnHide', watcher.UnregisterAllEvents)

	local views = UI.Controls.Dropdown(page, 120, { 'Party', 'Alts' }, function(name)
		view = name
		Group.Refresh()
	end)
	views:SetPoint('TOPLEFT', 0, -2)
end
