# Default categories

Songbook comes with these categories. They work with no setup, in every addon that uses Songbook.

Categories can hold other categories. Selecting a parent, such as Field Kit, shows the items of every category inside it.

| Category | Key | Takes | Priority | Icon |
|---|---|---|---|---|
| Junk | `junk` | grey items | 1st | 877477 (pet goat) |
| **Field Kit** | `field_kit` | the items of Camp, Reagents, Potions, Other, Food, Elixirs, Flasks, Scrolls and Imbues | | `inv_first_aid_70_medicalkit` |
| &nbsp;&nbsp;&nbsp;&nbsp;Camp | `camp` | the Hearthstone and camp pieces: Camp Tent, Campfire Kits, Fishing Hut and the other camp builds | 7th | `ui_campcollection` |
| &nbsp;&nbsp;&nbsp;&nbsp;Reagents | `reagents` | reagents, including class reagents the game files under Miscellaneous (Maple Seed) | 19th | 133944 (Maple Seed) |
| &nbsp;&nbsp;&nbsp;&nbsp;Potions | `potions` | potions | 17th | `inv_potion_131` |
| &nbsp;&nbsp;&nbsp;&nbsp;Other | `other_consumables` | every other consumable: bandages, explosives and the rest | 18th | `INV_Misc_Bandage_15` |
| &nbsp;&nbsp;&nbsp;&nbsp;Food | `food` | food and drink | 16th | 133899 |
| &nbsp;&nbsp;&nbsp;&nbsp;Elixirs | `elixirs` | elixirs | 12th | `INV_Potion_97` |
| &nbsp;&nbsp;&nbsp;&nbsp;Flasks | `flasks` | flasks | 13th | `INV_Potion_62` |
| &nbsp;&nbsp;&nbsp;&nbsp;Scrolls | `scrolls` | scrolls | 14th | 134938 |
| &nbsp;&nbsp;&nbsp;&nbsp;Imbues | `imbues` | oils and stones: sharpening stones, weightstones, wizard and mana oils | 15th | `INV_Stone_SharpeningStone_01` |
| **Fishing** | `fishing` | the items of Tackle and Lures | | `inv_fishingpole_01` |
| &nbsp;&nbsp;&nbsp;&nbsp;Tackle | `tackle` | fishing poles, hats, boots, line and hook | 8th | 133152 |
| &nbsp;&nbsp;&nbsp;&nbsp;Lures | `lures` | lures: Shiny Bauble, Nightcrawlers, Bright Baubles and the rest | 9th | `INV_Misc_Orb_03` |
| **Professions** | `professions` | the items of Work Orders, Materials, Tools and Recipes | | `Trade_BlackSmithing` |
| &nbsp;&nbsp;&nbsp;&nbsp;Materials | `materials` | trade goods: cloth, leather, ore, herbs | 20th | `INV_Fabric_Linen_01` |
| &nbsp;&nbsp;&nbsp;&nbsp;Work Orders | `work_orders` | writs: the Sealed writs and the 150 Craftsman's Writs they open into | 10th | 134328 (Sealed Journeyman's Writ) |
| &nbsp;&nbsp;&nbsp;&nbsp;Tools | `tools` | profession gear, plus Mining Pick, Skinning Knife, Blacksmith Hammer, Arclight Spanner, Flint and Tinder and the runed enchanting rods | 11th | `INV_Pick_02` |
| &nbsp;&nbsp;&nbsp;&nbsp;Recipes | `recipes` | recipes, patterns and plans | 21st | `INV_Scroll_03` |
| **Equipment** | `equipment` | the items of Weapons, Armor and Trinkets | | `inv_treasurechest_felfirecitadel` |
| &nbsp;&nbsp;&nbsp;&nbsp;Weapons | `weapons` | weapons | 23rd | 132400 |
| &nbsp;&nbsp;&nbsp;&nbsp;Armor | `armor` | armor | 24th | 132637 |
| &nbsp;&nbsp;&nbsp;&nbsp;Trinkets | `trinkets` | trinkets | 22nd | `INV_Jewelry_Talisman_01` |
| Containers | `containers` | bags and quivers | 25th | `INV_Misc_Bag_07` |
| **Quests** | `quests` | the items of Quest Starters, Usable, In Progress, Completed and Books | | `inv_misc_map_01` |
| &nbsp;&nbsp;&nbsp;&nbsp;Quest Starters | `quest_starters` | items that begin a quest you have not taken yet (needs bag and slot) | 2nd | `INV_Misc_Note_06` |
| &nbsp;&nbsp;&nbsp;&nbsp;Usable | `quest_usable` | quest items with a Use: effect | 3rd | `INV_Misc_Book_08` |
| &nbsp;&nbsp;&nbsp;&nbsp;In Progress | `quest_in_progress` | every other quest item (filed as a quest item, or bound as one), and quest steps the game files as Miscellaneous (Befouled Water Globe) | 4th | `INV_Misc_Note_03` |
| &nbsp;&nbsp;&nbsp;&nbsp;Completed | `quest_completed` | items that begin a quest you have already done (needs bag and slot), and items with only a hand-in left that are not library books | 5th | `INV_Misc_Note_02` |
| &nbsp;&nbsp;&nbsp;&nbsp;Books | `books` | the 40 library books, handed in to Garion Wendell in Stormwind or Owen Thadd in Undercity | 6th | `INV_Misc_Book_09` |
| Keys | `keys` | keys | 26th | `INV_Misc_Key_03` |
| Collectibles | `collectibles` | pets and mounts you have not learned yet, holiday ones included (Jingling Bell) | 27th | `INV_Box_PetCarrier_01` |
| Seasonal | `seasonal` | holiday items: Snowball, Preserved Holly, Filled Festive Mug | 28th | `INV_Holiday_Christmas_Present_01` |
| Reputation | `reputation` | items you hand in for reputation | 29th | 442743 |
| Miscellaneous | `miscellaneous` | everything no other category takes | last | 5524917 |

**Priority** is the categorization order: an item goes to the category with the highest priority that takes it. Each special case comes before the broader one that would otherwise take it: the quest categories and Books before everything but Junk (some quest items are filed as consumables, and the books as reagents), Tackle before Weapons and Armor, Work Orders before Potions and Other, Tools before Weapons, Lures before Imbues, Elixirs, Flasks, Scrolls, Imbues and Food before Potions, Potions before Other, Trinkets before Armor, and Reputation just before Miscellaneous, so it only gets what nothing else takes. Parents take nothing themselves; they hold what their categories hold.

Quest Starters and Completed need to know which copy of an item it is, so they work when an addon passes the bag and slot; asked about an item alone, those items go to In Progress. Taking or finishing a quest can move an item between the quest categories, and addons are told when that happens.

The player's own categories come after Junk and the quest categories, before Camp, so their rules come before the defaults. They start at the top level, and can be put inside any category.

An icon is a file id, an `Interface\Icons\` name, or a full texture path; the player can pick another.

The player can change any of this: rename a default, give it a new icon, add a rule to it (a rule adds to what it already takes), move it in the categorization order, put it inside another category, or put a single item somewhere else by hand. Defaults cannot be deleted.

Back to the [README](../README.md).
