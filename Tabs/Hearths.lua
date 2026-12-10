local _, PH = ...

PH.HearthsTab = {}

function PH.HearthsTab.Build(parent)
    PH.BuildToyTab(PH.HearthsTab, parent, {
        key = "hearths",
        store = "customHearths",
        items = PH.HearthItems,
        toys = PH.HearthToys,
        searchText = "Search hearthstones...",
        addText = "Add custom hearthstone",
    })
end
