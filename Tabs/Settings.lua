local _, PH = ...

local UI = PH.UI
local Controls = UI.Controls
local LibDBIcon = LibStub('LibDBIcon-1.0')

local Settings = { label = 'Settings', alwaysShown = true }
PH.Tabs.Settings = Settings

local function AddTabToggle(page, key, tab)
	return Controls.Toggle(page, tab.settingLabel or tab.label, not PortalHubDB.hiddenTabs[key], function(shown)
		PortalHubDB.hiddenTabs[key] = not shown or nil
		PH.ShowTabs()
		if tab.OnToggle then tab.OnToggle() end
	end)
end

-- no Refresh here, the switches always show what they're set to
function Settings.Build(page)
	local top = 10

	local function Place(piece, gap)
		piece:SetPoint('TOPLEFT', 0, -top)
		top = top + piece:GetHeight() + gap
	end

	local keybind = Controls.Keybind(page, 'Toggle Keybind', PortalHubDB.keybind, PH.SetKeybind)
	keybind:SetWidth(468)
	Place(keybind, 16)

	Place(Controls.Toggle(page, 'Show minimap button', not PortalHubDB.minimap.hide, function(shown)
		PortalHubDB.minimap.hide = not shown
		if shown then LibDBIcon:Show('PortalHub') else LibDBIcon:Hide('PortalHub') end
	end), 8)
	Place(Controls.Toggle(page, 'Announce mage portals to party/raid', PortalHubDB.announce, function(on)
		PortalHubDB.announce = on
		PH.WatchMagePortals()
	end), 8)
	Place(Controls.Toggle(page, 'Show unowned hearths and transmog toys', PortalHubDB.showUnowned, function(on)
		PortalHubDB.showUnowned = on
	end), 18)

	Place(UI.Text(page, 12, UI.Colors.text.secondary, 'Visible tabs'), 8)
	for _, key in ipairs(PH.TAB_ORDER) do
		local tab = PH.Tabs[key]
		if tab and not tab.alwaysShown then Place(AddTabToggle(page, key, tab), 6) end
	end
end
