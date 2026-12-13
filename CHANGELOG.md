# Changelog

## 1.2.0 - 2026-12-13

- Remembers the writ browser state between sessions: profession, reputation, skill, continent and region filters, crate filters, sort order, visible sections, and the selected writs and crates.
- The search box now also matches the crafted item, the recipe name, the turn-in NPC and zone, and crate materials, not only the writ name.
- New sort button cycles the writ list between default, name, crafting skill, reputation and coin reward.
- New selected-items summary under the list: selected count, total reputation, Merchant's Favor and coin reward.

## 1.1.5.3 - 2026-12-09

- Updates writ rewards for the December 8 hotfix: Journeyman now gives 175 reputation and up to 1 gold, Expert gives 225 and up to 2 gold 50 silver at level 20, and Artisan gives 300 and up to 6 gold at level 35.
- Treats Craftsman's Writs as one-time quests. Completed writs are marked with a green check, dimmed, counted in the footer, and can be hidden with the new **Hide completed** toggle.
- Adds a **Supply quests** guide covering Shipping Label, You're Hired! and Special Deliveries, with prerequisites, requirements, turn-in NPC, zone, coordinates, a **Set waypoint** button, rewards in reputation, Merchant's Favor and gold, retroactive progress and reward-choice advice.
- Adds a **standalone window**: `/writp` opens the writ interface anywhere, without the Auction House. It reuses the same filters, writ and crate lists, completion markers and supply guide. Searches still use the Auction House; when it is open, `/writp` selects the integrated tab instead. `/writp crates` opens the crate view, `/writp ah` forces the Auction House tab, and `/writp guide` opens the supply guide. `/writprof`, `/writ` and `/wprof` also work. **`/wp` is not used** because WaypointUI already binds it and swallows the command.
- Shows the Merchant's Favor reward for every Waylaid Crate in its tooltip, plus the crate tier and a reminder to hand it to your faction's trade representative; crates whose payout is still unknown now say so instead of hiding the Favor line.
- Also reads writ and crate data from tooltips built by bag and auction addons that skip the modern tooltip pipeline, so the extra lines no longer depend on a single hook.
- Fixes **Pesquisar** in the standalone window while the Auction House is open: it now keeps the window open and runs the search in Auctionator's Shopping tab behind it, instead of showing the "open the Auction House" warning. A chat line reminds you to move or close the window to see the results. The open-house check also recognises the modern auction frame.
- Guards the extra tooltip hook: this client's tooltip frame rejects `OnTooltipSetItem`, so the hook is now optional and can no longer interrupt loading.
- Shipping Label status in the supply guide now also uses `GetQuestsCompleted` and a **Mark Shipping Label as completed** button (per character), because the flag APIs were reporting a finished turn-in as not completed.
- Left-clicking a writ now selects it and searches it exactly like ticking its checkbox and pressing **Search**: the writ name plus its crafted item and recipe names.
- Adds a key binding under **Writ Profession** to open or close the standalone window.
- Shows the new coin-pouch reward, required level and completion state in writ and crafted-item tooltips.
- Confirms the last two turn-in destinations, so all 150 writs now show an NPC or object, zone and coordinates: Tranquil Mechanical Yeti at Umi Rumplesnicker in Everlook, Winterspring, and Cenarion Herb Bag at Noruu in Dae'gun, Mount Hyjal.
- Reflects the client fixes for writ destinations on the map, the corrected crate tier for Wool Cloth, Silk Cloth, Mageweave Cloth, Runecloth and Golden Power Cores, and the slightly higher writ distribution.
- Updates English and Portuguese release notes and adds `docs/SUPPLY_QUESTS.md`.

## 1.1.5.2 - 2026-12-05

- Fixes the region filter's `+` and `-` buttons being hidden behind the region dropdown on the Auction House tab. Region fields now step past the full dropdown frame and the buttons draw above it.

## 1.1.5.1 - 2026-12-05

- Confirms nine more writ turn-in destinations, raising coverage from 139 to 148 of the 150 writs. Only Tranquil Mechanical Yeti and Cenarion Herb Bag remain unconfirmed.
- Adds hand-ins for Radiant Circlet, Darkrune Gauntlets, Huge Thorium Battleaxe, Arcanite Skeleton Key, Wicked Leather Pants, Gordok Ogre Suit, Volcanic Breastplate, Heavy Scorpid Helm and Wizardweave Turban across Azshara, Winterspring, Silithus, Western Plaguelands, Blasted Lands and Burning Steppes.
- Adds multiple delivery-region filters for the selected continent. Use `+` to add another region and `-` to remove the last; changing the continent or any region clears selected writs.
- Shows Favor and silver rewards on filled Sealed Crates. Common and uncommon values are confirmed, Artisan silver remains estimated and rare sealed crates show "Not confirmed".

## 1.1.5 - 2026-12-05

- Fixes the Auctionator tab failing on newer Forever builds with "attempt to call a nil value" by reading item names and icons through `C_Item` instead of the removed `GetItemInfo` and `GetItemIcon` globals.
- Restores the crate silver column and crate reward tooltips on those builds through `C_CurrencyInfo.GetCoinTextureString`.
- Confirms 32 more writ turn-in destinations, raising coverage from 107 to 139 of the 150 writs, and shows both mapped positions for Goblin Jumper Cables XL.
- Announces new versions once in chat and reminds players to open the Writ Prof tab for the update notes.

## 1.1.4 - 2026-11-22

- Shows the matching Craftsman's Writs on crafted delivery items and highlights quests already accepted by the character.
- Asks before selling a delivery item for an active writ by right-clicking it in the default bags, Bagnon or EllesmereUIBags.
- Asks before posting a delivery item for an active writ through the default Auction House or Auctionator.
- Completes the crafted item IDs used to identify deliveries for all 150 writs.

## 1.1.3 - 2026-11-16

- Adds individual crate checkboxes. Searching selected entries now includes each selected crate and all materials needed to fill it, with duplicate search terms removed.
- Keeps profession filters visible but disabled while writs are hidden, and shows automatic update notes only once per addon version.
- Refreshes the selected-search button as crate material names finish loading.

## 1.1.2 - 2026-11-16

- Replaces broad north/central/south writ filters with the individual delivery zones for the selected continent.

## 1.1.1 - 2026-11-16

- Adds the reported Expert rewards and Artisan Favor values. Artisan silver is estimated at 10s/20s and marked with `~` until confirmed in-game.
- Keeps known Favor visible in crate tooltips when the silver reward is still unknown.

## 1.1.0 - 2026-11-16

- Adds a separate Auctionator tab for 30 Waylaid Crates, with filters for seven material categories, four tiers and item names.
- Shows Merchant's Favor and silver rewards for Apprentice and Journeyman crates. Expert and Artisan payouts remain marked as awaiting confirmation.
- Adds crate reward details to item tooltips and lets a crate row launch its Auctionator Shopping search.
- Adds Portuguese and English crate labels, with English fallback for the other supported client locales.

## 1.0.2 - 2026-11-14

- Adds checkboxes to choose individual writs or all writs visible under the current filters, preserving selections across filters.
- Searches selected writs together with their required crafted items and purchasable recipe items through Auctionator Shopping, removing duplicate terms.
- Updates the What's New notice to explain the new search workflow.

## 1.0.1 - 2026-11-14

- Adds the Writ Profession icon to the in-game AddOns list by declaring `IconTexture` and bundling a WoW-compatible TGA image.

## 1.0.0 - 2026-11-13

- First stable release for WoW Forever 1.60.1, following in-game validation by the author.
- Includes the redesigned Writs Auction House tab, readable filters and labels, and Auctionator shopping searches.
- Catalogues all 150 Craftsman's Writs, with profession, recipe, crafting skill, and reputation details.
- Identifies 107 writ turn-ins across 72 distinct destinations. The remaining 43 are clearly marked as awaiting confirmation.
- Includes the What's New notice and filters for profession, name, reputation and crafting skill.

## 0.4.1-alpha - 2026-11-13

- Improves contrast and corrects panel layering for profession, search, reputation and crafting skill labels, plus footer hints and counters.
- Refreshes the Writ Profession Auctionator tab with dark, gold-trimmed panels, profession icons, active-filter indicators, clearer writ rows and reputation badges.
- Adjusts search, scroll-list and footer spacing while preserving writ/recipe searches and the native Auctionator buying flow.
- Adds combinable reputation and crafting skill dropdown filters and shows skill values in writ rows (`~` marks estimated thresholds).
- Adds a classic WoW-style patch notice explaining the 43 unconfirmed turn-in locations in friendly language. The notice appears once per version and can be reopened from the Writs tab.

## 0.4.0-alpha - 2026-11-13

- Shows 107 turn-in NPCs or objects (72 distinct destinations), with a clear fallback for the remaining 43. Adds five player-confirmed Wowhead NPC links, reusing two existing delivery locations.
- Removes the quantity input from the custom Auctionator tab.
- Opens Auctionator's native buy screen after a successful single-writ or recipe search, including Legacy Auction House results.
- Preserves the existing Auctionator search and buying interface and updates localization for delivery labels.

## 0.3.0-alpha - 2026-11-11

- Adds the crafted item, crafting skill, recipe name and acquisition-source type to writ tooltips.
- Includes recipe metadata for all 150 writs; 99 Classic Era recipe-item IDs for localization and lookup (including a normalized spelling), and explicitly marks sources that could not be verified.
- Adds a quantity field (1–999), forwarding the target to Auctionator Shopping as an advanced search parameter.
- Right-clicking a writ searches its separate recipe item through Auctionator; item names are localized when available.
- Retains Auctionator's native buying flow and documents the one-stack-per-click behavior on the Legacy Auction House.


## 0.2.0-alpha - 2026-11-11

- Adds an Auctionator Auction House tab for filtering writs by profession or name.
- Clicking a writ searches it in Auctionator; the search button queries all filtered writs.
- Shows +75 / +125 / +200 reputation per writ in the tab and item tooltips.
- Localizes the filter UI and reputation label to the game client's locale.

## 0.1.0-alpha - 2026-11-11

- First test build for WoW Forever 1.60.1 (interface 16001).
- Identifies the profession(s) for 150 Craftsman's Writ item IDs.
- Adds a localized profession line to item tooltips using the modern tooltip API.
- No settings, external libraries, or SavedVariables.
