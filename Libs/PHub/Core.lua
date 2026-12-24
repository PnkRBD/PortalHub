local _, PH = ...

local FADE_SECONDS = 0.12
local WHITE = 'Interface\\Buttons\\WHITE8x8'
local EDGE = { edgeFile = WHITE, edgeSize = 1 }
local BOX = {
	bgFile = WHITE,
	edgeFile = WHITE,
	edgeSize = 1,
	insets = { left = 1, right = 1, top = 1, bottom = 1 },
}

local UI = { Controls = {} }
PH.UI = UI

UI.Font = 'Fonts\\FRIZQT__.TTF'
UI.ROW_HEIGHT = 28

local classColor = RAID_CLASS_COLORS[select(2, UnitClass('player'))]
UI.Colors = {
	accent = { classColor.r, classColor.g, classColor.b, 1 },
	background = {
		dark = { 0.068, 0.068, 0.08, 0.97 },
		light = { 0.093, 0.093, 0.105, 0.98 },
		hover = { 0.123, 0.123, 0.135, 0.98 },
		input = { 0.103, 0.103, 0.115, 1 },
	},
	border = {
		dark = { 0.1, 0.1, 0.1, 1 },
		default = { 0.12, 0.12, 0.12, 1 },
		input = { 0.15, 0.15, 0.15, 1 },
		light = { 0.18, 0.18, 0.18, 1 },
	},
	text = {
		primary = { 1, 1, 1, 1 },
		secondary = { 0.7, 0.7, 0.7, 1 },
		muted = { 0.5, 0.5, 0.5, 1 },
		disabled = { 0.35, 0.35, 0.35, 1 },
	},
}

function UI.Text(parent, size, color, text)
	local label = parent:CreateFontString(nil, 'OVERLAY')
	label:SetFont(UI.Font, size, '')
	label:SetTextColor(unpack(color))
	if text then label:SetText(text) end
	return label
end

function UI.Fill(parent, layer, color)
	local fill = parent:CreateTexture(nil, layer)
	fill:SetColorTexture(unpack(color))
	return fill
end

-- the frame needs BackdropTemplate
function UI.PaintBox(frame, background, border)
	frame:SetBackdrop(BOX)
	frame:SetBackdropColor(unpack(background))
	frame:SetBackdropBorderColor(unpack(border))
end

-- game icons come with an ugly border baked in, crop it off
function UI.Icon(parent, size)
	local icon = parent:CreateTexture(nil, 'ARTWORK')
	icon:SetSize(size, size)
	icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	return icon
end

function UI.Edge(parent, around)
	local edge = CreateFrame('Frame', nil, parent, 'BackdropTemplate')
	edge:SetPoint('TOPLEFT', around, -1, 1)
	edge:SetPoint('BOTTOMRIGHT', around, 1, -1)
	edge:SetBackdrop(EDGE)
	edge:SetBackdropBorderColor(0, 0, 0, 1)
	return edge
end

function UI.Fade(frame, shown)
	if shown and not frame:IsShown() then
		frame:SetAlpha(0)
		frame:Show()
	end

	local from, to = frame:GetAlpha(), shown and 1 or 0
	local start = GetTime()
	frame:SetScript('OnUpdate', function()
		local left = 1 - math.min((GetTime() - start) / FADE_SECONDS, 1)
		frame:SetAlpha(to + (from - to) * left * left)
		if left > 0 then return end

		frame:SetScript('OnUpdate', nil)
		frame:SetShown(shown)
	end)
end
