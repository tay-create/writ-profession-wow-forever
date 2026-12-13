**Writ Profession**

Writ Profession is a **World of Warcraft: Forever (1.60.1)** addon that identifies every Craftsman's Writ and Waylaid Crate: what to craft, which recipe and skill you need, the reputation reward, where to turn it in and what it pays. With **Auctionator** it adds a dedicated **Writ Prof** tab to the Auction House, and `/writp` opens the same interface anywhere in the world.

## What it does

- Catalogues **150 Craftsman's Writs** across Alchemy, Blacksmithing, Engineering, Leatherworking and Tailoring (two writs belong to two professions) and **30 Waylaid Crates** across seven material categories and four tiers.
- Writ tooltips show the crafted item, recipe, crafting skill, reputation reward, coin-pouch reward, required level, one-time/completed state, broad recipe source (trainer, vendor, world loot, quest, dungeon or crafted) and the turn-in NPC or object with zone and coordinates.
- **All 150 writs now have a confirmed turn-in destination**, including the final two: Tranquil Mechanical Yeti at Umi Rumplesnicker (Everlook, Winterspring) and Cenarion Herb Bag at Noruu (Dae'gun, Mount Hyjal).
- Filters for profession, writ name, reputation reward (**+175**, **+225**, **+300**), crafting skill (up to 75, 150, 225 or 300), continent and multiple delivery regions at once. Use `+` and `-` to add or remove region filters.
- **Completed writs** are tracked: a green check, a dimmed row, a counter in the footer and a **Hide completed** toggle.

## Auction House tab (Auctionator)

- **Left-click** a writ to search the writ, its crafted item and its recipe in Auctionator Shopping and open the buying screen when an auction exists. **Right-click** searches the separately sold recipe.
- **Checkboxes** select individual writs or every visible one; selections survive filter changes. **Search selected** searches all selected writs, required items and recipes together, removing duplicates.
- A separate **Crates** view lists the 30 Waylaid Crates with Merchant's Favor and silver rewards, material/tier/name filters and a click-to-search row.
- Filled crates become **Sealed Crates** with their own reward tooltip. Artisan silver is marked as estimated (`~`) and rare sealed crates say **Not confirmed** until verified.

## Standalone window and supply guide

- **`/writp`** opens the full interface outside the Auction House (`/writprof`, `/writ` and `/wprof` also work; **`/wp` is not used** because WaypointUI already owns it). `/writp crates`, `/writp ah`, `/writp guide` and `/writp help` go straight to each view.
- A **key binding** under Key Bindings → Addons → Writ Profession opens and closes the window.
- The **Supply quests** guide covers the new one-time chain after the December 8 update: **Shipping Label**, **You're Hired!** and **Special Deliveries**, with requirements, turn-in NPC, zone, coordinates, a **Set waypoint** button and the exact reputation, Merchant's Favor and gold rewards.
- Progress is retroactive for Special Deliveries, and a **Mark Shipping Label as completed** button fixes the flag when the client reports a finished turn-in as incomplete.

## Safety and convenience

- Delivery item tooltips name the matching writs and mark quests you have accepted or completed.
- For an active writ, Writ Profession asks before you sell the delivery item (default bags, Bagnon or EllesmereUIBags) or post it (default Auction House or Auctionator).
- A **What's New** notice appears once per version, with a button to open it again.
- Labels and profession names follow the game client language, with English fallback. Some NPC, zone or recipe names may stay in English when localized data is unavailable.

## Installation

1. Unpack the ZIP into `World of Warcraft/_forever_/Interface/AddOns/` so the path ends with `AddOns/WritProfession/WritProfession.toc`.
2. Restart the game after installing or use `/reload` after updating.
3. Auctionator is **optional**: without it, tooltips and the standalone window still work, but Auction House searches need it.

## Notes

- Crafting skill values can be estimated yellow-skill thresholds and are marked with `~`.
- Turn-in coordinates come from Forever quest records, QuestieDB Forever data, Wowhead Forever pages and player reports; a few are Classic-derived reference points pending in-game verification.
- Some recipe sources are known only by category (trainer, vendor, world loot, quest, dungeon).

Game version: WoW Forever 1.60.1 (interface 16001). Auctionator is optional, with no mandatory dependencies. Author: tay-create.
