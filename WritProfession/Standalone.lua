-- Standalone Writ Profession window.
-- Reuses the Auction House tab template so both entry points share the same
-- filters, writ list, crate list, completion markers and supply guide.
local _, addon = ...

local ui = addon.uiText
local window

local function printMessage(message)
    print("|cffffd466Writ Profession:|r " .. message)
end

local function createWindow()
    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    local frame = CreateFrame("Frame", "WritProfessionStandaloneFrame", UIParent, template)
    frame:SetSize(1000, 650)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 10)
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

    if frame.SetBackdrop then
        frame:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true,
            tileSize = 32,
            edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 },
        })
    else
        local background = frame:CreateTexture(nil, "BACKGROUND")
        background:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -8)
        background:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -8, 8)
        background:SetColorTexture(0.05, 0.04, 0.03, 0.96)
    end

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, -15)
    title:SetText(ui.header)
    title:SetTextColor(1, 0.82, 0.46)
    title:SetShadowColor(0, 0, 0, 0.9)
    title:SetShadowOffset(1, -1)

    local subtitle = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    subtitle:SetPoint("LEFT", title, "RIGHT", 14, -1)
    subtitle:SetText(ui.standaloneSubtitle)
    subtitle:SetTextColor(0.71, 0.66, 0.55)
    subtitle:SetShadowColor(0, 0, 0, 0.9)
    subtitle:SetShadowOffset(1, -1)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -6)

    local content = CreateFrame("Frame", "WritProfessionStandaloneContent", frame,
        "WritProfessionAuctionTabTemplate")
    content:ClearAllPoints()
    content:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -40)
    content:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -8, 8)
    content.frameSuffix = "Standalone"
    content:Show()

    -- Searching needs Auctionator, which only works with the Auction House open.
    -- Everything else works from this window. The window stays open: the search
    -- runs in Auctionator's Shopping tab behind it, so the player can keep
    -- picking writs and only move or close the window to see the results.
    local searchTerms = content.SearchTerms
    content.SearchTerms = function(self, names, quantity, itemID)
        local ahOpen = (AuctionFrame and AuctionFrame:IsShown())
            or (AuctionHouseFrame and AuctionHouseFrame:IsShown())
        if not ahOpen then
            printMessage(ui.searchNeedsHouse)
            return
        end
        if not (_G.AuctionatorShoppingFrame or _G.AuctionatorBuyingFrame) then
            printMessage(ui.tabUnavailable)
            return
        end
        searchTerms(self, names, quantity, itemID)
        printMessage(ui.searchSentBehind)
    end

    frame.content = content
    if UISpecialFrames then
        table.insert(UISpecialFrames, "WritProfessionStandaloneFrame")
    end
    return frame
end

function addon.OpenStandalone(showCrates)
    if not (WritProfessionAuctionTabMixin and WritProfessionAuctionTabMixin.SetView) then
        printMessage(ui.standaloneMissing)
        return
    end
    if not window then
        window = createWindow()
    end
    window.content:SetView(not showCrates, true)
    window:Show()
    return window
end

function addon.CloseStandalone()
    if window then
        window:Hide()
    end
end

function addon.ToggleStandalone()
    if window and window:IsShown() then
        window:Hide()
    else
        addon.OpenStandalone(false)
    end
end

function WritProfessionToggle()
    addon.ToggleStandalone()
end

BINDING_HEADER_WRITPROFESSION = ui.bindingHeader
BINDING_NAME_WRITPROFESSION_TOGGLE = ui.bindingToggle

-- Safety net: if AuctionTab.lua failed to register the commands, keep the
-- standalone window reachable and report the version in /writp debug.
if not SlashCmdList["WRITPROFESSION"] then
    SLASH_WRITPROFESSION1 = "/writp"
    SLASH_WRITPROFESSION2 = "/writprof"
    SLASH_WRITPROFESSION3 = "/writ"
    SLASH_WRITPROFESSION4 = "/wprof"
    SlashCmdList["WRITPROFESSION"] = function(message)
        local command = string.lower((message or ""):match("^%s*(.-)%s*$") or "")
        if command == "debug" then
            printMessage(("fallback handler | window=%s | mixin=%s"):format(
                tostring(addon.OpenStandalone ~= nil),
                tostring(WritProfessionAuctionTabMixin ~= nil)))
        elseif command == "guide" or command == "guia" or command == "supply" or command == "suprimentos" then
            addon.OpenStandalone(false)
            local content = _G.WritProfessionStandaloneContent
            if content and content.ShowSupplyQuests then
                content:ShowSupplyQuests()
            end
        elseif command == "help" or command == "ajuda" then
            printMessage(ui.slashHelp)
        else
            addon.OpenStandalone(command == "crates" or command == "caixotes")
        end
    end
end
