local _, ns = ...
local Logic = ns.Logic

local listeners = {}
local waiting, missing = {}, {}
local API = {}
local VERSION = 1

-- Every addon shares this table, so one that overwrote or added a call would change Songbook for all of them.
local function readOnly(t)
    return setmetatable({}, {
        __index = t,
        __newindex = function() error("Songbook's API is read-only.", 2) end,
        __metatable = false,
    })
end
Songbook = readOnly({ API = readOnly(API), VERSION = VERSION })

-- The categorization order is cached for a bag window asking about many items in one refresh; every change to the
-- categories goes through categoryChange, which clears it.
local filled, order
local function db()
    if SongbookDB == nil or SongbookDB ~= filled then
        SongbookDB = Logic.fill(SongbookDB)
        filled, order = SongbookDB, nil
    end
    return filled
end

local function categorizationOrder()
    order = order or Logic.list(db())
    return order
end

-- One broken listener must not stop the others, but its error should still reach the player's error display.
local function notify(itemID)
    for _, fn in ipairs(listeners) do
        local ok, err = pcall(fn, itemID)
        if not ok then geterrorhandler()(err) end
    end
end

-- What a rule needs to know about an item. GetItemInfo returns nothing until the server has sent the item's data;
-- GetItemInfoInstant always has the class fields.
local function infoOf(item)
    local ok, _, _, _, equipLoc, _, classID, subClassID = pcall(C_Item.GetItemInfoInstant, item)
    local info = { classID = ok and classID or nil, subClassID = ok and subClassID or nil,
        equipLoc = ok and equipLoc ~= "" and equipLoc or nil }
    if C_Item.GetItemSpell then
        local okSpell, spell = pcall(C_Item.GetItemSpell, item)
        info.usable = okSpell and spell ~= nil
    end
    local okInfo, name, _, quality, ilvl, _, _, _, _, _, _, _, _, _, bindType, expansionID = pcall(C_Item.GetItemInfo, item)
    if okInfo and quality ~= nil then
        info.loaded = true
        info.name, info.quality, info.ilvl, info.bindType, info.expansionID = name, quality, ilvl, bindType, expansionID
    end
    -- GetItemInfo gives the base level; a link of an upgraded or scaled copy has its own.
    if type(item) == "string" and C_Item.GetDetailedItemLevelInfo then
        local okLevel, level = pcall(C_Item.GetDetailedItemLevelInfo, item)
        if okLevel and level then info.ilvl = level end
    end
    return info
end

-- What only the bag slot can say about this copy of the item: whether it is bound, and its quest.
local function slotInfo(bag, slot)
    if bag == nil or slot == nil then return nil end
    local out = {}
    if ItemLocation and C_Item.IsBound then
        local ok, bound = pcall(C_Item.IsBound, ItemLocation:CreateFromBagAndSlot(bag, slot))
        out.bound = ok and bound or false
    end
    local ok, quest = pcall(C_Container.GetContainerItemQuestInfo, bag, slot)
    if ok and quest then
        out.questItem, out.questActive = quest.isQuestItem, quest.isActive
        if type(quest.questID) == "number" and quest.questID > 0 then
            out.questID = quest.questID
            out.questDone = C_QuestLog.IsQuestFlaggedCompleted(quest.questID) and true or false
        end
    end
    return out
end

function API.GetItemCategory(item, bag, slot)
    local itemID = Logic.itemID(item)
    if not itemID then return nil end
    local info = infoOf(item)
    -- The server said this id is not a real item; asking again would loop with the listener forever.
    if missing[itemID] then info.loaded = true end
    local key = Logic.classify(db(), itemID, info, slotInfo(bag, slot), categorizationOrder())
    if not key then
        waiting[itemID] = true
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
        return nil
    end
    return key, Logic.name(db(), key)
end

-- Every change goes through one of these two, so each change tells the listeners exactly once.
local function categoryChange(logicFn)
    return function(...)
        local result, err = logicFn(db(), ...)
        if result then
            order = nil
            notify()
        end
        return result, err
    end
end

local function pin(item, key)
    local itemID = Logic.itemID(item)
    local ok = Logic.setPinned(db(), itemID, key)
    if ok then notify(itemID) end
    return ok
end

function API.SetItemCategory(item, key)
    if key == nil then return false end
    return pin(item, key)
end

function API.RemoveItemCategory(item) return pin(item, nil) end

function API.GetCategoryItems(key) return Logic.pinnedItems(db(), key) end

function API.GetCategories() return Logic.list(db()) end

function API.IsInside(key, parentKey) return Logic.isInside(db(), key, parentKey) end

API.AddCategory = categoryChange(Logic.create)
API.RemoveCategory = categoryChange(Logic.delete)
API.SetCategoryName = categoryChange(Logic.rename)
API.SetCategoryIcon = categoryChange(Logic.setIcon)
API.SetCategoryPosition = categoryChange(Logic.move)
API.SetCategoryParent = categoryChange(Logic.setParent)
API.AddCategories = categoryChange(Logic.import)

API.SetCategoryRule = categoryChange(Logic.setRule)
API.RemoveCategoryRule = categoryChange(function(d, key) return Logic.setRule(d, key, nil) end)
function API.GetCategoryRule(key) return Logic.rule(db(), key) end

function API.AddListener(fn)
    if type(fn) == "function" then listeners[#listeners + 1] = fn end
end

function API.RemoveListener(fn)
    for i = #listeners, 1, -1 do
        if listeners[i] == fn then table.remove(listeners, i) end
    end
end

local function say(text) print("|cff66ccffSongbook:|r " .. text) end

local ELLESMERE = "EllesmereUI"

-- Each source imports once, so an item whose data has not arrived would be judged wrongly for good;
-- the import waits for it a few times first.
local function importEllesmere(triesLeft)
    if db().imported[ELLESMERE] then return end
    local raw = ns.Import.readEllesmere(_G.EUI_CategoryManager)
    if not raw then return end
    local pending = false
    local list, lost = ns.Import.ellesmere(raw, API.GetCategories(), function(id)
        local key = API.GetItemCategory(id)
        if key == nil then pending = true end
        return key
    end)
    if pending and triesLeft > 0 then
        C_Timer.After(2, function() importEllesmere(triesLeft - 1) end)
        return
    end
    local added, message = API.AddCategories(ELLESMERE, list)
    if not added then
        say(tostring(message))
    elseif #list > 0 then
        local moved = 0
        for _, entry in ipairs(list) do moved = moved + #(entry.items or {}) end
        say(("brought your EllesmereUI Bags categories over (%d items placed by hand)."):format(moved))
        if #lost > 0 then say("set these rules again: " .. table.concat(lost, ", ")) end
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("GET_ITEM_INFO_RECEIVED")
-- Taking, finishing or dropping a quest moves items between the quest categories.
for _, event in ipairs({ "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED" }) do f:RegisterEvent(event) end
f:SetScript("OnEvent", function(_, event, itemID, success)
    if event == "PLAYER_LOGIN" then db() importEllesmere(5) return end
    if event ~= "GET_ITEM_INFO_RECEIVED" then notify() return end
    if waiting[itemID] then
        waiting[itemID] = nil
        if success == false then missing[itemID] = true end
        notify(itemID)
    end
end)

local function count(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

SLASH_SONGBOOK1 = "/songbook"
SlashCmdList.SONGBOOK = function(input)
    local cmd, rest = (input or ""):match("^%s*(%S*)%s*(.-)%s*$")
    cmd = cmd:lower()
    if cmd == "list" or cmd == "" then
        for i, c in ipairs(API.GetCategories()) do say(("%d. %s (%s)"):format(i, c.name, c.key)) end
    elseif cmd == "test" then
        if not Logic.itemID(rest) then say("Give an item link or an item id.") return end
        local _, name = API.GetItemCategory(rest)
        say(name and ("%s is in %s."):format(rest, name) or (rest .. " is still loading; ask again in a moment."))
    elseif cmd == "debug" then
        say(("version %d, %d categories, %d items put in by hand, %d listeners, %d items loading."):format(
            VERSION, #API.GetCategories(), count(db().pinned), #listeners, count(waiting)))
    else
        say("Commands: list, test <item>, debug.")
    end
end
