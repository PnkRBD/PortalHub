local _, PH = ...

local UI = PH.UI
local Controls = UI.Controls
local Colors = UI.Colors

local ROW_HEIGHT = 22
local MOST_ROWS = 10
local MINUS = '\226\136\146'

local function AddChoice(area, text, index)
	local row = CreateFrame('Button', nil, area.content)
	row:SetHeight(ROW_HEIGHT)
	row:SetPoint('TOPLEFT', 0, -(index - 1) * ROW_HEIGHT)
	row:SetPoint('TOPRIGHT', 0, -(index - 1) * ROW_HEIGHT)

	local label = UI.Text(row, 11, Colors.text.secondary, text)
	label:SetPoint('LEFT', 6, 0)
	local mark = UI.Fill(row, 'BACKGROUND', Colors.accent)
	mark:SetAllPoints()
	mark:SetAlpha(0.18)
	local hover = UI.Fill(row, 'BORDER', Colors.background.light)
	hover:SetAllPoints()
	hover:Hide()

	local function Paint()
		local over = row:IsMouseOver()
		hover:SetShown(over)
		label:SetTextColor(unpack((over or row.picked) and Colors.text.primary or Colors.text.secondary))
	end

	function row:SetPicked(picked)
		row.picked = picked
		mark:SetShown(picked)
		Paint()
	end

	row:SetScript('OnEnter', Paint)
	row:SetScript('OnLeave', Paint)
	return row
end

-- starts on the first choice
function Controls.Dropdown(parent, width, choices, onPick)
	local button = CreateFrame('Button', nil, parent, 'BackdropTemplate')
	button:SetSize(width, UI.ROW_HEIGHT)
	UI.PaintBox(button, Colors.background.input, Colors.border.input)
	local label = UI.Text(button, 12, Colors.text.secondary, choices[1])
	label:SetPoint('LEFT', 10, 0)
	local sign = UI.Text(button, 14, Colors.accent, '+')
	sign:SetPoint('RIGHT', -10, 0)

	local menu = CreateFrame('Frame', nil, button, 'BackdropTemplate')
	menu:SetFrameLevel(400)
	menu:SetClampedToScreen(true)
	menu:EnableMouse(true)
	menu:SetSize(width, math.min(#choices, MOST_ROWS) * ROW_HEIGHT + 8)
	UI.PaintBox(menu, Colors.background.dark, Colors.border.light)
	menu:Hide()

	local area = UI.ScrollArea(menu, ROW_HEIGHT * 2)
	area:SetPoint('TOPLEFT', 2, -2)
	area:SetPoint('BOTTOMRIGHT', -2, 2)
	area:SetBarShown(#choices > MOST_ROWS)

	local rows = {}
	for index, choice in ipairs(choices) do
		rows[index] = AddChoice(area, choice, index)
		rows[index]:SetPicked(index == 1)
		rows[index]:SetScript('OnClick', function()
			for other, row in ipairs(rows) do row:SetPicked(other == index) end
			label:SetText(choice)
			UI.Fade(menu, false)
			onPick(choice)
		end)
	end

	local function OpenMenu()
		menu:ClearAllPoints()
		if button:GetBottom() < menu:GetHeight() + 50 then
			menu:SetPoint('BOTTOMLEFT', button, 'TOPLEFT', 0, 2)
		else
			menu:SetPoint('TOPLEFT', button, 'BOTTOMLEFT', 0, -2)
		end
		sign:SetText(MINUS)
		menu:RegisterEvent('GLOBAL_MOUSE_DOWN')
		UI.Fade(menu, true)
		area:SetContentHeight(#choices * ROW_HEIGHT)
	end

	button:SetScript('OnClick', function()
		if menu:IsShown() then UI.Fade(menu, false) else OpenMenu() end
	end)
	button:SetScript('OnEnter', function() button:SetBackdropBorderColor(unpack(Colors.accent)) end)
	button:SetScript('OnLeave', function() button:SetBackdropBorderColor(unpack(Colors.border.input)) end)

	menu:SetScript('OnEvent', function()
		if not (button:IsMouseOver() or menu:IsMouseOver()) then UI.Fade(menu, false) end
	end)
	menu:SetScript('OnHide', function()
		-- closing the window hides it too, don't let it come back open
		menu:Hide()
		menu:UnregisterAllEvents()
		sign:SetText('+')
	end)
	return button
end
