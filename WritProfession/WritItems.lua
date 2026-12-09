local _, addon = ...

local writsByItem = {}
for writID, recipe in pairs(addon.recipeData) do
    local delivery = addon.deliveryData[writID]
    if recipe.itemID and delivery and delivery.questID then
        local writs = writsByItem[recipe.itemID] or {}
        writs[#writs + 1] = writID
        writsByItem[recipe.itemID] = writs
    end
end
for _, writs in pairs(writsByItem) do
    table.sort(writs)
end

local ui = addon.writItemText
local noWrits = {}

local function isActive(writID)
    return C_QuestLog.IsOnQuest(addon.deliveryData[writID].questID)
end

local function getWritName(writID)
    local questID = addon.deliveryData[writID].questID
    local title = C_QuestLog.GetTitleForQuestID(questID)
    if title and title ~= "" then
        return title
    end
    return addon.GetItemName(writID) or ui.writName:format(addon.recipeData[writID].name)
end

function addon.HasActiveWritForItem(itemID)
    for _, writID in ipairs(writsByItem[itemID] or noWrits) do
        if isActive(writID) then
            return true
        end
    end
    return false
end

function addon.GetActiveWritNamesForItem(itemID)
    local names = {}
    for _, writID in ipairs(writsByItem[itemID] or noWrits) do
        if isActive(writID) then
            names[#names + 1] = getWritName(writID)
        end
    end
    return names
end

function addon.AddWritItemTooltip(tooltip, itemID)
    local writs = writsByItem[itemID]
    if not writs then
        return
    end
    tooltip:AddLine(" ")
    for _, writID in ipairs(writs) do
        local description = ui.requiredFor:format(getWritName(writID))
        if addon.IsWritCompleted(writID) then
            tooltip:AddLine(ui.completed .. description, 0.45, 0.95, 0.45, true)
        elseif isActive(writID) then
            tooltip:AddLine(ui.active .. description, 1, 0.55, 0.25, true)
        else
            tooltip:AddLine(description, 1, 0.82, 0.4, true)
        end
    end
end
