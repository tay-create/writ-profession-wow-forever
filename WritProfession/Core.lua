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

local function tooltipHasWritSection(tooltip)
    local name = tooltip.GetName and tooltip:GetName()
    if not name or not tooltip.NumLines then
        return false
    end
    local ui = addon.uiText
    local labels = {
        addon.professionLabel,
        ui and ui.crateReward,
        ui and ui.deliveryNPC,
        ui and ui.deliveryObject,
    }
    for index = 1, (tooltip:NumLines() or 0) do
        local line = _G[name .. "TextLeft" .. index]
        local text = line and line.GetText and line:GetText()
        if text then
            for _, label in ipairs(labels) do
                if label and text:find(label, 1, true) then
                    return true
                end
            end
        end
    end
    return false
end

local function showProfession(tooltip, itemID)
    if not tooltip or not tooltip.AddLine then
        return
    end
    if tooltip.IsForbidden and tooltip:IsForbidden() then
        return
    end
    if tooltipHasWritSection(tooltip) then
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

        if addon.IsWritCompleted(itemID) then
            tooltip:AddLine("|cff55ff55" .. addon.uiText.writCompleted .. "|r")
        else
            tooltip:AddLine("|cffffd466" .. addon.uiText.writOneTime .. "|r")
        end

        local money = addon.GetWritMoney(itemID)
        local moneyText = money and getCoinTextureString(money)
        if moneyText then
            tooltip:AddLine("|cffffd466" .. addon.uiText.writMoney .. ":|r "
                .. addon.uiText.writUpTo:format(moneyText), 1, 1, 1)
        end

        local requiredLevel = addon.GetWritRequiredLevel(itemID)
        if requiredLevel and requiredLevel > 10 then
            tooltip:AddLine("|cffffd466" .. addon.uiText.writLevel:format(requiredLevel) .. "|r")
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
        local tierNames = addon.crateTierNames
        if not tierNames then
            tierNames = {
                apprentice = ui.crateTierApprentice,
                journeyman = ui.crateTierJourneyman,
                expert = ui.crateTierExpert,
                artisan = ui.crateTierArtisan,
            }
            addon.crateTierNames = tierNames
        end
        local tierName = tierNames[crate.tier]
        tooltip:AddLine(" ")
        tooltip:AddLine("|cffffd466" .. ui.crateReward .. ":|r")
        if crate.favor then
            tooltip:AddLine(ui.crateFavorShort .. ": |cff55ff55" .. tostring(crate.favor) .. "|r", 1, 1, 1)
        else
            tooltip:AddLine(ui.crateFavorShort .. ": " .. ui.crateUnknown, 1, 1, 1)
        end
        if moneyReward then
            if crate.moneyEstimated then
                moneyReward = "~" .. moneyReward .. " (" .. ui.crateEstimated .. ")"
            end
            tooltip:AddLine(ui.crateMoneyColumn .. ": " .. moneyReward, 1, 1, 1)
        else
            tooltip:AddLine(ui.crateMoneyColumn .. ": " .. ui.crateUnknown, 1, 1, 1)
        end
        if tierName then
            tooltip:AddLine("|cff8ed6ff" .. ui.crateTierLabel .. ":|r " .. tierName, 1, 1, 1)
        end
        if crate.sealed then
            tooltip:AddLine("|cff8ed6ff" .. ui.crateDeliver .. "|r", 1, 1, 1)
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

-- Fallback for tooltips that never reach TooltipDataProcessor. Some bag and
-- auction addons build their own tooltip; a script hook covers them.
-- tooltipHasWritSection above stops the section from being added twice.
-- On this client HookScript may reject OnTooltipSetItem, so every attempt is
-- guarded and the load must never fail because of it.
local function hookWritTooltip(tooltip)
    if not tooltip or tooltip.writProfessionHooked then
        return
    end
    tooltip.writProfessionHooked = true

    local function scan(self)
        local link
        if self.GetItem then
            local ok, _, itemLink = pcall(self.GetItem, self)
            if ok then
                link = itemLink
            end
        end
        local itemID = link and tonumber(link:match("item:(%d+)"))
        if itemID then
            pcall(showProfession, self, itemID)
        end
    end

    local hooked = pcall(tooltip.HookScript, tooltip, "OnTooltipSetItem", scan)
    if not hooked then
        pcall(tooltip.HookScript, tooltip, "OnShow", scan)
    end
end

local function hookWritTooltips()
    hookWritTooltip(GameTooltip)
    hookWritTooltip(ItemRefTooltip)
    hookWritTooltip(ShoppingTooltip1)
    hookWritTooltip(ShoppingTooltip2)
end

pcall(hookWritTooltips)

local tooltipHookFrame = CreateFrame("Frame", nil, UIParent)
tooltipHookFrame:RegisterEvent("PLAYER_LOGIN")
tooltipHookFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    pcall(hookWritTooltips)
end)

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
    version = version or "1.1.5.3"

    local ui = addon.uiText
    if WritProfessionSettings.lastSeenChatVersion ~= version then
        WritProfessionSettings.lastSeenChatVersion = version
        local message = ui and ui.updateChatMessage
        if message then
            print("|cff33ff99Writ Profession:|r " .. message:format(version))
        end
    end

    -- Once per version, remind the player which slash command opens the addon.
    -- /wp is taken by WaypointUI, so the short command is /writp.
    if WritProfessionSettings.slashHintVersion ~= version then
        WritProfessionSettings.slashHintVersion = version
        if ui and ui.slashHint then
            print("|cff33ff99Writ Profession:|r " .. ui.slashHint)
        end
    end
end)

-- Diagnostic command. Registered early so it still works if a later file fails.
local function printWritProfessionDebug()
    local version
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        version = C_AddOns.GetAddOnMetadata("WritProfession", "Version")
    end
    if not version and GetAddOnMetadata then
        version = GetAddOnMetadata("WritProfession", "Version")
    end
    local mixin = WritProfessionAuctionTabMixin
    print("|cff33ff99Writ Profession debug:|r v" .. tostring(version or "?"))
    print("  locale=" .. tostring(GetLocale and GetLocale() or "?")
        .. " slash=" .. tostring(SlashCmdList and SlashCmdList["WRITPROFESSION"] ~= nil)
        .. " window=" .. tostring(addon.OpenStandalone ~= nil)
        .. " mixin=" .. tostring(mixin ~= nil)
        .. " setview=" .. tostring(mixin and mixin.SetView ~= nil))
    print("  auctionator=" .. tostring(Auctionator ~= nil)
        .. " auctionframe=" .. tostring(AuctionFrame ~= nil)
        .. " tabframe=" .. tostring(_G.WritProfessionAuctionFrame ~= nil)
        .. " questlog=" .. tostring(C_QuestLog ~= nil))
end

SLASH_WRITPROFDEBUG1 = "/writprofdebug"
SlashCmdList["WRITPROFDEBUG"] = printWritProfessionDebug
