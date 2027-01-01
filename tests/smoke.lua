-- Loads the addon against stubbed WoW globals and drives the public interface the way another addon would.
local fails = 0
local out = io.stdout
local function check(cond, msg)
    if not cond then
        fails = fails + 1
        out:write("FAIL " .. msg .. "\n")
    end
end

local frames = {}
function CreateFrame()
    local f = { scripts = {}, events = {} }
    function f:RegisterEvent(e)
        self.events[e] = true
    end
    function f:SetScript(name, fn)
        self.scripts[name] = fn
    end
    frames[#frames + 1] = f
    return f
end
local function fire(event, ...)
    for _, f in ipairs(frames) do
        if f.events[event] and f.scripts.OnEvent then
            f.scripts.OnEvent(f, event, ...)
        end
    end
end
SlashCmdList = {}
local handled = {}
geterrorhandler = function()
    return function(err)
        handled[#handled + 1] = err
    end
end
local printed = {}
print = function(...)
    printed[#printed + 1] = table.concat({ ... }, " ")
end

local items = {
    [6256] = { name = "Fishing Pole", class = 2, sub = 20, quality = 1, ilvl = 1, bind = 0 },
    [118] = { name = "Minor Healing Potion", class = 0, sub = 1, quality = 1, ilvl = 5, bind = 0 },
    [9999] = { name = "Broken Tooth", class = 15, sub = 0, quality = 0, ilvl = 1, bind = 0 },
    [5000] = {
        name = "Lucky Charm",
        class = 4,
        sub = 0,
        quality = 2,
        ilvl = 20,
        bind = 2,
        equipLoc = "INVTYPE_TRINKET",
    },
    [7777] = { class = 4, sub = 1 },
    [8888] = { name = "Broken Sword", class = 2, sub = 7, quality = 0, ilvl = 1, bind = 0 },
}
local requested = {}
local function idOf(item)
    return type(item) == "number" and item or tonumber(tostring(item):match("item:(%d+)") or item)
end
C_Item = {
    GetItemInfoInstant = function(item)
        local it = items[idOf(item)]
        if not it then
            return nil
        end
        return idOf(item), "", "", it.equipLoc or "", 0, it.class, it.sub
    end,
    GetItemInfo = function(item)
        local it = items[idOf(item)]
        if not (it and it.name) then
            return nil
        end
        return it.name, "link", it.quality, it.ilvl, 1, "", "", 1, "", 0, 0, it.class, it.sub, it.bind, 0
    end,
    RequestLoadItemDataByID = function(id)
        requested[id] = true
    end,
    IsBound = function(loc)
        return loc.bag == 0 and loc.slot == 1
    end,
}
C_Container = {
    GetContainerItemQuestInfo = function(bag, slot)
        if bag == 0 and slot == 3 then
            return { isQuestItem = true, questID = 42, isActive = false }
        end
        return { isQuestItem = false }
    end,
}
C_QuestLog = {
    IsQuestFlaggedCompleted = function(id)
        return id == 43
    end,
}
ItemLocation = {
    CreateFromBagAndSlot = function(_, bag, slot)
        return { bag = bag, slot = slot }
    end,
}

items[21308] = { name = "Jingling Bell", class = 15, sub = 3, quality = 1, ilvl = 1, bind = 3 }
C_PetJournal = {
    GetPetInfoByItemID = function(id)
        if id == 21308 then
            return "Father Winter's Helper"
        end
    end,
}
items[4] = { name = "Odd Trinket", class = 15, sub = 4, quality = 1, ilvl = 1, bind = 0 }
C_Timer = {
    After = function(_, fn)
        fn()
    end,
}
_G.EUI_CategoryManager = {
    GetCategories = function()
        return {
            { _defaultName = "Camp Items", name = "Camp Items" },
            { _defaultName = "user:1", name = "Fishing Spots", icon = 136245, isUserCreated = true },
        }
    end,
    RuleSet = function(_, key)
        if key == "user:1" then
            return { all = { classID = 17 } }
        end
    end,
    AssignedItems = function(_, key)
        if key == "Camp Items" then
            return { 4 }
        end
        return {}
    end,
}

local ns = {}
for _, file in ipairs({ "Lists.lua", "Logic.lua", "Import.lua" }) do
    assert(loadfile(file))("Songbook", ns)
end
-- UI.lua draws frames; the test stands in for it and records what Songbook asked it to show.
local offered, debugShown = {}, 0
ns.UI = {
    ShowImport = function(offer, yes, no)
        offered[#offered + 1] = { offer = offer, yes = yes, no = no }
    end,
    ShowDebug = function()
        debugShown = debugShown + 1
    end,
}
assert(loadfile("Core.lua"))("Songbook", ns)
fire("PLAYER_LOGIN")

local API = Songbook and Songbook.API
check(API and SongbookDB and SongbookDB.version == 2, "the interface is published and saved data made at login")
check(not pcall(function()
    API.GetItemCategory = print
end), "the API cannot be overwritten")
check(not pcall(function()
    API.Extra = print
end), "or added to")
check(not pcall(function()
    Songbook.API = {}
end) and Songbook.VERSION == 1, "nor the Songbook table")
check(getmetatable(API) == false, "and its metatable is locked")
check(#offered == 1 and not SongbookDB.imported.EllesmereUI, "at login the import is offered, not done")
check(SLASH_SONGBOOK2 == "/sb", "/sb is taken when no other addon has it")
local offer = offered[1].offer
check(
    offer.left[1].name == "Camp Items" and offer.left[1].text:find("Camp", 1, true),
    "the prompt says where Camp Items goes"
)
check(offer.left[2].text:find("new category Fishing Spots", 1, true), "and that Fishing Spots is new")
offered[1].no()
check(SongbookDB.declined.EllesmereUI and not SongbookDB.imported.EllesmereUI, "No is remembered and imports nothing")
fire("PLAYER_LOGIN")
check(#offered == 1, "after No it does not open by itself")
SlashCmdList.SONGBOOK("import")
check(#offered == 2, "/songbook import shows it again")
offered[2].yes()
check(SongbookDB.imported.EllesmereUI, "Bring them over imports")
check(API.GetItemCategory(4) == "camp", "an item placed by hand in EllesmereUI's Camp Items lands in Camp")
local spots
for _, c in ipairs(API.GetCategories()) do
    if c.name == "Fishing Spots" then
        spots = c
    end
end
check(spots and API.GetCategoryRule(spots.key).classID == 17, "a player's own category comes over with its rule")
local log = ns.Debug.messages()
check(log[#log]:find("EllesmereUI", 1, true), "the debug window's messages say so")
check(#printed == 0, "and nothing is printed to chat")

local key, name = API.GetItemCategory(6256)
check(key == "tackle" and name == "Tackle", "a fishing pole is in Tackle by default")
check(API.GetItemCategory("|cffffffff|Hitem:118::::::::|h[Minor Healing Potion]|h|r") == "potions", "links work too")
check(API.GetItemCategory(9999) == "junk", "a grey item is junk")
check(API.GetItemCategory(21308) == "collectibles", "a holiday pet the pet journal knows is Collectibles")
check(API.GetItemCategory("not an item") == nil, "nonsense gives nil")

local heard = {}
local function listener(itemID)
    heard[#heard + 1] = itemID or "all"
end
API.AddListener(listener)

check(API.GetItemCategory(7777) == nil and requested[7777], "an item still loading gives nil and is asked for")
items[7777] = { name = "Leather Cap", class = 4, sub = 2, quality = 2, ilvl = 10, bind = 0 }
fire("GET_ITEM_INFO_RECEIVED", 7777, true)
check(heard[#heard] == 7777, "the listener hears when it loads")
check(API.GetItemCategory(7777) == "armor", "and the answer is there now")
fire("GET_ITEM_INFO_RECEIVED", 7777, true)
check(#heard == 1, "an item nobody waits for tells nobody")

check(API.GetItemCategory(4444) == nil, "an id the game does not know is asked for")
fire("GET_ITEM_INFO_RECEIVED", 4444, false)
check(API.GetItemCategory(4444) == "miscellaneous", "an id the server says is not an item is Miscellaneous")
requested[4444] = nil
API.GetItemCategory(4444)
check(not requested[4444], "and is not requested again")

local function broken()
    error("listener bug")
end
API.AddListener(broken)
local fishing = API.AddCategory("Angling")
check(
    #handled == 1 and tostring(handled[1]):find("listener bug", 1, true),
    "a broken listener's error reaches the error handler"
)
API.RemoveListener(broken)
check(fishing and heard[#heard] == "all", "a new category tells listeners, with no item")
check(API.SetItemCategory(6256, fishing) and heard[#heard] == 6256, "putting an item in by hand tells listeners which")
check(API.GetItemCategory(6256) == fishing, "the pole now shows in Fishing")
check(#API.GetCategoryItems(fishing) == 1, "Fishing lists the pole")
check(API.SetItemCategory(6256, nil) == false and API.GetItemCategory(6256) == fishing, "SetItemCategory needs a key")
check(API.RemoveItemCategory(6256) and API.GetItemCategory(6256) == "tackle", "back to automatic")

local jewelry = API.AddCategory("Jewelry")
check(API.SetCategoryRule(jewelry, { equipLoc = { "INVTYPE_TRINKET", "INVTYPE_FINGER" } }), "set a rule")
check(API.GetItemCategory(5000) == jewelry, "the trinket goes to Jewelry")
check(API.GetCategoryRule(jewelry).equipLoc[1] == "INVTYPE_TRINKET", "the rule can be read")
local ok, message = API.SetCategoryRule(jewelry, { colour = 1 })
check(ok == false and message:find("colour"), "a bad rule is refused with a message")
check(
    API.RemoveCategoryRule(jewelry) and API.GetItemCategory(5000) == "trinkets",
    "clearing the rule: a trinket is Trinkets"
)

local boe = API.AddCategory("BoE")
API.SetCategoryRule(boe, { bind = "boe" })
check(API.GetItemCategory(5000) == boe, "BoE in general")
check(API.GetItemCategory(5000, 0, 1) == "trinkets", "a bound copy in a bag slot is not BoE")
check(API.GetItemCategory(5000, 0, 2) == boe, "an unbound copy is")

check(
    API.SetCategoryName("armor", "Clothes") and select(2, API.GetItemCategory(7777)) == "Clothes",
    "a built-in can be renamed"
)
check(select(2, API.SetCategoryName(boe, "clothes")) ~= nil, "a taken name is refused with a message")
local function entry(k)
    for _, c in ipairs(API.GetCategories()) do
        if c.key == k then
            return c
        end
    end
end
check(API.SetCategoryIcon(fishing, 132) and entry(fishing).icon == 132, "icons")
check(entry("junk").builtin and not entry(fishing).builtin, "built-ins are marked")
check(API.SetCategoryParent(fishing, "field_kit") and entry(fishing).parent == "field_kit", "nesting a category")
check(select(2, API.SetCategoryParent("field_kit", fishing)) ~= nil, "a loop is refused with a message")
check(
    API.SetCategoryPosition("junk", #API.GetCategories() - 1) and API.GetItemCategory(8888) == "weapons",
    "Junk last lets Weapons keep a grey sword"
)
check(API.GetCategories()[#API.GetCategories()].key == "miscellaneous", "Miscellaneous stays last")
check(select(2, API.RemoveCategory("weapons")) ~= nil, "a built-in cannot be deleted")
check(API.RemoveCategory(fishing), "a custom one can")

local count = #heard
check(
    API.AddCategories("OldAddon", { { name = "Raid", items = { 118 } }, { name = "jewelry" } }) == 1,
    "import: one new, one merged"
)
check(#heard == count + 1, "an import tells listeners once")
check(API.GetItemCategory(118) ~= "potions", "imported items are put in by hand")
check(API.AddCategories("OldAddon", {}) == nil, "a source imports once")

check(
    API.GetItemCategory(5000, 0, 3) == "quest_starters",
    "a slot that begins a quest not taken goes to Quest Starters"
)
count = #heard
fire("QUEST_ACCEPTED", 42)
check(#heard == count + 1 and heard[#heard] == "all", "taking a quest tells listeners")
API.RemoveListener(listener)
count = #heard
API.AddCategory("Quiet")
check(#heard == count, "a removed listener hears nothing")

check(API.IsInside("tackle", "fishing") and not API.IsInside("fishing", "tackle"), "IsInside follows the parents")
SlashCmdList.SONGBOOK("debug")
check(debugShown == 1, "/songbook debug opens the debug window")
local seen = ns.Debug.inspect(9999)
check(
    seen.rows[3][2]:find("Junk", 1, true) and seen.rows[4][2]:find("qualityMax", 1, true),
    "it names the category and why"
)
check(ns.Debug.stats():find("listeners", 1, true), "and keeps the stats line")
local said = {}
API.AddMessageListener(function(text)
    said[#said + 1] = text
end)
SlashCmdList.SONGBOOK("import")
check(said[1] and said[1]:find("No EllesmereUI", 1, true), "a message listener hears Songbook's messages")
check(#printed == 0, "Songbook never prints")

io.write(fails == 0 and "ok\n" or (fails .. " failures\n"))
os.exit(fails == 0 and 0 or 1)
