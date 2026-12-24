local _, PH = ...

-- toys only in here, no items
PH.Tabs.Transmog = {
	label = 'Transmog',
	settingLabel = 'Transmog toys',
	name = 'transmog',
	store = 'customToys',
	items = {},
	toys = PH.TransmogToys,
	searchHint = 'Search transmog toys...',
	addHint = 'Add custom toy',
	Build = PH.BuildToyTab,
}
