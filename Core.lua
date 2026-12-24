local _, PH = ...

local LibDBIcon = LibStub('LibDBIcon-1.0')

local BIND_ACTION = 'CLICK PortalHub_ToggleButton:LeftButton'
local EMPTY_TABLES = { 'minimap', 'favorites', 'recents', 'usedNew', 'customToys', 'customHearths', 'hiddenTabs', 'altKeys' }

-- the keybind clicks this, nobody ever sees it
local toggleButton = CreateFrame('Button', 'PortalHub_ToggleButton', UIParent)
toggleButton:RegisterForClicks('AnyDown')
toggleButton:SetScript('OnClick', PH.Toggle)

local minimapButton = LibStub('LibDataBroker-1.1'):NewDataObject('PortalHub', {
	type = 'launcher',
	text = 'PortalHub',
	icon = 'Interface\\AddOns\\PortalHub\\Media\\portalhub_icon',
	OnClick = function(_, button)
		if button == 'LeftButton' then PH.Toggle() end
	end,
	OnTooltipShow = function(tooltip)
		tooltip:AddLine('|cff6D00FDPortalHub|r', 1, 1, 1)
		tooltip:AddLine('Left-click to toggle', 0.7, 0.7, 0.7)
	end,
})

local function Bind(key)
	for _, oldKey in ipairs({ GetBindingKey(BIND_ACTION) }) do SetBinding(oldKey) end
	return key == 'NONE' or SetBinding(key, BIND_ACTION)
end

function PH.SetKeybind(key)
	if not Bind(key) then
		Bind(PortalHubDB.keybind)
		return false
	end

	PortalHubDB.keybind = key
	SaveBindings(GetCurrentBindingSet())
	return true
end

-- /ph check, for finding typos in the portal list after a patch
local function CheckPortals()
	print(('|cff6D00FDPortalHub:|r portal data check (client %s)'):format((GetBuildInfo())))

	local allFound = true
	for _, group in ipairs(PH.PortalGroups) do
		for _, portal in ipairs(group.portals) do
			local spellID = PH.PortalSpell(portal)
			if not spellID or not C_Spell.GetSpellName(spellID) then
				allFound = false
				print(('  |cffff4444not in client:|r %s [%s] spell %s'):format(portal.name, group.name, tostring(spellID)))
			end
		end
	end
	if allFound then print('  all portal spells exist in this client') end

	local newest = PH.Seasons[1]
	local isCurrent = PH.PortalGroups[1].portals == newest.portals
	print(isCurrent and '  Current Season = newest lineup' or '  newest season is |cffffaa00not on this client yet|r')
	for _, portal in ipairs(newest.portals) do
		local spellID = PH.PortalSpell(portal)
		local spell = spellID and C_Spell.GetSpellName(spellID) or '|cffff4444(missing)|r'
		print(('    %s -> %s'):format(portal.name, spell))
	end
end

SLASH_PORTALHUB1 = '/ph'
SLASH_PORTALHUB2 = '/portalhub'
SlashCmdList.PORTALHUB = function(text)
	if text:lower():match('^%s*check') then CheckPortals() else PH.Toggle() end
end

EventUtil.ContinueOnPlayerLogin(function()
	PortalHubDB = PortalHubDB or { keybind = 'NONE' }
	for _, name in ipairs(EMPTY_TABLES) do PortalHubDB[name] = PortalHubDB[name] or {} end

	PH.AddSeasons()
	PH.WatchMagePortals()
	PH.WatchMyKey()
	LibDBIcon:Register('PortalHub', minimapButton, PortalHubDB.minimap)
	Bind(PortalHubDB.keybind)
end)
