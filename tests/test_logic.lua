local ns = {}
assert(loadfile("Lists.lua"))("Songbook", ns)
assert(loadfile("Logic.lua"))("Songbook", ns)
local L = ns.Logic
local fails = 0
local function eq(a, b, msg)
    if a ~= b then
        fails = fails + 1
        print("FAIL " .. msg .. ": got " .. tostring(a) .. " want " .. tostring(b))
    end
end
local function db()
    return L.fill(nil)
end
local function item(t)
    t.loaded = true
    return t
end

-- built-in categories by item class
local d = db()
eq(L.classify(d, 1, item({ classID = 0, subClassID = 1 })), "potions", "a potion")
eq(L.classify(d, 1002, item({ classID = 0, subClassID = 7 })), "other_consumables", "a bandage")
eq(
    L.classify(d, 1003, item({ classID = 0, subClassID = 8 })),
    "other_consumables",
    "an Other consumable such as a Craftsman's Writ"
)
eq(L.classify(d, 2, item({ classID = 2 })), "weapons", "class 2 is weapons")
eq(L.classify(d, 3, item({ classID = 4 })), "armor", "class 4 is armor")
eq(L.classify(d, 4, item({ classID = 7 })), "materials", "class 7 is materials")
eq(L.classify(d, 5, item({ classID = 99 })), "miscellaneous", "unknown class is Miscellaneous")
eq(L.classify(d, 7, item({ classID = 4, quality = 0 })), "junk", "grey armor is junk")
eq(L.classify(d, 7, item({ classID = 12, quality = 0 })), "junk", "a grey quest item is junk too")
eq(L.classify(d, 8, item({ classID = 4, quality = 2 })), "armor", "a green item is not junk")
eq(L.list(d)[1].key, "junk", "Junk comes first")
eq(L.list(d)[1].builtin, true, "built-ins are marked")

-- no guess while the item loads
eq(L.classify(d, 9, { classID = 4 }), nil, "an item still loading gets no category")
L.setPinned(d, 9, "weapons")
eq(L.classify(d, 9, { classID = 4 }), "weapons", "an item put in by hand is known even while loading")

-- by hand wins; one category per item; back to automatic
d = db()
local fishing = L.create(d, "Angling")
eq(fishing, "custom:1", "first custom key")
eq(L.setPinned(d, 6256, fishing), true, "put an item in by hand")
eq(L.classify(d, 6256, item({ classID = 2 })), fishing, "it shows in the player's category")
L.setPinned(d, 6256, "armor")
eq(L.classify(d, 6256, item({ classID = 2, quality = 0 })), "armor", "moving it again: one category, and it beats Junk")
eq(#L.pinnedItems(d, fishing), 0, "and it leaves the first list")
eq(#L.pinnedItems(d, "armor"), 1, "and is in the new one")
eq(L.setPinned(d, 6256, nil), true, "back to automatic")
eq(L.classify(d, 6256, item({ classID = 2, subClassID = 20 })), "tackle", "automatic again: a pole is in Tackle")
eq(L.setPinned(d, 6256, "miscellaneous"), false, "nothing goes in Miscellaneous by hand")
eq(L.setPinned(d, 6256, "nope"), false, "nor in a category that does not exist")

-- names, order, delete
d = db()
eq(select(1, L.create(d, "  ")), nil, "empty name refused")
local a = L.create(d, "Camping")
eq(select(1, L.create(d, "camping")), nil, "duplicate name refused, ignoring case")
eq(select(1, L.create(d, "Armor")), nil, "a built-in name is taken too")
eq(L.rename(d, "armor", "Clothes"), true, "a built-in can be renamed")
eq(L.name(d, "armor"), "Clothes", "rename shows")
eq(L.setIcon(d, "armor", 123), true, "a built-in can get an icon")
eq(L.icon(d, "armor"), 123, "icon shows")
L.setPinned(d, 11, a)
L.move(d, a, 1)
eq(L.list(d)[1].key, a, "move to the top")
eq(L.list(d)[#L.list(d)].key, "miscellaneous", "Miscellaneous stays last")
eq(L.move(d, "miscellaneous", 1), false, "Miscellaneous cannot move")
eq(L.delete(d, "armor"), false, "a built-in cannot be deleted")
eq(L.delete(d, a), true, "a custom one can")
eq(L.setPinned(d, 12, a), false, "a deleted category takes no items")
eq(L.classify(d, 11, item({ classID = 4 })), "armor", "its items go back to automatic")

-- a new category goes after Junk, before the item types
d = db()
L.create(d, "First")
local second = L.create(d, "Second")
eq(L.list(d)[9].key, second, "after Junk, the quest categories and the player's earlier category")
eq(L.list(d)[10].key, "field_kit", "and before the other built-ins")

-- one rule per category
d = db()
local green = L.create(d, "Green gear")
eq(L.setRule(d, green, { qualityMin = 2, qualityMax = 2, classID = 4 }), true, "set a rule")
eq(L.classify(d, 20, item({ classID = 4, quality = 2 })), green, "the rule catches a green armor piece")
eq(L.classify(d, 21, item({ classID = 4, quality = 3 })), "armor", "a blue one does not match")
L.move(d, "armor", 1)
eq(L.classify(d, 20, item({ classID = 4, quality = 2 })), "armor", "order decides: Armor above the rule category wins")
L.move(d, green, 1)
L.setRule(d, green, { classID = { 2, 4 } })
eq(L.classify(d, 22, item({ classID = 2 })), green, "setting again replaces the rule; a list matches any value")
eq(L.classify(d, 23, item({ classID = 7 })), "materials", "a value not in the list does not match")
local r = L.rule(d, green)
r.classID[1] = 7
eq(L.classify(d, 23, item({ classID = 7 })), "materials", "changing a returned rule changes nothing")
eq(L.setRule(d, green, nil), true, "clear the rule")
eq(L.rule(d, green), nil, "no rule now")
eq(L.classify(d, 22, item({ classID = 2 })), "weapons", "and it no longer catches items")
eq(select(2, L.setRule(d, green, {})), "A rule needs at least one condition.", "an empty rule is refused")
eq(select(2, L.setRule(d, green, { colour = 1 })), "Unknown rule condition: colour.", "a misspelt condition is refused")
eq(L.setRule(d, green, { bind = "nope" }), false, "an unknown binding is refused")
eq(L.setRule(d, "miscellaneous", { classID = 2 }), false, "Miscellaneous takes no rule")
eq(L.setRule(d, "junk", { name = "bauble" }), true, "a built-in can have a rule")
eq(L.classify(d, 24, item({ classID = 7, quality = 2, name = "Shiny Bauble" })), "junk", "which pulls more items in")

-- each condition
local function matches(rule, info, bound)
    return L.matchRule(rule, info, bound)
end
eq(
    matches({ name = { "potion", "elixir" } }, { name = "Elixir of Wisdom" }),
    true,
    "name contains any of a list, any case"
)
eq(matches({ equipLoc = { "INVTYPE_TRINKET", "INVTYPE_FINGER" } }, { equipLoc = "INVTYPE_FINGER" }), true, "equip slot")
eq(matches({ equipLoc = "INVTYPE_TRINKET" }, { equipLoc = "INVTYPE_NECK" }), false, "another equip slot")
eq(matches({ subClassID = 0 }, { subClassID = 0 }), true, "subclass")
eq(matches({ expansion = 1 }, { expansionID = 1 }), true, "expansion")
eq(matches({ ilvlMin = 10, ilvlMax = 20 }, { ilvl = 15 }), true, "item level in range")
eq(matches({ ilvlMin = 10 }, { ilvl = 5 }), false, "item level below")
eq(matches({ bind = "boe" }, { bindType = 2 }), true, "bind on equip, asked about in general")
eq(matches({ bind = "boe" }, { bindType = 2 }, { bound = false }), true, "bind on equip, this copy not bound")
eq(matches({ bind = "boe" }, { bindType = 2 }, { bound = true }), false, "a bound copy is not BoE")
eq(matches({ bind = "bop" }, { bindType = 1 }), true, "bind on pickup")
eq(matches({ bind = "warbound" }, { bindType = 9 }), true, "warbound until equipped counts as warbound")
eq(matches({ bind = { "bop", "warbound" } }, { bindType = 7 }), true, "a list of bindings")
eq(matches({ bind = "boe" }, { bindType = 8 }), false, "warbound is not BoE")

-- import
d = db()
local camp = L.create(d, "Camping")
eq(
    L.import(
        d,
        "Other",
        { { name = "camping", items = { 1 } }, { name = "Raid", icon = 5, rule = { classID = 0 }, items = { 2, "3" } } }
    ),
    1,
    "one new category, one merged"
)
eq(L.classify(d, 1, item({ classID = 2 })), camp, "a merged category gets the items")
local raid
for _, c in ipairs(L.list(d)) do
    if c.name == "Raid" then
        raid = c.key
    end
end
eq(L.name(d, raid), "Raid", "the new category is made")
eq(L.icon(d, raid), 5, "with its icon")
eq(L.classify(d, 3, item({ classID = 2 })), raid, "and its items")
eq(L.classify(d, 4, item({ classID = 0 })), raid, "and its rule")
eq(select(2, L.import(d, "Other", {})), "Already imported from Other.", "a source imports once")
local before = #L.list(d)
eq(
    L.import(d, "Bad", { { name = "Fine" }, { name = "Broken", rule = { colour = 1 } } }),
    nil,
    "a bad entry stops the import"
)
eq(#L.list(d), before, "and nothing was added")
local _, why =
    L.import(d, "Bad", { { name = string.rep("x", 41) }, { name = "Ok" }, { name = "Broken", rule = { colour = 1 } } })
eq(
    why,
    'Nothing imported from Bad. Fix these and try again:\nentry 1 "'
        .. string.rep("x", 41)
        .. '": name must be 1 to 40 characters\nentry 3 "Broken": Unknown rule condition: colour.',
    "the refusal lists every bad entry"
)
eq(L.import(d, "Bad", { { name = "Fine" } }), 1, "the source can be tried again after a refusal")

-- saved data from version 1
d = L.fill({
    version = 1,
    custom = { ["custom:1"] = { id = 1, name = "Old" } },
    order = { "reagentbag", "custom:1" },
    include = { [5] = "custom:1" },
    exclude = {},
    off = {},
    rules = { ["custom:1"] = { { classID = 2 } } },
    names = {},
    icons = {},
    nextCustom = 2,
})
eq(L.classify(d, 5, item({ classID = 4 })), "custom:1", "items put in by hand are kept")
eq(L.classify(d, 6, item({ classID = 2 })), "custom:1", "the first rule is kept")
eq(L.classify(d, 7, item({ classID = 4 })), "armor", "and it does not match everything")
eq(d.include, nil, "old fields are gone")

-- the default set
d = db()
eq(L.classify(d, 279978, item({ classID = 15 })), "camp", "Camp Tent is a camp item")
eq(L.classify(d, 6948, item({ classID = 15 })), "camp", "the Hearthstone is in Camp")
eq(L.classify(d, 6529, item({ classID = 0, subClassID = 6 })), "lures", "a lure is in Lures, not Imbues")
eq(L.classify(d, 6256, item({ classID = 2, subClassID = 20 })), "tackle", "a fishing pole is in Tackle, not Weapons")
eq(
    L.classify(d, 19972, item({ classID = 4, equipLoc = "INVTYPE_HEAD" })),
    "tackle",
    "a fishing hat is Tackle, not Armor"
)
eq(L.classify(d, 2901, item({ classID = 2, subClassID = 14 })), "tools", "Mining Pick is a tool")
eq(L.classify(d, 50, item({ classID = 19 })), "tools", "profession gear is a tool")
eq(L.classify(d, 51, item({ classID = 0, subClassID = 3 })), "flasks", "a flask")
eq(L.classify(d, 57, item({ classID = 0, subClassID = 2 })), "elixirs", "an elixir")
eq(L.classify(d, 58, item({ classID = 0, subClassID = 4 })), "scrolls", "a scroll")
eq(L.classify(d, 52, item({ classID = 0, subClassID = 6 })), "imbues", "a sharpening stone is a weapon buff")
eq(L.classify(d, 55, item({ classID = 0, subClassID = 1 })), "potions", "a potion is a consumable")
eq(L.classify(d, 20744, item({ classID = 0, subClassID = 8 })), "imbues", "an oil filed as Other is in Imbues")
eq(L.classify(d, 21241, item({ classID = 0, subClassID = 8 })), "food", "a drink filed as Other is in Food")
eq(L.classify(d, 6218, item({ classID = 7 })), "tools", "an enchanting rod filed as a trade good is a tool")
eq(
    L.classify(d, 17034, item({ classID = 15, subClassID = 1, quality = 1 })),
    "reagents",
    "a class reagent filed under Miscellaneous (Maple Seed)"
)
eq(L.classify(d, 56, item({ classID = 0, subClassID = 5 })), "food", "food and drink")
eq(L.classify(d, 56, item({ classID = 4, equipLoc = "INVTYPE_TRINKET" })), "trinkets", "a trinket leaves Armor")
eq(L.classify(d, 57, item({ classID = 9 })), "recipes", "recipes")
eq(L.classify(d, 279978, item({ classID = 15, quality = 0 })), "junk", "Junk is still first")
local parents = {}
for _, c in ipairs(L.list(d)) do
    parents[c.key] = c.parent
end
eq(parents.fishing, nil, "Fishing is at the top")
eq(parents.lures, "fishing", "Lures is inside Fishing")
eq(parents.trinkets, "equipment", "Trinkets is inside Equipment")
eq(parents.junk, nil, "Junk is at the top")
for _, c in ipairs(L.list(d)) do
    eq(c.icon ~= nil, true, c.key .. " has an icon")
end
eq(L.classify(d, 58, item({ classID = 99 })), "miscellaneous", "a parent takes nothing itself")

-- quests
d = db()
eq(L.classify(d, 60, item({ classID = 12 })), "quest_in_progress", "a quest item")
eq(L.classify(d, 61, item({ classID = 0, bindType = 4 })), "quest_in_progress", "a consumable bound as a quest item")
eq(L.classify(d, 62, item({ classID = 12, usable = true })), "quest_usable", "a quest item you use")
eq(
    L.classify(d, 63, item({ classID = 0, subClassID = 1, usable = true })),
    "potions",
    "a usable item that is not a quest item"
)
eq(L.classify(d, 64, item({ classID = 12 }), { questID = 9 }), "quest_starters", "begins a quest not taken yet")
eq(
    L.classify(d, 64, item({ classID = 12 }), { questID = 9, questActive = true }),
    "quest_in_progress",
    "the quest is taken"
)
eq(L.classify(d, 64, item({ classID = 12 }), { questID = 9, questDone = true }), "quest_completed", "the quest is done")
eq(
    L.classify(d, 66, item({ classID = 12, usable = true }), { questID = 9, questDone = true }),
    "quest_completed",
    "a usable item whose quest is done"
)
eq(
    L.classify(d, 65, item({ classID = 15 }), { questItem = true }),
    "quest_in_progress",
    "the bag slot says it is a quest item"
)
eq(L.classify(d, 66, item({ classID = 15 })), "miscellaneous", "Miscellaneous takes what is left")
eq(
    L.classify(d, 209847, item({ classID = 5, subClassID = 0 })),
    "books",
    "a library book, though the game files it as a reagent"
)
eq(L.classify(d, 215817, item({ classID = 15 })), "books", "Demons and You is a library book")
eq(
    L.classify(d, 262888, item({ classID = 0, subClassID = 8, quality = 3 })),
    "work_orders",
    "a Sealed Journeyman's Writ"
)
eq(
    L.classify(d, 264039, item({ classID = 0, subClassID = 8, quality = 3 })),
    "work_orders",
    "Craftsman's Writ: Fine Leather Pants"
)
eq(L.classify(d, 264160, item({ classID = 0, subClassID = 8 })), "work_orders", "the last Craftsman's Writ")
eq(L.classify(d, 264161, item({ classID = 0, subClassID = 8 })), "other_consumables", "past the writs")
eq(
    L.classify(d, 254432, item({ classID = 15, subClassID = 0, quality = 2 })),
    "reputation",
    "a centaur totem is Reputation"
)
eq(
    L.classify(d, 67, item({ classID = 15, subClassID = 0, quality = 1 })),
    "miscellaneous",
    "an unlisted white Miscellaneous item is not Reputation"
)
eq(L.classify(d, 17202, item({ classID = 15, subClassID = 3 })), "seasonal", "a holiday item is Seasonal")
eq(L.classify(d, 21171, item({ classID = 15, subClassID = 4 })), "seasonal", "and so is the listed Filled Festive Mug")
eq(
    L.classify(d, 21328, item({ classID = 15, subClassID = 0, quality = 1 })),
    "seasonal",
    "a holiday item Forever files as Junk is Seasonal by list"
)
eq(L.classify(d, 21308, item({ classID = 15, subClassID = 2 })), "collectibles", "a pet to learn is Collectibles")
eq(L.classify(d, 68, item({ classID = 15, subClassID = 5 })), "collectibles", "and so is a mount to learn")
eq(
    L.classify(d, 21308, item({ classID = 15, subClassID = 3, collectible = true })),
    "collectibles",
    "a holiday pet is Collectibles, not Seasonal"
)
eq(
    L.classify(d, 282337, item({ classID = 15, subClassID = 4 })),
    "quest_in_progress",
    "a listed quest chain step is In Progress"
)
local key, why = L.explain(d, 17202, item({ classID = 15, subClassID = 3 }))
eq(key, "seasonal", "explain gives the same answer as classify")
eq(why, "rule classID 15, subClassID 3 (Seasonal)", "and the rule that gave it")
eq(select(2, L.explain(d, 21171, item({ classID = 15, subClassID = 4 }))), "on Songbook's Seasonal list", "or the list")
eq(
    L.classify(d, 226404, item({ classID = 7, quality = 1 })),
    "materials",
    "a listed token keeps an earlier category that takes it"
)
local parentOf = {}
for _, c in ipairs(L.list(d)) do
    parentOf[c.key] = c.parent
end
eq(parentOf.quest_completed, "quests", "the quest categories are inside Quests")

-- nesting
d = db()
local mine = L.create(d, "Mine")
eq(L.setParent(d, mine, "field_kit"), true, "put a category inside another")
eq(L.parent(d, mine), "field_kit", "and it shows")
eq(L.setParent(d, "field_kit", mine), false, "not inside one of its own categories")
eq(L.setParent(d, mine, mine), false, "not inside itself")
eq(L.setParent(d, mine, "nope"), false, "not inside a category that does not exist")
eq(L.setParent(d, "tackle", nil), true, "a built-in can go to the top")
eq(L.parent(d, "tackle"), nil, "and stays there")
local inner = L.create(d, "Inner")
L.setParent(d, inner, mine)
L.delete(d, mine)
eq(L.parent(d, inner), "field_kit", "deleting a parent moves its categories up a level")
eq(
    L.import(d, "Nest", { { name = "Child", parent = "Group" }, { name = "Group", parent = "professions" } }),
    2,
    "import with parents"
)
local byName = {}
for _, c in ipairs(L.list(d)) do
    byName[c.name] = c
end
eq(byName.Child.parent, byName.Group.key, "a parent named later in the list")
eq(byName.Group.parent, "professions", "a parent by key")
eq(
    select(2, L.import(d, "Nest2", { { name = "Lost", parent = "Nowhere" } })),
    'Nothing imported from Nest2. Fix these and try again:\nentry 1 "Lost": no category called Nowhere',
    "an unknown parent is refused"
)

-- item ids
eq(L.itemID(6256), 6256, "number")
eq(L.itemID("|cffffffff|Hitem:6256::::::::|h[Fishing Pole]|h|r"), 6256, "link")
eq(L.itemID("6256"), 6256, "numeric string")
eq(L.itemID("nonsense"), nil, "no id")

-- IsInside: a category, its parent and further up
do
    local d = db()
    eq(L.isInside(d, "tackle", "fishing"), true, "Tackle is inside Fishing")
    eq(L.isInside(d, "tackle", "tackle"), true, "a category is inside itself")
    eq(L.isInside(d, "fishing", "tackle"), false, "a parent is not inside its child")
    eq(L.isInside(d, "tackle", "equipment"), false, "nor inside another branch")
    eq(L.isInside(d, nil, "fishing"), false, "no key, not inside")
    eq(L.isInside(d, "gone:1", "fishing"), false, "a key Songbook does not know is not inside")
    eq(L.isInside(d, "tackle", "gone:1"), false, "nor is anything inside one")
    local key = L.create(d, "Bobbers")
    L.setParent(d, key, "tackle")
    eq(L.isInside(d, key, "fishing"), true, "two levels down still counts")
    L.setParent(d, "tackle", nil)
    eq(L.isInside(d, key, "fishing"), false, "moving Tackle to the top takes its categories with it")
end

print(fails == 0 and "ok" or (fails .. " failures"))
os.exit(fails == 0 and 0 or 1)
