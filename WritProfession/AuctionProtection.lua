local _, addon = ...
local ui = addon.writItemText
local dialog = "WRIT_PROFESSION_CONFIRM_AUCTION_POST"
local guarded = {}

local function read(value)
    if not (issecretvalue and issecretvalue(value)) then
        return value
    end
end

local function getQuote(location, duration, quantity, price, buyout)
    if not location or not location:IsValid() or not location:IsBagAndSlot() then
        return
    end
    local bag, slot = location:GetBagAndSlot()
    local item = C_Container.GetContainerItemInfo(bag, slot)
    local itemID = item and read(item.itemID)
    if itemID then
        return {
            bag = bag,
            slot = slot,
            itemID = itemID,
            link = read(item.hyperlink),
            guid = read(C_Item.GetItemGUID(location)),
            count = read(item.stackCount),
            duration = read(duration),
            quantity = read(quantity),
            price = read(price),
            buyout = read(buyout),
        }
    end
end

local function blizzardQuote(button)
    return getQuote(button:GetParent():GetPostDetails())
end

local function auctionatorQuote(button)
    local form = button:GetParent()
    local item = form.itemInfo
    if item and form.GetDuration and form.Quantity and form.Price and form.BidPrice then
        return getQuote(item.location, form:GetDuration(), form.Quantity:GetNumber(),
            form.BidPrice:GetAmount(), form.Price:GetAmount())
    end
end

local function canPost(button)
    return AuctionHouseFrame and AuctionHouseFrame:IsShown() and not InCombatLockdown()
        and button:IsVisible() and button:IsEnabled()
end

local function sameQuote(a, b)
    return b and a.bag == b.bag and a.slot == b.slot and a.itemID == b.itemID
        and a.link == b.link and a.guid == b.guid and a.count == b.count
        and a.duration == b.duration and a.quantity == b.quantity and a.price == b.price and a.buyout == b.buyout
end

StaticPopupDialogs[dialog] = {
    text = ui.postMessage,
    button1 = ui.post,
    button2 = CANCEL,
    timeout = 0,
    hideOnEscape = true,
    OnAccept = function(_, pending)
        if not pending or not canPost(pending.button)
            or not sameQuote(pending.quote, pending.getQuote(pending.button)) then
            print("Writ Profession: " .. ui.postChanged)
            return
        end
        pending.post(pending.button, "LeftButton", false)
    end,
}

-- Run the original click handler after confirmation so the usual deposit and posting checks still apply.
-- Guard the button's click script too, since Auctionator can activate it through a keyboard binding.
local function guard(button, readQuote)
    if not button or guarded[button] then
        return
    end
    local post = button:GetScript("OnClick")
    if not post then
        return
    end
    button:SetScript("OnClick", function(self, ...)
        local quote = canPost(self) and readQuote(self)
        if not quote or not addon.HasActiveWritForItem(quote.itemID) then
            return post(self, ...)
        end
        local name = quote.link or C_Item.GetItemNameByID(quote.itemID) or ("#" .. quote.itemID)
        if quote.quantity then
            name = quote.quantity .. "× " .. name
        end
        local writs = addon.GetActiveWritNamesForItem(quote.itemID)
        StaticPopup_Hide(dialog)
        StaticPopup_Show(dialog, name, table.concat(writs, "\n"), {
            button = self, quote = quote, getQuote = readQuote, post = post,
        })
    end)
    guarded[button] = true
end

local function attach()
    local house = AuctionHouseFrame
    if house then
        local items, commodities = house.ItemSellFrame, house.CommoditiesSellFrame
        guard(items and items.PostButton, blizzardQuote)
        guard(commodities and commodities.PostButton, blizzardQuote)
        guard(AuctionatorPostButton, auctionatorQuote)
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("AUCTION_HOUSE_SHOW")
events:RegisterEvent("AUCTION_HOUSE_CLOSED")
events:SetScript("OnEvent", function(_, event)
    if event == "AUCTION_HOUSE_SHOW" then
        attach()
        C_Timer.After(0, attach)
    else
        StaticPopup_Hide(dialog)
    end
end)
