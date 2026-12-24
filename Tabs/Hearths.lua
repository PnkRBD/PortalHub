local _, PH = ...

-- store is where the ones you add yourself are saved
PH.Tabs.Hearths = {
	label = 'Hearths',
	name = 'hearths',
	store = 'customHearths',
	items = PH.HearthItems,
	toys = PH.HearthToys,
	searchHint = 'Search hearthstones...',
	addHint = 'Add custom hearthstone',
	Build = PH.BuildToyTab,
}
