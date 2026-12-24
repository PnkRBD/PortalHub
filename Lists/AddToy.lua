local _, PH = ...

local UI = PH.UI
local Colors = UI.Colors

local ROW_STEP = 36
local MOST_RESULTS = 50

local owned = {}

local Result = {}

function Result:SetEntry(toy)
	self.entry = toy
	self.icon:SetTexture(toy.icon)
	self.name:SetText(toy.name)
	self.add:SetText(toy.listed and 'Listed' or 'Add')
	self.add:SetTextColor(unpack(toy.listed and { 0.4, 0.4, 0.4 } or { 0, 0.8, 0 }))
end

local function NewResult(parent)
	local row = Mixin(CreateFrame('Button', nil, parent), Result)
	row:SetHeight(32)
	local hover = UI.Fill(row, 'BACKGROUND', { 1, 1, 1, 0.04 })
	hover:SetAllPoints()
	hover:Hide()

	row.icon = UI.Icon(row, 24)
	row.icon:SetPoint('LEFT', 6, 0)
	row.name = UI.Text(row, 12, Colors.text.primary)
	row.name:SetPoint('LEFT', row.icon, 'RIGHT', 8, 0)
	row.name:SetPoint('RIGHT', -60, 0)
	row.name:SetJustifyH('LEFT')
	row.add = UI.Text(row, 11, Colors.text.muted)
	row.add:SetPoint('RIGHT', -8, 0)

	row:SetScript('OnEnter', function()
		hover:Show()
		GameTooltip:SetOwner(row, 'ANCHOR_RIGHT')
		GameTooltip:SetToyByItemID(row.entry.id)
		GameTooltip:Show()
	end)
	row:SetScript('OnLeave', function()
		hover:Hide()
		GameTooltip:Hide()
	end)
	row:SetScript('OnClick', function()
		if not row.entry.listed then row.list.Add(row.entry) end
	end)
	return row
end

local function ListedToys()
	local listed = {}
	for _, toys in ipairs({ PH.TransmogToys, PH.HearthToys, PH.HearthItems }) do
		for _, toy in ipairs(toys) do listed[toy.id] = true end
	end
	for id in pairs(PortalHubDB.customToys) do listed[id] = true end
	for id in pairs(PortalHubDB.customHearths) do listed[id] = true end
	return listed
end

local function FindByID(id, listed)
	if listed[id] then return {}, 'This toy is already in your list.' end

	local _, name, icon = C_ToyBox.GetToyInfo(id)
	if not name then return {}, 'No toy found with that ID.' end
	if not PlayerHasToy(id) then return {}, "You don't own this toy." end
	return { { id = id, name = name, icon = icon } }
end

local function OwnedToys()
	local toys = {}
	for index = 1, C_ToyBox.GetNumFilteredToys() do
		local id = C_ToyBox.GetToyFromIndex(index)
		if PlayerHasToy(id) then toys[#toys + 1] = id end
	end
	return toys
end

local function CheckedFilters(count, IsChecked)
	local checked = {}
	for index = 1, count do checked[index] = IsChecked(index) end
	return checked
end

-- the game only lists what the toy box filters let through, so open them all,
-- read it, and put them back how they were
local function ReadOwnedToys()
	local collected, unusable = C_ToyBox.GetCollectedShown(), C_ToyBox.GetUnusableShown()
	local sources = CheckedFilters(C_PetJournal.GetNumPetSources(), C_ToyBox.IsSourceTypeFilterChecked)
	local expansions = CheckedFilters(GetNumExpansions(), C_ToyBox.IsExpansionTypeFilterChecked)

	C_ToyBox.SetCollectedShown(true)
	C_ToyBox.SetUnusableShown(true)
	C_ToyBox.SetAllSourceTypeFilters(true)
	C_ToyBox.SetAllExpansionTypeFilters(true)
	C_ToyBox.SetFilterString('')
	owned = OwnedToys()

	C_ToyBox.SetCollectedShown(collected)
	C_ToyBox.SetUnusableShown(unusable)
	for index, checked in ipairs(sources) do C_ToyBox.SetSourceTypeFilter(index, checked) end
	for index, checked in ipairs(expansions) do C_ToyBox.SetExpansionTypeFilter(index, checked) end
	-- no toy box until the collections have been opened once
	C_ToyBox.SetFilterString(ToyBox and ToyBox.searchString or '')
end

local function FindByName(text, listed)
	local wanted, found = text:lower(), {}
	for _, id in ipairs(owned) do
		local _, name, icon = C_ToyBox.GetToyInfo(id)
		-- no name until the game has loaded the item
		if name and name:lower():find(wanted, 1, true) then
			found[#found + 1] = { id = id, name = name, icon = icon, listed = listed[id] }
		end
		if #found == MOST_RESULTS then break end
	end
	table.sort(found, function(first, second) return first.name < second.name end)
	return found, #found == 0 and 'No matching toys found.' or nil
end

local function FindToys(text)
	if text == '' then return {} end

	local id = tonumber(text:match('item:(%d+)') or text)
	if id then return FindByID(id, ListedToys()) end
	return FindByName(text, ListedToys())
end

-- covers the tab until you're done adding
function PH.AddToyScreen(parent, store, OnDone)
	local screen = CreateFrame('Frame', nil, parent)
	screen:SetAllPoints()
	screen:SetFrameLevel(parent:GetFrameLevel() + 50)
	screen:EnableMouse(true)
	screen:Hide()
	local red, green, blue = unpack(Colors.background.dark)
	UI.Fill(screen, 'BACKGROUND', { red, green, blue, 1 }):SetAllPoints()

	UI.Text(screen, 11, Colors.text.muted, 'Search your toys by name or paste an item ID.'):SetPoint('TOPLEFT', 4, -8)
	local close = UI.Controls.CrossButton(screen, 16, function() screen:Hide() end)
	close:SetPoint('TOPRIGHT', -2, -4)

	local list = PH.List(screen, NewResult, ROW_STEP)
	list:SetPoint('TOPLEFT', 4, -82)
	list:SetPoint('BOTTOMRIGHT')
	local note = UI.Text(list, 12, Colors.text.muted)
	note:SetPoint('TOP', 0, -20)

	local search

	local function Search()
		local found, why = FindToys(search.field:GetText())
		list:SetEntries(found)
		note:SetText(why)
	end

	search = UI.Controls.SearchBox(screen, 'Toy name or item ID...', PH.Throttle(0.3, Search))
	search:SetPoint('TOPLEFT', 4, -46)
	search:SetPoint('TOPRIGHT', -4, -46)
	search.field:SetScript('OnEnterPressed', Search)

	function list.Add(toy)
		store[toy.id] = { id = toy.id, name = toy.name }
		Search()
	end

	screen:SetScript('OnShow', function()
		ReadOwnedToys()
		search.field:SetText('')
		Search()
		search.field:SetFocus()
	end)
	screen:SetScript('OnHide', function()
		if parent:IsVisible() then OnDone() end
	end)
	return screen
end
