local _, PH = ...

local UI = PH.UI

local BAR = { width = 6, gap = 4, shortest = 30 }
local THUMB_ALPHA = { idle = 0.15, hover = 0.3, grabbed = 0.4 }

local Area = {}

function Area:ScrollTo(offset)
	self.view:SetVerticalScroll(math.clamp(offset, 0, self.view:GetVerticalScrollRange()))
end

-- new content, so start over from the top
function Area:SetContentHeight(height)
	self.content:SetSize(self.view:GetWidth(), math.max(1, height))
	self.view:SetVerticalScroll(0)
end

function Area:SetBarShown(shown)
	self.track:SetShown(shown)
	self.view:SetPoint('BOTTOMRIGHT', shown and -(BAR.width + BAR.gap) or 0, 0)
end

local function PlaceThumb(area)
	local range = area.view:GetVerticalScrollRange()
	area.thumb:SetShown(range > 0)
	if range <= 0 then return end

	local trackHeight, viewHeight = area.track:GetHeight(), area.view:GetHeight()
	local thumbHeight = math.max(BAR.shortest, trackHeight * viewHeight / (viewHeight + range))
	area.thumb:SetHeight(thumbHeight)
	area.thumb:SetPoint('TOP', 0, -(trackHeight - thumbHeight) * area.view:GetVerticalScroll() / range)
end

local function AddThumb(area)
	local thumb = CreateFrame('Frame', nil, area.track)
	thumb:SetWidth(BAR.width)
	thumb:EnableMouse(true)
	thumb:Hide()
	local fill = UI.Fill(thumb, 'ARTWORK', { 1, 1, 1, 1 })
	fill:SetAllPoints()

	local grabbedAt, scrolledTo

	local function Paint()
		local look = grabbedAt and 'grabbed' or thumb:IsMouseOver() and 'hover' or 'idle'
		fill:SetAlpha(THUMB_ALPHA[look])
	end

	local function Drag()
		local _, cursor = GetCursorPosition()
		local moved = (grabbedAt - cursor) / thumb:GetEffectiveScale()
		local room = area.track:GetHeight() - thumb:GetHeight()
		area:ScrollTo(scrolledTo + moved / room * area.view:GetVerticalScrollRange())
	end

	local function LetGo()
		grabbedAt = nil
		thumb:SetScript('OnUpdate', nil)
		Paint()
	end

	thumb:SetScript('OnMouseDown', function(_, button)
		if button ~= 'LeftButton' then return end

		grabbedAt, scrolledTo = select(2, GetCursorPosition()), area.view:GetVerticalScroll()
		thumb:SetScript('OnUpdate', Drag)
		Paint()
	end)
	thumb:SetScript('OnMouseUp', LetGo)
	thumb:SetScript('OnHide', LetGo)
	thumb:SetScript('OnEnter', Paint)
	thumb:SetScript('OnLeave', Paint)
	Paint()
	return thumb
end

function UI.ScrollArea(parent, step)
	local area = Mixin(CreateFrame('Frame', nil, parent), Area)

	area.view = CreateFrame('ScrollFrame', nil, area)
	area.view:SetPoint('TOPLEFT')
	area.view:EnableMouseWheel(true)
	area.content = CreateFrame('Frame', nil, area.view)
	area.content:SetSize(1, 1)
	area.view:SetScrollChild(area.content)

	area.track = CreateFrame('Frame', nil, area)
	area.track:SetWidth(BAR.width)
	area.track:SetPoint('TOPRIGHT')
	area.track:SetPoint('BOTTOMRIGHT')
	UI.Fill(area.track, 'BACKGROUND', { 1, 1, 1, 0.03 }):SetAllPoints()
	area.thumb = AddThumb(area)
	area:SetBarShown(true)

	area.view:SetScript('OnMouseWheel', function(_, delta)
		area:ScrollTo(area.view:GetVerticalScroll() - delta * step)
	end)
	area.view:SetScript('OnVerticalScroll', function() PlaceThumb(area) end)
	area.view:SetScript('OnScrollRangeChanged', function() PlaceThumb(area) end)
	return area
end
