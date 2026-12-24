local _, PH = ...

local UI = PH.UI
local Colors = UI.Colors

-- a tab with toys in it, each one brings its own list and its own saved toys
function PH.ToyEntries(tab)
	local entries, listed = {}, {}

	local function Add(toy, action, owned, custom)
		listed[toy.id] = true
		entries[#entries + 1] = {
			id = toy.id,
			left = owned and toy.id or nil,
			name = toy.name,
			action = action,
			tab = tab.name,
			star = toy.id,
			custom = custom,
			isNew = owned and PH.NewEntries[toy.id] and not PortalHubDB.usedNew[toy.id],
		}
	end

	for _, item in ipairs(tab.items) do Add(item, 'item', C_Item.GetItemCount(item.id) > 0) end
	for _, toy in ipairs(tab.toys) do Add(toy, 'toy', PlayerHasToy(toy.id)) end
	-- we sometimes add a toy to the list later that people had already added
	for id, toy in pairs(PortalHubDB[tab.store]) do
		if not listed[id] then Add(toy, 'toy', PlayerHasToy(id), PortalHubDB[tab.store]) end
	end
	return entries
end

local function AddButton(page, hint, onClick)
	local button = CreateFrame('Button', nil, page)
	button:SetSize(28, 28)
	local fill = UI.Fill(button, 'BACKGROUND', { 1, 1, 1, 1 })
	fill:SetAllPoints()
	fill:SetAlpha(0.06)
	local plus = UI.Text(button, 16, Colors.text.muted, '+')
	plus:SetPoint('CENTER', 0, 1)

	button:SetScript('OnEnter', function()
		fill:SetAlpha(0.12)
		plus:SetTextColor(unpack(Colors.text.primary))
		GameTooltip:SetOwner(button, 'ANCHOR_RIGHT')
		GameTooltip:AddLine(hint)
		GameTooltip:Show()
	end)
	button:SetScript('OnLeave', function()
		fill:SetAlpha(0.06)
		plus:SetTextColor(unpack(Colors.text.muted))
		GameTooltip:Hide()
	end)
	button:SetScript('OnClick', onClick)
	return button
end

function PH.BuildToyTab(page, tab)
	local list = PH.EntryList(page)
	list:SetPoint('TOPLEFT', 0, -46)
	list:SetPoint('BOTTOMRIGHT')
	local search

	function tab.Refresh()
		local entries = PH.ToyEntries(tab)
		if not PortalHubDB.showUnowned then
			entries = tFilter(entries, function(entry) return entry.left end, true)
		end
		list:SetEntries(PH.FilterAndSort(entries, search.field:GetText()))
	end
	list.Refresh = tab.Refresh

	search = UI.Controls.SearchBox(page, tab.searchHint, tab.Refresh)
	search:SetWidth(210)
	search:SetPoint('TOPLEFT')

	local addScreen
	local add = AddButton(page, tab.addHint, function()
		addScreen = addScreen or PH.AddToyScreen(page, PortalHubDB[tab.store], tab.Refresh)
		addScreen:SetShown(not addScreen:IsShown())
	end)
	add:SetPoint('LEFT', search, 'RIGHT', 8, 0)
end
