# Changelog

## 1.4.0 (2026-12-31)

**Added**
- Seasonal: holiday items such as Snowball and Preserved Holly.
- Collectibles: pets and mounts to learn, holiday ones such as Jingling Bell included.
- The debug window (`/songbook debug`, or `/sb debug` when free): drop an item or shift-click a link to see its category, why, and the game's data for it, with Songbook's messages and the stats line.
- The EllesmereUI Bags import now asks first, showing where each category goes. No is remembered; `/songbook import` or the debug window shows it again.
- `AddMessageListener` and `RemoveMessageListener`, for addons that want to show Songbook's messages.

**Fixed**
- Quest steps the game files as Miscellaneous, such as Befouled Water Globe, go to Quests > In Progress.

**Changed**
- Songbook no longer prints to chat.
- `/songbook list` and `/songbook test` are gone: the debug window shows any item's category, and bag addons show the list.
- `Songbook` and `Songbook.API` are read-only: setting a field on either raises an error.

## 1.3.2 (2026-12-31)

**Fixed**
- Class reagents the game files under Miscellaneous, such as Maple Seed, go to Reagents.

**Added**
- Books, under Quests: the 40 library books handed in to the librarian. The game files most of them as reagents.
- Work Orders, under Professions: the Sealed writs and the 150 Craftsman's Writs they open into.
- Other, under Field Kit: bandages, explosives and the rest of the consumables that are not potions.

**Changed**
- Reagents icon: Maple Seed.
- Potions takes only potions.

## 1.3.1 (2026-12-29)

**Fixed**
- The Junk goat icon drew blank.

## 1.3 (2026-12-29)

**Added**
- `Songbook.API.IsInside(key, parentKey)`: whether a category sits inside another, at any depth.

## 1.2 (2026-12-29)

**Added**
- At first login Songbook brings over EllesmereUI Bags categories, their rules and hand-placed items. Addons no longer do this themselves.

## 1.1 (2026-12-29)

**Changed**
- Renamed from Categorizor to Songbook. The slash command is now `/songbook`, the interface is `Songbook.API`, and addons depend on `Songbook`.

## 1.0.1 (2026-12-29)

**Changed**
- Reputation: Al'Aketh Cultist's Ear
- Completed: Demons and You, Geomancy: The Stone-Cold Truth

## 1.0 (2026-12-29)

**Added**
- Every item gets one category out of the box, from a nested default set: Junk, Quests (Quest Starters, Usable, In Progress, Completed), Field Kit (Camp, Reagents, Potions, Food, Elixirs, Flasks, Scrolls, Imbues (with a list of weapon oils and stones)), Fishing (Tackle, Lures), Professions (Materials, Tools, Recipes), Equipment (Weapons, Armor, Trinkets), Containers, Keys, Reputation, Miscellaneous
- Categories can hold other categories
- Your own categories: create, rename, change icon, reorder, delete
- Put an item in any category by hand, or send it back to automatic
- A rule per category on quality, item class and subclass, equip slot, binding, expansion, name and item level
- One category order shared by every addon
- No guesses: an item whose data has not loaded yet gets no category until it loads, and addons are told when it does
- Bring over categories from another addon in one call
- A simple interface for other addons: ask an item's category, list the categories, hear about changes
