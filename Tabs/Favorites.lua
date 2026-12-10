local _, PH = ...

local UI = PH.UI
local Colors = UI.Colors

local ipairs = ipairs
local pairs = pairs
local CreateFrame = CreateFrame
local C_Spell_GetSpellTexture = C_Spell.GetSpellTexture
local PlayerHasToy = PlayerHasToy
local GetItemCount = C_Item.GetItemCount
local IsSpellKnown = C_SpellBook.IsSpellKnown
local UnitFactionGroup = UnitFactionGroup
local InCombatLockdown = InCombatLockdown
local unpack = unpack

PH.FavoritesTab = {}

local function CollectFavorites()
    local results = {}
    local favs = PortalHubDB.favorites
    local faction = UnitFactionGroup("player")
    local seen = {}
    local dungeonData = PH.DungeonPortalData

    for _, expName in ipairs(dungeonData.expansionOrder) do
        for _, entry in ipairs(dungeonData.expansions[expName]) do
            local spellID = PH.SelectSpellID(entry)
            if spellID and favs[spellID] and not seen[spellID] and IsSpellKnown(spellID) then
                seen[spellID] = true
                results[#results + 1] = {
                    id = spellID, favKey = spellID, name = entry.name,
                    action = "spell", tab = "portals",
                }
            end
        end
    end

    for _, entry in ipairs(PH.MagePortalData) do
        if not entry.faction or entry.faction == faction then
            local favID = entry.portalID or entry.teleportID
            if favs[favID] then
                local castID = (entry.portalID and IsSpellKnown(entry.portalID) and entry.portalID)
                    or (entry.teleportID and IsSpellKnown(entry.teleportID) and entry.teleportID)
                if castID then
                    results[#results + 1] = {
                        id = castID, favKey = favID, name = entry.name,
                        action = "spell", tab = "mage",
                    }
                end
            end
        end
    end

    for _, item in ipairs(PH.HearthItems) do
        if favs[item.id] and GetItemCount(item.id) > 0 then
            results[#results + 1] = {
                id = item.id, favKey = item.id, name = item.name,
                action = "item", tab = "hearths",
            }
        end
    end

    local listed = {}
    local function AddToy(id, name, tab)
        if favs[id] and not listed[id] and PlayerHasToy(id) then
            listed[id] = true
            results[#results + 1] = { id = id, favKey = id, name = name, action = "toy", tab = tab }
        end
    end

    for _, toy in ipairs(PH.HearthToys) do AddToy(toy.id, toy.name, "hearths") end
    for id, toy in pairs(PortalHubDB.customHearths) do AddToy(id, toy.name, "hearths") end
    for _, toy in ipairs(PH.TransmogToys) do AddToy(toy.id, toy.name, "transmog") end
    for id, toy in pairs(PortalHubDB.customToys) do AddToy(id, toy.name, "transmog") end

    return results
end

local function CollectRecents()
    local results = {}
    local favs = PortalHubDB.favorites
    for _, entry in ipairs(PortalHubDB.recents) do
        if not favs[entry.id] then
            local available
            if entry.action == "spell" then
                available = IsSpellKnown(entry.id)
            elseif entry.action == "toy" then
                available = PlayerHasToy(entry.id)
            else
                available = GetItemCount(entry.id) > 0
            end
            if available then
                results[#results + 1] = entry
            end
        end
    end
    return results
end

local function GetEntryIcon(entry)
    if entry.action == "spell" then
        return C_Spell_GetSpellTexture(entry.id) or PH.FALLBACK_SPELL_ICON
    end
    return PH.GetItemIcon(entry.id)
end

function PH.FavoritesTab.Build(parent)
    local scrollArea = CreateFrame("Frame", nil, parent)
    scrollArea:SetPoint("TOPLEFT", 0, -4)
    scrollArea:SetPoint("BOTTOMRIGHT", 0, 0)

    local scroll, scrollChild, updateThumb = PH.CreateScrollArea(scrollArea)

    local function CreateFavoriteRow(rowParent)
        local row = PH.SetupRowBase(rowParent)

        row._icon = row:CreateTexture(nil, "ARTWORK")
        row._icon:SetSize(PH.ICON_SIZE, PH.ICON_SIZE)
        row._icon:SetPoint("LEFT", 6, 0)
        row._icon:SetTexCoord(PH.ICON_ZOOM, 1 - PH.ICON_ZOOM, PH.ICON_ZOOM, 1 - PH.ICON_ZOOM)

        row._border = CreateFrame("Frame", nil, row, "BackdropTemplate")
        row._border:SetPoint("TOPLEFT", row._icon, -1, 1)
        row._border:SetPoint("BOTTOMRIGHT", row._icon, 1, -1)
        row._border:SetBackdrop(PH.ICON_BORDER_BACKDROP)
        row._border:SetBackdropBorderColor(0, 0, 0, 1)

        row._label = row:CreateFontString(nil, "OVERLAY")
        row._label:SetFont(UI.Font, 13, "")
        row._label:SetPoint("LEFT", row._icon, "RIGHT", 12, 0)
        row._label:SetPoint("RIGHT", row, "RIGHT", -50, 0)
        row._label:SetJustifyH("LEFT")

        row._tabHint = row:CreateFontString(nil, "OVERLAY")
        row._tabHint:SetFont(UI.Font, 10, "")
        row._tabHint:SetPoint("RIGHT", -10, 0)
        row._tabHint:SetJustifyH("RIGHT")
        row._tabHint:SetTextColor(unpack(Colors.text.muted))

        PH.BindHoverScripts(row)
        row:RegisterForClicks("LeftButtonDown")
        row:SetScript("PostClick", function(self)
            if not self._action then return end
            PH.FlashRow(self)
            PH.RecordUse(self._entryID, self._name, self._action, self._tabName)
        end)
        return row
    end

    local pool = PH.CreateRowPool(scrollChild, CreateFavoriteRow)

    local function AcquireRow()
        local row = pool.Acquire()
        row._icon:Show()
        row._border:Show()
        if row._unfavBtn then row._unfavBtn:Hide() end
        return row
    end

    local function SetupAsHeader(row, text)
        row._icon:Hide()
        row._border:Hide()
        row._label:ClearAllPoints()
        row._label:SetPoint("LEFT", 6, 0)
        row._label:SetText(text)
        row._tabHint:SetText("")
        row._action = nil
        row._tooltipKind = nil
        row:SetAttribute("type", nil)
        row._hoverBg:SetColorTexture(1, 1, 1, 0)
    end

    local function SetupAsEntry(row, entry)
        row._icon:SetTexture(GetEntryIcon(entry))
        row._label:ClearAllPoints()
        row._label:SetPoint("LEFT", row._icon, "RIGHT", 12, 0)
        row._label:SetPoint("RIGHT", row, "RIGHT", -50, 0)
        row._label:SetText(entry.name)
        row._label:SetTextColor(unpack(Colors.text.primary))
        row._tabHint:ClearAllPoints()
        row._tabHint:SetPoint("RIGHT", -10, 0)
        row._tabHint:SetText(entry.tab)

        row._entryID = entry.id
        row._name = entry.name
        row._action = entry.action
        row._tabName = entry.tab
        row._tooltipKind = entry.action
        row._tooltipID = entry.id

        row:SetAttribute("type", entry.action)
        if entry.action == "spell" then
            row:SetAttribute("unit", "player")
            row:SetAttribute("spell", entry.id)
        elseif entry.action == "toy" then
            row:SetAttribute("toy", entry.id)
        else
            row:SetAttribute("item", entry.name)
        end
    end

    local function AddUnfavButton(row, favKey, refreshFn)
        if not row._unfavBtn then
            local button = CreateFrame("Button", nil, row)
            button:SetSize(16, 16)
            button:SetPoint("RIGHT", -8, 0)
            button:SetNormalTexture(PH.STAR_PATH)
            button:GetNormalTexture():SetVertexColor(1, 0.82, 0, 1)
            button:SetFrameLevel(row:GetFrameLevel() + 5)
            button:SetScript("OnEnter", function(self)
                self:GetNormalTexture():SetVertexColor(1, 0.4, 0.4, 1)
            end)
            button:SetScript("OnLeave", function(self)
                self:GetNormalTexture():SetVertexColor(1, 0.82, 0, 1)
            end)
            row._unfavBtn = button
        end

        row._tabHint:ClearAllPoints()
        row._tabHint:SetPoint("RIGHT", -30, 0)

        local button = row._unfavBtn
        button:Show()
        button:SetScript("OnClick", function()
            PH.ToggleFavorite(favKey)
            refreshFn()
        end)
    end

    local emptyText = scrollArea:CreateFontString(nil, "OVERLAY")
    emptyText:SetFont(UI.Font, 12, "")
    emptyText:SetPoint("TOP", 0, -40)
    emptyText:SetTextColor(unpack(Colors.text.muted))
    emptyText:SetText("No favorites yet. Star items on other tabs\nto see them here. Recently used items\nwill also appear below.")
    emptyText:SetJustifyH("CENTER")
    emptyText:Hide()

    local function Refresh()
        if InCombatLockdown() then return end
        pool.ReleaseAll()

        local favorites = CollectFavorites()
        local recents = CollectRecents()
        local hasContent = #favorites > 0 or #recents > 0
        local y = 0

        if #favorites > 0 then
            local header = AcquireRow()
            SetupAsHeader(header, "|cffFFD700Favorites|r")
            PH.PlaceRow(header, scrollChild, y)
            y = y - 30

            for _, entry in ipairs(favorites) do
                local row = AcquireRow()
                SetupAsEntry(row, entry)
                AddUnfavButton(row, entry.favKey, Refresh)
                PH.PlaceRow(row, scrollChild, y)
                y = y - PH.ROW_SPACING
            end
        end

        if #recents > 0 then
            y = y - 8
            local header = AcquireRow()
            SetupAsHeader(header, "|cffAAAAAARecently Used|r")
            PH.PlaceRow(header, scrollChild, y)
            y = y - 30

            for _, entry in ipairs(recents) do
                local row = AcquireRow()
                SetupAsEntry(row, entry)
                PH.PlaceRow(row, scrollChild, y)
                y = y - PH.ROW_SPACING
            end
        end

        emptyText:SetShown(not hasContent)
        PH.FinishScrollLayout(scrollChild, scroll, updateThumb, y)
    end

    PH.FavoritesTab.Refresh = Refresh
end
