local _, PH = ...

local UI = PH.UI
local Colors = UI.Colors

local ROLE_ICONS = { TANK = 'roleicon-tank', HEALER = 'roleicon-healer', DAMAGER = 'roleicon-dps' }

local Card = {}

local function RatingColor(rating)
	if rating == 0 then return unpack(Colors.text.disabled) end
	if RaiderIO then
		local red, green, blue = RaiderIO.GetScoreColor(rating)
		return red, green, blue
	end

	local color = C_ChallengeMode.GetDungeonScoreRarityColor(rating)
	if color then return color:GetRGB() end
	return 1, 1, 1
end

function Card:SetEntry(entry)
	local spellID = PH.KnownSpell(entry.spellID)
	self.entry = entry
	self:SetAttribute('type1', spellID and 'spell')
	self:SetAttribute('spell1', spellID)

	self.name:SetText(entry.note and entry.name .. '  ' .. entry.note or entry.name)
	self.name:SetTextColor(entry.classColor:GetRGB())
	self.key:SetText(entry.level and ('+%d %s'):format(entry.level, entry.dungeon) or 'No key')
	self.key:SetTextColor(unpack(entry.level and Colors.text.secondary or Colors.text.disabled))
	self.rating:SetText(entry.rating)
	self.rating:SetTextColor(RatingColor(entry.rating))
	self.known:SetShown(spellID ~= nil)

	self.icon:SetShown(entry.spellID ~= nil)
	self.edge:SetShown(entry.spellID ~= nil)
	if entry.spellID then
		self.icon:SetTexture(C_Spell.GetSpellTexture(entry.spellID))
		self.icon:SetDesaturated(not spellID)
		self.icon:SetAlpha(spellID and 1 or 0.5)
	end
	self.name:SetPoint('BOTTOMLEFT', self, 'LEFT', entry.spellID and 56 or 12, 1)

	local role = ROLE_ICONS[entry.role]
	self.role:SetShown(role ~= nil)
	if role then self.role:SetAtlas(role) end
end

local function AddKeyLines(entry)
	GameTooltip:AddLine(entry.name, entry.classColor:GetRGB())
	if entry.level then
		GameTooltip:AddLine(('+%d %s'):format(entry.level, entry.dungeon), 0.9, 0.9, 0.9)
	else
		GameTooltip:AddLine('No key', 0.6, 0.6, 0.6)
	end
	if entry.rating > 0 then GameTooltip:AddLine('Rating: ' .. entry.rating, 0.8, 0.8, 0.8) end
end

local function ShowTooltip(card)
	local entry = card.entry
	card:SetBackdropBorderColor(unpack(Colors.border.light))
	GameTooltip:SetOwner(card, 'ANCHOR_RIGHT')
	if entry.unit then GameTooltip:SetUnit(entry.unit) else AddKeyLines(entry) end

	if entry.spellID then
		GameTooltip:AddLine(' ')
		if PH.KnownSpell(entry.spellID) then
			GameTooltip:AddLine('Click to teleport', 0.5, 1, 0.5)
		else
			GameTooltip:AddLine('Portal not learned', 1, 0.5, 0.5)
		end
	end
	if entry.Remove then GameTooltip:AddLine('Ctrl + right-click to remove', 0.5, 0.5, 0.5) end
	GameTooltip:Show()
end

local function HideTooltip(card)
	card:SetBackdropBorderColor(unpack(Colors.border.dark))
	GameTooltip:Hide()
end

local function OnUsed(card, button)
	local entry = card.entry
	if button == 'RightButton' then
		if entry.Remove and IsControlKeyDown() then entry.Remove() end
	elseif PH.KnownSpell(entry.spellID) then
		UI.CastTracker.WaitForCast(card)
	end
end

local function NewCard(parent)
	local card = CreateFrame('Button', nil, parent, 'SecureActionButtonTemplate, BackdropTemplate')
	Mixin(card, Card)
	card:SetHeight(56)
	-- keep the cast fill off the border
	card.castInset = 1
	card:SetAttribute('useOnKeyDown', true)
	card:SetAttribute('unit1', 'player')
	card:RegisterForClicks('LeftButtonDown', 'RightButtonDown')
	UI.PaintBox(card, Colors.background.light, Colors.border.dark)

	card.icon = UI.Icon(card, 36)
	card.icon:SetPoint('LEFT', 10, 0)
	card.edge = UI.Edge(card, card.icon)
	card.role = card:CreateTexture(nil, 'OVERLAY')
	card.role:SetSize(14, 14)
	card.role:SetPoint('BOTTOMRIGHT', card.icon, 4, -4)
	card.known = UI.Fill(card, 'OVERLAY', Colors.accent)
	card.known:SetWidth(2)
	card.known:SetPoint('TOPLEFT', 1, -1)
	card.known:SetPoint('BOTTOMLEFT', 1, 1)

	card.name = UI.Text(card, 13, Colors.text.primary)
	card.name:SetPoint('BOTTOMRIGHT', card, 'RIGHT', -75, 1)
	card.name:SetJustifyH('LEFT')
	card.name:SetWordWrap(false)
	card.key = UI.Text(card, 11, Colors.text.secondary)
	card.key:SetPoint('TOPLEFT', card.name, 'BOTTOMLEFT', 0, -2)
	card.rating = UI.Text(card, 13, Colors.text.primary)
	card.rating:SetPoint('TOP', card, 'RIGHT', -30, 0)
	UI.Text(card, 9, Colors.text.disabled, 'IO'):SetPoint('BOTTOM', card, 'RIGHT', -30, 1)

	card:SetScript('OnEnter', ShowTooltip)
	card:SetScript('OnLeave', HideTooltip)
	card:SetScript('PostClick', OnUsed)
	return card
end

function PH.CardList(parent) return PH.List(parent, NewCard, 62) end
