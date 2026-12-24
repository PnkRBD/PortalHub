local _, PH = ...

local UI = PH.UI
local Colors = UI.Colors

local STAR = 'Interface\\AddOns\\PortalHub\\Media\\favorite_star'
local STAR_COLORS = {
	on = { 1, 0.82, 0, 1 },
	onHover = { 1, 0.4, 0.4, 1 },
	off = { 0.3, 0.3, 0.3, 0.5 },
	offHover = { 1, 0.82, 0, 0.6 },
}
local GLOBAL_COOLDOWN = 1.5
local COOLDOWN_EVENTS = { 'SPELL_UPDATE_COOLDOWN', 'BAG_UPDATE_COOLDOWN' }

local Row = {}

local function TimeLeft(seconds)
	if seconds >= 3600 then return ('%dh %dm'):format(seconds / 3600, seconds % 3600 / 60) end
	if seconds >= 60 then return ('%dm %ds'):format(seconds / 60, seconds % 60) end
	return ('%ds'):format(seconds)
end

local function PaintStar(star)
	local look = PortalHubDB.favorites[star:GetParent().entry.star] and 'on' or 'off'
	if star:IsMouseOver() then look = look .. 'Hover' end
	star:GetNormalTexture():SetVertexColor(unpack(STAR_COLORS[look]))
end

local function AddStar(row)
	local star = CreateFrame('Button', nil, row)
	star:SetSize(16, 16)
	star:SetPoint('RIGHT', -8, 0)
	star:SetNormalTexture(STAR)
	star:SetScript('OnEnter', PaintStar)
	star:SetScript('OnLeave', PaintStar)
	star:SetScript('OnClick', function()
		PH.ToggleFavorite(row.entry.star)
		PaintStar(star)
		if row.list.Refresh then row.list.Refresh() end
	end)
	return star
end

local function AddRemoveButton(row)
	local remove = UI.Controls.CrossButton(row, 16, function()
		row.entry.custom[row.entry.id] = nil
		PortalHubDB.favorites[row.entry.id] = nil
		row.list.Refresh()
	end)
	remove:SetPoint('RIGHT', -40, 0)
	remove:HookScript('OnEnter', function()
		GameTooltip:SetOwner(remove, 'ANCHOR_RIGHT')
		GameTooltip:AddLine('Remove custom toy', 1, 0.3, 0.3)
		GameTooltip:Show()
	end)
	remove:HookScript('OnLeave', function() GameTooltip:Hide() end)
	return remove
end

local function AddCooldown(row)
	local cooldown = CreateFrame('Cooldown', nil, row, 'CooldownFrameTemplate')
	cooldown:SetAllPoints(row.icon)
	cooldown:SetDrawEdge(false)
	cooldown:SetHideCountdownNumbers(false)
	cooldown:GetCountdownFontString():SetFont(UI.Font, 12, 'OUTLINE')
	return cooldown
end

local function SetCast(row, button, action, id)
	row:SetAttribute('type' .. button, id and action)
	row:SetAttribute('unit' .. button, action == 'spell' and 'player' or nil)
	-- by id, the name only works on English clients
	row:SetAttribute(action .. button, action == 'item' and id and 'item:' .. id or id)
end

-- left and right are what each mouse button casts, nothing in either means you don't have it
function Row:SetEntry(entry)
	local owned = entry.left or entry.right
	self.entry = entry
	self.cooldownID = owned
	SetCast(self, 1, entry.action, entry.left)
	SetCast(self, 2, entry.action, entry.right)

	self.icon:SetTexture(PH.EntryIcon(entry))
	self.icon:SetDesaturated(not owned)
	self.icon:SetAlpha(owned and 1 or 0.4)
	self.label:SetText(entry.isNew and entry.name .. '  |cff19ff19NEW|r' or entry.name)
	self.label:SetTextColor(unpack(owned and Colors.text.primary or Colors.text.disabled))
	self:PlaceSide(entry, owned)
	self:ShowCooldown()
end

function Row:PlaceSide(entry, owned)
	local starred = entry.star ~= nil and owned ~= nil
	local right = starred and 36 or 10
	self.star:SetShown(starred)
	if starred then PaintStar(self.star) end

	if entry.custom and not self.remove then self.remove = AddRemoveButton(self) end
	if self.remove then self.remove:SetShown(entry.custom ~= nil) end
	if entry.custom then right = 64 end

	self.side:SetPoint('RIGHT', -right, 0)
	self.side:SetText(entry.side or '')
end

function Row:ShowCooldown()
	self.countsDown = false
	if not self.cooldownID then
		self.cooldown:Clear()
	elseif self.entry.action == 'spell' then
		local duration = C_Spell.GetSpellCooldownDuration(self.cooldownID, true)
		if duration then self.cooldown:SetCooldownFromDurationObject(duration) else self.cooldown:Clear() end
	else
		self:ShowItemCooldown()
	end
end

function Row:ShowItemCooldown()
	local start, duration = C_Item.GetItemCooldown(self.cooldownID)
	self.countsDown = duration > GLOBAL_COOLDOWN
	if self.countsDown then self.cooldown:SetCooldown(start, duration) else self.cooldown:Clear() end

	-- favorites say which tab it's from in that spot
	if self.entry.side then return end
	self.side:SetText(self.countsDown and TimeLeft(start + duration - GetTime()) or '')
end

local TOOLTIPS = { spell = 'SetSpellByID', toy = 'SetToyByItemID', item = 'SetItemByID' }

local function ShowTooltip(row)
	local entry = row.entry
	row.hover:Show()
	GameTooltip:SetOwner(row, 'ANCHOR_RIGHT')
	GameTooltip[TOOLTIPS[entry.action]](GameTooltip, entry.id)
	if entry.left and entry.right and entry.left ~= entry.right then
		GameTooltip:AddLine(' ')
		GameTooltip:AddLine('Left-click: Portal (Group)', 0.5, 1, 0.5)
		GameTooltip:AddLine('Right-click: Teleport (Solo)', 0.3, 0.8, 1)
	end
	GameTooltip:Show()
end

local function HideTooltip(row)
	row.hover:Hide()
	GameTooltip:Hide()
end

local function OnUsed(row, button)
	local id = row.entry[button == 'RightButton' and 'right' or 'left']
	if not id then return end

	row.cooldownID = id
	row.label:SetText(row.entry.name)
	UI.CastTracker.WaitForCast(row)
	PH.RecordUse(row.entry, id)
end

local function NewRow(parent)
	local row = Mixin(CreateFrame('Button', nil, parent, 'SecureActionButtonTemplate'), Row)
	row:SetHeight(36)
	row:SetAttribute('useOnKeyDown', true)
	row:RegisterForClicks('LeftButtonDown', 'RightButtonDown')

	row.hover = UI.Fill(row, 'BACKGROUND', { 1, 1, 1, 0.04 })
	row.hover:SetAllPoints()
	row.hover:Hide()
	row.icon = UI.Icon(row, 32)
	row.icon:SetPoint('LEFT', 6, 0)
	UI.Edge(row, row.icon)
	row.cooldown = AddCooldown(row)
	row.star = AddStar(row)
	row.side = UI.Text(row, 11, Colors.text.muted)
	row.label = UI.Text(row, 13, Colors.text.primary)
	row.label:SetPoint('LEFT', row.icon, 'RIGHT', 12, 0)
	row.label:SetPoint('RIGHT', row.side, 'LEFT', -8, 0)
	row.label:SetJustifyH('LEFT')

	row:SetScript('OnEnter', ShowTooltip)
	row:SetScript('OnLeave', HideTooltip)
	row:SetScript('PostClick', OnUsed)
	return row
end

function PH.EntryList(parent)
	local list = PH.List(parent, NewRow, 42)
	local ticker

	local function ShowCooldowns()
		for _, row in ipairs(list.rows) do
			if row:IsVisible() then row:ShowCooldown() end
		end
	end

	local function CountDown()
		for _, row in ipairs(list.rows) do
			if row.countsDown and row:IsVisible() then row:ShowItemCooldown() end
		end
	end

	list:SetScript('OnEvent', PH.Throttle(0.5, ShowCooldowns))
	list:SetScript('OnShow', function()
		FrameUtil.RegisterFrameForEvents(list, COOLDOWN_EVENTS)
		-- toys go on cooldown when the cast is done, not on the click
		list:RegisterUnitEvent('UNIT_SPELLCAST_SUCCEEDED', 'player')
		ticker = C_Timer.NewTicker(1, CountDown)
	end)
	list:SetScript('OnHide', function()
		list:UnregisterAllEvents()
		ticker:Cancel()
	end)
	return list
end
