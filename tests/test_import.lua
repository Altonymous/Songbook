local ns = {}
assert(loadfile("Import.lua"))("Songbook", ns)
local I = ns.Import
local fails = 0
local function eq(a, b, msg)
    if a ~= b then
        fails = fails + 1
        print("FAIL " .. msg .. ": got " .. tostring(a) .. " want " .. tostring(b))
    end
end

-- EllesmereUI rule sets as one Songbook rule
local r, whole = I.ellesmereRule({
    all = { classID = 4, subClassID = 2, quality = { [2] = true, [3] = true }, bind = "boe", ilvlMin = 20 },
})
eq(whole, true, "plain rule comes whole")
eq(r.classID, 4, "class")
eq(r.subClassID, 2, "subclass")
eq(r.qualityMin, 2, "quality low")
eq(r.qualityMax, 3, "quality high")
eq(r.bind, "boe", "bind")
eq(r.ilvlMin, 20, "ilvl")
r, whole = I.ellesmereRule({ all = { names = { { text = "Potion" }, { text = "Elixir" } } } })
eq(whole, true, "any of several names")
eq(type(r.name), "table", "names become a list")
eq(r.name[2], "Elixir", "second name")
r, whole = I.ellesmereRule({ all = { quality = { [0] = true, [3] = true } } })
eq(r, nil, "a gap in qualities cannot be one range")
eq(whole, false, "and is reported")
r, whole = I.ellesmereRule({ all = { classID = 2 }, any = { { quality = { [1] = true } } } })
eq(whole, false, "Match Any Of cannot come")
r, whole = I.ellesmereRule({ all = { inSet = true } })
eq(whole, false, "an equipment set condition cannot come")
r, whole = I.ellesmereRule({ all = { inSet = false, slots = {} } })
eq(r, nil, "off conditions are no rule")
eq(whole, true, "and nothing is lost")
eq(select(2, I.ellesmereRule(nil)), true, "no rule set is fine")

-- EllesmereUI categories as an import list
local cats = {
    { key = "junk", name = "Junk" },
    { key = "camp", name = "Camp", parent = "field_kit" },
    { key = "tools", name = "Tools" },
    { key = "materials", name = "Materials" },
    { key = "quests", name = "Quests" },
    { key = "fishing", name = "Fishing" },
    { key = "tackle", name = "Tackle", parent = "fishing" },
    { key = "miscellaneous", name = "Miscellaneous" },
}
local now = {
    [6948] = "miscellaneous",
    [211527] = "miscellaneous",
    [7005] = "tools",
    [6256] = "tackle",
    [216483] = "miscellaneous",
}
local list, lost, left = I.ellesmere(
    {
        { key = "Junk", name = "Junk", items = { 3448, 7074 } },
        { key = "Camp Items", name = "Camp Items", items = { 6948, 211527, 279950 } },
        { key = "Trade Goods", name = "Trade Goods", items = { 7005 } },
        { key = "Quest Items", name = "Quest Items", items = { 216483 } },
        { key = "Custom_1", name = "Fishing", icon = 136245, user = true, items = { 6256 } },
        {
            key = "Custom_2",
            name = " Herbs ",
            icon = 136065,
            user = true,
            set = { all = { classID = 7, subClassID = 9 } },
            items = { 765 },
        },
        {
            key = "Custom_3",
            name = "Odd",
            icon = "atlas-name",
            user = true,
            set = { all = { tracks = { hero = true } } },
        },
        { key = "Custom_4", name = string.rep("x", 41), user = true },
        { key = "Housing", name = "Housing", items = { 1 } },
    },
    cats,
    function(id)
        return now[id]
    end
)
local byName = {}
for _, e in ipairs(list) do
    byName[e.name] = e
end
eq(byName.Junk, nil, "items marked junk go back to the defaults")
eq(#byName.Camp.items, 2, "camp items the defaults leave in Miscellaneous come over, under the default's name")
eq(byName.Camp.items[2], 211527, "the sleeping bag among them")
eq(byName["Trade Goods"], nil, "an item the defaults already file elsewhere is left to them")
eq(byName.Fishing, nil, "a player category named like a default merges into it, and its pole is already Tackle")
eq(byName.Herbs and byName.Herbs.rule.subClassID, 9, "a new player category comes over with its rule")
eq(byName.Herbs.items[1], 765, "and its items")
eq(byName.Odd.icon, nil, "an atlas icon is left out")
eq(byName.Odd.rule, nil, "an unsupported rule is left out")
eq(lost[1], "Odd", "and named")
eq(byName.Housing, nil, "a built-in with no Songbook match is skipped")
eq(byName["Quest Items"], nil, "quest items are never moved, even from Miscellaneous")
eq(#list, 3, "Camp, Herbs, Odd")
eq(#left, 5, "five left to the defaults (279950 is still loading)")

-- reading EllesmereUI's category manager
local mgr = {
    GetCategories = function()
        return {
            { _defaultName = "Camp Items", name = "Camp Items" },
            { _defaultName = "user:1", name = "Fishing Spots", icon = 136245, isUserCreated = true },
            { _defaultName = "Item Set Gear", name = "Item Set Gear", isSetGear = true },
        }
    end,
    RuleSet = function(_, key)
        if key == "user:1" then
            return { all = { classID = 17 } }
        end
    end,
    AssignedItems = function(_, key)
        if key == "user:1" then
            return { 6256 }
        end
        return {}
    end,
}
local raw = I.readEllesmere(mgr)
eq(#raw, 2, "set gear is a view, not a category")
eq(raw[2].user, true, "a player's own category is marked")
eq(raw[2].set.all.classID, 17, "with its rule")
eq(raw[2].items[1], 6256, "and its items")
eq(I.readEllesmere(nil), nil, "no EllesmereUI, nothing to read")

local plan = {
    { name = "Camp Items", target = "camp", items = 2 },
    { name = "Darkmoon", new = true, items = 3, hasRule = false, ruleLost = false },
    { name = "Raid Mats", new = true, items = 0, hasRule = false, ruleLost = true },
    { name = "Old View", stays = true },
}
local after = {
    { key = "junk", name = "Junk", builtin = true },
    { key = "custom:1", name = "Darkmoon" },
    { key = "custom:2", name = "Raid Mats" },
    { key = "field_kit", name = "Field Kit", builtin = true },
    { key = "camp", name = "Camp", parent = "field_kit", builtin = true },
}
local leftRows, rightRows, summary = I.describe(plan, after)
eq(
    leftRows[1].text,
    "Field Kit \194\187 Camp, with 2 items you placed",
    "the prompt says where a category goes, with its parent"
)
eq(leftRows[2].text, "new category Darkmoon, with its 3 items", "a new one says what it brings")
eq(leftRows[3].kind, "lost", "a lost rule is marked")
eq(leftRows[4].kind, "lost", "and so is a category that cannot come")
eq(rightRows[1].text, nil, "an unchanged category says nothing")
eq(rightRows[5].text, "+ your Camp Items (2 items you placed)", "a merged one says what came in")
eq(rightRows[5].depth, 1, "and sits inside its parent")
eq(summary[1], "2 new categories: Darkmoon, Raid Mats.", "the summary counts in words")

print(fails == 0 and "ok" or (fails .. " failures"))
os.exit(fails == 0 and 0 or 1)
