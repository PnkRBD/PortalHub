local _, PH = ...

local UI = PH.UI
local Controls = UI.Controls
local Colors = UI.Colors

local TOGGLE = { size = 14, halo = 2, seconds = 0.14, sparks = 7, reach = 13 }
local TAB = { height = 32, padding = 24 }

function Controls.CrossButton(parent, size, onClick)
	local button = CreateFrame('Button', nil, parent)
	button:SetSize(size, size)
	local cross = UI.Text(button, size * 0.7, Colors.text.muted, '\195\151')
	cross:SetPoint('CENTER')

	button:SetScript('OnEnter', function() cross:SetTextColor(1, 0.4, 0.4) end)
	button:SetScript('OnLeave', function() cross:SetTextColor(unpack(Colors.text.muted)) end)
	button:SetScript('OnClick', onClick)
	return button
end

function Controls.SearchBox(parent, hint, onChange)
	local box = CreateFrame('Frame', nil, parent, 'BackdropTemplate')
	box:SetHeight(UI.ROW_HEIGHT)
	UI.PaintBox(box, Colors.background.input, Colors.border.input)

	local glass = box:CreateTexture(nil, 'ARTWORK')
	glass:SetSize(16, 16)
	glass:SetPoint('LEFT', 10, 0)
	glass:SetTexture('Interface\\Common\\UI-Searchbox-Icon')
	glass:SetVertexColor(unpack(Colors.text.muted))

	local field = CreateFrame('EditBox', nil, box)
	field:SetPoint('LEFT', glass, 'RIGHT', 8, 0)
	field:SetPoint('RIGHT', -32, 0)
	field:SetHeight(20)
	field:SetAutoFocus(false)
	field:SetFont(UI.Font, 12, '')
	field:SetTextColor(unpack(Colors.text.primary))
	box.field = field

	local hintText = UI.Text(field, 12, Colors.text.muted, hint)
	hintText:SetPoint('LEFT')

	local clear = Controls.CrossButton(box, 20, function()
		field:SetText('')
		field:ClearFocus()
	end)
	clear:SetPoint('RIGHT', -6, 0)
	clear:Hide()

	local function PaintBorder()
		local lit = box:IsMouseOver() or field:HasFocus()
		box:SetBackdropBorderColor(unpack(lit and Colors.accent or Colors.border.input))
	end

	for _, part in ipairs({ box, field, clear }) do
		part:HookScript('OnEnter', PaintBorder)
		part:HookScript('OnLeave', PaintBorder)
	end
	field:SetScript('OnEditFocusGained', PaintBorder)
	field:SetScript('OnEditFocusLost', PaintBorder)
	field:SetScript('OnEscapePressed', field.ClearFocus)
	field:SetScript('OnTextChanged', function()
		local empty = field:GetText() == ''
		hintText:SetShown(empty)
		clear:SetShown(not empty)
		onChange()
	end)
	return box
end

local function AddSpark(button, light, angle)
	local spark = UI.Fill(button, 'OVERLAY', Colors.accent)
	spark:SetSize(2, 2)
	spark:SetPoint('CENTER', light)
	spark:SetAlpha(0)
	spark:SetBlendMode('ADD')

	local burst = spark:CreateAnimationGroup()
	local fly = burst:CreateAnimation('Translation')
	fly:SetOffset(math.cos(angle) * TOGGLE.reach, math.sin(angle) * TOGGLE.reach)
	fly:SetDuration(0.45)
	fly:SetSmoothing('OUT')
	local appear = burst:CreateAnimation('Alpha')
	appear:SetFromAlpha(0)
	appear:SetToAlpha(1)
	appear:SetDuration(0.05)
	local vanish = burst:CreateAnimation('Alpha')
	vanish:SetFromAlpha(1)
	vanish:SetToAlpha(0)
	vanish:SetDuration(0.4)
	vanish:SetStartDelay(0.05)
	return burst
end

function Controls.Toggle(parent, text, on, onChange)
	local button = CreateFrame('Button', nil, parent)
	button:SetSize(200, TOGGLE.size + TOGGLE.halo * 2)

	local light = CreateFrame('Frame', nil, button, 'BackdropTemplate')
	light:SetSize(TOGGLE.size, TOGGLE.size)
	light:SetPoint('LEFT', TOGGLE.halo, 0)
	UI.PaintBox(light, Colors.background.dark, Colors.border.light)
	local fill = light:CreateTexture(nil, 'ARTWORK')
	fill:SetSize(TOGGLE.size - 4, TOGGLE.size - 4)
	fill:SetPoint('CENTER')
	local halo = button:CreateTexture(nil, 'BACKGROUND')
	halo:SetPoint('TOPLEFT', light, -TOGGLE.halo, TOGGLE.halo)
	halo:SetPoint('BOTTOMRIGHT', light, TOGGLE.halo, -TOGGLE.halo)
	local label = UI.Text(button, 11, Colors.text.primary, text)
	label:SetPoint('LEFT', light, 'RIGHT', 8, 0)

	local bursts = {}
	for number = 1, TOGGLE.sparks do
		bursts[number] = AddSpark(button, light, number * math.pi * 2 / TOGGLE.sparks)
	end

	local red, green, blue = unpack(Colors.accent)
	local glow = on and 1 or 0

	local function Mix(off, lit) return math.lerp(off, lit, glow) end

	local function Paint()
		light:SetBackdropColor(Mix(0.05, red * 0.7), Mix(0.05, green * 0.7), Mix(0.05, blue * 0.7))
		light:SetBackdropBorderColor(Mix(0.22, red), Mix(0.22, green), Mix(0.22, blue))
		fill:SetColorTexture(Mix(0.13, red), Mix(0.13, green), Mix(0.13, blue), Mix(0.4, 1))
		halo:SetColorTexture(red, green, blue, 0.32 * glow)
		label:SetTextColor(unpack(on and Colors.text.primary or Colors.text.muted))
	end

	button:SetScript('OnClick', function()
		on = not on
		if on then
			for _, burst in ipairs(bursts) do burst:Restart() end
		end

		local from, to, start = glow, on and 1 or 0, GetTime()
		button:SetScript('OnUpdate', function()
			local left = 1 - math.min((GetTime() - start) / TOGGLE.seconds, 1)
			glow = to + (from - to) * left * left
			Paint()
			if left == 0 then button:SetScript('OnUpdate', nil) end
		end)
		onChange(on)
	end)

	Paint()
	return button
end

local TabBar = {}

function TabBar:Select(key)
	self.selected = key
	for tabKey, tab in pairs(self.tabs) do
		tab.label:SetTextColor(unpack(tabKey == key and Colors.text.primary or Colors.text.muted))
		tab.line:SetShown(tabKey == key)
	end
	self.onSelect(key)
end

function TabBar:SetTabs(keys)
	for _, tab in pairs(self.tabs) do tab:Hide() end

	local textWidth = 0
	for _, key in ipairs(keys) do textWidth = textWidth + self.tabs[key].label:GetStringWidth() end
	-- mages have a tab more, squeeze them all onto one line
	local padding = math.min(TAB.padding, (self:GetWidth() - textWidth) / #keys)

	local left = 0
	for _, key in ipairs(keys) do
		local tab = self.tabs[key]
		tab:SetWidth(tab.label:GetStringWidth() + padding)
		tab:SetPoint('TOPLEFT', left, 0)
		tab:Show()
		left = left + tab:GetWidth()
	end
end

local function AddTab(bar, key, text)
	local tab = CreateFrame('Button', nil, bar)
	tab:SetHeight(TAB.height)
	tab.label = UI.Text(tab, 13, Colors.text.muted, text)
	tab.label:SetPoint('CENTER', 0, 2)
	tab.line = UI.Fill(tab, 'ARTWORK', Colors.accent)
	tab.line:SetHeight(2)
	tab.line:SetPoint('BOTTOMLEFT')
	tab.line:SetPoint('BOTTOMRIGHT')

	local function PaintHover(color)
		if bar.selected ~= key then tab.label:SetTextColor(unpack(color)) end
	end

	tab:SetScript('OnClick', function() bar:Select(key) end)
	tab:SetScript('OnEnter', function() PaintHover(Colors.text.secondary) end)
	tab:SetScript('OnLeave', function() PaintHover(Colors.text.muted) end)
	bar.tabs[key] = tab
end

function Controls.TabBar(parent, width, tabs, onSelect)
	local bar = Mixin(CreateFrame('Frame', nil, parent), TabBar)
	bar:SetSize(width, TAB.height)
	bar.tabs, bar.onSelect = {}, onSelect

	local line = UI.Fill(bar, 'BACKGROUND', Colors.border.default)
	line:SetHeight(1)
	line:SetPoint('BOTTOMLEFT')
	line:SetPoint('BOTTOMRIGHT')

	for key, tab in pairs(tabs) do AddTab(bar, key, tab.label) end
	return bar
end
