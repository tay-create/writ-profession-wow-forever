local _, addon = ...

WritProfessionAuctionTabMixin = {}

local ui = addon.uiText
local rowHeight = 33
local crateRowHeight = 36
local sectionHeaderHeight = 24
local reputationChoices = { 0, 175, 225, 300 }
local skillChoices = { 0, 75, 150, 225, 300 }
local continentChoices = { "all", "kalimdor", "easternKingdoms" }
local regionChoices = { "all" }
local categoryChoices = { "all", "herbs", "ore", "textiles", "curiosities", "fabrics", "ingots", "parts" }
local tierChoices = { "all", "apprentice", "journeyman", "expert", "artisan" }
local moneyChoices = { "all", "upTo5", "5To10", "over10" }
local continentLabels = {
    kalimdor = ui.continentKalimdor,
    easternKingdoms = ui.continentEasternKingdoms,
}
local sortModes = { "default", "name", "skill", "reputation", "money" }
local function sortModeLabel(mode)
    local labels = {
        default = ui.sortDefault,
        name = ui.sortName,
        skill = ui.sortSkill,
        reputation = ui.sortReputation,
        money = ui.sortMoney,
    }
    return labels[mode] or mode
end
local zoneContinents = {
    ["Alterac Mountains"] = "easternKingdoms",
    ["Arathi Highlands"] = "easternKingdoms",
    Ashenvale = "kalimdor",
    Azshara = "kalimdor",
    Badlands = "easternKingdoms",
    ["Blasted Lands"] = "easternKingdoms",
    ["Burning Steppes"] = "easternKingdoms",
    ["Deadwind Pass"] = "easternKingdoms",
    Desolace = "kalimdor",
    Duskwood = "easternKingdoms",
    ["Dustwallow Marsh"] = "kalimdor",
    ["Eastern Plaguelands"] = "easternKingdoms",
    Felwood = "kalimdor",
    Feralas = "kalimdor",
    ["Hillsbrad Foothills"] = "easternKingdoms",
    Moonglade = "kalimdor",
    ["Mount Hyjal"] = "kalimdor",
    Riverglades = "easternKingdoms",
    ["Searing Gorge"] = "easternKingdoms",
    Silithus = "kalimdor",
    ["Stonetalon Mountains"] = "kalimdor",
    ["Stranglethorn Vale"] = "easternKingdoms",
    ["Swamp of Sorrows"] = "easternKingdoms",
    Tanaris = "kalimdor",
    ["The Hinterlands"] = "easternKingdoms",
    ["Thousand Needles"] = "kalimdor",
    ["Un'Goro Crater"] = "kalimdor",
    ["Western Plaguelands"] = "easternKingdoms",
    Wetlands = "easternKingdoms",
    Winterspring = "kalimdor",
}
local function updateRegionChoices(continent)
    local zones = {}
    for zone, zoneContinent in pairs(zoneContinents) do
        if zoneContinent == continent then
            table.insert(zones, zone)
        end
    end
    table.sort(zones)

    for index = #regionChoices, 2, -1 do
        regionChoices[index] = nil
    end
    for _, zone in ipairs(zones) do
        table.insert(regionChoices, zone)
    end
end

local function buildRegionSet(slots)
    local set = {}
    for _, slot in ipairs(slots or {}) do
        if slot.value and slot.value ~= "all" then
            set[slot.value] = true
        end
    end
    return set
end

local function zoneMatchesRegions(zone, regionSet)
    if not next(regionSet) then
        return true
    end
    return zone ~= nil and regionSet[zone] == true
end
local categoryLabels = {
    all = ui.crateTypeAll,
    herbs = ui.crateTypeHerbs,
    ore = ui.crateTypeOre,
    textiles = ui.crateTypeTextiles,
    curiosities = ui.crateTypeCuriosities,
    fabrics = ui.crateTypeFabrics,
    ingots = ui.crateTypeIngots,
    parts = ui.crateTypeParts,
}
local tierLabels = {
    all = ui.crateTierAll,
    apprentice = ui.crateTierApprentice,
    journeyman = ui.crateTierJourneyman,
    expert = ui.crateTierExpert,
    artisan = ui.crateTierArtisan,
}
local moneyLabels = {
    all = ui.crateMoneyAll,
    upTo5 = ui.crateMoneyUpTo5,
    ["5To10"] = ui.crateMoney5To10,
    over10 = ui.crateMoneyOver10,
}
local professionIcons = {
    [0] = "Interface\\Icons\\INV_Scroll_03",
    "Interface\\Icons\\Trade_Alchemy",
    "Interface\\Icons\\Trade_BlackSmithing",
    "Interface\\Icons\\Trade_Engineering",
    "Interface\\Icons\\Trade_LeatherWorking",
    "Interface\\Icons\\Trade_Tailoring",
}

local function getItemName(itemID)
    return addon.GetItemName(itemID)
end

local function getItemIcon(itemID)
    return addon.GetItemIcon(itemID)
end

local function countSealedCrates()
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo) then
        return nil
    end
    local total = 0
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local itemID = info and info.itemID
            if itemID and not (issecretvalue and issecretvalue(itemID)) and addon.sealedCratesByID[itemID] then
                total = total + (info.stackCount or 1)
            end
        end
    end
    return total
end

local function belongsToProfession(itemID, index)
    if index == 0 then
        return true
    end
    for _, profession in ipairs(addon.writs[itemID]) do
        if profession == index then
            return true
        end
    end
    return false
end

local function createText(parent, font, text, point, relativePoint, x, y)
    local label = parent:CreateFontString(nil, "OVERLAY", font)
    label:SetPoint(point, parent, relativePoint, x, y)
    label:SetText(text)
    return label
end

local function setReadableText(label, red, green, blue)
    label:SetTextColor(red, green, blue, 1)
    label:SetShadowColor(0, 0, 0, 0.9)
    label:SetShadowOffset(1, -1)
end

local function createPanel(parent, name)
    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    local panel = CreateFrame("Frame", name, parent, template)
    local background = panel:CreateTexture(nil, "BACKGROUND")
    background:SetPoint("TOPLEFT", panel, "TOPLEFT", 3, -3)
    background:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -3, 3)
    background:SetColorTexture(0.09, 0.065, 0.045, 0.93)

    if panel.SetBackdrop then
        panel:SetBackdrop({
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        panel:SetBackdropBorderColor(0.72, 0.52, 0.25, 0.95)
    else
        local border = panel:CreateTexture(nil, "BORDER")
        border:SetPoint("TOPLEFT", panel, "TOPLEFT", 2, -2)
        border:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -2, -2)
        border:SetHeight(2)
        border:SetColorTexture(0.60, 0.42, 0.19, 0.8)
    end

    return panel
end

local function createDivider(parent, x, y, rightInset)
    local line = parent:CreateTexture(nil, "ARTWORK")
    line:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    line:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -rightInset, y)
    line:SetHeight(1)
    line:SetColorTexture(0.67, 0.46, 0.18, 0.55)
    return line
end

local function createFilterDropdown(parent, choices, getValue, labelFor, onChoose, width)
    local dropdown = CreateFrame("Frame", nil, parent, "UIDropDownMenuTemplate")
    UIDropDownMenu_SetWidth(dropdown, width or 132)
    UIDropDownMenu_Initialize(dropdown, function(_, level)
        for _, value in ipairs(choices) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = labelFor(value)
            info.checked = getValue() == value
            info.func = function()
                onChoose(value)
                UIDropDownMenu_SetSelectedValue(dropdown, value)
                UIDropDownMenu_SetText(dropdown, labelFor(value))
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)
    UIDropDownMenu_SetSelectedValue(dropdown, getValue())
    UIDropDownMenu_SetText(dropdown, labelFor(getValue()))
    return dropdown
end

local function getAddonVersion()
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        return C_AddOns.GetAddOnMetadata("WritProfession", "Version") or "1.2.0"
    end
    if GetAddOnMetadata then
        return GetAddOnMetadata("WritProfession", "Version") or "1.2.0"
    end
    return "1.2.0"
end

local function createRow(parent, frame)
    local row = CreateFrame("Button", nil, parent)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row:SetHeight(rowHeight)
    row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")

    row.background = row:CreateTexture(nil, "BACKGROUND")
    row.background:SetAllPoints()
    row.border = row:CreateTexture(nil, "BORDER")
    row.border:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 4, 0)
    row.border:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 0)
    row.border:SetHeight(1)
    row.border:SetColorTexture(0.56, 0.39, 0.16, 0.30)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(24, 24)
    row.icon:SetPoint("LEFT", row, "LEFT", 34, 0)
    row.checkbox = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
    row.checkbox:SetSize(24, 24)
    row.checkbox:SetPoint("LEFT", row, "LEFT", 5, 0)
    row.checkbox:SetScript("OnClick", function(checkbox)
        local checked = checkbox:GetChecked()
        frame.selectedIDs[row.itemID] = checked and true or nil
        if checked then
            frame:RequestRelatedItemNames(row.itemID)
        end
        frame:UpdateSelectionState()
    end)
    row.iconBorder = row:CreateTexture(nil, "OVERLAY")
    row.iconBorder:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    row.iconBorder:SetSize(33, 33)
    row.iconBorder:SetPoint("CENTER", row.icon, "CENTER", 0, 0)
    row.iconBorder:SetVertexColor(0.85, 0.68, 0.40)
    row.completedMark = row:CreateTexture(nil, "OVERLAY")
    row.completedMark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    row.completedMark:SetSize(16, 16)
    row.completedMark:SetPoint("TOPRIGHT", row.icon, "TOPRIGHT", 5, 5)
    row.completedMark:SetVertexColor(0.35, 1, 0.35)
    row.completedMark:Hide()
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 10, 0)
    row.name:SetPoint("RIGHT", row, "RIGHT", -217, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)

    row.skill = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.skill:SetPoint("RIGHT", row, "RIGHT", -153, 0)
    row.skill:SetWidth(60)
    row.skill:SetJustifyH("RIGHT")
    row.skill:SetTextColor(0.91, 0.75, 0.49)

    row.repBackground = row:CreateTexture(nil, "BORDER")
    row.repBackground:SetPoint("RIGHT", row, "RIGHT", -7, 0)
    row.repBackground:SetSize(139, 24)
    row.repBackground:SetColorTexture(0.14, 0.23, 0.12, 0.43)
    row.reputation = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.reputation:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    row.reputation:SetWidth(129)
    row.reputation:SetJustifyH("RIGHT")
    row.reputation:SetTextColor(0.71, 0.88, 0.54)

    row:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        if GameTooltip.SetItemByID then
            GameTooltip:SetItemByID(button.itemID)
        else
            GameTooltip:SetHyperlink("item:" .. button.itemID)
        end
        local recipe = addon.recipeData[button.itemID]
        if recipe and recipe.learnMode == "item" then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(ui.rightClickRecipe, 0.45, 0.95, 0.45)
        end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    row:SetScript("OnClick", function(button, mouseButton)
        if mouseButton == "RightButton" then
            frame:SearchRecipe(button.itemID)
            return
        end
        -- Left click does the same as checking the box and pressing Search:
        -- it selects the writ and searches every selected writ.
        frame.selectedIDs[button.itemID] = true
        if button.checkbox then
            button.checkbox:SetChecked(true)
        end
        frame:UpdateSelectionState()
        frame:SearchSelected()
    end)
    return row
end

local function createCrateRow(parent, frame)
    local row = CreateFrame("Button", nil, parent)
    row:RegisterForClicks("LeftButtonUp")
    row:SetHeight(crateRowHeight)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")

    row.background = row:CreateTexture(nil, "BACKGROUND")
    row.background:SetAllPoints()
    row.checkbox = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
    row.checkbox:SetSize(24, 24)
    row.checkbox:SetPoint("LEFT", row, "LEFT", 5, 0)
    row.checkbox:SetScript("OnClick", function(checkbox)
        local checked = checkbox:GetChecked()
        frame.selectedCrateIDs[row.itemID] = checked and true or nil
        if checked then
            frame:RequestCrateItemNames(row.itemID)
        end
        frame:UpdateSelectionState()
    end)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(24, 24)
    row.icon:SetPoint("LEFT", row, "LEFT", 34, 0)

    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 9, 0)
    row.name:SetPoint("RIGHT", row, "RIGHT", -244, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)

    row.tier = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.tier:SetPoint("RIGHT", row, "RIGHT", -170, 0)
    row.tier:SetWidth(78)
    row.tier:SetJustifyH("RIGHT")
    row.tier:SetTextColor(0.91, 0.75, 0.49)

    row.favor = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.favor:SetPoint("RIGHT", row, "RIGHT", -91, 0)
    row.favor:SetWidth(65)
    row.favor:SetJustifyH("RIGHT")
    row.favor:SetTextColor(0.71, 0.88, 0.54)

    row.money = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.money:SetPoint("RIGHT", row, "RIGHT", -9, 0)
    row.money:SetWidth(76)
    row.money:SetJustifyH("RIGHT")
    row.money:SetTextColor(0.95, 0.83, 0.48)

    row:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        if GameTooltip.SetItemByID then
            GameTooltip:SetItemByID(button.itemID)
        else
            GameTooltip:SetHyperlink("item:" .. button.itemID)
        end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    row:SetScript("OnClick", function(button)
        frame:SearchCrate(button.itemID)
    end)

    return row
end

local function createSectionHeader(parent, text)
    local header = CreateFrame("Frame", nil, parent)
    header:SetHeight(sectionHeaderHeight)
    header.background = header:CreateTexture(nil, "BACKGROUND")
    header.background:SetPoint("TOPLEFT", header, "TOPLEFT", 0, -2)
    header.background:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 1)
    header.background:SetColorTexture(0.24, 0.17, 0.09, 0.55)
    header.label = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    header.label:SetPoint("LEFT", header, "LEFT", 10, 0)
    header.label:SetText(text)
    header.label:SetTextColor(1, 0.82, 0.46)
    return header
end

function WritProfessionAuctionTabMixin:OnLoad()
    local browser = addon.GetBrowserSettings()
    local writSaved = browser.writ
    local crateSaved = browser.crate
    self.profession = tonumber(writSaved.profession) or 0
    self.reputationFilter = tonumber(writSaved.reputation) or 0
    self.skillFilter = tonumber(writSaved.skill) or 0
    self.continentFilter = writSaved.continent or "all"
    self.regionSlots = {}
    self.category = writSaved.category or "all"
    self.tier = writSaved.tier or "all"
    self.moneyFilter = writSaved.money or "all"
    self.hideCompleted = writSaved.hideCompleted and true or false
    self.showWrits = writSaved.showWrits ~= false
    self.showCrates = writSaved.showCrates ~= false
    self.sortMode = writSaved.sortMode or "default"
    self.sortedIDs = {}
    self.sortedCrates = {}
    self.selectedIDs = {}
    for itemID in pairs(writSaved.selected or {}) do
        if addon.writs[itemID] then
            self.selectedIDs[itemID] = true
        end
    end
    self.selectedCrateIDs = {}
    for itemID in pairs(crateSaved.selected or {}) do
        self.selectedCrateIDs[itemID] = true
    end
    self.completedIDs = {}
    self.completedCount = 0
    self.rows = {}
    self.zoneSectionHeaders = {}
    self.crateRows = {}
    self.professionButtons = {}
    self.requested = {}
    self.searchSequence = 0
    self.crateSearchSequence = 0

    if Auctionator and Auctionator.EventBus and Auctionator.Shopping and Auctionator.Shopping.Tab then
        Auctionator.EventBus:Register(self, {
            Auctionator.Shopping.Tab.Events.SearchStart,
            Auctionator.Shopping.Tab.Events.SearchEnd,
        })
    end

    for itemID in pairs(addon.writs) do
        table.insert(self.sortedIDs, itemID)
    end
    table.sort(self.sortedIDs)
    for _, crate in ipairs(addon.crates or {}) do
        table.insert(self.sortedCrates, crate)
    end
    table.sort(self.sortedCrates, function(left, right)
        return left.itemID < right.itemID
    end)

    self.sidebarPanel = createPanel(self)
    self.sidebarPanel:SetPoint("TOPLEFT", self, "TOPLEFT", 2, -8)
    self.sidebarPanel:SetPoint("BOTTOMRIGHT", self, "BOTTOMLEFT", 198, 7)

    self.mainPanel = createPanel(self)
    self.mainPanel:SetPoint("TOPLEFT", self, "TOPLEFT", 201, -8)
    self.mainPanel:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -3, 7)

    -- Keep labels on the panel's overlay layer so the panel background cannot dim them.
    local professionTitle = createText(self.sidebarPanel, "GameFontNormalLarge", ui.profession, "TOPLEFT", "TOPLEFT", 14, -11)
    setReadableText(professionTitle, 1, 0.82, 0)
    local searchTitle = createText(self.mainPanel, "GameFontNormalLarge", ui.find, "TOPLEFT", "TOPLEFT", 17, -11)
    setReadableText(searchTitle, 1, 0.82, 0)
    createDivider(self.sidebarPanel, 12, -43, 12)
    self.filterDivider = createDivider(self.mainPanel, 12, -171, 12)

    for index = 0, #addon.professionNames do
        local button = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
        button:SetSize(170, 32)
        button:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -64 - index * 39)
        button:SetText("")
        local normalTexture = button:GetNormalTexture()
        if normalTexture then
            normalTexture:SetVertexColor(0.85, 0.62, 0.47)
        end
        button.icon = button:CreateTexture(nil, "ARTWORK")
        button.icon:SetSize(21, 21)
        button.icon:SetPoint("LEFT", button, "LEFT", 10, 0)
        button.icon:SetTexture(professionIcons[index])
        button.label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        button.label:SetPoint("LEFT", button.icon, "RIGHT", 9, 0)
        button.label:SetPoint("RIGHT", button, "RIGHT", -7, 0)
        button.label:SetJustifyH("LEFT")
        button.label:SetWordWrap(false)
        button.label:SetText(index == 0 and ui.all or addon.professionNames[index])
        button.selectedMark = button:CreateTexture(nil, "OVERLAY")
        button.selectedMark:SetPoint("LEFT", button, "LEFT", 2, 0)
        button.selectedMark:SetSize(3, 22)
        button.selectedMark:SetColorTexture(1, 0.80, 0.35)
        button:SetScript("OnClick", function()
            if not self.showWrits then
                return
            end
            self.profession = index
            self:UpdateItems(false)
        end)
        self.professionButtons[index] = button
    end

    self.newsButton = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
    self.newsButton:SetSize(170, 28)
    self.newsButton:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -313)
    self.newsButton:SetText(ui.newsButton)
    self.newsButton:SetScript("OnClick", function()
        self:ShowPatchNotes()
    end)

    self.supplyButton = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
    self.supplyButton:SetSize(170, 28)
    self.supplyButton:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -347)
    self.supplyButton:SetText(ui.supplyButton)
    self.supplyButton:SetScript("OnClick", function()
        self:ShowSupplyQuests()
    end)

    self.hint = createText(self.sidebarPanel, "GameFontHighlightSmall", ui.hint, "BOTTOMLEFT", "BOTTOMLEFT", 15, 17)
    setReadableText(self.hint, 0.90, 0.84, 0.71)
    self.hint:SetWidth(165)
    self.hint:SetJustifyH("LEFT")
    self.hint:SetWordWrap(true)

    self.searchBox = CreateFrame("EditBox", nil, self, "InputBoxTemplate")
    self.searchBox:SetAutoFocus(false)
    self.searchBox:SetHeight(23)
    self.searchBox:SetPoint("TOPLEFT", self, "TOPLEFT", 221, -38)
    self.searchBox:SetPoint("TOPRIGHT", self, "TOPRIGHT", -176, -38)
    self.searchBox:SetScript("OnEscapePressed", function(box)
        box:ClearFocus()
    end)
    self.searchBox:SetScript("OnEnterPressed", function(box)
        box:ClearFocus()
    end)
    self.searchBox:SetScript("OnTextChanged", function()
        self:UpdateItems(false)
    end)

    self.sortButton = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
    self.sortButton:SetSize(144, 23)
    self.sortButton:SetPoint("TOPRIGHT", self, "TOPRIGHT", -24, -38)
    self.sortButton:SetScript("OnClick", function()
        self:CycleSortMode()
    end)
    self.sortButton:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetText(ui.sortTooltip, 1, 0.82, 0)
    end)
    self.sortButton:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    local updateFilterVisibility

    self.reputationLabel = createText(self.mainPanel, "GameFontNormalSmall", ui.reputationFilter, "TOPLEFT", "TOPLEFT", 17, -65)
    setReadableText(self.reputationLabel, 0.91, 0.78, 0.47)
    self.skillLabel = createText(self.mainPanel, "GameFontNormalSmall", ui.skillFilter, "TOPLEFT", "TOPLEFT", 192, -65)
    setReadableText(self.skillLabel, 0.91, 0.78, 0.47)

    self.reputationDropdown = createFilterDropdown(self, reputationChoices,
        function() return self.reputationFilter end,
        function(value) return value == 0 and ui.all or "+" .. value end,
        function(value)
            self.reputationFilter = value
            self:UpdateItems(false)
        end)
    self.reputationDropdown:SetPoint("TOPLEFT", self, "TOPLEFT", 201, -83)

    self.skillDropdown = createFilterDropdown(self, skillChoices,
        function() return self.skillFilter end,
        function(value) return value == 0 and ui.all or ui.skillUpTo:format(value) end,
        function(value)
            self.skillFilter = value
            self:UpdateItems(false)
        end)
    self.skillDropdown:SetPoint("TOPLEFT", self, "TOPLEFT", 376, -83)

    self.continentLabel = createText(self.mainPanel, "GameFontNormalSmall", ui.continentFilter,
        "TOPLEFT", "TOPLEFT", 367, -65)
    setReadableText(self.continentLabel, 0.91, 0.78, 0.47)

    local function clearWritSelection()
        if next(self.selectedIDs) then
            self.selectedIDs = {}
            self:UpdateSelectionState()
        end
    end

    local regionSlotsPerRow = 2
    -- UIDropDownMenu_SetWidth makes the whole dropdown frame 45px wider than
    -- the requested width. Step past that frame so slots and the +/- buttons
    -- never sit underneath the dropdown art.
    local regionDropdownFrameWidth = 150 + 45
    local regionSlotStepX = regionDropdownFrameWidth + 20
    local regionSlotStepY = 36

    local function layoutRegionSlots(showSlots)
        for index, slot in ipairs(self.regionSlots) do
            local column = (index - 1) % regionSlotsPerRow
            local row = math.floor((index - 1) / regionSlotsPerRow)
            slot.dropdown:ClearAllPoints()
            slot.dropdown:SetPoint("TOPLEFT", self, "TOPLEFT",
                201 + column * regionSlotStepX, -155 - row * regionSlotStepY)
            slot.dropdown:SetShown(showSlots)
        end

        local lastIndex = math.max(#self.regionSlots, 1) - 1
        local lastColumn = lastIndex % regionSlotsPerRow
        local lastRow = math.floor(lastIndex / regionSlotsPerRow)
        local buttonsX = 201 + lastColumn * regionSlotStepX + regionDropdownFrameWidth + 15
        local buttonsY = -157 - lastRow * regionSlotStepY

        self.addRegionButton:ClearAllPoints()
        self.addRegionButton:SetPoint("TOPLEFT", self, "TOPLEFT", buttonsX, buttonsY)
        self.addRegionButton:SetShown(showSlots)
        self.removeRegionButton:ClearAllPoints()
        self.removeRegionButton:SetPoint("TOPLEFT", self, "TOPLEFT", buttonsX + 30, buttonsY)
        self.removeRegionButton:SetShown(showSlots and #self.regionSlots > 1)
    end

    local function addRegionSlot()
        local slot = { value = "all" }
        slot.dropdown = createFilterDropdown(self, regionChoices,
            function() return slot.value end,
            function(value) return value == "all" and ui.regionAll or value end,
            function(value)
                slot.value = value
                clearWritSelection()
                self:UpdateItems(false)
            end, 150)
        slot.dropdown:SetPoint("TOPLEFT", self, "TOPLEFT", 201, -155)
        self.regionSlots[#self.regionSlots + 1] = slot
        return slot
    end

    self.continentDropdown = createFilterDropdown(self, continentChoices,
        function() return self.continentFilter end,
        function(value) return value == "all" and ui.all or continentLabels[value] end,
        function(value)
            self.continentFilter = value
            updateRegionChoices(value)
            for _, slot in ipairs(self.regionSlots) do
                slot.value = "all"
                UIDropDownMenu_SetSelectedValue(slot.dropdown, "all")
                UIDropDownMenu_SetText(slot.dropdown, ui.regionAll)
            end
            clearWritSelection()
            updateFilterVisibility()
            self:UpdateItems(false)
        end, 125)
    self.continentDropdown:SetPoint("TOPLEFT", self, "TOPLEFT", 551, -83)

    self.regionLabel = createText(self.mainPanel, "GameFontNormalSmall", ui.regionFilter,
        "TOPLEFT", "TOPLEFT", 17, -137)
    setReadableText(self.regionLabel, 0.91, 0.78, 0.47)

    -- Create the first dropdown before the buttons so the buttons always draw
    -- above it, even when the dropdown frame is wider than its visible art.
    addRegionSlot()

    self.addRegionButton = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
    self.addRegionButton:SetSize(25, 22)
    self.addRegionButton:SetFrameLevel(self:GetFrameLevel() + 2)
    self.addRegionButton:SetText("+")
    self.addRegionButton:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetText(ui.addRegion, 1, 0.82, 0)
    end)
    self.addRegionButton:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    self.addRegionButton:SetScript("OnClick", function()
        addRegionSlot()
        clearWritSelection()
        updateFilterVisibility()
        self:UpdateItems(false)
    end)

    self.removeRegionButton = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
    self.removeRegionButton:SetSize(25, 22)
    self.removeRegionButton:SetFrameLevel(self:GetFrameLevel() + 2)
    self.removeRegionButton:SetText("-")
    self.removeRegionButton:SetScript("OnEnter", function(button)
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:SetText(ui.removeRegion, 1, 0.82, 0)
    end)
    self.removeRegionButton:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    self.removeRegionButton:SetScript("OnClick", function()
        local slot = table.remove(self.regionSlots)
        if slot then
            slot.dropdown:Hide()
        end
        clearWritSelection()
        updateFilterVisibility()
        self:UpdateItems(false)
    end)

    self.categoryLabel = createText(self.mainPanel, "GameFontNormalSmall", ui.crateFilterType,
        "TOPLEFT", "TOPLEFT", 17, -101)
    setReadableText(self.categoryLabel, 0.91, 0.78, 0.47)
    self.tierLabel = createText(self.mainPanel, "GameFontNormalSmall", ui.crateFilterTier,
        "TOPLEFT", "TOPLEFT", 192, -101)
    setReadableText(self.tierLabel, 0.91, 0.78, 0.47)

    self.categoryDropdown = createFilterDropdown(self, categoryChoices,
        function() return self.category end,
        function(value) return categoryLabels[value] end,
        function(value)
            self.category = value
            self:UpdateItems(false)
        end)
    self.categoryDropdown:SetPoint("TOPLEFT", self, "TOPLEFT", 201, -119)

    self.tierDropdown = createFilterDropdown(self, tierChoices,
        function() return self.tier end,
        function(value) return tierLabels[value] end,
        function(value)
            self.tier = value
            self:UpdateItems(false)
        end)
    self.tierDropdown:SetPoint("TOPLEFT", self, "TOPLEFT", 376, -119)

    self.moneyLabel = createText(self.mainPanel, "GameFontNormalSmall", ui.crateFilterMoney,
        "TOPLEFT", "TOPLEFT", 367, -101)
    setReadableText(self.moneyLabel, 0.91, 0.78, 0.47)
    self.moneyDropdown = createFilterDropdown(self, moneyChoices,
        function() return self.moneyFilter end,
        function(value) return moneyLabels[value] end,
        function(value)
            self.moneyFilter = value
            self:UpdateItems(false)
        end, 125)
    self.moneyDropdown:SetPoint("TOPLEFT", self, "TOPLEFT", 551, -119)

    updateFilterVisibility = function()
        local showWritFilters = self.showWrits
        self.reputationLabel:SetShown(showWritFilters)
        self.reputationDropdown:SetShown(showWritFilters)
        self.skillLabel:SetShown(showWritFilters)
        self.skillDropdown:SetShown(showWritFilters)
        self.continentLabel:SetShown(showWritFilters)
        self.continentDropdown:SetShown(showWritFilters)

        local showRegionFilter = showWritFilters and self.continentFilter ~= "all"
        self.regionLabel:SetShown(showRegionFilter)

        local regionRows = math.max(1, math.ceil(#self.regionSlots / regionSlotsPerRow))
        local regionExtraHeight = showRegionFilter and (regionRows - 1) * regionSlotStepY or 0
        layoutRegionSlots(showRegionFilter)

        local showCrateFilters = self.showCrates
        self.categoryLabel:SetShown(showCrateFilters)
        self.categoryDropdown:SetShown(showCrateFilters)
        self.tierLabel:SetShown(showCrateFilters)
        self.tierDropdown:SetShown(showCrateFilters)
        self.moneyLabel:SetShown(showCrateFilters)
        self.moneyDropdown:SetShown(showCrateFilters)

        local controlsY = (showRegionFilter and -181 or -145) - regionExtraHeight
        local controlsLabelY = (showRegionFilter and -177 or -141) - regionExtraHeight
        self.selectVisible:ClearAllPoints()
        self.selectVisible:SetPoint("TOPLEFT", self, "TOPLEFT", 214, controlsY)
        self.selectVisibleLabel:ClearAllPoints()
        self.selectVisibleLabel:SetPoint("TOPLEFT", self.mainPanel, "TOPLEFT", 42, controlsLabelY)
        self.showWritsCheckbox:ClearAllPoints()
        self.showWritsCheckbox:SetPoint("TOPLEFT", self, "TOPLEFT", 395, controlsY)
        self.showWritsLabel:ClearAllPoints()
        self.showWritsLabel:SetPoint("TOPLEFT", self.mainPanel, "TOPLEFT", 223, controlsLabelY)
        self.showCratesCheckbox:ClearAllPoints()
        self.showCratesCheckbox:SetPoint("TOPLEFT", self, "TOPLEFT", 510, controlsY)
        self.showCratesLabel:ClearAllPoints()
        self.showCratesLabel:SetPoint("TOPLEFT", self.mainPanel, "TOPLEFT", 338, controlsLabelY)

        local dividerY = (showRegionFilter and -207 or -171) - regionExtraHeight
        self.filterDivider:ClearAllPoints()
        self.filterDivider:SetPoint("TOPLEFT", self.mainPanel, "TOPLEFT", 12, dividerY)
        self.filterDivider:SetPoint("TOPRIGHT", self.mainPanel, "TOPRIGHT", -12, dividerY)
        self.list:ClearAllPoints()
        self.list:SetPoint("TOPLEFT", self, "TOPLEFT", 213, (showRegionFilter and -214 or -178) - regionExtraHeight)
        self.list:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -33, 68)
    end

    self.list = CreateFrame("ScrollFrame", nil, self, "UIPanelScrollFrameTemplate")
    self.list:SetPoint("TOPLEFT", self, "TOPLEFT", 213, -178)
    self.list:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -33, 68)
    self.listContent = CreateFrame("Frame", nil, self.list)
    self.listContent:SetSize(500, 1)
    self.list:SetScrollChild(self.listContent)
    self.list:SetScript("OnSizeChanged", function(scroll)
        self.listContent:SetWidth(math.max(1, scroll:GetWidth()))
    end)

    self.selectVisible = CreateFrame("CheckButton", nil, self, "UICheckButtonTemplate")
    self.selectVisible:SetSize(22, 22)
    self.selectVisible:SetPoint("TOPLEFT", self, "TOPLEFT", 214, -145)
    self.selectVisible:SetScript("OnClick", function(checkbox)
        local checked = checkbox:GetChecked()
        for _, itemID in ipairs(self.showWrits and self.filteredIDs or {}) do
            self.selectedIDs[itemID] = checked and true or nil
            if checked then
                self:RequestRelatedItemNames(itemID)
            end
        end
        self:UpdateSelectionState()
    end)
    self.selectVisibleLabel = createText(self.mainPanel, "GameFontHighlightSmall", ui.selectVisible,
        "TOPLEFT", "TOPLEFT", 42, -141)
    setReadableText(self.selectVisibleLabel, 0.90, 0.84, 0.71)

    self.showWritsCheckbox = CreateFrame("CheckButton", nil, self, "UICheckButtonTemplate")
    self.showWritsCheckbox:SetSize(22, 22)
    self.showWritsCheckbox:SetPoint("TOPLEFT", self, "TOPLEFT", 395, -145)
    self.showWritsCheckbox:SetChecked(true)
    self.showWritsCheckbox:SetScript("OnClick", function(checkbox)
        self.showWrits = checkbox:GetChecked()
        updateFilterVisibility()
        self:UpdateItems(true)
    end)
    self.showWritsLabel = createText(self.mainPanel, "GameFontHighlightSmall", ui.showWrits,
        "TOPLEFT", "TOPLEFT", 223, -141)
    setReadableText(self.showWritsLabel, 0.90, 0.84, 0.71)

    self.showCratesCheckbox = CreateFrame("CheckButton", nil, self, "UICheckButtonTemplate")
    self.showCratesCheckbox:SetSize(22, 22)
    self.showCratesCheckbox:SetPoint("TOPLEFT", self, "TOPLEFT", 510, -145)
    self.showCratesCheckbox:SetChecked(true)
    self.showCratesCheckbox:SetScript("OnClick", function(checkbox)
        self.showCrates = checkbox:GetChecked()
        updateFilterVisibility()
        self:UpdateItems(true)
    end)
    self.showCratesLabel = createText(self.mainPanel, "GameFontHighlightSmall", ui.showCrates,
        "TOPLEFT", "TOPLEFT", 338, -141)
    setReadableText(self.showCratesLabel, 0.90, 0.84, 0.71)

    self.showWritsCheckbox:SetChecked(self.showWrits)
    self.showCratesCheckbox:SetChecked(self.showCrates)

    -- Restore the region filters once every control exists.
    if self.continentFilter ~= "all" then
        updateRegionChoices(self.continentFilter)
        for index, value in ipairs(writSaved.regions or {}) do
            while #self.regionSlots < index do
                addRegionSlot()
            end
            local slot = self.regionSlots[index]
            slot.value = value
            UIDropDownMenu_SetSelectedValue(slot.dropdown, value)
            UIDropDownMenu_SetText(slot.dropdown, value == "all" and ui.regionAll or value)
        end
    end

    updateFilterVisibility()

    self.writSectionHeader = createSectionHeader(self.listContent, ui.writSection)
    self.hideCompletedCheckbox = CreateFrame("CheckButton", nil, self.writSectionHeader, "UICheckButtonTemplate")
    self.hideCompletedCheckbox:SetSize(20, 20)
    self.hideCompletedCheckbox:SetPoint("RIGHT", self.writSectionHeader, "RIGHT", -8, 0)
    self.hideCompletedCheckbox:SetScript("OnClick", function(checkbox)
        self.hideCompleted = checkbox:GetChecked() and true or false
        self:UpdateItems(true)
    end)
    self.hideCompletedLabel = self.writSectionHeader:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    self.hideCompletedLabel:SetPoint("RIGHT", self.hideCompletedCheckbox, "LEFT", -4, 0)
    self.hideCompletedLabel:SetText(ui.hideCompleted)
    self.hideCompletedLabel:SetTextColor(0.90, 0.84, 0.71)
    self.hideCompletedLabel:SetShadowColor(0, 0, 0, 0.9)
    self.hideCompletedLabel:SetShadowOffset(1, -1)
    self.crateSectionHeader = createSectionHeader(self.listContent, ui.crateSection)

    self.count = createText(self.mainPanel, "GameFontHighlightSmall", "", "BOTTOMLEFT", "BOTTOMLEFT", 14, 12)
    setReadableText(self.count, 0.90, 0.84, 0.71)
    self.progress = createText(self.mainPanel, "GameFontHighlightSmall", "", "BOTTOMLEFT", "BOTTOMLEFT", 14, 29)
    setReadableText(self.progress, 0.90, 0.84, 0.71)
    self.summary = createText(self.mainPanel, "GameFontHighlightSmall", "", "BOTTOMLEFT", "BOTTOMLEFT", 14, 46)
    setReadableText(self.summary, 1, 0.82, 0.46)
    self.searchButton = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
    self.searchButton:SetSize(205, 29)
    self.searchButton:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -19, 16)
    self.searchButton:SetScript("OnClick", function()
        self:SearchSelected()
    end)

    self.empty = createText(self.listContent, "GameFontHighlight", ui.combinedEmpty, "TOPLEFT", "TOPLEFT", 12, -17)
    setReadableText(self.empty, 0.90, 0.84, 0.71)
    self.empty:Hide()

    self:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    self:RegisterEvent("QUEST_LOG_UPDATE")
    self:RegisterEvent("QUEST_TURNED_IN")
    self:SetScript("OnEvent", function(frame, event, itemID, success)
        if event == "GET_ITEM_INFO_RECEIVED" then
            if frame.pendingRecipeItemID == itemID then
                local recipeName = getItemName(itemID)
                if recipeName then
                    frame.pendingRecipeItemID = nil
                    frame:SearchTerms({ recipeName }, 1, itemID)
                end
            end
            frame:OnCrateSearchItemLoaded(itemID, success)
            if (addon.writs[itemID] or addon.cratesByID[itemID]) and frame:IsShown() then
                frame:UpdateItems(true)
            elseif next(frame.selectedCrateIDs) then
                frame:UpdateSelectionState()
            end
        elseif frame:IsShown() then
            frame:RefreshCompletedWrits()
            frame:UpdateItems(true)
        end
    end)

    self:RefreshCompletedWrits()
    self:UpdateItems(false)
end

-- Show or hide the writ and crate sections. The checkbox scripts update the
-- filter layout, so they are reused instead of duplicating that logic.
function WritProfessionAuctionTabMixin:SetView(showWrits, showCrates)
    local writScript = self.showWritsCheckbox:GetScript("OnClick")
    self.showWritsCheckbox:SetChecked(showWrits and true or false)
    if writScript then
        writScript(self.showWritsCheckbox)
    end
    local crateScript = self.showCratesCheckbox:GetScript("OnClick")
    self.showCratesCheckbox:SetChecked(showCrates and true or false)
    if crateScript then
        crateScript(self.showCratesCheckbox)
    end
end

function WritProfessionAuctionTabMixin:RefreshCompletedWrits()
    local completed = {}
    local count = 0
    for _, itemID in ipairs(self.sortedIDs) do
        if addon.IsWritCompleted(itemID) then
            completed[itemID] = true
            count = count + 1
        end
    end
    self.completedIDs = completed
    self.completedCount = count
end

function WritProfessionAuctionTabMixin:OnShow()
    self:RefreshCompletedWrits()
    local itemIDs = {}
    for _, itemID in ipairs(self.sortedIDs) do
        table.insert(itemIDs, itemID)
    end
    for _, crate in ipairs(self.sortedCrates) do
        table.insert(itemIDs, crate.itemID)
    end
    for _, itemID in ipairs(itemIDs) do
        if not self.requested[itemID] then
            self.requested[itemID] = true
            if C_Item and C_Item.RequestLoadItemDataByID then
                C_Item.RequestLoadItemDataByID(itemID)
            elseif Item and Item.CreateFromItemID then
                Item:CreateFromItemID(itemID):ContinueOnItemLoad(function()
                    if self:IsShown() then
                        self:UpdateItems(true)
                    end
                end)
            end
        end
    end
    self:UpdateItems(true)
    if type(WritProfessionSettings) ~= "table" then
        WritProfessionSettings = {}
    end
    local version = getAddonVersion()
    if self.autoPatchNotesShownVersion ~= version and WritProfessionSettings.lastSeenPatch ~= version then
        self.autoPatchNotesShownVersion = version
        WritProfessionSettings.lastSeenPatch = version
        self:ShowPatchNotes()
    end
end

function WritProfessionAuctionTabMixin:ShowPatchNotes()
    if not self.patchNotes then
        local popup = createPanel(UIParent, "WritProfessionPatchNotesFrame" .. (self.frameSuffix or ""))
        popup:SetSize(550, 365)
        popup:SetPoint("CENTER", UIParent, "CENTER", 0, 45)
        popup:SetFrameStrata("DIALOG")
        popup:SetClampedToScreen(true)
        popup:EnableMouse(true)
        popup:SetMovable(true)
        popup:RegisterForDrag("LeftButton")
        popup:SetScript("OnDragStart", popup.StartMoving)
        popup:SetScript("OnDragStop", popup.StopMovingOrSizing)

        local title = createText(popup, "GameFontNormalLarge", ui.newsTitle, "TOPLEFT", "TOPLEFT", 25, -24)
        title:SetTextColor(1, 0.82, 0.46)
        createDivider(popup, 22, -53, 22)

        local intro = createText(popup, "GameFontHighlight", ui.newsIntro, "TOPLEFT", "TOPLEFT", 26, -70)
        intro:SetWidth(498)
        intro:SetJustifyH("LEFT")
        intro:SetJustifyV("TOP")
        intro:SetWordWrap(true)

        local details = createText(popup, "GameFontHighlight", ui.newsDetails, "TOPLEFT", "TOPLEFT", 26, -141)
        details:SetWidth(498)
        details:SetJustifyH("LEFT")
        details:SetJustifyV("TOP")
        details:SetWordWrap(true)

        local close = CreateFrame("Button", nil, popup, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", popup, "TOPRIGHT", -5, -6)
        local ok = CreateFrame("Button", nil, popup, "UIPanelButtonTemplate")
        ok:SetSize(135, 28)
        ok:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -23, 17)
        ok:SetText(ui.newsClose)
        ok:SetScript("OnClick", function() popup:Hide() end)

        if UISpecialFrames then
            table.insert(UISpecialFrames, "WritProfessionPatchNotesFrame" .. (self.frameSuffix or ""))
        end
        self.patchNotes = popup
    end
    self.patchNotes:Show()
end

function WritProfessionAuctionTabMixin:ShowSupplyQuests()
    if not self.supplyFrame then
        local popup = createPanel(UIParent, "WritProfessionSupplyFrame" .. (self.frameSuffix or ""))
        popup:SetSize(620, 540)
        popup:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
        popup:SetFrameStrata("DIALOG")
        popup:SetClampedToScreen(true)
        popup:EnableMouse(true)
        popup:SetMovable(true)
        popup:RegisterForDrag("LeftButton")
        popup:SetScript("OnDragStart", popup.StartMoving)
        popup:SetScript("OnDragStop", popup.StopMovingOrSizing)

        local title = createText(popup, "GameFontNormalLarge", ui.supplyTitle, "TOPLEFT", "TOPLEFT", 24, -20)
        title:SetTextColor(1, 0.82, 0.46)
        createDivider(popup, 22, -49, 22)

        local scroll = CreateFrame("ScrollFrame", nil, popup, "UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT", popup, "TOPLEFT", 16, -60)
        scroll:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -34, 58)
        local content = CreateFrame("Frame", nil, scroll)
        content:SetSize(540, 1)
        scroll:SetScrollChild(content)

        local y = 0
        local function addLabel(text, font, color, gap)
            local label = content:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
            label:SetPoint("TOPLEFT", content, "TOPLEFT", 4, -y)
            label:SetWidth(510)
            label:SetJustifyH("LEFT")
            label:SetJustifyV("TOP")
            label:SetWordWrap(true)
            label:SetText(text or "")
            if color then
                label:SetTextColor(color[1], color[2], color[3])
                label:SetShadowColor(0, 0, 0, 0.9)
                label:SetShadowOffset(1, -1)
            end
            local height = label:GetStringHeight()
            if not height or height <= 0 then
                height = 14 * math.max(1, math.ceil(#(text or "") / 78))
            end
            y = y + height + (gap or 4)
            return label
        end

        local function addDivider()
            local line = content:CreateTexture(nil, "ARTWORK")
            line:SetPoint("TOPLEFT", content, "TOPLEFT", 4, -y)
            line:SetPoint("TOPRIGHT", content, "TOPRIGHT", -20, -y)
            line:SetHeight(1)
            line:SetColorTexture(0.67, 0.46, 0.18, 0.55)
            y = y + 9
        end

        local function addMapButton(destination)
            local button = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
            button:SetSize(120, 22)
            button:SetPoint("TOPLEFT", content, "TOPLEFT", 4, -y)
            button:SetText(ui.supplyMap)
            button:SetScript("OnClick", function()
                self:SetSupplyWaypoint(destination)
            end)
            y = y + 28
        end

        local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
        local destination = faction == "Horde" and ui.supplyHorde or ui.supplyAlliance

        addLabel(ui.supplyIntro, "GameFontHighlightSmall", { 0.90, 0.84, 0.71 }, 6)
        addLabel(ui.supplySource, "GameFontHighlightSmall", { 0.90, 0.84, 0.71 }, 6)
        self.supplyProgressLabel = addLabel("", "GameFontNormal", { 0.66, 0.84, 1 }, 6)
        addLabel(ui.supplyTotal, "GameFontHighlightSmall", { 0.71, 0.88, 0.54 }, 4)
        addLabel(ui.supplySealedNote, "GameFontHighlightSmall", { 0.90, 0.84, 0.71 }, 8)
        addDivider()

        for index, step in ipairs(ui.supplySteps or {}) do
            addLabel(step.title, "GameFontNormal", { 1, 0.82, 0.46 }, 4)
            addLabel(step.requirement, "GameFontHighlightSmall", { 0.94, 0.88, 0.74 }, 3)
            addLabel(step.action, "GameFontHighlightSmall", { 0.94, 0.88, 0.74 }, 3)
            if index == 1 then
                self.supplyLabelStatusLabel = addLabel("", "GameFontHighlightSmall", { 1, 0.82, 0.46 }, 4)
                local markButton = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
                markButton:SetSize(215, 20)
                markButton:SetPoint("TOPLEFT", content, "TOPLEFT", 4, -y)
                markButton:SetScript("OnClick", function()
                    addon.SetShippingLabelCompleted(not addon.IsShippingLabelCompleted())
                    self:UpdateSupplyStatus()
                end)
                y = y + 26
                self.supplyLabelButton = markButton
            elseif index == 2 then
                self.supplyCrateCountLabel = addLabel("", "GameFontHighlightSmall", { 0.94, 0.88, 0.74 }, 4)
            end
            addLabel(ui.supplyTurnIn:format(destination.npc, destination.zone, destination.x, destination.y),
                "GameFontHighlightSmall", { 0.56, 0.84, 1 }, 4)
            addMapButton(destination)
            addLabel(step.reward, "GameFontHighlightSmall", { 0.71, 0.88, 0.54 }, 8)
            addDivider()
        end

        addLabel(ui.supplyChoiceTitle, "GameFontNormal", { 1, 0.82, 0.46 }, 4)
        addLabel(ui.supplyChoiceJourneyman, "GameFontHighlightSmall", { 0.94, 0.88, 0.74 }, 3)
        addLabel(ui.supplyChoiceExpert, "GameFontHighlightSmall", { 0.94, 0.88, 0.74 }, 3)
        addLabel(ui.supplyChoiceArtisan, "GameFontHighlightSmall", { 0.94, 0.88, 0.74 }, 8)
        addLabel(ui.supplyNote, "GameFontHighlightSmall", { 0.90, 0.84, 0.71 }, 5)
        addLabel(ui.supplyTip, "GameFontHighlightSmall", { 0.71, 0.88, 0.54 }, 8)

        content:SetHeight(math.max(1, y))

        local close = CreateFrame("Button", nil, popup, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", popup, "TOPRIGHT", -5, -6)
        local ok = CreateFrame("Button", nil, popup, "UIPanelButtonTemplate")
        ok:SetSize(135, 28)
        ok:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -23, 17)
        ok:SetText(ui.newsClose)
        ok:SetScript("OnClick", function() popup:Hide() end)

        if UISpecialFrames then
            table.insert(UISpecialFrames, "WritProfessionSupplyFrame" .. (self.frameSuffix or ""))
        end
        self.supplyFrame = popup
    end

    self.supplyProgressLabel:SetText(ui.supplyProgress:format(self.completedCount or 0, #self.sortedIDs))
    self:UpdateSupplyStatus()

    self.supplyFrame:Show()
end

function WritProfessionAuctionTabMixin:UpdateSupplyStatus()
    if self.supplyLabelStatusLabel then
        local labelDone = addon.IsShippingLabelCompleted()
        self.supplyLabelStatusLabel:SetText(labelDone and ui.supplyLabelCompleted or ui.supplyLabelAvailable)
        if labelDone then
            self.supplyLabelStatusLabel:SetTextColor(0.45, 0.95, 0.45)
        else
            self.supplyLabelStatusLabel:SetTextColor(1, 0.82, 0.46)
        end
        if self.supplyLabelButton then
            self.supplyLabelButton:SetText(labelDone and ui.supplyLabelUnmark or ui.supplyLabelMark)
        end
    end

    if self.supplyCrateCountLabel then
        local sealedCrates = countSealedCrates()
        if sealedCrates then
            self.supplyCrateCountLabel:SetText(ui.supplyCratesInBags:format(sealedCrates))
        end
    end
end

function WritProfessionAuctionTabMixin:SetSupplyWaypoint(destination)
    if not destination then
        return
    end

    local x = destination.x / 100
    local y = destination.y / 100
    local mapID = destination.mapID
    local set

    if mapID and C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates then
        local ok = pcall(function()
            local point = UiMapPoint.CreateFromCoordinates(mapID, x, y)
            if C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(mapID) then
                error("waypoint not allowed")
            end
            C_Map.SetUserWaypoint(point)
        end)
        set = ok
    end

    if not set and mapID and TomTom and TomTom.AddWaypoint then
        local ok = pcall(TomTom.AddWaypoint, TomTom, mapID, x, y, { title = destination.zone })
        set = ok
    end

    if set then
        print("Writ Profession: " .. ui.supplyMapSet:format(destination.zone, destination.x, destination.y))
    else
        print("Writ Profession: " .. ui.supplyMapFailed:format(destination.zone, destination.x, destination.y))
    end
end

local function writMatchesSearch(itemID, name, search)
    if search == "" then
        return true
    end
    local recipe = addon.recipeData[itemID]
    local delivery = addon.deliveryData[itemID]
    local parts = { name or "" }
    if recipe then
        parts[#parts + 1] = recipe.name or ""
        parts[#parts + 1] = recipe.recipeName or ""
    end
    if delivery then
        parts[#parts + 1] = delivery.npc or ""
        parts[#parts + 1] = delivery.zone or ""
    end
    return table.concat(parts, " "):lower():find(search, 1, true) ~= nil
end

local function crateMatchesSearch(crate, name, search)
    if search == "" then
        return true
    end
    local parts = { name or "" }
    for _, materialID in ipairs(crate.materials or {}) do
        parts[#parts + 1] = getItemName(materialID) or ""
    end
    return table.concat(parts, " "):lower():find(search, 1, true) ~= nil
end

function WritProfessionAuctionTabMixin:UpdateItems(keepScroll)
    local oldScroll = keepScroll and self.list:GetVerticalScroll() or 0
    local search = self.searchBox:GetText():lower()
    local filtered = {}
    local filteredCrates = {}
    local loaded = 0
    local regionSet = buildRegionSet(self.regionSlots)

    for _, itemID in ipairs(self.sortedIDs) do
        local recipe = addon.recipeData[itemID]
        local delivery = addon.deliveryData[itemID]
        local matchesContinent = self.continentFilter == "all"
            or not (delivery and delivery.zone)
            or zoneContinents[delivery.zone] == self.continentFilter
        local matchesRegion = zoneMatchesRegions(delivery and delivery.zone, regionSet)
        if belongsToProfession(itemID, self.profession)
            and matchesContinent
            and matchesRegion
            and (self.reputationFilter == 0 or addon.GetWritReputation(itemID) == self.reputationFilter)
            and (self.skillFilter == 0 or (recipe and recipe.skill and recipe.skill <= self.skillFilter))
            and (not self.hideCompleted or not self.completedIDs[itemID]) then
            local name = getItemName(itemID)
            if writMatchesSearch(itemID, name, search) then
                table.insert(filtered, itemID)
                if name then
                    loaded = loaded + 1
                end
            end
        end
    end

    for _, crate in ipairs(self.sortedCrates) do
        local matchesCategory = self.category == "all" or crate.category == self.category
        local matchesTier = self.tier == "all" or crate.tier == self.tier
        local matchesMoney = self.moneyFilter == "all"
            or (self.moneyFilter == "upTo5" and crate.moneyCopper and crate.moneyCopper <= 500)
            or (self.moneyFilter == "5To10" and crate.moneyCopper and crate.moneyCopper > 500 and crate.moneyCopper <= 1000)
            or (self.moneyFilter == "over10" and crate.moneyCopper and crate.moneyCopper > 1000)
        if matchesCategory and matchesTier and matchesMoney then
            local name = getItemName(crate.itemID)
            if crateMatchesSearch(crate, name, search) then
                table.insert(filteredCrates, crate)
            end
        end
    end

    -- Sort the writ list (within the zone groups when they are shown).
    if self.sortMode and self.sortMode ~= "default" then
        local function sortValue(itemID)
            if self.sortMode == "name" then
                return (getItemName(itemID) or ""):lower()
            elseif self.sortMode == "skill" then
                local recipe = addon.recipeData[itemID]
                return recipe and recipe.skill or 0
            elseif self.sortMode == "reputation" then
                return addon.GetWritReputation(itemID) or 0
            elseif self.sortMode == "money" then
                return addon.GetWritMoney(itemID) or 0
            end
            return itemID
        end
        table.sort(filtered, function(left, right)
            local a, b = sortValue(left), sortValue(right)
            if a ~= b then
                return a < b
            end
            return left < right
        end)
    end

    self.filteredIDs = filtered
    self.filteredCrates = filteredCrates
    local visibleWrits = self.showWrits and filtered or {}
    local visibleCrates = self.showCrates and filteredCrates or {}
    for index = 0, #addon.professionNames do
        local button = self.professionButtons[index]
        button:SetEnabled(self.showWrits)
        button:SetAlpha(self.showWrits and 1 or 0.48)
        button.icon:SetVertexColor(self.showWrits and 1 or 0.55, self.showWrits and 1 or 0.55,
            self.showWrits and 1 or 0.55)
        if self.showWrits and index == self.profession then
            button:LockHighlight()
            button.selectedMark:Show()
            button.label:SetTextColor(1, 0.85, 0.42)
        else
            button:UnlockHighlight()
            button.selectedMark:Hide()
            local textColor = self.showWrits and 0.94 or 0.55
            button.label:SetTextColor(textColor, self.showWrits and 0.88 or 0.55,
                self.showWrits and 0.74 or 0.55)
        end
    end

    local position = 0
    local renderIndex = 0
    local writIndex = 0
    local visibleZoneHeaders = 0

    local function renderWrit(itemID)
        writIndex = writIndex + 1
        local row = self.rows[writIndex]
        if not row then
            row = createRow(self.listContent, self)
            self.rows[writIndex] = row
        end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", self.listContent, "TOPLEFT", 0, -position)
        row:SetPoint("TOPRIGHT", self.listContent, "TOPRIGHT", 0, -position)
        row.itemID = itemID
        renderIndex = renderIndex + 1
        row.background:SetColorTexture(0.28, 0.20, 0.11, renderIndex % 2 == 0 and 0.60 or 0.36)
        row.icon:SetTexture(getItemIcon(itemID) or "Interface\\Icons\\INV_Scroll_03")
        local name = getItemName(itemID)
        row.name:SetText(name or ui.loading:format(itemID))
        local recipe = addon.recipeData[itemID]
        row.skill:SetText(recipe and recipe.skill and ((recipe.skillApproximate and "~" or "") .. recipe.skill) or "-")
        row.reputation:SetText("+" .. addon.GetWritReputation(itemID) .. " " .. addon.reputationLabel)
        local completed = self.completedIDs[itemID] and true or false
        row.completedMark:SetShown(completed)
        row.icon:SetDesaturated(completed)
        row.icon:SetAlpha(completed and 0.55 or 1)
        if name then
            row:Enable()
            row.name:SetTextColor(completed and 0.58 or 1, completed and 0.72 or 0.88, completed and 0.58 or 0.74)
            row.skill:SetTextColor(completed and 0.58 or 0.91, completed and 0.68 or 0.75, completed and 0.58 or 0.49)
            row.reputation:SetTextColor(completed and 0.62 or 0.71, completed and 0.78 or 0.88, completed and 0.62 or 0.54)
        else
            row:Disable()
        end
        row:Show()
        position = position + rowHeight
    end

    self.hideCompletedCheckbox:SetChecked(self.hideCompleted)
    local showWritHeader = self.showWrits and (#visibleWrits > 0 or self.hideCompleted)
    if showWritHeader then
        self.writSectionHeader:ClearAllPoints()
        self.writSectionHeader:SetPoint("TOPLEFT", self.listContent, "TOPLEFT", 0, -position)
        self.writSectionHeader:SetPoint("TOPRIGHT", self.listContent, "TOPRIGHT", 0, -position)
        self.writSectionHeader:Show()
        position = position + sectionHeaderHeight
    else
        self.writSectionHeader:Hide()
    end

    if self.continentFilter == "all" then
        for _, itemID in ipairs(visibleWrits) do
            renderWrit(itemID)
        end
    else
        local groupsByZone = {}
        local writGroups = {}
        local unconfirmedWrits = {}
        for _, itemID in ipairs(visibleWrits) do
            local delivery = addon.deliveryData[itemID]
            local zone = delivery and delivery.zone
            if zone then
                local group = groupsByZone[zone]
                if not group then
                    group = { zone = zone, itemIDs = {} }
                    groupsByZone[zone] = group
                    table.insert(writGroups, group)
                end
                table.insert(group.itemIDs, itemID)
            else
                table.insert(unconfirmedWrits, itemID)
            end
        end

        table.sort(writGroups, function(left, right)
            return left.zone < right.zone
        end)

        for _, group in ipairs(writGroups) do
            visibleZoneHeaders = visibleZoneHeaders + 1
            local header = self.zoneSectionHeaders[visibleZoneHeaders]
            if not header then
                header = createSectionHeader(self.listContent, group.zone)
                self.zoneSectionHeaders[visibleZoneHeaders] = header
            end
            header.label:SetText(group.zone)
            header:ClearAllPoints()
            header:SetPoint("TOPLEFT", self.listContent, "TOPLEFT", 0, -position)
            header:SetPoint("TOPRIGHT", self.listContent, "TOPRIGHT", 0, -position)
            header:Show()
            position = position + sectionHeaderHeight

            for _, itemID in ipairs(group.itemIDs) do
                renderWrit(itemID)
            end
        end

        if #unconfirmedWrits > 0 then
            visibleZoneHeaders = visibleZoneHeaders + 1
            local header = self.zoneSectionHeaders[visibleZoneHeaders]
            if not header then
                header = createSectionHeader(self.listContent, ui.deliveryUnconfirmed)
                self.zoneSectionHeaders[visibleZoneHeaders] = header
            end
            header.label:SetText(ui.deliveryUnconfirmed)
            header:ClearAllPoints()
            header:SetPoint("TOPLEFT", self.listContent, "TOPLEFT", 0, -position)
            header:SetPoint("TOPRIGHT", self.listContent, "TOPRIGHT", 0, -position)
            header:Show()
            position = position + sectionHeaderHeight

            for _, itemID in ipairs(unconfirmedWrits) do
                renderWrit(itemID)
            end
        end
    end

    for index = visibleZoneHeaders + 1, #self.zoneSectionHeaders do
        self.zoneSectionHeaders[index]:Hide()
    end
    for index = writIndex + 1, #self.rows do
        self.rows[index]:Hide()
    end

    if #visibleCrates > 0 then
        self.crateSectionHeader:ClearAllPoints()
        self.crateSectionHeader:SetPoint("TOPLEFT", self.listContent, "TOPLEFT", 0, -position)
        self.crateSectionHeader:SetPoint("TOPRIGHT", self.listContent, "TOPRIGHT", 0, -position)
        self.crateSectionHeader:Show()
        position = position + sectionHeaderHeight
    else
        self.crateSectionHeader:Hide()
    end

    for index, crate in ipairs(visibleCrates) do
        local row = self.crateRows[index]
        if not row then
            row = createCrateRow(self.listContent, self)
            self.crateRows[index] = row
        end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", self.listContent, "TOPLEFT", 0, -position)
        row:SetPoint("TOPRIGHT", self.listContent, "TOPRIGHT", 0, -position)
        row.itemID = crate.itemID
        row.checkbox:SetChecked(self.selectedCrateIDs[crate.itemID] or false)
        renderIndex = renderIndex + 1
        row.background:SetColorTexture(0.28, 0.20, 0.11, renderIndex % 2 == 0 and 0.60 or 0.36)
        row.icon:SetTexture(getItemIcon(crate.itemID) or "Interface\\Icons\\INV_Misc_Crate_01")
        row.name:SetText(getItemName(crate.itemID) or ui.crateLoading:format(crate.itemID))
        row.tier:SetText(tierLabels[crate.tier])
        row.favor:SetText(crate.favor and tostring(crate.favor) or ui.crateUnknown)
        local moneyText = crate.moneyCopper and addon.GetCoinTextureString(crate.moneyCopper)
        if moneyText and crate.moneyEstimated then
            moneyText = "~" .. moneyText
        end
        row.money:SetText(moneyText or ui.crateUnknown)
        row:Show()
        position = position + crateRowHeight
    end
    for index = #visibleCrates + 1, #self.crateRows do
        self.crateRows[index]:Hide()
    end

    self.empty:ClearAllPoints()
    self.empty:SetPoint("TOPLEFT", self.listContent, "TOPLEFT", 12, -(position + 8))
    self.empty:SetShown(#visibleWrits + #visibleCrates == 0)
    self.listContent:SetHeight(math.max(1, position))
    self.list:SetVerticalScroll(oldScroll)
    self.progress:SetText(ui.progress:format(loaded, #filtered) .. "  |  "
        .. ui.completedCount:format(self.completedCount or 0, #self.sortedIDs))
    if self.sortButton then
        self.sortButton:SetText(ui.sortLabel:format(sortModeLabel(self.sortMode)))
    end
    self:UpdateSelectionState()
    self:SaveBrowserState()
end

function WritProfessionAuctionTabMixin:CycleSortMode()
    local nextMode = "default"
    for index, mode in ipairs(sortModes) do
        if mode == self.sortMode then
            nextMode = sortModes[index % #sortModes + 1]
            break
        end
    end
    self.sortMode = nextMode
    self:UpdateItems(true)
end

function WritProfessionAuctionTabMixin:SaveBrowserState()
    if not self.searchBox then
        return
    end
    local browser = addon.GetBrowserSettings()
    local writ = browser.writ
    writ.profession = self.profession
    writ.reputation = self.reputationFilter
    writ.skill = self.skillFilter
    writ.continent = self.continentFilter
    writ.category = self.category
    writ.tier = self.tier
    writ.money = self.moneyFilter
    writ.hideCompleted = self.hideCompleted and true or false
    writ.showWrits = self.showWrits and true or false
    writ.showCrates = self.showCrates and true or false
    writ.sortMode = self.sortMode
    writ.regions = {}
    for _, slot in ipairs(self.regionSlots) do
        table.insert(writ.regions, slot.value or "all")
    end
    writ.selected = {}
    for itemID in pairs(self.selectedIDs) do
        writ.selected[itemID] = true
    end
    browser.crate.selected = {}
    for itemID in pairs(self.selectedCrateIDs) do
        browser.crate.selected[itemID] = true
    end
end

function WritProfessionAuctionTabMixin:RequestRelatedItemNames(itemID)
    local recipe = addon.recipeData[itemID]
    if not recipe or not C_Item or not C_Item.RequestLoadItemDataByID then
        return
    end
    if recipe.itemID then
        C_Item.RequestLoadItemDataByID(recipe.itemID)
    end
    if recipe.learnMode == "item" and recipe.recipeItemID then
        C_Item.RequestLoadItemDataByID(recipe.recipeItemID)
    end
end

function WritProfessionAuctionTabMixin:RequestCrateItemNames(itemID)
    local crate = addon.cratesByID[itemID]
    if not crate then
        return
    end

    local itemIDs = { crate.itemID }
    for _, materialID in ipairs(crate.materials or {}) do
        table.insert(itemIDs, materialID)
    end

    for _, requiredID in ipairs(itemIDs) do
        if not getItemName(requiredID) and not self.requested[requiredID] then
            self.requested[requiredID] = true
            if C_Item and C_Item.RequestLoadItemDataByID then
                C_Item.RequestLoadItemDataByID(requiredID)
            elseif Item and Item.CreateFromItemID then
                local item = Item:CreateFromItemID(requiredID)
                if item and item.ContinueOnItemLoad then
                    item:ContinueOnItemLoad(function()
                        if self:IsShown() then
                            self:UpdateItems(true)
                        end
                    end)
                end
            end
        end
    end
end

function WritProfessionAuctionTabMixin:UpdateSelectionState()
    local selectedCount = 0
    local namesReady = true
    for _, itemID in ipairs(self.sortedIDs) do
        if self.selectedIDs[itemID] then
            selectedCount = selectedCount + 1
            if not getItemName(itemID) then
                namesReady = false
            end
        end
    end
    for _, crate in ipairs(self.sortedCrates) do
        if self.selectedCrateIDs[crate.itemID] then
            selectedCount = selectedCount + 1
            if not getItemName(crate.itemID) then
                namesReady = false
            end
            for _, materialID in ipairs(crate.materials or {}) do
                if not getItemName(materialID) then
                    namesReady = false
                end
            end
        end
    end

    local visibleSelected = 0
    local visibleWrits = self.showWrits and self.filteredIDs or {}
    for _, itemID in ipairs(visibleWrits) do
        if self.selectedIDs[itemID] then
            visibleSelected = visibleSelected + 1
        end
    end

    local reputation, money, favor = 0, 0, 0
    for _, itemID in ipairs(self.sortedIDs) do
        if self.selectedIDs[itemID] then
            reputation = reputation + (addon.GetWritReputation(itemID) or 0)
            money = money + (addon.GetWritMoney(itemID) or 0)
        end
    end
    for _, crate in ipairs(self.sortedCrates) do
        if self.selectedCrateIDs[crate.itemID] then
            favor = favor + (crate.favor or 0)
            money = money + (crate.moneyCopper or 0)
        end
    end
    if self.summary then
        self.summary:SetText(ui.selectedSummary:format(selectedCount, reputation, favor,
            addon.GetCoinTextureString(money)))
    end
    for _, row in ipairs(self.rows) do
        if row:IsShown() then
            row.checkbox:SetChecked(self.selectedIDs[row.itemID] or false)
        end
    end
    for _, row in ipairs(self.crateRows) do
        if row:IsShown() then
            row.checkbox:SetChecked(self.selectedCrateIDs[row.itemID] or false)
        end
    end

    self.selectVisible:SetEnabled(#visibleWrits > 0)
    self.selectVisible:SetChecked(#visibleWrits > 0 and visibleSelected == #visibleWrits)
    local visibleCrateCount = self.showCrates and #self.filteredCrates or 0
    self.count:SetText(ui.count:format(#visibleWrits) .. "  |  " .. ui.crateCount:format(visibleCrateCount)
        .. "  |  " .. ui.selectedCount:format(selectedCount))
    self.searchButton:SetText(ui.searchSelected:format(selectedCount))
    self.searchButton:SetEnabled(selectedCount > 0 and namesReady)
end

function WritProfessionAuctionTabMixin:SearchSelected()
    self:CancelPendingCrateSearch()
    self.pendingRecipeItemID = nil
    local terms = {}
    local seen = {}
    local function addTerm(name)
        if name and name ~= "" and not seen[name:lower()] then
            seen[name:lower()] = true
            table.insert(terms, name)
        end
    end

    for _, itemID in ipairs(self.sortedIDs) do
        if self.selectedIDs[itemID] then
            local writName = getItemName(itemID)
            if not writName then
                return
            end
            addTerm(writName)

            local recipe = addon.recipeData[itemID]
            if recipe then
                addTerm((recipe.itemID and getItemName(recipe.itemID)) or recipe.name)
                if recipe.learnMode == "item" then
                    addTerm((recipe.recipeItemID and getItemName(recipe.recipeItemID)) or recipe.recipeName)
                end
            end
        end
    end

    for _, crate in ipairs(self.sortedCrates) do
        if self.selectedCrateIDs[crate.itemID] then
            local crateName = getItemName(crate.itemID)
            if not crateName then
                return
            end
            addTerm(crateName)
            for _, materialID in ipairs(crate.materials or {}) do
                local materialName = getItemName(materialID)
                if not materialName then
                    return
                end
                addTerm(materialName)
            end
        end
    end

    self:SearchTerms(terms, 1)
end

function WritProfessionAuctionTabMixin:SearchRecipe(itemID)
    self:CancelPendingCrateSearch()
    self.pendingRecipeItemID = nil
    local recipe = addon.recipeData[itemID]
    if not recipe or recipe.learnMode ~= "item" then
        return
    end
    if recipe.recipeItemID then
        local localizedName = getItemName(recipe.recipeItemID)
        if localizedName then
            self:SearchTerms({ localizedName }, 1, recipe.recipeItemID)
            return
        end
        if C_Item and C_Item.RequestLoadItemDataByID then
            self.pendingRecipeItemID = recipe.recipeItemID
            C_Item.RequestLoadItemDataByID(recipe.recipeItemID)
            return
        end
        if Item and Item.CreateFromItemID then
            self.pendingRecipeItemID = recipe.recipeItemID
            Item:CreateFromItemID(recipe.recipeItemID):ContinueOnItemLoad(function()
                if self.pendingRecipeItemID == recipe.recipeItemID then
                    self.pendingRecipeItemID = nil
                    self:SearchTerms({ getItemName(recipe.recipeItemID) or recipe.recipeName }, 1, recipe.recipeItemID)
                end
            end)
            return
        end
    end
    self:SearchTerms({ recipe.recipeName }, 1)
end

function WritProfessionAuctionTabMixin:SearchItems(itemIDs)
    self:CancelPendingCrateSearch()
    self.pendingRecipeItemID = nil
    local terms = {}
    for _, itemID in ipairs(itemIDs) do
        local name = getItemName(itemID)
        if not name then
            return
        end
        table.insert(terms, name)
    end
    self:SearchTerms(terms, 1, #itemIDs == 1 and itemIDs[1] or nil)
end

function WritProfessionAuctionTabMixin:CancelPendingCrateSearch()
    self.crateSearchSequence = (self.crateSearchSequence or 0) + 1
    self.pendingCrateSearch = nil
end

function WritProfessionAuctionTabMixin:SearchCrate(itemID)
    self:CancelPendingCrateSearch()
    self.pendingRecipeItemID = nil

    local crate = addon.cratesByID[itemID]
    if not crate then
        return
    end

    local pending = {
        sequence = self.crateSearchSequence,
        itemIDs = {},
        names = {},
        waiting = {},
        waitingIDs = {},
        remaining = 0,
    }
    local seenIDs = {}
    local function addItem(itemIDToAdd)
        if not itemIDToAdd or seenIDs[itemIDToAdd] then
            return
        end
        seenIDs[itemIDToAdd] = true
        table.insert(pending.itemIDs, itemIDToAdd)

        local name = getItemName(itemIDToAdd)
        if name and name ~= "" then
            pending.names[itemIDToAdd] = name
        else
            pending.waiting[itemIDToAdd] = true
            table.insert(pending.waitingIDs, itemIDToAdd)
            pending.remaining = pending.remaining + 1
        end
    end

    addItem(crate.itemID)
    for _, materialID in ipairs(crate.materials or {}) do
        addItem(materialID)
    end

    self.pendingCrateSearch = pending
    if pending.remaining == 0 then
        self:CompleteCrateSearch(pending)
        return
    end

    if C_Item and C_Item.RequestLoadItemDataByID then
        for _, waitingID in ipairs(pending.waitingIDs) do
            C_Item.RequestLoadItemDataByID(waitingID)
        end
    elseif Item and Item.CreateFromItemID then
        for _, waitingID in ipairs(pending.waitingIDs) do
            local item = Item:CreateFromItemID(waitingID)
            if item and item.ContinueOnItemLoad then
                item:ContinueOnItemLoad(function()
                    self:OnCrateSearchItemLoaded(waitingID, true)
                end)
            else
                self:CancelPendingCrateSearch()
                return
            end
        end
    else
        self:CancelPendingCrateSearch()
    end
end

function WritProfessionAuctionTabMixin:OnCrateSearchItemLoaded(itemID, success)
    local pending = self.pendingCrateSearch
    if not pending or pending.sequence ~= self.crateSearchSequence or not pending.waiting[itemID] then
        return
    end
    if success == false then
        self:CancelPendingCrateSearch()
        return
    end

    local name = getItemName(itemID)
    if not name or name == "" then
        self:CancelPendingCrateSearch()
        return
    end

    pending.waiting[itemID] = nil
    pending.names[itemID] = name
    pending.remaining = pending.remaining - 1
    if pending.remaining == 0 then
        self:CompleteCrateSearch(pending)
    end
end

function WritProfessionAuctionTabMixin:CompleteCrateSearch(pending)
    if self.pendingCrateSearch ~= pending or pending.sequence ~= self.crateSearchSequence then
        return
    end

    local names = {}
    local seenNames = {}
    for _, itemID in ipairs(pending.itemIDs) do
        local name = pending.names[itemID]
        if not name then
            self:CancelPendingCrateSearch()
            return
        end
        local normalizedName = name:lower()
        if not seenNames[normalizedName] then
            seenNames[normalizedName] = true
            table.insert(names, name)
        end
    end

    self.pendingCrateSearch = nil
    self:SearchTerms(names, 1)
end

function WritProfessionAuctionTabMixin:SearchTerms(names, quantity, itemID)
    self:CancelPendingCrateSearch()
    local terms = {}
    for _, name in ipairs(names) do
        if Auctionator and Auctionator.Search and Auctionator.Search.ReconstituteAdvancedSearch then
            table.insert(terms, Auctionator.Search.ReconstituteAdvancedSearch({
                searchString = name,
                isExact = true,
                quantity = quantity,
            }))
        else
            table.insert(terms, '"' .. name .. '"')
        end
    end

    if #terms == 0 then
        return
    end

    local tab = _G.AuctionatorTabs_Shopping or _G.AuctionatorTabs_Buying
    local shopping = _G.AuctionatorShoppingFrame or _G.AuctionatorBuyingFrame
    if not shopping or not shopping.DoSearch then
        print("|cffffd466Writ Profession:|r " .. ui.tabUnavailable)
        return
    end

    if tab then
        tab:Click()
    end
    shopping.singleSearch = #terms == 1
    if #terms == 1 then
        shopping.SearchOptions:SetSearchTerm(terms[1])
    end
    self.searchSequence = self.searchSequence + 1
    self.pendingPurchase = #terms == 1 and {
        sequence = self.searchSequence,
        itemID = itemID,
        name = names[1]:lower(),
    } or nil
    self.startingWritSearch = true
    shopping:DoSearch(terms)
    self.startingWritSearch = false
end

function WritProfessionAuctionTabMixin:ReceiveEvent(eventName, results)
    if eventName == Auctionator.Shopping.Tab.Events.SearchStart then
        if not self.startingWritSearch then
            self:CancelPendingCrateSearch()
            self.searchSequence = self.searchSequence + 1
            self.pendingPurchase = nil
        end
        return
    end

    local pending = self.pendingPurchase
    self.pendingPurchase = nil
    if not pending or not Auctionator.Buying or not Auctionator.Buying.Events then
        return
    end

    local isLegacy = Auctionator.Constants and Auctionator.Constants.IsLegacyAH
    for _, rowData in ipairs(results or {}) do
        local itemID
        local available
        if isLegacy then
            available = rowData.entries and #rowData.entries > 0
            if rowData.itemString then
                if C_Item and C_Item.GetItemInfoInstant then
                    local instant = C_Item.GetItemInfoInstant(rowData.itemString)
                    if type(instant) == "table" then
                        itemID = instant.itemID
                    elseif type(instant) == "number" then
                        itemID = instant
                    end
                end
                itemID = itemID or tonumber(rowData.itemString:match("item:(%d+)"))
            end
        else
            itemID = rowData.itemKey and rowData.itemKey.itemID
            available = itemID and rowData.totalQuantity and rowData.totalQuantity > 0
        end

        if available then
            local matches = pending.itemID and itemID == pending.itemID
            if not pending.itemID then
                local name = rowData.plainItemName or (itemID and getItemName(itemID))
                if not name and isLegacy and rowData.entries[1].itemLink then
                    name = Auctionator.Utilities.GetNameFromLink(rowData.entries[1].itemLink)
                end
                matches = name and name:lower() == pending.name
            end
            if matches then
                C_Timer.After(0, function()
                    local shopping = _G.AuctionatorShoppingFrame
                    if self.searchSequence ~= pending.sequence or not shopping or not shopping:IsShown() then
                        return
                    end

                    local event
                    local info
                    if isLegacy then
                        event = Auctionator.Buying.Events.ShowForShopping
                    else
                        if not C_AuctionHouse or not C_AuctionHouse.GetItemKeyInfo then
                            return
                        end
                        info = C_AuctionHouse.GetItemKeyInfo(rowData.itemKey)
                        if not info then
                            return
                        end
                        event = info.isCommodity and Auctionator.Buying.Events.ShowCommodityBuy
                            or Auctionator.Buying.Events.ShowItemBuy
                    end
                    Auctionator.EventBus:RegisterSource(self, "Writ Profession")
                    Auctionator.EventBus:Fire(self, event, rowData, info)
                    Auctionator.EventBus:Fire(self, Auctionator.Shopping.Tab.Events.BuyScreenShown)
                    Auctionator.EventBus:UnregisterSource(self)
                end)
                return
            end
        end
    end
end

if Auctionator and Auctionator.Tabs and Auctionator.Tabs.Register then
    Auctionator.Tabs.Register({
        name = "WritProfession",
        textLabel = ui.tab,
        tabTemplate = "WritProfessionAuctionTabTemplate",
        tabHeader = ui.header,
        tabFrameName = "WritProfessionAuctionFrame",
        tabOrder = 5,
    })
end

local function printSlash(message)
    print("|cffffd466Writ Profession:|r " .. message)
end

local function selectAuctionatorTab(tabName)
    local button = _G["AuctionatorTabs_" .. tabName]
    if not button then
        return false
    end
    button:Click()
    return true
end

local function isAuctionHouseOpen()
    if AuctionFrame and AuctionFrame:IsShown() then
        return true
    end
    if AuctionHouseFrame and AuctionHouseFrame:IsShown() then
        return true
    end
    return false
end

local function openWritView(showCrates)
    local frame = isAuctionHouseOpen() and _G.WritProfessionAuctionFrame
    if frame then
        if addon.CloseStandalone then
            addon.CloseStandalone()
        end
        selectAuctionatorTab("WritProfession")
        frame:SetView(not showCrates, true)
        return
    end
    if addon.OpenStandalone then
        addon.OpenStandalone(showCrates)
    else
        printSlash(ui.standaloneMissing)
    end
end

local function openGuide()
    local frame = _G.WritProfessionAuctionFrame
    if not frame and addon.OpenStandalone then
        addon.OpenStandalone(false)
        frame = _G.WritProfessionStandaloneContent
    end
    if frame and frame.ShowSupplyQuests then
        frame:ShowSupplyQuests()
    else
        printSlash(ui.tabUnavailable)
    end
end

local function onSlashCommand(message)
    local command = string.lower((message or ""):match("^%s*(.-)%s*$") or "")
    if command == "crates" or command == "caixotes" then
        openWritView(true)
    elseif command == "guide" or command == "guia" or command == "supply" or command == "suprimentos" then
        openGuide()
    elseif command == "ah" or command == "leilao" then
        if not isAuctionHouseOpen() then
            printSlash(ui.openHouseFirst)
        elseif not selectAuctionatorTab("WritProfession") then
            printSlash(ui.tabUnavailable)
        end
    elseif command == "standalone" or command == "janela" then
        if addon.OpenStandalone then
            addon.OpenStandalone(false)
        end
    elseif command == "help" or command == "ajuda" then
        printSlash(ui.slashHelp)
    elseif command == "debug" then
        local version
        if C_AddOns and C_AddOns.GetAddOnMetadata then
            version = C_AddOns.GetAddOnMetadata("WritProfession", "Version")
        end
        if not version and GetAddOnMetadata then
            version = GetAddOnMetadata("WritProfession", "Version")
        end
        printSlash(("v%s | window=%s | tab=%s | auctionator=%s"):format(
            tostring(version or "?"),
            tostring(addon.OpenStandalone ~= nil),
            tostring(_G.WritProfessionAuctionFrame ~= nil),
            tostring(Auctionator ~= nil)))
    elseif command == "" then
        openWritView(false)
    else
        printSlash(ui.slashHelp)
    end
end

SLASH_WRITPROFESSION1 = "/writp"
SLASH_WRITPROFESSION2 = "/writprof"
SLASH_WRITPROFESSION3 = "/writ"
SLASH_WRITPROFESSION4 = "/wprof"
SLASH_WRITPROFESSION5 = "/writprofissao"
SlashCmdList["WRITPROFESSION"] = onSlashCommand
