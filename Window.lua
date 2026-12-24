local _, PH = ...

local UI = PH.UI
local Colors = UI.Colors

local WIDTH, HEIGHT = 500, 620

PH.TAB_ORDER = { 'Portals', 'Mage', 'Hearths', 'Group', 'Transmog', 'Favorites', 'Settings' }

local window, tabBar
local pages = {}
local selected
-- the window is still there while it fades out, so remember it's closed
local isOpen = false

local function RefreshTab()
	local tab = PH.Tabs[selected]
	if tab.Refresh then tab.Refresh() end
end

local function ShowPage(key)
	if selected then pages[selected]:Hide() end
	selected = key
	pages[key]:Show()
end

local function AddPage(key, tab, content)
	local page = CreateFrame('Frame', nil, content)
	page:SetPoint('TOPLEFT', 0, -40)
	page:SetPoint('BOTTOMRIGHT')
	page:Hide()
	tab.Build(page, tab)
	page:SetScript('OnShow', function()
		if tab.OnShow then tab.OnShow() end
		RefreshTab()
	end)
	pages[key] = page
end

function PH.ShowTabs()
	local shown = {}
	for _, key in ipairs(PH.TAB_ORDER) do
		local tab = PH.Tabs[key]
		if tab and (tab.alwaysShown or not PortalHubDB.hiddenTabs[key]) then shown[#shown + 1] = key end
	end
	tabBar:SetTabs(shown)
	return shown[1]
end

local function AddHeader()
	local title = UI.Text(window, 14, Colors.text.primary, '|cff6D00FDPortalHub|r')
	title:SetPoint('TOPLEFT', 16, -16)
	-- secure buttons can't hang off text, so work out where the title ends
	PH.HouseButton(window):SetPoint('TOPLEFT', 20 + title:GetStringWidth(), -12)

	local line = UI.Fill(window, 'ARTWORK', Colors.border.light)
	line:SetHeight(1)
	line:SetPoint('TOPLEFT', 16, -40)
	line:SetPoint('TOPRIGHT', -16, -40)
	UI.Controls.CrossButton(window, 24, PH.Hide):SetPoint('RIGHT', window, 'TOPRIGHT', -10, -22)

	local version = C_AddOns.GetAddOnMetadata('PortalHub', 'Version')
	UI.Text(window, 12, Colors.text.muted, 'v' .. version):SetPoint('BOTTOMLEFT', 12, 8)
end

local function AddTabs()
	local content = CreateFrame('Frame', nil, window)
	content:SetPoint('TOPLEFT', 16, -52)
	content:SetPoint('BOTTOMRIGHT', -16, 20)
	tabBar = UI.Controls.TabBar(content, WIDTH - 32, PH.Tabs, ShowPage)
	tabBar:SetPoint('TOPLEFT')

	for key, tab in pairs(PH.Tabs) do AddPage(key, tab, content) end
	tabBar:Select(PH.ShowTabs())
end

local function WatchGame()
	local RefreshSoon = PH.Throttle(0.5, function()
		if isOpen then RefreshTab() end
	end)

	window:RegisterEvent('PLAYER_REGEN_DISABLED')
	window:SetScript('OnEvent', function(_, event)
		-- the rows are locked in combat, so get out while we still can
		if event == 'PLAYER_REGEN_DISABLED' then window:Hide() else RefreshSoon() end
	end)
	window:SetScript('OnShow', function()
		isOpen = true
		window:RegisterEvent('SPELLS_CHANGED')
		window:RegisterEvent('TOYS_UPDATED')
	end)
	window:SetScript('OnHide', function()
		isOpen = false
		window:UnregisterEvent('SPELLS_CHANGED')
		window:UnregisterEvent('TOYS_UPDATED')
		UI.CastTracker.Stop()
	end)
end

local function BuildWindow()
	window = CreateFrame('Frame', 'PortalHub_MainFrame', UIParent, 'BackdropTemplate')
	window:Hide()
	window:SetSize(WIDTH, HEIGHT)
	window:SetPoint('CENTER')
	window:SetFrameStrata('FULLSCREEN_DIALOG')
	window:SetFrameLevel(300)
	UI.PaintBox(window, Colors.background.dark, Colors.border.default)

	window:SetClampedToScreen(true)
	window:SetMovable(true)
	-- the game remembers where you drag named windows, this one starts in the middle
	window:SetDontSavePosition(true)
	window:EnableMouse(true)
	window:RegisterForDrag('LeftButton')
	window:SetScript('OnDragStart', function() window:StartMoving() end)
	window:SetScript('OnDragStop', function() window:StopMovingOrSizing() end)
	-- escape closes it
	table.insert(UISpecialFrames, 'PortalHub_MainFrame')

	AddHeader()
	AddTabs()
	WatchGame()
end

function PH.Hide()
	isOpen = false
	UI.Fade(window, false)
end

function PH.Toggle()
	if isOpen then
		PH.Hide()
	elseif InCombatLockdown() then
		print('|cff6D00FDPortalHub:|r Cannot open during combat')
	else
		if not window then BuildWindow() end
		isOpen = true
		UI.Fade(window, true)
	end
end
