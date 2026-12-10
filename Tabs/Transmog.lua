local _, PH = ...

PH.TransmogTab = {}

function PH.TransmogTab.Build(parent)
    PH.BuildToyTab(PH.TransmogTab, parent, {
        key = "transmog",
        store = "customToys",
        items = {},
        toys = PH.TransmogToys,
        searchText = "Search transmog toys...",
        addText = "Add custom toy",
    })
end
