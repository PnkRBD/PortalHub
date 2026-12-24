local _, PH = ...

local UI = PH.UI

local TITLE_HEIGHT = 30

local List = {}

local function PlaceTitle(list, number, text, top)
	list.titles[number] = list.titles[number] or UI.Text(list.content, 13, UI.Colors.text.primary)
	list.titles[number]:SetPoint('LEFT', list.content, 'TOPLEFT', 6, -top - 18)
	list.titles[number]:SetText(text)
	list.titles[number]:Show()
end

local function PlaceRow(list, number, entry, top)
	local row = list.rows[number]
	if not row then
		row = list.NewRow(list.content)
		row.list = list
		list.rows[number] = row
	end
	row:SetPoint('TOPLEFT', 0, -top)
	row:SetPoint('TOPRIGHT', 0, -top)
	row:SetEntry(entry)
	row:Show()
end

-- an entry with a title is a heading, everything else gets a row
function List:SetEntries(entries)
	local top, rowCount, titleCount = 0, 0, 0
	for _, entry in ipairs(entries) do
		if entry.title then
			titleCount = titleCount + 1
			if top > 0 then top = top + 8 end
			PlaceTitle(self, titleCount, entry.title, top)
			top = top + TITLE_HEIGHT
		else
			rowCount = rowCount + 1
			PlaceRow(self, rowCount, entry, top)
			top = top + self.rowStep
		end
	end

	for number = rowCount + 1, #self.rows do self.rows[number]:Hide() end
	for number = titleCount + 1, #self.titles do self.titles[number]:Hide() end
	self:SetContentHeight(top + 8)
end

-- rows are kept and reused, NewRow only runs when the list runs out of them
function PH.List(parent, NewRow, rowStep)
	local list = Mixin(UI.ScrollArea(parent, 126), List)
	list.NewRow, list.rowStep = NewRow, rowStep
	list.rows, list.titles = {}, {}
	return list
end
