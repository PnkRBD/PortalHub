local _, PH = ...

local HOUSE_SPELL = 1233637

-- the little house beside the title, teleports to the first house you own
function PH.HouseButton(parent)
	local button = CreateFrame('Button', 'PortalHubHouseButton', parent, 'SecureActionButtonTemplate')
	button:SetSize(20, 20)
	button:RegisterForClicks('LeftButtonUp')
	button:SetAttribute('useOnKeyDown', false)

	local icon = button:CreateTexture(nil, 'ARTWORK')
	icon:SetAllPoints()
	icon:SetAtlas('homestone-minimap-icon-innerglow')
	icon:SetAlpha(0.85)
	local edge = PH.UI.Edge(button, button)
	edge:SetBackdropBorderColor(unpack(PH.UI.Colors.border.light))
	edge:Hide()

	button:SetScript('OnEnter', function()
		icon:SetAlpha(1)
		edge:Show()
		GameTooltip:SetOwner(button, 'ANCHOR_TOP')
		GameTooltip:SetSpellByID(HOUSE_SPELL)
		GameTooltip:AddLine(' ')
		GameTooltip:AddLine('Click to teleport home', 0.5, 1, 0.5)
		GameTooltip:Show()
	end)
	button:SetScript('OnLeave', function()
		icon:SetAlpha(0.85)
		edge:Hide()
		GameTooltip:Hide()
	end)

	local function SetHouse(house)
		button:SetAttribute('type', 'teleporthome')
		button:SetAttribute('house-neighborhood-guid', house.neighborhoodGUID)
		button:SetAttribute('house-guid', house.houseGUID)
		button:SetAttribute('house-plot-id', house.plotID)
	end

	EventUtil.RegisterOnceFrameEventAndCallback('PLAYER_HOUSE_LIST_UPDATED', function(houses)
		local house = houses[1]
		if not house then return end

		-- the answer can land mid fight, the button is locked until it's over
		if InCombatLockdown() then
			EventUtil.RegisterOnceFrameEventAndCallback('PLAYER_REGEN_ENABLED', function() SetHouse(house) end)
		else
			SetHouse(house)
		end
	end)
	C_Housing.GetPlayerOwnedHouses()
	return button
end
