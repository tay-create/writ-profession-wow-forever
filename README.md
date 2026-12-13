# Writ Profession

World of Warcraft: Forever addon that identifies the profession, required crafted item, crafting skill, recipe and reputation associated with each **Craftsman's Writ**. It also catalogues **30 Waylaid Crates**. With Auctionator enabled, it adds the **Writ Prof** tab to the Auction House with sections for writs and crates.

## Current version

**1.2.0 Build** for Forever 1.60.1, interface **16001**. The data includes **150** writ IDs across Alchemy, Blacksmithing, Engineering, Leatherworking and Tailoring, plus **30** Waylaid Crate IDs across seven material categories and four tiers. Two writs belong to two professions. The AddOns list displays the addon's own icon. The 1.2.0 update follows the December 8 hotfix: writs are now one-time quests, pay more reputation and coin, and the tab tracks completed writs and the new supply quest chain. It also remembers your filters and selections between sessions, searches crafted items, recipes, turn-in NPCs and crate materials too, adds a sort button and shows a summary of the selected writs and crates.

Crafted delivery item tooltips name the matching writs and mark quests you've accepted or already completed. For an active writ, Writ Profession asks for confirmation before a right-click sale through the default bags, Bagnon or EllesmereUIBags, and before posting from the default Auction House or Auctionator.

The writ tooltip shows the required item, recipe, crafting skill, one-time/completed state, coin-pouch reward, required level and broad recipe acquisition method (trainer, vendor, world loot, quest, dungeon or crafted recipe). Verified NPC names are displayed where available. Many recipe sources do not have an individually verified NPC or drop location and are described by source type, with unknown origins marked clearly. Some skills show the yellow-skill threshold as an estimate, rather than the minimum required skill.

The tooltip shows quest turn-in NPCs or objects and zones for all **150 writs**, including coordinates where available. The 1.1.5.3 update adds the final two destinations: Tranquil Mechanical Yeti ends at **Umi Rumplesnicker** in Everlook, Winterspring (60.9, 37.6), and Cenarion Herb Bag ends at **Noruu** in Dae'gun, Mount Hyjal (69.0, 50.6). The 1.1.5.1 update added nine destinations from Wowhead Forever quest and NPC pages, including the Arcanite Skeleton Key at Suspicious Adventurer and the Scorched Dwarf object in Burning Steppes. Ziv'al's location comes from the Oracle News Network NPC tracker; Darkrune Gauntlets and Heavy Scorpid Helm coordinates come from Wowhead guide comments, and Zannok Hidepiercer's spot also matches vendor data. Older entries use [Forever XP quest-end records](https://forever-xp.com/), QuestieDB's Forever quest finishers and [Icy Veins quest maps](https://db.icy-veins.com/wow-forever/quests/zones/crafting/). Goblin Jumper Cables XL lists both mapped positions for Caretaker Alen. Ghostweave Vest is turned in at An Old Tombstone. Coordinates for Gilveradin Sunchaser and Atal'ai Exile are Classic-derived reference points pending in-game verification. Bor'dorc's Winterspring coordinates (64.8, 33.2) were provided by the player. Zone and NPC names may be in English even on localized clients.

The addon follows the game client language for labels and profession names. **99 recipes** have identified Classic Era recipe item IDs for localized item names and localized Auctionator searches. Some recipe names need special handling or cannot be cross-referenced directly in Classic Era data, including *Recipe: Potion of Demon Slaying* and *Recipe: Distilled Firewater* and other Forever-specific variations.

## Auctionator integration

Open the auction house and select the **Escrituras / Writs** tab, or type **`/writp`** in chat (`/writprof`, `/writ` and `/wprof` also work; **`/wp` is not used** because WaypointUI already binds that command). Outside the Auction House, `/writp` opens a **standalone window** with the same filters, writ list, crate list, completion markers and supply guide, so you can check rewards and plan deliveries anywhere. Auction searches still need the Auction House: when it is open, `/writp` selects the integrated tab instead, and **Pesquisar** in the standalone window keeps the window open while the search runs in Auctionator's Shopping tab behind it (move or close the window to see the results). **`/writp crates`** opens the crate view, **`/writp ah`** opens the Auction House tab, **`/writp guide`** opens the supply quest guide, and **`/writp help`** lists the commands. You can also assign a key to **Writ Profession → Open or close the Writ Profession window** in the game's Key Bindings. Combine filters for profession, writ name, reputation reward (**+175**, **+225** or **+300**), crafting skill (up to 75, 150, 225 or 300), continent and one or more delivery regions. The region list appears after selecting Kalimdor or Eastern Kingdoms and contains the named areas with known writ destinations. Use `+` to add another region filter and `-` to remove the last one; changing the continent or any region clears the selected writs. The skill filter uses the recipe's stored skill value. Some recipe skill values are estimated yellow-skill thresholds, as marked in their tooltips.

The tab uses a classic WoW-style dark leather and gold layout, with profession icons and a highlighted active filter. Writ rows show the item icon, crafting skill (a `~` marks estimates) and reputation reward, with the number of visible writs, name-loading progress and completed-writ count below the list. Completed writs show a green check, are dimmed, and can be hidden with **Hide completed** in the Craftsman's Writs section header.

The **Novidades / What's new** button opens release notes and explains why some delivery locations have not yet been confirmed. The notice opens automatically on the first visit to the tab after each addon update.

- **Left click** a writ to search that writ in Auctionator **Shopping** and open its native buying screen when an auction is available.
- **Right click** a writ with an item recipe to search for the recipe using its localized item name when available and open the native buying screen if found.
- **Checkboxes** allow selecting individual writs or all currently filtered writs. Selections are retained while switching filters. **Search selected** looks up each selected writ, its required crafted item and its item-based recipe (when applicable) together in Auctionator Shopping. Duplicate search terms are removed. Availability depends on current auctions. Left-clicking a writ ticks its checkbox and runs the same search right away; right-click searches only the recipe.

### Supply quests (December 8 update)

The **Supply quests** sidebar button opens a structured in-game guide for the new one-time chain. Each step lists the requirement, what to collect or complete, the turn-in NPC, zone and coordinates, a **Set waypoint** button, and the exact reputation, Merchant's Favor and gold rewards.

1. **Shipping Label** — the first stocked Waylaid Crate gives a Shipping Label item. Turn it in to **Marcy Baker** (Alliance, Three Corners, Redridge Mountains) or **Dokimi** (Horde, west of the Crossroads, The Barrens). Rewards **2,000 reputation**, **50 Merchant's Favor** and **660 XP**.
2. **You're Hired!** — requires Shipping Label. Deliver **3 additional stocked Waylaid Crates**. Rewards **3,000 reputation**, **25 Merchant's Favor** and **1 Sealed Journeyman Writ**.
3. **Special Deliveries** — requires You're Hired!. Complete **3 Craftsman's Writs**. Rewards **4,000 reputation**, **30 Merchant's Favor** and a choice of **Sealed Journeyman, Expert or Artisan Writ**.

The whole chain gives **9,000 reputation**, **105 Merchant's Favor** and two sealed writs. The quests themselves pay **0 gold**; the sealed writs pay their normal coin pouch when completed: Journeyman up to **1 gold**, Expert up to **2 gold 50 silver**, Artisan up to **6 gold**. Choosing the Artisan reward and completing both sealed writs can add up to **7 gold** and **+475 reputation**. Progress for Special Deliveries is **retroactive** for writs completed after the December 8 change, even before accepting the quest. Because writs are now one-time quests, each character can complete a given writ only once. See [docs/SUPPLY_QUESTS.md](docs/SUPPLY_QUESTS.md) for the Portuguese guide and reward-choice tips.

On Forever's *Legacy Auction House*, Auctionator's buying screen purchases **one auction stack per click**. You can buy additional stacks using its **Chain buy stacks** option and the Buy Stack button. Auctions can contain multiple units per stack.

Auctionator is an optional dependency. Without it, tooltips still work. The addon saves only the last version of the update notice you've seen in `WritProfessionSettings`.

## Waylaid Crates

Open the **Caixotes / Crates** tab to browse the 30 Waylaid Crates. Filter by material category (**Herbs, Ore, Textiles, Curiosities, Fabrics, Ingots** or **Parts**), tier (**Apprentice, Journeyman, Expert** or **Artisan**) and item name. The list shows Merchant's Favor and silver earned from each filled crate. Click a row to search that crate in Auctionator Shopping. Hover over it to inspect its accepted materials and reward. Filled crates become Sealed Crates with their own item IDs; hovering a sealed crate shows the Favor and silver you receive. Artisan silver is marked as estimated, and rare sealed crates show **Not confirmed** until a payout is verified.

Confirmed payouts are **5 Favor + 2s 50c** for Apprentice white crates, **10 Favor + 5s** for Apprentice green, **10 Favor + 5s** for Journeyman white, **20 Favor + 10s** for Journeyman green, **15 Favor + 7s 50c** for Expert white and **30 Favor + 15s** for Expert green. Artisan crates give **20 Favor** when white and **40 Favor** when green. Their silver rewards are estimated at **10s** and **20s** respectively, and the addon marks these values with `~` until they are confirmed in-game.

Following the December 8 client fix, **Wool Cloth**, **Silk Cloth**, **Mageweave Cloth**, **Runecloth** and **Golden Power Cores** now seal at the tier shown in the crate data instead of producing a lower-tier crate.

## Installation

1. Extract the release ZIP into `World of Warcraft/_forever_/Interface/AddOns/`. Check that the resulting file path ends with `AddOns/WritProfession/WritProfession.toc`.
2. Restart the game after first installation or reload the interface with `/reload` after updates.
3. Verify **Writ Profession** and **Auctionator** are enabled in the AddOns list.

## In-game testing

1. Hover over a Craftsman's Writ, for instance item `264014` (Shadow Protection Potion). Verify that item, skill, recipe, source, reputation, coin pouch, one-time/completed state and turn-in lines appear on the tooltip. The turn-in location for this example is Kzixx in Duskwood (81.8, 19.8).
2. Hover over writ `264144` (Gordok Ogre Suit) and check that both Leatherworking and Tailoring appear.
3. Open **Escrituras** and confirm the **Novidades** popup appears once for this version. Close it and reopen it using the sidebar button. Combine profession, +225 reputation, and skill up to 225 filters. Confirm the filtered list and counts change. Click a writ and confirm it ticks that writ's checkbox and runs the same search as **Search selected** (writ, required item and item-based recipe names), then buy through Auctionator.
4. Check writs `264014` (Shadow Protection Potion) and `264038` (Heavy Leather Ball), then click **Search selected**. Confirm Shopping searches both writs, their required items and both item-based recipes. Change profession filters and verify that the selections remain checked. The **Select visible** checkbox should only change the currently filtered writs.
5. Right-click a writ whose recipe is sold separately, for example `264038` (Heavy Leather Ball). Confirm that Auctionator searches for the recipe and opens its native purchase screen when an auction is available.
6. Try **Chain buy stacks** in Auctionator, if you want multiple stacks.
7. If there is a Lua error, enter `/console scriptErrors 1`, then `/reload`, and capture the complete error message.
8. Open **Caixotes** and verify that all 30 crates appear. Select each category and tier filter and confirm that the list and count update together. Search for `Apprentice Herbs` and click its row to check that Auctionator Shopping searches the crate.
9. Verify the visible rewards for Apprentice, Journeyman and Expert crates. Artisan entries should show **20/40 Favor** and estimated **~10s/~20s** in the silver column.
10. Select Kalimdor, use `+` to add a second region, choose two different zones and confirm the list shows writs from either zone. Remove the last region with `-` and verify the selected writs are cleared.
11. Hover over a filled Sealed Crate such as item `248765` and confirm the Favor and silver reward line. Rare sealed crates such as `248775` should show **Not confirmed**.

12. Turn in one writ, then reopen the **Escrituras** tab. The writ should show a green check, be dimmed, and increase the completed counter. Enable **Hide completed** and confirm the row disappears; disable it to bring the row back.

13. Open **Missões de suprimento** (Supply quests) and check that the Shipping Label, You're Hired! and Special Deliveries steps, rewards and completed-writ progress are readable in your client language. The Shipping Label line and the **Mark Shipping Label as completed** button are per character: use the button if the quest is already done but the status still says "not completed yet", and unmark it to go back.

14. Verify the reputation filter now offers **+175**, **+225** and **+300**. Hover writs `264011` (Journeyman), `264056` (Expert) and `264116` (Artisan) and confirm the new reputation, coin-pouch range and level requirement.

15. Outside the Auction House, type `/writp` and confirm the standalone window opens with the writ list and filters. Type `/writp crates` and confirm the crate view shows, then `/writp` to return to writs. Type `/writp guide` and confirm the supply guide opens. Close the window with Escape and reopen it. Assign a key under Key Bindings → Addons → Writ Profession and confirm it opens and closes the window.

16. With the Auction House open, type `/writp` and confirm the integrated **Writ Prof** tab is selected and searching works. Open the standalone window with the Auction House open and press **Pesquisar**: the window stays open, the search runs in the Auctionator Shopping tab behind it, and a chat line explains how to see the results. Type `/writp ah` from outside the Auction House and confirm the "open the Auction House" message. Type `/writp help` and confirm the command list is printed in chat.

## Sources and maintenance

The writ mapping and required recipe/skill data were checked against [The Forever Era: Merchant's Favor](https://theforeverera.com/en/merchants-favor/) for client build 1.60.1.70888. The December 8, 2026 reward and one-time changes follow the official hotfix notes, as summarized by [VICE](https://www.vice.com/en/article/world-of-warcraft-forever-all-class-changes-in-december-8-hotfix/). Crate categories, tiers, materials and Apprentice/Journeyman payouts were checked against the [60.tools Merchant's Favor guide](https://www.60.tools/guides/merchants-favor). Expert payouts follow live turn-in reports summarized by [Conquest Capped](https://conquestcapped.com/guides/wow-forever/wow-forever-merchants-favor/) and the [Waylaid Auction Helper changelog](https://www.curseforge.com/wow/addons/waylaid-auction-helper/files/9598817). The latest Waylaid Auction Helper reports Artisan Favor as 20/40 and estimates its silver payouts at 10s/20s until a turn-in confirms them. The 60.tools page predates these newer payout reports. The recipe item IDs and broad item-source categories were cross-referenced with the [Classic Era item cache](https://github.com/Napalmsteak/WoW-Classic-Item-Caches). Vendor and drop locations may differ in Forever. Skill estimates are explicitly marked.

The addon's source files are `Data.lua`, `RecipeData.lua`, `DeliveryData.lua`, `CrateData.lua`, `Locales.lua`, `Core.lua`, `AuctionTab.lua` and `CrateTab.lua`, with their XML templates loaded through `WritProfession.toc`. Turn-in information comes from [Forever XP quest pages](https://forever-xp.com/). The author completed in-game checks for the 1.0.0 release, including the Auction House integration.
