local _, PH = ...

local UI = PH.UI
local Controls = UI.Controls
local Colors = UI.Colors

local function EditButton(parent)
	local button = CreateFrame('Button', nil, parent, 'BackdropTemplate')
	button:SetSize(140, UI.ROW_HEIGHT - 6)
	UI.PaintBox(button, Colors.background.light, Colors.border.default)

	local label = UI.Text(button, 11, Colors.text.primary)
	label:SetPoint('CENTER')
	button.label = label
	local line = UI.Fill(button, 'OVERLAY', Colors.accent)
	line:SetHeight(2)
	line:SetPoint('BOTTOMLEFT', 1, 1)
	line:SetPoint('BOTTOMRIGHT', -1, 1)
	line:Hide()

	button:SetScript('OnEnter', function()
		button:SetBackdropColor(unpack(Colors.background.hover))
		line:Show()
	end)
	button:SetScript('OnLeave', function()
		button:SetBackdropColor(unpack(Colors.background.light))
		line:Hide()
	end)
	button:SetScript('OnMouseDown', function() label:SetPoint('CENTER', 1, -1) end)
	button:SetScript('OnMouseUp', function() label:SetPoint('CENTER') end)
	return button
end

-- Bind(key) says no when the game won't take the key, then the old one stays
function Controls.Keybind(parent, title, key, Bind)
	local control = CreateFrame('Frame', nil, parent)
	control:SetHeight(UI.ROW_HEIGHT + 22)
	UI.Text(control, 11, Colors.text.primary, title):SetPoint('TOPLEFT')

	local row = CreateFrame('Frame', nil, control, 'BackdropTemplate')
	row:SetPoint('BOTTOMLEFT')
	row:SetPoint('BOTTOMRIGHT')
	row:SetHeight(UI.ROW_HEIGHT)
	UI.PaintBox(row, Colors.background.input, Colors.border.input)

	local edit = EditButton(row)
	edit:SetPoint('RIGHT', -3, 0)
	local clear = Controls.CrossButton(row, 18)
	clear:SetPoint('RIGHT', edit, 'LEFT', -4, 0)
	local keyText = UI.Text(row, 12, Colors.text.primary)
	keyText:SetPoint('LEFT', 10, 0)

	local listener = CreateFrame('Frame', nil, control)
	listener:EnableKeyboard(true)
	listener:Hide()

	local function Paint()
		local listening = listener:IsShown()
		keyText:SetText(listening and 'Press a key...' or key == 'NONE' and 'Not bound' or key)
		edit.label:SetText(listening and 'Cancel' or 'Edit Keybind')
		clear:SetShown(not listening and key ~= 'NONE')

		if listening then
			row:SetBackdropBorderColor(0.9, 0.2, 0.2)
		else
			row:SetBackdropBorderColor(unpack(row:IsMouseOver() and Colors.accent or Colors.border.input))
		end
	end

	local function SetKey(wanted)
		if Bind(wanted) then key = wanted end
		Paint()
	end

	listener:SetScript('OnShow', Paint)
	listener:SetScript('OnHide', function()
		listener:Hide()
		Paint()
	end)
	listener:SetScript('OnKeyDown', function(_, pressed)
		if IsKeyPressIgnoredForBinding(pressed) then return end

		-- eat this one press, or it does its normal job too
		listener:SetPropagateKeyboardInput(false)
		listener:Hide()
		if pressed ~= 'ESCAPE' then SetKey(CreateKeyChordStringUsingMetaKeyState(pressed)) end
	end)

	edit:SetScript('OnClick', function()
		listener:SetPropagateKeyboardInput(true)
		listener:SetShown(not listener:IsShown())
	end)
	clear:SetScript('OnClick', function() SetKey('NONE') end)
	for _, part in ipairs({ row, edit, clear }) do
		part:HookScript('OnEnter', Paint)
		part:HookScript('OnLeave', Paint)
	end

	Paint()
	return control
end
