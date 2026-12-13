-- Source: https://www.wowhead.com/forever/guide/professions/craftsmans-writs-overview-recipes-rewards
-- Verified: 2026-11-11. 150 unique writ IDs; IDs are independent of client locale.
-- Updated 2026-12-09 for the December 8 Forever hotfix: writs are now one-time
-- quests and pay more reputation and coin. Profession indexes: 1 Alchemy,
-- 2 Blacksmithing, 3 Engineering, 4 Leatherworking, 5 Tailoring.
local _, addon = ...

-- Writ rank data, grouped by rank in the Forever item ID catalog.
-- The December 8 hotfix raised reputation and coin payouts and added character
-- level requirements to Expert and Artisan writs.
local writRanks = {
    { first = 264011, last = 264055, tier = "journeyman", reputation = 175, moneyCopper = 10000, level = 10 },
    { first = 264056, last = 264115, tier = "expert", reputation = 225, moneyCopper = 25000, level = 20 },
    { first = 264116, last = 264160, tier = "artisan", reputation = 300, moneyCopper = 60000, level = 35 },
}

local function getWritRank(itemID)
    if type(itemID) ~= "number" then
        return nil
    end
    for _, rank in ipairs(writRanks) do
        if itemID >= rank.first and itemID <= rank.last then
            return rank
        end
    end
end

function addon.GetWritReputation(itemID)
    local rank = getWritRank(itemID)
    return rank and rank.reputation
end

function addon.GetWritTier(itemID)
    local rank = getWritRank(itemID)
    return rank and rank.tier
end

function addon.GetWritMoney(itemID)
    local rank = getWritRank(itemID)
    return rank and rank.moneyCopper
end

function addon.GetWritRequiredLevel(itemID)
    local rank = getWritRank(itemID)
    return rank and rank.level
end

-- C_QuestLog is the modern API used by Forever. Older or alternate builds may
-- only expose the global IsQuestFlaggedCompleted, so both are probed safely.
-- GetQuestsCompleted is a third source, used when the flag APIs disagree.
local completedQuests, completedQuestsAt
local function scanCompletedQuests()
    local now = GetTime and GetTime() or 0
    if completedQuests and (now - (completedQuestsAt or 0)) < 3 then
        return completedQuests
    end
    local list = {}
    if type(GetQuestsCompleted) == "function" then
        local ok = pcall(GetQuestsCompleted, list)
        if not ok then
            list = {}
        end
    end
    completedQuests = list
    completedQuestsAt = now
    return completedQuests
end

function addon.IsQuestCompleted(questID)
    if type(questID) ~= "number" then
        return false
    end
    local completed
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local ok, value = pcall(C_QuestLog.IsQuestFlaggedCompleted, questID)
        if ok and not (issecretvalue and issecretvalue(value)) then
            completed = value
        end
    end
    if completed == nil and type(IsQuestFlaggedCompleted) == "function" then
        local ok, value = pcall(IsQuestFlaggedCompleted, questID)
        if ok and not (issecretvalue and issecretvalue(value)) then
            completed = value
        end
    end
    if completed == true then
        return true
    end
    local scanned = scanCompletedQuests()
    return scanned[questID] == true
end

function addon.IsWritCompleted(itemID)
    local delivery = addon.deliveryData and addon.deliveryData[itemID]
    return delivery ~= nil and addon.IsQuestCompleted(delivery.questID)
end

-- Per-character settings live inside the account-wide table, keyed by
-- character and realm, so completion state stays independent per character.
function addon.GetCharacterKey()
    local name = UnitName and UnitName("player") or "?"
    local realm = GetRealmName and GetRealmName() or "?"
    return name .. "-" .. realm
end

function addon.GetCharacterSettings()
    if type(WritProfessionSettings) ~= "table" then
        WritProfessionSettings = {}
    end
    local characters = WritProfessionSettings.characters
    if type(characters) ~= "table" then
        characters = {}
        WritProfessionSettings.characters = characters
    end
    local key = addon.GetCharacterKey()
    local data = characters[key]
    if type(data) ~= "table" then
        data = {}
        characters[key] = data
    end
    return data
end

-- Browser preferences (filters, sort order, selections) shared by the tabs.
-- Stored account-wide so the writ list looks the same on every character.
function addon.GetBrowserSettings()
    if type(WritProfessionSettings) ~= "table" then
        WritProfessionSettings = {}
    end
    local browser = WritProfessionSettings.browser
    if type(browser) ~= "table" then
        browser = {}
        WritProfessionSettings.browser = browser
    end
    if type(browser.writ) ~= "table" then
        browser.writ = {}
    end
    if type(browser.crate) ~= "table" then
        browser.crate = {}
    end
    return browser
end

-- Shipping Label (98247 Alliance / 98248 Horde) is sometimes not flagged as
-- completed by the flag APIs on this client, so the guide also accepts a
-- manual mark the player can toggle.
function addon.IsShippingLabelCompleted()
    if addon.IsQuestCompleted(98247) or addon.IsQuestCompleted(98248) then
        return true
    end
    return addon.GetCharacterSettings().shippingLabelDone == true
end

function addon.SetShippingLabelCompleted(value)
    local data = addon.GetCharacterSettings()
    data.shippingLabelDone = value and true or nil
end

addon.writs = {
    [264011] = { 1 }, -- Elixir of Ogre's Strength
    [264012] = { 1 }, -- Elixir of Wisdom
    [264013] = { 1 }, -- Lesser Mana Potion
    [264014] = { 1 }, -- Shadow Protection Potion
    [264015] = { 1 }, -- Free Action Potion
    [264016] = { 1 }, -- Elixir of Lesser Agility
    [264017] = { 1 }, -- Lesser Troll's Blood Elixir
    [264018] = { 1 }, -- Elixir of Defense
    [264019] = { 1 }, -- Draught of Water Breathing
    [264020] = { 2 }, -- Pearl-Handled Dagger
    [264021] = { 2 }, -- Golden Rod
    [264022] = { 2 }, -- Iridescent Hammer
    [264023] = { 2 }, -- Silver Skeleton Key
    [264024] = { 2 }, -- Heavy Bronze Mace
    [264025] = { 2 }, -- Rough Bronze Leggings
    [264026] = { 2 }, -- Green Iron Gauntlets
    [264027] = { 2 }, -- Big Bronze Knife
    [264028] = { 2 }, -- Green Iron Boots
    [264029] = { 3 }, -- Ornate Spyglass
    [264030] = { 3 }, -- Explosive Sheep
    [264031] = { 3 }, -- Moonsight Rifle
    [264032] = { 3 }, -- Minor Recombobulator
    [264033] = { 3 }, -- Practice Lock
    [264034] = { 3 }, -- Shadow Goggles
    [264035] = { 3 }, -- Gnomish Universal Remote
    [264036] = { 3 }, -- Big Bronze Bomb
    [264037] = { 3 }, -- Crafted Solid Shot
    [264038] = { 4 }, -- Heavy Leather Ball
    [264039] = { 4 }, -- Fine Leather Pants
    [264040] = { 4 }, -- Herbalist's Gloves
    [264041] = { 4 }, -- Dark Leather Tunic
    [264042] = { 4 }, -- Pilferer's Gloves
    [264043] = { 4 }, -- Heavy Quiver
    [264044] = { 4 }, -- Dark Leather Shoulders
    [264045] = { 4 }, -- Barbaric Gloves
    [264046] = { 4 }, -- Red Whelp Gloves
    [264047] = { 5 }, -- Lesser Wizard's Robe
    [264048] = { 5 }, -- Blue Overalls
    [264049] = { 5 }, -- Azure Silk Hood
    [264050] = { 5 }, -- Small Silk Pack
    [264051] = { 5 }, -- Phoenix Pants
    [264052] = { 5 }, -- Red Woolen Boots
    [264053] = { 5 }, -- Colorful Kilt
    [264054] = { 5 }, -- Greater Adept's Robe
    [264055] = { 5 }, -- Spider Silk Slippers
    [264056] = { 1 }, -- Frost Protection Potion
    [264057] = { 1 }, -- Lesser Invisibility Potion
    [264058] = { 1 }, -- Lesser Stoneshield Potion
    [264059] = { 1 }, -- Nature Protection Potion
    [264060] = { 1 }, -- Catseye Draught
    [264061] = { 1 }, -- Great Rage Potion
    [264062] = { 1 }, -- Mana Potion
    [264063] = { 1 }, -- Fire Protection Potion
    [264064] = { 1 }, -- Shadow Oil
    [264065] = { 1, 3 }, -- Goblin Rocket Fuel
    [264066] = { 1 }, -- Elixir of Agility
    [264067] = { 1 }, -- Wildvine Potion
    [264068] = { 2 }, -- Steel Plate Helm
    [264069] = { 3 }, -- Inlaid Mithril Cylinder
    [264070] = { 2 }, -- Steel Weapon Chain
    [264071] = { 2 }, -- Ornate Mithril Shoulders
    [264072] = { 2 }, -- Blue Glittering Axe
    [264073] = { 2 }, -- Moonsteel Broadsword
    [264074] = { 2 }, -- Golden Scale Coif
    [264075] = { 2 }, -- Solid Sharpening Stone
    [264076] = { 2 }, -- Wicked Mithril Blade
    [264077] = { 2 }, -- Truesilver Rod
    [264078] = { 2 }, -- Golden Scale Gauntlets
    [264079] = { 2 }, -- Heavy Mithril Axe
    [264080] = { 3 }, -- Mechanical Dragonling
    [264081] = { 3 }, -- Advanced Target Dummy
    [264082] = { 3 }, -- Craftsman's Monocle
    [264083] = { 3 }, -- Goblin Land Mine
    [264084] = { 3 }, -- Catseye Ultra Goggles
    [264085] = { 3 }, -- Unstable Trigger
    [264086] = { 3 }, -- Flash Bomb
    [264087] = { 3 }, -- Fire Goggles
    [264088] = { 3 }, -- Mithril Frag Bomb
    [264089] = { 3 }, -- Gyromatic Micro-Adjuster
    [264090] = { 3 }, -- Mechanical Repair Kit
    [264091] = { 3 }, -- Dark Iron Bomb
    [264092] = { 4 }, -- Comfortable Leather Hat
    [264093] = { 4 }, -- Guardian Cloak
    [264094] = { 4 }, -- Dusky Bracers
    [264095] = { 4 }, -- Wild Leather Helmet
    [264096] = { 4 }, -- Wild Leather Shoulders
    [264097] = { 4 }, -- Quickdraw Quiver
    [264098] = { 4 }, -- Swift Boots
    [264099] = { 4 }, -- Nightscape Shoulders
    [264100] = { 4 }, -- Big Voodoo Mask
    [264101] = { 4 }, -- Big Voodoo Robe
    [264102] = { 4 }, -- Turtle Scale Breastplate
    [264103] = { 4 }, -- Thick Leather Ammo Pouch
    [264104] = { 5 }, -- Mageweave Bag
    [264105] = { 5 }, -- Shadoweave Gloves
    [264106] = { 5 }, -- Crimson Silk Robe
    [264107] = { 5 }, -- Shadoweave Robe
    [264108] = { 5 }, -- Enchanted Mageweave Pouch
    [264109] = { 5 }, -- Star Belt
    [264110] = { 5 }, -- Black Mageweave Vest
    [264111] = { 5 }, -- Red Mageweave Pants
    [264112] = { 5 }, -- Orange Martial Shirt
    [264113] = { 5 }, -- White Bandit Mask
    [264114] = { 5 }, -- Cindercloth Robe
    [264115] = { 5 }, -- Earthen Silk Belt
    [264116] = { 1 }, -- Potion of Demonslaying
    [264117] = { 1 }, -- Dreamless Sleep Potion
    [264118] = { 1 }, -- Greater Fire Protection Potion
    [264119] = { 1 }, -- Draught of Detect Demon
    [264120] = { 1 }, -- Gift of Arthas
    [264121] = { 1 }, -- Flask of Chromatic Resistance
    [264122] = { 1 }, -- Limited Invulnerability Potion
    [264123] = { 1 }, -- Major Rejuvenation Potion
    [264124] = { 1 }, -- Distilled Firewater
    [264125] = { 2 }, -- Radiant Circlet
    [264126] = { 2 }, -- Radiant Belt
    [264127] = { 2 }, -- Orcish War Leggings
    [264128] = { 2 }, -- Mithril Spurs
    [264129] = { 2 }, -- Imperial Plate Chest
    [264130] = { 2 }, -- Darkrune Gauntlets
    [264131] = { 2 }, -- Huge Thorium Battleaxe
    [264132] = { 2 }, -- Arcanite Skeleton Key
    [264133] = { 2 }, -- Ebon Shiv
    [264134] = { 3 }, -- Masterwork Target Dummy
    [264135] = { 3 }, -- Green Lens
    [264136] = { 3 }, -- Lifelike Mechanical Toad
    [264137] = { 3 }, -- Gnomish Alarm-O-Bot
    [264138] = { 3 }, -- Goblin Jumper Cables XL
    [264139] = { 3 }, -- Field Repair Bot 74A
    [264140] = { 3 }, -- Truesilver Transformer
    [264141] = { 3 }, -- Sniper Scope
    [264142] = { 3 }, -- Tranquil Mechanical Yeti
    [264143] = { 4 }, -- Wicked Leather Pants
    [264144] = { 4, 5 }, -- Gordok Ogre Suit
    [264145] = { 4 }, -- Volcanic Breastplate
    [264146] = { 4 }, -- Runic Leather Headband
    [264147] = { 4 }, -- Wicked Leather Bracers
    [264148] = { 4 }, -- Chimeric Vest
    [264149] = { 4 }, -- Heavy Scorpid Helm
    [264150] = { 4 }, -- Runic Leather Bracers
    [264151] = { 4 }, -- Frostsaber Boots
    [264152] = { 5 }, -- Wizardweave Turban
    [264153] = { 5 }, -- Runecloth Bag
    [264154] = { 5 }, -- Runecloth Boots
    [264155] = { 5 }, -- Tuxedo Jacket
    [264156] = { 5 }, -- Felcloth Boots
    [264157] = { 5 }, -- Cenarion Herb Bag
    [264158] = { 5 }, -- Shadoweave Mask
    [264159] = { 5 }, -- Ghostweave Vest
    [264160] = { 5 }, -- Soul Pouch
}
