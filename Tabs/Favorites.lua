local _, PH = ...

local UI = PH.UI

local EMPTY = 'No favorites yet. Star items on other tabs\nto see them here. Recently used items\nwill also appear below.'

local Favorites = { label = 'Favorites' }
PH.Tabs.Favorites = Favorites

local function AddStarred(entries, tabEntries)
	for _, entry in ipairs(tabEntries) do
		if PortalHubDB.favorites[entry.star] and (entry.left or entry.right) then
			-- only know the teleport? then left click does that one too
			entry.left = entry.left or entry.right
			entry.side = entry.tab
			entry.custom, entry.isNew = nil, nil
			entries[#entries + 1] = entry
		end
	end
end

local function StillHave(recent)
	if recent.action == 'spell' then return C_SpellBook.IsSpellKnown(recent.id) end
	if recent.action == 'toy' then return PlayerHasToy(recent.id) end
	return C_Item.GetItemCount(recent.id) > 0
end

local function AddRecents(entries)
	for _, recent in ipairs(PortalHubDB.recents) do
		if not PortalHubDB.favorites[recent.id] and StillHave(recent) then
			local entry = CopyTable(recent)
			entry.left = recent.id
			entry.side = recent.tab
			entries[#entries + 1] = entry
		end
	end
end

function Favorites.Build(page)
	local list = PH.EntryList(page)
	list:SetPoint('TOPLEFT', 0, -4)
	list:SetPoint('BOTTOMRIGHT')
	local empty = UI.Text(page, 12, UI.Colors.text.muted, EMPTY)
	empty:SetPoint('TOP', 0, -44)

	function Favorites.Refresh()
		local entries = { { title = '|cffFFD700Favorites|r' } }
		AddStarred(entries, PH.PortalEntries(PH.AllPortals()))
		AddStarred(entries, PH.MageEntries())
		AddStarred(entries, PH.ToyEntries(PH.Tabs.Hearths))
		AddStarred(entries, PH.ToyEntries(PH.Tabs.Transmog))
		if #entries == 1 then entries = {} end

		local starred = #entries
		entries[starred + 1] = { title = '|cffAAAAAARecently Used|r' }
		AddRecents(entries)
		if #entries == starred + 1 then entries[starred + 1] = nil end

		empty:SetShown(#entries == 0)
		list:SetEntries(entries)
	end
	list.Refresh = Favorites.Refresh
end
