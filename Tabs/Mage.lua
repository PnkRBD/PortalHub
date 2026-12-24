local _, PH = ...

local UI = PH.UI

local Mage = { label = 'Mage' }
if select(2, UnitClass('player')) == 'MAGE' then PH.Tabs.Mage = Mage end

local function MissingHalf(portalSpell, teleportSpell, city)
	if teleportSpell and not portalSpell and city.portalID then return '|cff80ccff(TP only)|r' end
	if portalSpell and not teleportSpell then return '|cffff80ff(Portal only)|r' end
end

-- left click is the portal for the group, right click the teleport for you
function PH.MageEntries()
	local entries = {}
	local faction = UnitFactionGroup('player')
	for _, city in ipairs(PH.MageCities) do
		if not city.faction or city.faction == faction then
			local portalSpell, teleportSpell = PH.KnownSpell(city.portalID), PH.KnownSpell(city.teleportID)
			entries[#entries + 1] = {
				id = portalSpell or teleportSpell or city.portalID or city.teleportID,
				left = portalSpell,
				right = teleportSpell,
				name = city.name,
				action = 'spell',
				tab = 'mage',
				star = city.portalID or city.teleportID,
				side = MissingHalf(portalSpell, teleportSpell, city),
			}
		end
	end
	return entries
end

function Mage.Build(page)
	local hint = UI.Text(page, 11, UI.Colors.text.muted, 'L-click: Portal (group)  \226\128\162  R-click: Teleport (solo)')
	hint:SetPoint('TOPLEFT', 6, -6)

	local list = PH.EntryList(page)
	list:SetPoint('TOPLEFT', 0, -28)
	list:SetPoint('BOTTOMRIGHT')

	function Mage.Refresh() list:SetEntries(PH.MageEntries()) end
end
