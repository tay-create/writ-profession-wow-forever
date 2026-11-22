local _, addon = ...
local ui = addon.writItemText
local dialog = "WRIT_PROFESSION_CONFIRM_MERCHANT_SALE"
local overlays = {}
local watchedBags = {}
local ellesmereButtons = setmetatable({}, { __mode = "k" })
local ellesmereRegistered
local refreshSoon

local function isReadable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function getSaleItem(bag, slot)
    local item = C_Container.GetContainerItemInfo(bag, slot)
    if item and isReadable(item.itemID) and isReadable(item.hyperlink)
        and isReadable(item.stackCount) and isReadable(item.hasNoValue)
        and type(item.itemID) == "number" and type(item.hyperlink) == "string"
        and type(item.stackCount) == "number" and not item.hasNoValue then
        return item
    end
end

local function canSell()
    return MerchantFrame and MerchantFrame:IsShown()
        and not InCombatLockdown() and not InRepairMode()
        and not SpellIsTargeting() and GetCursorInfo() == nil
end

local function getItemGUID(bag, slot)
    local location = ItemLocation:CreateFromBagAndSlot(bag, slot)
    local guid = C_Item.GetItemGUID(location)
    return isReadable(guid) and guid or nil
end

local function getBagSlot(button)
    if button.IsCached and button:IsCached() then
        return
    end
    local bag = button.GetBag and button:GetBag()
    if bag == nil and button.GetBagID then
        bag = button:GetBagID()
    end
    if not isReadable(bag) or type(bag) ~= "number" or bag < 0 or bag > NUM_TOTAL_BAG_FRAMES then
        return
    end
    local slot = button:GetID()
    if isReadable(slot) and type(slot) == "number" and slot > 0 then
        return bag, slot
    end
end

StaticPopupDialogs[dialog] = {
    text = ui.sellMessage,
    button1 = ui.sell,
    button2 = CANCEL,
    timeout = 0,
    hideOnEscape = true,
    OnAccept = function(_, sale)
        local item = sale and canSell() and getSaleItem(sale.bag, sale.slot)
        local merchant = UnitGUID("npc")
        if not item or not isReadable(merchant) or merchant ~= sale.merchant
            or item.itemID ~= sale.itemID or item.hyperlink ~= sale.link
            or item.stackCount ~= sale.count or not isReadable(item.isLocked) or item.isLocked
            or getItemGUID(sale.bag, sale.slot) ~= sale.guid then
            print("Writ Profession: " .. ui.changed)
            return
        end
        C_Container.UseContainerItem(sale.bag, sale.slot)
    end,
}

local function confirmSale(button)
    if not canSell() or IsModifiedClick() then
        return
    end
    local bag, slot = getBagSlot(button)
    local item = bag and getSaleItem(bag, slot)
    if not item or not isReadable(item.isLocked) or item.isLocked then
        return
    end
    local names = addon.GetActiveWritNamesForItem(item.itemID)
    if #names == 0 then
        return
    end
    local merchant = UnitGUID("npc")
    if not isReadable(merchant) then
        return
    end
    StaticPopup_Hide(dialog)
    StaticPopup_Show(dialog, item.stackCount .. "× " .. item.hyperlink, table.concat(names, "\n"), {
        bag = bag,
        slot = slot,
        itemID = item.itemID,
        link = item.hyperlink,
        count = item.stackCount,
        guid = getItemGUID(bag, slot),
        merchant = merchant,
    })
end

-- An addon-owned overlay receives the sale click without replacing Blizzard's item functions or bag scripts.
-- Left clicks still reach the bag button. Ellesmere slots redraw their own tooltips and
-- use an overlay that takes mouse focus as well as the right click.
local function protect(button)
    local overlay = overlays[button]
    if not overlay then
        overlay = CreateFrame("Button", nil, button)
        overlay:SetAllPoints(button)
        overlay:SetPassThroughButtons("LeftButton", "MiddleButton", "Button4", "Button5")
        overlay:SetMouseClickEnabled(true)
        overlay:RegisterForClicks("RightButtonUp")
        overlay:SetScript("OnEnter", function()
            local enter = button:GetScript("OnEnter")
            if enter then enter(button) end
        end)
        overlay:SetScript("OnLeave", function()
            local leave = button:GetScript("OnLeave")
            if leave then leave(button) end
        end)
        local marker = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        marker:SetText("W")
        marker:SetTextColor(1, 0.66, 0.12)
        marker:SetPoint("TOPRIGHT", -2, -1)
        overlay:SetScript("OnClick", function()
            confirmSale(button)
        end)
        overlays[button] = overlay
    end
    overlay:SetMouseMotionEnabled(ellesmereButtons[button] == true)
    overlay:SetFrameStrata(button:GetFrameStrata())
    -- Ellesmere can draw slot decorations up to six levels above its item button.
    overlay:SetFrameLevel(button:GetFrameLevel() + 7)
    overlay:Show()
end

local function protectItem(button)
    if not button:IsVisible() then
        return false
    end
    local bag, slot = getBagSlot(button)
    local item = bag and getSaleItem(bag, slot)
    if item and addon.HasActiveWritForItem(item.itemID) then
        protect(button)
        return true
    end
    return false
end

local function scanBag(frame, protected)
    if not frame:IsVisible() then
        return
    end
    for _, child in ipairs({ frame:GetChildren() }) do
        if (child.GetBagID or child.GetBag) and child:IsObjectType("Button") then
            if protectItem(child) then
                protected[child] = true
            end
        else
            scanBag(child, protected)
        end
    end
end

local function watchBag(frame)
    if frame and not watchedBags[frame] then
        frame:HookScript("OnShow", refreshSoon)
        watchedBags[frame] = true
    end
end

local function protectEllesmereBags(protected)
    local modules = EllesmereUI and EllesmereUI._ModuleNS
    local bags = modules and modules.EllesmereUIBags
    if not bags or not bags.itemSlots then
        return
    end
    watchBag(EUI_MainBagFrame)
    watchBag(EUI_ReagentBagFrame)
    watchBag(EUI_BagsWindowFrame)
    -- Ellesmere moves pooled slots between categories and scroll frames as it renders.
    local function identifySlots(slots)
        for _, button in pairs(slots) do
            ellesmereButtons[button] = true
        end
    end
    identifySlots(bags.itemSlots)
    local internals = bags._bagsInternals
    if internals and internals.reagentSlots then
        identifySlots(internals.reagentSlots)
    end
    for button in pairs(ellesmereButtons) do
        if protectItem(button) then
            protected[button] = true
        end
    end
end

local function connectEllesmere()
    local bags = EUI_MainBagFrame
    if ellesmereRegistered or not (bags and bags.RegisterItemOverlayIcon) then
        return
    end
    bags.RegisterItemOverlayIcon("WritProfession", function(button, data)
        if data and type(data.bag) == "number" and data.bag >= 0
            and data.bag <= NUM_TOTAL_BAG_FRAMES and data.slot and data.slot > 0 then
            ellesmereButtons[button] = true
            if canSell() and not IsModifiedClick() and protectItem(button) then
                return
            end
        end
        if overlays[button] and ellesmereButtons[button] then
            overlays[button]:Hide()
        end
    end)
    ellesmereRegistered = true
end

local function protectBagnon(protected)
    local frames = Bagnon and Bagnon.Frames
    local inventory = frames and frames.Get and frames:Get("inventory")
    if inventory and inventory.GetChildren then
        watchBag(inventory)
        scanBag(inventory, protected)
    end
end

local function refresh()
    connectEllesmere()
    local protected = {}
    if canSell() and not IsModifiedClick() then
        protectEllesmereBags(protected)
        for _, bag in ContainerFrameUtil_EnumerateContainerFrames() do
            if bag:IsVisible() then
                for _, button in bag:EnumerateValidItems() do
                    if protectItem(button) then
                        protected[button] = true
                    end
                end
            end
        end
        protectBagnon(protected)
    end
    for button, overlay in pairs(overlays) do
        if not protected[button] then
            overlay:Hide()
        end
    end
end

local queued
local function queueRefresh()
    if queued then
        return
    end
    queued = true
    C_Timer.After(0, function()
        queued = nil
        refresh()
    end)
end
refreshSoon = function()
    if MerchantFrame and MerchantFrame:IsShown() then
        queueRefresh()
    end
end

local events = CreateFrame("Frame")
for _, event in ipairs({
    "MERCHANT_SHOW", "MERCHANT_CLOSED", "BAG_UPDATE", "QUEST_LOG_UPDATE",
    "MODIFIER_STATE_CHANGED", "CURSOR_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
}) do
    events:RegisterEvent(event)
end
events:SetScript("OnEvent", function(_, event)
    if event == "MERCHANT_CLOSED" or event == "PLAYER_REGEN_DISABLED" then
        StaticPopup_Hide(dialog)
        for _, overlay in pairs(overlays) do
            overlay:Hide()
        end
    elseif event == "MERCHANT_SHOW" then
        -- The merchant event can arrive before the merchant and custom bags finish opening.
        queueRefresh()
        if MerchantFrame and MerchantFrame:IsShown() then
            refresh()
        end
    elseif MerchantFrame and MerchantFrame:IsShown() then
        if event == "PLAYER_REGEN_ENABLED" or event == "MODIFIER_STATE_CHANGED" or event == "CURSOR_CHANGED" then
            refresh()
        else
            refreshSoon()
        end
    end
end)
EventRegistry:RegisterCallback("ContainerFrame.OpenBag", refreshSoon, events)
EventRegistry:RegisterCallback("ContainerFrame.CloseBag", refreshSoon, events)
EventRegistry:RegisterCallback("ContainerFrameItemButton.EnterButton", function(_, button)
    if canSell() and not IsModifiedClick() then
        protectItem(button)
    end
end, events)
