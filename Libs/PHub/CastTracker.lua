local _, PH = ...

local UI = PH.UI

local FILL_ALPHA = 0.45
local WAITING = { 'UNIT_SPELLCAST_START', 'UNIT_SPELLCAST_SUCCEEDED', 'UNIT_SPELLCAST_FAILED' }

local CastTracker = {}
UI.CastTracker = CastTracker

local clicked, casting
local castStart, castEnd, castEntry, shownTenths
local events = CreateFrame('Frame')
local driver = CreateFrame('Frame')
driver:Hide()

local function AddCastBar(row)
	local red, green, blue = unpack(UI.Colors.accent)
	local inset = row.castInset or 0
	local fill = UI.Fill(row, 'BACKGROUND', { red, green, blue, FILL_ALPHA })
	fill:SetDrawLayer('BACKGROUND', 1)
	fill:SetPoint('TOPLEFT', inset, -inset)
	fill:SetPoint('BOTTOMLEFT', inset, inset)

	local edge = UI.Fill(row, 'BACKGROUND', { 1, 1, 1, 0.9 })
	edge:SetDrawLayer('BACKGROUND', 2)
	edge:SetPoint('TOPRIGHT', fill)
	edge:SetPoint('BOTTOMRIGHT', fill)
	edge:SetWidth(1)

	-- the seconds take the spot of whatever text the row has on the right
	local seconds = UI.Text(row, 13, UI.Colors.text.primary)
	if row.side then
		seconds:SetPoint('RIGHT', row.side)
	else
		seconds:SetPoint('RIGHT', -62, 0)
	end
	row.castBar = { fill = fill, edge = edge, seconds = seconds }
end

local function SetCastShown(row, shown)
	for _, part in pairs(row.castBar) do part:SetShown(shown) end
	if row.side then row.side:SetShown(not shown) end
end

function CastTracker.Stop()
	if casting then SetCastShown(casting, false) end
	clicked, casting = nil, nil
	driver:Hide()
	events:UnregisterAllEvents()
end

local function FillCast()
	-- hiding the driver can still let one last update through
	if not casting then return end

	local now = GetTime()
	-- a refresh mid cast can hand the row to some other portal
	if now >= castEnd or not casting:IsVisible() or casting.entry.id ~= castEntry then
		CastTracker.Stop()
		return
	end

	local bar = casting.castBar
	local room = casting:GetWidth() - 2 * (casting.castInset or 0)
	bar.fill:SetWidth(math.max(1, room * (now - castStart) / (castEnd - castStart)))
	local tenths = math.ceil((castEnd - now) * 10)
	if tenths ~= shownTenths then
		shownTenths = tenths
		bar.seconds:SetFormattedText('%.1f', tenths / 10)
	end
end

local function StartFill()
	local _, _, _, startTime, endTime = UnitCastingInfo('player')
	if not startTime or not clicked:IsVisible() then
		CastTracker.Stop()
		return
	end

	-- from here only the end of the cast counts, other spells going off don't
	events:UnregisterAllEvents()
	events:RegisterUnitEvent('UNIT_SPELLCAST_STOP', 'player')

	casting, castEntry = clicked, clicked.entry.id
	castStart, castEnd, shownTenths = startTime / 1000, endTime / 1000, nil
	if not casting.castBar then AddCastBar(casting) end
	SetCastShown(casting, true)
	driver:Show()
	FillCast()
end

function CastTracker.WaitForCast(row)
	-- clicking again mid cast doesn't restart it
	if casting then return end

	clicked = row
	FrameUtil.RegisterFrameForUnitEvents(events, WAITING, 'player')
end

driver:SetScript('OnUpdate', FillCast)
events:SetScript('OnEvent', function(_, event)
	if event == 'UNIT_SPELLCAST_START' then StartFill() else CastTracker.Stop() end
end)
