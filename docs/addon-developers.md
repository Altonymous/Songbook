# Using Songbook in your addon

Songbook answers one question: which category is this item in? Give it an item; it gives back a category. Showing the answer is up to your addon.

- [API at a glance](#api-at-a-glance)
- [Getting started](#getting-started)
- [How an item gets its category](#how-an-item-gets-its-category)
- [Examples](#examples)
- [Examples for an addon with a category editor](#examples-for-an-addon-with-a-category-editor)
- [Built-in keys](#built-in-keys)
- [Versioning](#versioning)

## API at a glance

All on `Songbook.API`. `item` is an item id or an item link; `key` is a category key such as `"junk"`.

Most addons need only `GetItemCategory`, `GetCategories` and `AddListener`. The Add, Remove and Set calls are for addons that let the player edit categories.

### Item actions

| Call | Use it when | Returns |
|---|---|---|
| [`GetItemCategory(item, bag, slot)`](#show-an-items-category-in-its-tooltip) | You want an item's category; pass bag and slot when you have them | key, name; or nil while the item loads |
| [`SetItemCategory(item, key)`](#put-an-item-in-a-category-by-hand) | The player puts an item in a category | ok |
| [`RemoveItemCategory(item)`](#send-an-item-back-to-automatic) | The player sends it back to automatic | ok |
| `GetCategoryItems(key)` | Your editor lists the items put in by hand | list of item ids |

### Category actions

| Call | Use it when | Returns |
|---|---|---|
| [`GetCategories()`](#fill-a-move-to-category-menu) | You list the categories | key, name, icon, builtin, parent of each |
| [`IsInside(key, parentKey)`](#show-a-parents-items-with-its-categories-items) | You need to know if a category sits inside another, at any depth; a category counts as inside itself | true or false |
| [`AddCategory(name, icon)`](#make-a-category-that-collects-items-by-rule) | The player makes a category | key, or nil and a message |
| `RemoveCategory(key)` | The player deletes one of theirs; categories inside it move up a level | ok, or false and a message |
| `SetCategoryName(key, name)` | The player renames one | ok, or false and a message |
| `SetCategoryIcon(key, icon)` | The player picks an icon | ok |
| [`SetCategoryPosition(key, position)`](#let-weapons-keep-grey-weapons) | The player changes which category comes first | ok |
| [`SetCategoryParent(key, parentKey)`](#put-a-category-inside-another) | The player puts a category inside another; nil puts it back at the top | ok, or false and a message |
| [`AddCategories(source, list)`](#bring-over-categories-from-another-addon) | You move your addon's own categories into Songbook | how many were added, or nil and a message |

### Rule actions

| Call | Use it when | Returns |
|---|---|---|
| [`SetCategoryRule(key, rule)`](#make-a-category-that-collects-items-by-rule) | The player sets or edits a category's rule | ok, or false and a message |
| `RemoveCategoryRule(key)` | The player clears it | ok |
| `GetCategoryRule(key)` | Your editor shows it | the rule, or nil |

### Listener actions

| Call | Use it when | Returns |
|---|---|---|
| [`AddListener(fn)`](#redraw-when-the-player-changes-categories) | You redraw when categories change or an item finishes loading | nothing; your function gets an item id, or nothing |
| `RemoveListener(fn)` | You stop listening | nothing |
| `AddMessageListener(fn)` | You want to show Songbook's messages, such as an import result or error; Songbook itself never prints | nothing; your function gets the message text |
| `RemoveMessageListener(fn)` | You stop showing them | nothing |

### What a rule can check

Each category has at most one rule: a table of conditions, all of which must hold. A condition can take a list of values, and then any of them matches: `equipLoc = { "INVTYPE_TRINKET", "INVTYPE_FINGER" }`. For "this or that" across different conditions, make two categories.

| Condition | Matches items whose |
|---|---|
| `qualityMin`, `qualityMax` | quality is in that range (0 grey to 7 heirloom) |
| `classID`, `subClassID` | item class or subclass is this (or one of these) |
| `equipLoc` | equip slot is this (or one of these), such as `"INVTYPE_TRINKET"` |
| `bind` | binding is `"bop"`, `"boe"` or `"warbound"` (or one of these); with a bag and slot, a bound copy no longer counts as `"boe"` |
| `expansion` | expansion is this (or one of these) |
| `name` | name contains this text (or one of these), any case |
| `ilvlMin`, `ilvlMax` | item level is in that range |

## Getting started

### 1. Depend on it

```
## Dependencies: Songbook
```

Use `## OptionalDeps: Songbook` instead if your addon works without it. On CurseForge, add Songbook under your project's **Relations** as a Required (or Optional) Dependency so the app installs it with yours.

### 2. Ask it about an item

```lua
local Songbook = Songbook -- nil when not installed

if Songbook then
    local key, name = Songbook.API.GetItemCategory(itemLink)
end
```

Store the **key** (`"junk"`, `"custom:3"`), never the name: players rename categories, keys never change.

The first time the game sees an item, its details have not arrived from the server yet. Songbook then returns `nil` instead of a guess, and calls your listener once the details arrive. Ask again then. Items in the player's bags are almost always loaded already.

### 3. Hear about changes

Your listener is called with an item id when only that item changed: it finished loading, or was put in a category or sent back to automatic. It is called with nothing when a category or rule changed, since any item may move.

```lua
Songbook.API.AddListener(function(itemID)
    if itemID then MyBagWindow:RefreshItem(itemID) else MyBagWindow:Refresh() end
end)
```

## How an item gets its category

1. An item the player put in a category by hand goes there.
2. Otherwise the categories are checked in the **categorization order** (their priority), and the first that matches takes it:
   1. **Junk**: grey items
   2. **Quests**: Quest Starters, Usable, In Progress, Completed, Books
   3. **The player's own categories**: by their rule
   4. **The other defaults**: Camp, Tackle, Lures, Tools and the rest; see [Default categories](default-categories.md)
3. If none matches: **Miscellaneous**, which is always last.

The player, or any addon with an editor, can change that order with `SetCategoryPosition`; it is the same for every addon. It decides which category an item lands in, not where your window draws it: if your window lets the player drag headers around, keep that order yourself.

Nesting does not change this either: an item gets the one category that takes it, such as Lures, and a parent such as Fishing shows the items of the categories inside it ([example](#show-a-parents-items-with-its-categories-items)).

## Examples

### Show an item's category in its tooltip

Use this when you have one item and want to show where it belongs.

```lua
local _, name = Songbook.API.GetItemCategory(itemLink)
if name then tooltip:AddLine("Category: " .. name) end
```

### Draw a bag window by category

Use this when your window shows items under category headers. Ask once per item, then draw the categories in your own order, or in the categorization order as here. An item still loading is left out until your listener redraws.

```lua
local byCategory = {}
for _, item in ipairs(MyBagWindow:Items()) do
    local key = Songbook.API.GetItemCategory(item.link, item.bag, item.slot)
    if key then
        byCategory[key] = byCategory[key] or {}
        table.insert(byCategory[key], item)
    end
end

for _, category in ipairs(Songbook.API.GetCategories()) do
    if byCategory[category.key] then
        MyBagWindow:DrawHeader(category.name, category.icon)
        MyBagWindow:DrawItems(byCategory[category.key])
    end
end
```

### Sell only what the player counts as junk

Use this in a vendor helper, so the player's own choices (a grey item they moved out of Junk, say) are respected.

```lua
if Songbook.API.GetItemCategory(itemLink, bag, slot) == "junk" then
    C_Container.UseContainerItem(bag, slot)
end
```

### Show a parent's items with its categories' items

Use this when the player selects a parent, such as Fishing, and you list everything inside it, including Tackle and Lures.

```lua
for _, item in ipairs(MyBagWindow:Items()) do
    if Songbook.API.IsInside(Songbook.API.GetItemCategory(item.link, item.bag, item.slot), selectedKey) then
        MyBagWindow:DrawItem(item)
    end
end
```

### Fill a "Move to category" menu

Use this when you need the category names, for a menu or a settings list.

```lua
for _, category in ipairs(Songbook.API.GetCategories()) do
    menu:AddButton(category.name, function() Songbook.API.SetItemCategory(itemLink, category.key) end)
end
```

### Redraw when the player changes categories

Use this so your window follows changes made in any addon. Redraw one item when you are told which; redraw everything otherwise.

```lua
Songbook.API.AddListener(function(itemID)
    if itemID then MyBagWindow:RefreshItem(itemID) else MyBagWindow:Refresh() end
end)
```

### Keep working when Songbook is not installed

Use this with `## OptionalDeps: Songbook`, falling back to the game's item type.

```lua
local function categoryName(itemLink)
    if Songbook then return select(2, Songbook.API.GetItemCategory(itemLink)) end
    local classID = select(6, C_Item.GetItemInfoInstant(itemLink))
    return classID and C_Item.GetItemClassInfo(classID) or OTHER
end
```

## Examples for an addon with a category editor

Only needed if your addon lets the player create or change categories.

### Make a category that collects items by rule

Use this when the player makes a category such as "Upgrades": green or blue armor and weapons.

```lua
local key, message = Songbook.API.AddCategory("Upgrades", 133784)
if not key then print(message) return end -- e.g. the name is taken
Songbook.API.SetCategoryRule(key, { classID = { 2, 4 }, qualityMin = 2, qualityMax = 3 })
```

### Put an item in a category by hand

Use this when the player drags an item onto a category. It stays there whatever the rule says.

```lua
Songbook.API.SetItemCategory(itemLink, targetKey)
```

### Send an item back to automatic

Use this for "Reset category": Songbook then decides the item's category again.

```lua
Songbook.API.RemoveItemCategory(itemLink)
```

### Let Weapons keep grey weapons

Use this when the player wants item types to come before Junk.

```lua
local last = #Songbook.API.GetCategories() - 1 -- Miscellaneous stays after it
Songbook.API.SetCategoryPosition("junk", last)
```

### Put a category inside another

Use this when the player drags a category onto another in your editor. It changes where the category is shown, not which items it takes.

```lua
Songbook.API.SetCategoryParent(myKey, "field_kit")
Songbook.API.SetCategoryParent(myKey, nil) -- back to the top
```

A category cannot go inside itself or inside one of its own categories.

### Bring over categories from another addon

Use this once, when your addon had its own categories and now uses Songbook's. EllesmereUI Bags categories need no call: Songbook brings them over itself. Read your own saved data and put each category in this shape:

| Field | Meaning |
|---|---|
| `name` | category name |
| `icon` | icon file id or texture path (optional) |
| `rule` | a rule, as in [What a rule can check](#what-a-rule-can-check) (optional) |
| `items` | item ids to put in this category by hand (optional) |
| `parent` | key or name of the category to put it inside (optional) |

A name the player already has is merged into that category. If any entry is bad (a name over 40 characters, or a rule Songbook does not know), nothing is imported, and the message lists every bad entry so you can fix them all at once. Each `source` imports once: calling again with the same source returns nil and a message, so it is safe to run at every login. Listeners are called once, at the end.

```lua
local list = {}
for _, old in ipairs(MyAddonDB.categories) do
    table.insert(list, { name = old.name, icon = old.icon, items = old.itemIDs })
end
Songbook.API.AddCategories("MyAddon", list)
```

## Built-in keys

Every default's key, and what it takes, is in [Default categories](default-categories.md). The player's own categories are `custom:1`, `custom:2`, and so on.

Built-in categories can be renamed, given a new icon and given a rule, but not deleted. A rule on a built-in adds to what it already takes: Weapons with `{ equipLoc = "INVTYPE_TRINKET" }` takes weapons and trinkets, so renaming it "Weapons and Trinkets" gives a merged category. `GetCategories` marks them with `builtin = true`, so an editor can hide Delete for them.

## Versioning

`Songbook.VERSION` goes up only for a change that would break your addon. Calls and keys stay as they are; new built-in categories and rule conditions may be added.

`Songbook` and `Songbook.API` are read-only: setting a field on either raises an error, so no addon can change a call for the others. Call the functions by name; `pairs` does not list them.

Back to the [README](../README.md).
