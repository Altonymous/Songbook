local _, ns = ...
local Logic = {}
ns.Logic = Logic

local function set(ids)
    local out = {}
    for _, id in ipairs(ids) do
        out[id] = true
    end
    return out
end

local LISTS = ns.Lists
local CAMP, TACKLE, LURES, TOOLS, IMBUES, FOOD, COMPLETED, REPUTATION =
    set(LISTS.camp),
    set(LISTS.tackle),
    set(LISTS.lures),
    set(LISTS.tools),
    set(LISTS.imbues),
    set(LISTS.food),
    set(LISTS.completed),
    set(LISTS.reputation)
local BOOKS, WORK_ORDERS, QUEST_CHAIN, SEASONAL =
    set(LISTS.books), set(LISTS.work_orders), set(LISTS.quest_chain), set(LISTS.seasonal)

-- Classic icon paths, there since launch. Newer file ids (EllesmereUI's 75xxxxx ones) are missing on Forever.
local ICONS = "Interface\\Icons\\"

-- A quest item: filed as one (class 12), bound as one (Enum.ItemBind.Quest is 4), or marked so in its bag slot.
local function questItem(info, slot)
    return info.classID == 12 or info.bindType == 4 or (slot ~= nil and slot.questItem == true)
end

local function questDone(slot)
    return slot ~= nil and slot.questID ~= nil and slot.questDone == true
end

-- The built-in categories, in their default categorization order: each special case comes before the broader
-- category that would otherwise take its items. rules are any-of, in the same shape as a player's rule; classID
-- values are Enum.ItemClass ids, so they do not depend on the game's language. Consumable subclasses follow
-- Enum.ItemConsumableSubclass (1 potion, 2 elixir, 3 flask, 4 scroll, 6 item enhancement). test is for what a rule cannot
-- say: the quest log, read through the bag slot. Parents take nothing themselves. early ones stay ahead of the player's
-- own categories. The quest tests leave each other's items alone, so their order is free to be the display order.
Logic.BUILTIN = {
    { key = "junk", name = "Junk", icon = 877477, early = true, rules = { { qualityMax = 0 } } },
    { key = "quests", name = "Quests", icon = ICONS .. "inv_misc_map_01", early = true },
    {
        key = "quest_starters",
        name = "Quest Starters",
        icon = ICONS .. "INV_Misc_Note_06",
        parent = "quests",
        early = true,
        test = function(_, slot)
            return slot ~= nil and slot.questID ~= nil and not slot.questActive and not slot.questDone
        end,
    },
    {
        key = "quest_usable",
        name = "Usable",
        icon = ICONS .. "INV_Misc_Book_08",
        parent = "quests",
        early = true,
        test = function(info, slot)
            return info.usable == true and questItem(info, slot) and not questDone(slot)
        end,
    },
    {
        key = "quest_in_progress",
        name = "In Progress",
        icon = ICONS .. "INV_Misc_Note_03",
        parent = "quests",
        early = true,
        items = QUEST_CHAIN,
        test = function(info, slot)
            return questItem(info, slot) and not questDone(slot)
        end,
    },
    {
        key = "quest_completed",
        name = "Completed",
        icon = ICONS .. "INV_Misc_Note_02",
        parent = "quests",
        early = true,
        items = COMPLETED,
        test = function(_, slot)
            return questDone(slot)
        end,
    },
    {
        key = "books",
        name = "Books",
        icon = ICONS .. "INV_Misc_Book_09",
        parent = "quests",
        early = true,
        items = BOOKS,
    },
    { key = "field_kit", name = "Field Kit", icon = ICONS .. "inv_first_aid_70_medicalkit" },
    { key = "fishing", name = "Fishing", icon = ICONS .. "inv_fishingpole_01" },
    { key = "professions", name = "Professions", icon = ICONS .. "Trade_BlackSmithing" },
    { key = "equipment", name = "Equipment", icon = ICONS .. "inv_treasurechest_felfirecitadel" },
    { key = "camp", name = "Camp", icon = ICONS .. "ui_campcollection", parent = "field_kit", items = CAMP },
    {
        key = "tackle",
        name = "Tackle",
        icon = 133152,
        parent = "fishing",
        items = TACKLE,
        rules = { { classID = 2, subClassID = 20 } },
    },
    { key = "lures", name = "Lures", icon = ICONS .. "INV_Misc_Orb_03", parent = "fishing", items = LURES },
    { key = "work_orders", name = "Work Orders", icon = 134328, parent = "professions", items = WORK_ORDERS },
    {
        key = "tools",
        name = "Tools",
        icon = ICONS .. "INV_Pick_02",
        parent = "professions",
        items = TOOLS,
        rules = { { classID = 19 } },
    },
    {
        key = "elixirs",
        name = "Elixirs",
        icon = ICONS .. "INV_Potion_97",
        parent = "field_kit",
        rules = { { classID = 0, subClassID = 2 } },
    },
    {
        key = "flasks",
        name = "Flasks",
        icon = ICONS .. "INV_Potion_62",
        parent = "field_kit",
        rules = { { classID = 0, subClassID = 3 } },
    },
    {
        key = "scrolls",
        name = "Scrolls",
        icon = 134938,
        parent = "field_kit",
        rules = { { classID = 0, subClassID = 4 } },
    },
    {
        key = "imbues",
        name = "Imbues",
        icon = ICONS .. "INV_Stone_SharpeningStone_01",
        parent = "field_kit",
        items = IMBUES,
        rules = { { classID = 0, subClassID = 6 }, { classID = { 3, 8 } } },
    },
    {
        key = "food",
        name = "Food",
        icon = 133899,
        parent = "field_kit",
        items = FOOD,
        rules = { { classID = 0, subClassID = 5 } },
    },
    {
        key = "potions",
        name = "Potions",
        icon = ICONS .. "inv_potion_131",
        parent = "field_kit",
        rules = { { classID = 0, subClassID = 1 } },
    },
    {
        key = "other_consumables",
        name = "Other",
        icon = ICONS .. "INV_Misc_Bandage_15",
        parent = "field_kit",
        rules = { { classID = 0 } },
    },
    {
        key = "reagents",
        name = "Reagents",
        icon = 133944,
        parent = "field_kit",
        rules = { { classID = { 5, 6 } }, { classID = 15, subClassID = 1 } },
    },
    {
        key = "materials",
        name = "Materials",
        icon = ICONS .. "INV_Fabric_Linen_01",
        parent = "professions",
        rules = { { classID = 7 } },
    },
    {
        key = "recipes",
        name = "Recipes",
        icon = ICONS .. "INV_Scroll_03",
        parent = "professions",
        rules = { { classID = 9 } },
    },
    {
        key = "trinkets",
        name = "Trinkets",
        icon = ICONS .. "INV_Jewelry_Talisman_01",
        parent = "equipment",
        rules = { { equipLoc = "INVTYPE_TRINKET" } },
    },
    { key = "weapons", name = "Weapons", icon = 132400, parent = "equipment", rules = { { classID = 2 } } },
    { key = "armor", name = "Armor", icon = 132637, parent = "equipment", rules = { { classID = 4 } } },
    { key = "containers", name = "Containers", icon = ICONS .. "INV_Misc_Bag_07", rules = { { classID = { 1, 11 } } } },
    { key = "keys", name = "Keys", icon = ICONS .. "INV_Misc_Key_03", rules = { { classID = 13 } } },
    -- Miscellaneous subclasses (Enum.ItemMiscellaneousSubclass): 2 companion pet, 3 holiday, 5 mount.
    -- Collectibles first: a holiday pet (Jingling Bell) is filed by the game as Holiday, and the pet and mount
    -- journals are what know it teaches one.
    {
        key = "collectibles",
        name = "Collectibles",
        icon = ICONS .. "INV_Box_PetCarrier_01",
        rules = { { classID = 15, subClassID = { 2, 5 } } },
        test = function(info)
            return info.collectible == true
        end,
    },
    {
        key = "seasonal",
        name = "Seasonal",
        icon = ICONS .. "INV_Holiday_Christmas_Present_01",
        items = SEASONAL,
        rules = { { classID = 15, subClassID = 3 } },
    },
    -- Just before Miscellaneous, so it only gets what nothing else takes.
    { key = "reputation", name = "Reputation", icon = 442743, items = REPUTATION },
}
-- Always last, and takes whatever no other category does.
Logic.LAST = { key = "miscellaneous", name = "Miscellaneous", icon = 5524917 }
local LAST = Logic.LAST.key

local byKey = {}
for _, c in ipairs(Logic.BUILTIN) do
    byKey[c.key] = c
end
byKey[LAST] = Logic.LAST

local VERSION = 2

function Logic.newDB()
    return {
        version = VERSION,
        custom = {},
        order = {},
        names = {},
        icons = {},
        parents = {},
        pinned = {},
        rules = {},
        imported = {},
        declined = {},
        nextCustom = 1,
    }
end

-- Version 1 kept a list of rules per category and an include list; a list-shaped rule would match every item now.
local function upgrade(db)
    if (db.version or 1) >= VERSION then
        return
    end
    db.pinned = db.pinned or db.include or {}
    for key, rule in pairs(db.rules or {}) do
        if rule[1] ~= nil then
            db.rules[key] = type(rule[1]) == "table" and rule[1] or nil
        end
    end
    db.include, db.exclude, db.off = nil, nil, nil
    db.version = VERSION
end

function Logic.fill(db)
    db = db or Logic.newDB()
    upgrade(db)
    for k, v in pairs(Logic.newDB()) do
        if db[k] == nil then
            db[k] = v
        end
    end
    return db
end

local function exists(db, key)
    return byKey[key] ~= nil or db.custom[key] ~= nil
end

-- Everything an item can be put in by hand, given a rule or moved: every category but the last one.
local function placeable(db, key)
    return key ~= LAST and exists(db, key)
end

function Logic.name(db, key)
    if db.names[key] then
        return db.names[key]
    end
    if byKey[key] then
        return byKey[key].name
    end
    return db.custom[key] and db.custom[key].name or nil
end

-- db.parents holds the player's changes: a key, or false for a built-in moved to the top.
function Logic.parent(db, key)
    local saved = db.parents[key]
    if saved ~= nil then
        return saved or nil
    end
    return byKey[key] and byKey[key].parent or nil
end

-- A category counts as inside itself, so a bag window showing the picked category's items needs one test.
function Logic.isInside(db, key, parentKey)
    if key == nil or parentKey == nil then
        return false
    end
    while key do
        if key == parentKey then
            return true
        end
        key = Logic.parent(db, key)
    end
    return false
end

function Logic.icon(db, key)
    return db.icons[key] or (db.custom[key] and db.custom[key].icon) or (byKey[key] and byKey[key].icon) or nil
end

-- Every category in categorization order: saved order first, then anything new (built-ins, then customs) at the end.
-- Miscellaneous always comes last and cannot be moved.
function Logic.list(db)
    local out, seen = {}, {}
    local function add(key)
        if seen[key] or not placeable(db, key) then
            return
        end
        seen[key] = true
        out[#out + 1] = {
            key = key,
            name = Logic.name(db, key),
            icon = Logic.icon(db, key),
            builtin = byKey[key] ~= nil,
            parent = Logic.parent(db, key),
        }
    end
    for _, key in ipairs(db.order) do
        add(key)
    end
    for _, c in ipairs(Logic.BUILTIN) do
        add(c.key)
    end
    local customs = {}
    for key in pairs(db.custom) do
        customs[#customs + 1] = key
    end
    table.sort(customs, function(a, b)
        return db.custom[a].id < db.custom[b].id
    end)
    for _, key in ipairs(customs) do
        add(key)
    end
    out[#out + 1] = { key = LAST, name = Logic.name(db, LAST), icon = Logic.icon(db, LAST), builtin = true }
    return out
end

-- Enum.ItemBind: 7 and 8 are account bound, 9 is account bound until equipped; all three are warbound to a player.
local BIND = {
    bop = function(bindType)
        return bindType == 1
    end,
    boe = function(bindType, slot)
        return bindType == 2 and not (slot and slot.bound)
    end,
    warbound = function(bindType)
        return bindType == 7 or bindType == 8 or bindType == 9
    end,
}

local function anyOf(want, test)
    if type(want) ~= "table" then
        return test(want)
    end
    for _, w in ipairs(want) do
        if test(w) then
            return true
        end
    end
    return false
end

local function equals(have)
    return function(w)
        return w == have
    end
end

local CONDITIONS = {
    qualityMin = function(want, info)
        return info.quality ~= nil and info.quality >= want
    end,
    qualityMax = function(want, info)
        return info.quality ~= nil and info.quality <= want
    end,
    classID = function(want, info)
        return anyOf(want, equals(info.classID))
    end,
    subClassID = function(want, info)
        return anyOf(want, equals(info.subClassID))
    end,
    equipLoc = function(want, info)
        return anyOf(want, equals(info.equipLoc))
    end,
    expansion = function(want, info)
        return anyOf(want, equals(info.expansionID))
    end,
    ilvlMin = function(want, info)
        return info.ilvl ~= nil and info.ilvl >= want
    end,
    ilvlMax = function(want, info)
        return info.ilvl ~= nil and info.ilvl <= want
    end,
    bind = function(want, info, slot)
        return anyOf(want, function(w)
            return BIND[w](info.bindType, slot)
        end)
    end,
    name = function(want, info)
        local have = info.name and info.name:lower()
        return have ~= nil and anyOf(want, function(w)
            return have:find(w:lower(), 1, true) ~= nil
        end)
    end,
}

-- slot is what the bag slot says about this copy: { bound, questItem, questID, questActive, questDone }. It is nil
-- when the caller asked about the item in general.
function Logic.matchRule(rule, info, slot)
    for field, want in pairs(rule) do
        if not CONDITIONS[field](want, info, slot) then
            return false
        end
    end
    return true
end

function Logic.checkRule(rule)
    if type(rule) ~= "table" or next(rule) == nil then
        return false, "A rule needs at least one condition."
    end
    for field, want in pairs(rule) do
        if not CONDITIONS[field] then
            return false, "Unknown rule condition: " .. tostring(field) .. "."
        end
        if field == "bind" and not anyOf(want, function(w)
            return BIND[w] ~= nil
        end) then
            return false, 'bind is "bop", "boe" or "warbound".'
        end
    end
    return true
end

local function builtinMatch(def, itemID, info, slot)
    if def.items and def.items[itemID] then
        return true
    end
    if def.test and def.test(info, slot) then
        return true
    end
    for _, rule in ipairs(def.rules or {}) do
        if Logic.matchRule(rule, info, slot) then
            return true
        end
    end
    return false
end

-- info: { loaded, classID, subClassID, equipLoc, quality, name, bindType, expansionID, ilvl, collectible }. Until loaded, only
-- the class fields are known, and a guess could put a grey item in its item type instead of Junk, so the answer is nil.
-- list: Logic.list(db), passed in by callers that classify many items at once.
function Logic.classify(db, itemID, info, slot, list)
    local pinned = db.pinned[itemID]
    if pinned and placeable(db, pinned) then
        return pinned
    end
    if not info.loaded then
        return nil
    end
    for _, c in ipairs(list or Logic.list(db)) do
        local rule, def = db.rules[c.key], byKey[c.key]
        if (rule and Logic.matchRule(rule, info, slot)) or (def and builtinMatch(def, itemID, info, slot)) then
            return c.key
        end
    end
    return LAST
end

local function trim(name)
    return ((name or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function keyByName(db, name)
    for _, c in ipairs(Logic.list(db)) do
        if c.name:lower() == name:lower() then
            return c.key
        end
    end
end

local function validName(name)
    return name ~= "" and #name <= 40
end

local function checkName(db, name, except)
    if not validName(name) then
        return false, "A category name is 1 to 40 characters."
    end
    local taken = keyByName(db, name)
    if taken and taken ~= except then
        return false, "There is already a category called " .. name .. "."
    end
    return true
end

local function orderedKeys(db, without)
    local keys = {}
    for _, c in ipairs(Logic.list(db)) do
        if c.key ~= LAST and c.key ~= without then
            keys[#keys + 1] = c.key
        end
    end
    return keys
end

-- A new category goes after the early built-ins and the player's other categories, before the rest, so its rule gets a chance.
function Logic.create(db, name, icon)
    name = trim(name)
    local ok, err = checkName(db, name)
    if not ok then
        return nil, err
    end
    local id = db.nextCustom
    db.nextCustom = id + 1
    local key = "custom:" .. id
    db.custom[key] = { id = id, name = name, icon = icon }
    local keys, at = orderedKeys(db, key), nil
    for i, k in ipairs(keys) do
        if not at and byKey[k] and not byKey[k].early then
            at = i
        end
    end
    table.insert(keys, at or #keys + 1, key)
    db.order = keys
    return key
end

function Logic.rename(db, key, name)
    if not exists(db, key) then
        return false, "No such category."
    end
    name = trim(name)
    local ok, err = checkName(db, name, key)
    if not ok then
        return false, err
    end
    if db.custom[key] then
        db.custom[key].name = name
    else
        db.names[key] = name
    end
    return true
end

function Logic.setIcon(db, key, icon)
    if not exists(db, key) then
        return false
    end
    if db.custom[key] then
        db.custom[key].icon = icon
    else
        db.icons[key] = icon
    end
    return true
end

-- Only the player's own categories can be deleted; items put in them by hand go back to automatic, and the
-- categories inside them move up a level.
function Logic.delete(db, key)
    if not db.custom[key] then
        return false, "Only your own categories can be deleted."
    end
    local up = Logic.parent(db, key)
    for _, c in ipairs(Logic.list(db)) do
        if c.parent == key then
            db.parents[c.key] = up or false
        end
    end
    db.custom[key], db.rules[key], db.parents[key] = nil, nil, nil
    for id, k in pairs(db.pinned) do
        if k == key then
            db.pinned[id] = nil
        end
    end
    db.order = orderedKeys(db)
    return true
end

function Logic.move(db, key, position)
    if not placeable(db, key) or type(position) ~= "number" then
        return false
    end
    local keys = orderedKeys(db, key)
    table.insert(keys, math.max(1, math.min(position, #keys + 1)), key)
    db.order = keys
    return true
end

-- parentKey nil puts the category at the top. A category cannot go inside itself or inside one of its own.
function Logic.setParent(db, key, parentKey)
    if not placeable(db, key) then
        return false, "No such category."
    end
    if parentKey ~= nil then
        if not placeable(db, parentKey) then
            return false, "No such category to put it in."
        end
        local up = parentKey
        while up do
            if up == key then
                return false, "A category cannot go inside itself or one of its own categories."
            end
            up = Logic.parent(db, up)
        end
    end
    db.parents[key] = parentKey or false
    return true
end

-- key nil sends the item back to automatic.
function Logic.setPinned(db, itemID, key)
    if not itemID or (key ~= nil and not placeable(db, key)) then
        return false
    end
    db.pinned[itemID] = key
    return true
end

function Logic.pinnedItems(db, key)
    local ids = {}
    for id, k in pairs(db.pinned) do
        if k == key then
            ids[#ids + 1] = id
        end
    end
    table.sort(ids)
    return ids
end

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[k] = copy(v)
    end
    return out
end

-- rule nil clears the category's rule. A copy is kept, so the caller changing its table later changes nothing here.
function Logic.setRule(db, key, rule)
    if not placeable(db, key) then
        return false, "No such category."
    end
    if rule ~= nil then
        local ok, err = Logic.checkRule(rule)
        if not ok then
            return false, err
        end
    end
    db.rules[key] = copy(rule)
    return true
end

function Logic.rule(db, key)
    return copy(db.rules[key])
end

-- Checks every entry before changing anything, so a bad entry leaves the player's categories as they were.
function Logic.import(db, source, list)
    if type(source) ~= "string" or source == "" then
        return nil, "Give the name of the addon you import from."
    end
    if db.imported[source] then
        return nil, "Already imported from " .. source .. "."
    end
    if type(list) ~= "table" then
        return nil, "Give a list of categories."
    end
    local listed = {}
    for _, entry in ipairs(list) do
        if type(entry) == "table" and type(entry.name) == "string" then
            listed[trim(entry.name):lower()] = true
        end
    end
    local function knownParent(ref)
        return type(ref) == "string" and (placeable(db, ref) or keyByName(db, ref) or listed[trim(ref):lower()])
    end
    local problems = {}
    for i, entry in ipairs(list) do
        local name = trim(type(entry) == "table" and entry.name or nil)
        local problem
        if not validName(name) then
            problem = "name must be 1 to 40 characters"
        elseif entry.rule ~= nil then
            problem = select(2, Logic.checkRule(entry.rule))
        elseif entry.parent ~= nil and not knownParent(entry.parent) then
            problem = "no category called " .. tostring(entry.parent)
        end
        if problem then
            problems[#problems + 1] = ('entry %d "%s": %s'):format(i, name, problem)
        end
    end
    if #problems > 0 then
        return nil,
            ("Nothing imported from %s. Fix these and try again:\n%s"):format(source, table.concat(problems, "\n"))
    end
    local added = 0
    for _, entry in ipairs(list) do
        local key = keyByName(db, trim(entry.name))
        if not key then
            key = Logic.create(db, entry.name, entry.icon)
            added = added + 1
        end
        if entry.rule ~= nil and db.rules[key] == nil and key ~= LAST then
            db.rules[key] = copy(entry.rule)
        end
        for _, id in ipairs(entry.items or {}) do
            Logic.setPinned(db, Logic.itemID(id), key)
        end
    end
    -- Parents are set once every entry exists, so an entry can name a parent that comes later in the list.
    for _, entry in ipairs(list) do
        if entry.parent ~= nil then
            local parentKey = placeable(db, entry.parent) and entry.parent or keyByName(db, trim(entry.parent))
            Logic.setParent(db, keyByName(db, trim(entry.name)), parentKey)
        end
    end
    db.imported[source] = true
    return added
end

local function describeValue(v)
    if type(v) ~= "table" then
        return tostring(v)
    end
    local parts = {}
    for _, x in ipairs(v) do
        parts[#parts + 1] = tostring(x)
    end
    return table.concat(parts, " or ")
end

function Logic.describeRule(rule)
    local fields = {}
    for field in pairs(rule) do
        fields[#fields + 1] = field
    end
    table.sort(fields)
    local parts = {}
    for _, field in ipairs(fields) do
        parts[#parts + 1] = field .. " " .. describeValue(rule[field])
    end
    return table.concat(parts, ", ")
end

local function reason(db, itemID, info, slot, list)
    if not info.loaded then
        return nil, "still loading"
    end
    for _, c in ipairs(list) do
        local rule, def = db.rules[c.key], byKey[c.key]
        local name = Logic.name(db, c.key)
        if rule and Logic.matchRule(rule, info, slot) then
            return c.key, ("the player's rule on %s: %s"):format(name, Logic.describeRule(rule))
        end
        if def then
            if def.items and def.items[itemID] then
                return c.key, ("on Songbook's %s list"):format(name)
            end
            if def.test and def.test(info, slot) then
                return c.key,
                    ("the %s check (%s)"):format(
                        name,
                        c.key == "collectibles" and "pet or mount journal" or "quest log"
                    )
            end
            for _, r in ipairs(def.rules or {}) do
                if Logic.matchRule(r, info, slot) then
                    return c.key, ("rule %s (%s)"):format(Logic.describeRule(r), name)
                end
            end
        end
    end
    return LAST, "nothing else took it"
end

-- What the debug window shows: the same answer as classify, and what gave it.
function Logic.explain(db, itemID, info, slot, list)
    list = list or Logic.list(db)
    local pinned = db.pinned[itemID]
    if pinned and placeable(db, pinned) then
        local _, without = reason(db, itemID, info, slot, list)
        return pinned, "placed by hand; without that: " .. without
    end
    return reason(db, itemID, info, slot, list)
end

-- An item id from a number, a number in a string, or an item link.
function Logic.itemID(item)
    if type(item) == "number" then
        return item
    end
    if type(item) == "string" then
        local id = item:match("item:(%d+)") or item:match("^%s*(%d+)%s*$")
        return id and tonumber(id) or nil
    end
end
