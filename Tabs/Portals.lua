local _, PH = ...

local Controls = PH.UI.Controls

local Portals = { label = 'Portals' }
PH.Tabs.Portals = Portals

function PH.PortalEntries(portals)
	local entries = {}
	for index, portal in ipairs(portals) do
		local spellID = PH.PortalSpell(portal)
		entries[index] = {
			id = spellID,
			left = PH.KnownSpell(spellID),
			name = portal.name,
			action = 'spell',
			tab = 'portals',
			star = spellID,
		}
	end
	return entries
end

local function GroupsWithPortals()
	local names, byName = {}, {}
	for _, group in ipairs(PH.PortalGroups) do
		if #PH.AvailablePortals(group.portals) > 0 then
			names[#names + 1] = group.name
			byName[group.name] = group.portals
		end
	end
	return names, byName
end

function Portals.Build(page)
	local names, byName = GroupsWithPortals()
	local picked = names[1]
	local list = PH.EntryList(page)
	list:SetPoint('TOPLEFT', 0, -46)
	list:SetPoint('BOTTOMRIGHT')

	local search

	-- searching looks through every expansion, not just the picked one
	function Portals.Refresh()
		local wanted = search.field:GetText()
		local portals = wanted == '' and PH.AvailablePortals(byName[picked]) or PH.AllPortals()
		list:SetEntries(PH.FilterAndSort(PH.PortalEntries(portals), wanted))
	end
	list.Refresh = Portals.Refresh

	search = Controls.SearchBox(page, 'Search portals...', Portals.Refresh)
	search:SetWidth(210)
	search:SetPoint('TOPLEFT', 218, 0)
	local groups = Controls.Dropdown(page, 210, names, function(name)
		picked = name
		search.field:SetText('')
		Portals.Refresh()
	end)
	groups:SetPoint('TOPLEFT')
end
