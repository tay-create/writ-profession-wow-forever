local _, addon = ...

-- The Forever client exposes item data only through C_Item; the old global
-- GetItemInfo/GetItemIcon/GetCoinTextureString functions may be absent.
local function getItemName(itemID)
    if not itemID then
        return nil
    end
    local name
    if C_Item and C_Item.GetItemInfo then
        local info = C_Item.GetItemInfo(itemID)
        -- Newer builds return an ItemInfo table instead of the name first.
        if type(info) == "table" then
            name = info.name
        else
            name = info
        end
    end
    if not name and C_Item and C_Item.GetItemNameByID then
        name = C_Item.GetItemNameByID(itemID)
    end
    if not name and type(GetItemInfo) == "function" then
        name = GetItemInfo(itemID)
    end
    return name
end

local function getItemIcon(itemID)
    if not itemID then
        return nil
    end
    if C_Item and C_Item.GetItemIconByID then
        local icon = C_Item.GetItemIconByID(itemID)
        if icon then
            return icon
        end
    end
    if C_Item and C_Item.GetItemInfoInstant then
        local first, _, _, _, icon = C_Item.GetItemInfoInstant(itemID)
        if type(first) == "table" then
            icon = first.icon
        end
        if icon then
            return icon
        end
    end
    if type(GetItemIcon) == "function" then
        return GetItemIcon(itemID)
    end
end

local function getCoinTextureString(copper)
    if not copper then
        return nil
    end
    if C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString then
        return C_CurrencyInfo.GetCoinTextureString(copper)
    end
    if type(GetCoinTextureString) == "function" then
        return GetCoinTextureString(copper)
    end
end

addon.GetItemName = getItemName
addon.GetItemIcon = getItemIcon
addon.GetCoinTextureString = getCoinTextureString

local function getCraftedItemName(recipe)
    if recipe.itemID then
        local name = getItemName(recipe.itemID)
        if name then
            return name
        end
    end
    return recipe.name
end

local function getRecipeSource(recipe)
    local ui = addon.recipeSourceText
    if recipe.sourceNPC then
        return recipe.sourceNPC
    end
    if recipe.sourceType == "vendor" then
        return recipe.sourceLocation and ui.vendorAt:format(recipe.sourceLocation) or ui.vendor
    elseif recipe.sourceType == "drop" then
        return ui.drop
    elseif recipe.sourceType == "quest" then
        return recipe.sourceLocation and ui.questAt:format(recipe.sourceLocation) or ui.quest
    elseif recipe.sourceType == "dungeon" then
        return ui.dungeon:format(recipe.sourceLocation or ui.unknownLocation)
    elseif recipe.sourceType == "raid" then
        return ui.raid:format(recipe.sourceLocation or ui.unknownLocation)
    elseif recipe.sourceType == "crafted" then
        return ui.crafted:format(addon.professionNames[recipe.sourceProfession] or ui.unknownLocation)
    end
    return ui.unknown
end

local function showProfession(tooltip, itemID)
    if not tooltip or not tooltip.AddLine then
        return
    end
    if tooltip.IsForbidden and tooltip:IsForbidden() then
        return
    end

    addon.AddWritItemTooltip(tooltip, itemID)

    local professions = addon.writs[itemID]
    if professions then
        local names = {}
        for index = 1, #professions do
            names[index] = addon.professionNames[professions[index]]
        end

        tooltip:AddLine("|cff33ff99" .. addon.professionLabel .. ": " .. table.concat(names, " / ") .. "|r")
        local reputation = addon.GetWritReputation(itemID)
        if reputation then
            tooltip:AddLine("|cff66ccff" .. addon.reputationLabel .. ": +" .. reputation .. "|r")
        end

        local recipe = addon.recipeData[itemID]
        if recipe then
            local ui = addon.uiText
            tooltip:AddLine(" ")
            tooltip:AddLine("|cffffd466" .. ui.craftedItem .. ":|r " .. getCraftedItemName(recipe), 1, 1, 1)
            local skill = tostring(recipe.skill)
            if recipe.skillApproximate then
                skill = ui.skillApproximate:format(skill)
            end
            tooltip:AddLine("|cffffd466" .. ui.recipeSkill .. ":|r " .. skill, 1, 1, 1)

            if recipe.learnMode == "trainer" then
                tooltip:AddLine("|cffffd466" .. ui.recipe .. ":|r " .. ui.trainer, 1, 1, 1)
                tooltip:AddLine("|cffffd466" .. ui.recipeSource .. ":|r " .. ui.trainerSource, 1, 1, 1)
            else
                local recipeName = recipe.recipeItemID and getItemName(recipe.recipeItemID)
                if not recipeName and recipe.recipeItemID and C_Item and C_Item.RequestLoadItemDataByID then
                    C_Item.RequestLoadItemDataByID(recipe.recipeItemID)
                end
                tooltip:AddLine("|cffffd466" .. ui.recipe .. ":|r " .. (recipeName or recipe.recipeName), 1, 1, 1)
                tooltip:AddLine("|cffffd466" .. ui.recipeSource .. ":|r " ..
                    getRecipeSource(recipe), 1, 1, 1)
            end
        end
    end

    local crate = addon.cratesByID and addon.cratesByID[itemID]
    if not crate and addon.sealedCratesByID then
        crate = addon.sealedCratesByID[itemID]
    end
    if crate then
        local ui = addon.uiText
        local moneyReward = crate.moneyCopper and getCoinTextureString(crate.moneyCopper)
        if crate.favor or moneyReward then
            tooltip:AddLine(" ")
            tooltip:AddLine("|cffffd466" .. ui.crateReward .. ":|r")
            if crate.favor then
                tooltip:AddLine(ui.crateFavorShort .. ": " .. crate.favor, 1, 1, 1)
            end
            if moneyReward then
                if crate.moneyEstimated then
                    moneyReward = "~" .. moneyReward .. " (" .. ui.crateEstimated .. ")"
                end
                tooltip:AddLine(ui.crateMoneyColumn .. ": " .. moneyReward, 1, 1, 1)
            end
        elseif crate.sealed then
            tooltip:AddLine(" ")
            tooltip:AddLine("|cffffd466" .. ui.crateReward .. ":|r " .. ui.crateUnknown)
        end
    end

    local delivery = not crate and addon.deliveryData[itemID]
    if delivery then
        local ui = addon.uiText
        tooltip:AddLine(" ")
        if delivery.npc then
            tooltip:AddLine("|cff8ed6ff" .. ui.deliveryNPC .. ":|r " .. delivery.npc, 1, 1, 1)
        elseif delivery.object then
            tooltip:AddLine("|cff8ed6ff" .. ui.deliveryObject .. ":|r " .. delivery.object, 1, 1, 1)
        end
        if delivery.zone then
            local location = delivery.zone
            if delivery.x and delivery.y then
                location = string.format("%s (%.1f, %.1f)", location, delivery.x, delivery.y)
                if delivery.alternateX and delivery.alternateY then
                    location = location .. string.format(" / (%.1f, %.1f)", delivery.alternateX, delivery.alternateY)
                end
            end
            tooltip:AddLine("|cff8ed6ff" .. ui.deliveryLocation .. ":|r " .. location, 1, 1, 1)
        elseif not delivery.npc and not delivery.object then
            tooltip:AddLine("|cff8ed6ff" .. ui.deliveryLocation .. ":|r " .. ui.deliveryUnconfirmed, 1, 1, 1)
        end
    end
    if tooltip.Show then
        tooltip:Show()
    end
end

-- Forever uses the modern tooltip pipeline, including item links in Auctionator.
if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
    and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
        local itemID = data and data.id
        if not (issecretvalue and issecretvalue(itemID)) and type(itemID) == "number" then
            showProfession(tooltip, itemID)
        end
    end)
end

local updateNoticeFrame = CreateFrame("Frame", nil, UIParent)
updateNoticeFrame:RegisterEvent("PLAYER_LOGIN")
updateNoticeFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")

    if type(WritProfessionSettings) ~= "table" then
        WritProfessionSettings = {}
    end

    local version
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        version = C_AddOns.GetAddOnMetadata("WritProfession", "Version")
    end
    if not version and GetAddOnMetadata then
        version = GetAddOnMetadata("WritProfession", "Version")
    end
    version = version or "1.1.5.1"

    if WritProfessionSettings.lastSeenChatVersion == version then
        return
    end

    WritProfessionSettings.lastSeenChatVersion = version
    local message = addon.uiText and addon.uiText.updateChatMessage
    if message then
        print("|cff33ff99Writ Profession:|r " .. message:format(version))
    end
end)
