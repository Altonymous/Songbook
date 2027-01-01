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
        __newindex = function()
            error("Songbook's API is read-only.", 2)
        end,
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
        if not ok then
            geterrorhandler()(err)
        end
    end
    if ns.UI and ns.UI.Refresh then
        local ok, err = pcall(ns.UI.Refresh)
        if not ok then
            geterrorhandler()(err)
        end
    end
end

-- What a rule needs to know about an item. GetItemInfo returns nothing until the server has sent the item's data;
-- GetItemInfoInstant always has the class fields.
local function infoOf(item)
    local ok, _, _, _, equipLoc, _, classID, subClassID = pcall(C_Item.GetItemInfoInstant, item)
    local info = {
        classID = ok and classID or nil,
        subClassID = ok and subClassID or nil,
        equipLoc = ok and equipLoc ~= "" and equipLoc or nil,
    }
    if C_Item.GetItemSpell then
        local okSpell, spell = pcall(C_Item.GetItemSpell, item)
        info.usable = okSpell and spell ~= nil
    end
    local okInfo, name, _, quality, ilvl, _, _, _, _, _, _, _, _, _, bindType, expansionID =
        pcall(C_Item.GetItemInfo, item)
    if okInfo and quality ~= nil then
        info.loaded = true
        info.name, info.quality, info.ilvl, info.bindType, info.expansionID = name, quality, ilvl, bindType, expansionID
    end
    local itemID = Logic.itemID(item)
    if itemID and C_PetJournal and C_PetJournal.GetPetInfoByItemID then
        local okPet, speciesName = pcall(C_PetJournal.GetPetInfoByItemID, itemID)
        if okPet and speciesName then
            info.collectible = true
        end
    end
    if itemID and not info.collectible and C_MountJournal and C_MountJournal.GetMountFromItem then
        local okMount, mountID = pcall(C_MountJournal.GetMountFromItem, itemID)
        if okMount and mountID then
            info.collectible = true
        end
    end
    -- GetItemInfo gives the base level; a link of an upgraded or scaled copy has its own.
    if type(item) == "string" and C_Item.GetDetailedItemLevelInfo then
        local okLevel, level = pcall(C_Item.GetDetailedItemLevelInfo, item)
        if okLevel and level then
            info.ilvl = level
        end
    end
    return info
end

-- What only the bag slot can say about this copy of the item: whether it is bound, and its quest.
local function slotInfo(bag, slot)
    if bag == nil or slot == nil then
        return nil
    end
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
    if not itemID then
        return nil
    end
    local info = infoOf(item)
    -- The server said this id is not a real item; asking again would loop with the listener forever.
    if missing[itemID] then
        info.loaded = true
    end
    local key = Logic.classify(db(), itemID, info, slotInfo(bag, slot), categorizationOrder())
    if not key then
        waiting[itemID] = true
        if C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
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
    if ok then
        notify(itemID)
    end
    return ok
end

function API.SetItemCategory(item, key)
    if key == nil then
        return false
    end
    return pin(item, key)
end

function API.RemoveItemCategory(item)
    return pin(item, nil)
end

function API.GetCategoryItems(key)
    return Logic.pinnedItems(db(), key)
end

function API.GetCategories()
    return Logic.list(db())
end

function API.IsInside(key, parentKey)
    return Logic.isInside(db(), key, parentKey)
end

API.AddCategory = categoryChange(Logic.create)
API.RemoveCategory = categoryChange(Logic.delete)
API.SetCategoryName = categoryChange(Logic.rename)
API.SetCategoryIcon = categoryChange(Logic.setIcon)
API.SetCategoryPosition = categoryChange(Logic.move)
API.SetCategoryParent = categoryChange(Logic.setParent)
API.AddCategories = categoryChange(Logic.import)

API.SetCategoryRule = categoryChange(Logic.setRule)
API.RemoveCategoryRule = categoryChange(function(d, key)
    return Logic.setRule(d, key, nil)
end)
function API.GetCategoryRule(key)
    return Logic.rule(db(), key)
end

function API.AddListener(fn)
    if type(fn) == "function" then
        listeners[#listeners + 1] = fn
    end
end

function API.RemoveListener(fn)
    for i = #listeners, 1, -1 do
        if listeners[i] == fn then
            table.remove(listeners, i)
        end
    end
end

-- Songbook never prints: its messages go to the debug window and to any addon that asks to show them.
local messages, messageListeners = {}, {}
local function message(text)
    messages[#messages + 1] = (date and date("%H:%M:%S") or "") .. " " .. text
    for _, fn in ipairs(messageListeners) do
        local ok, err = pcall(fn, text)
        if not ok then
            geterrorhandler()(err)
        end
    end
    if ns.UI and ns.UI.Refresh then
        ns.UI.Refresh()
    end
end

function API.AddMessageListener(fn)
    if type(fn) == "function" then
        messageListeners[#messageListeners + 1] = fn
    end
end

function API.RemoveMessageListener(fn)
    for i = #messageListeners, 1, -1 do
        if messageListeners[i] == fn then
            table.remove(messageListeners, i)
        end
    end
end

local ELLESMERE = "EllesmereUI"

local function copy(t)
    if type(t) ~= "table" then
        return t
    end
    local out = {}
    for k, v in pairs(t) do
        out[k] = copy(v)
    end
    return out
end

-- What the import would bring, or pending while an item it moves is still loading: a source imports once, so an
-- item judged before its data arrived would be judged wrongly for good.
local function ellesmereOffer()
    if db().imported[ELLESMERE] then
        return nil
    end
    local raw = ns.Import.readEllesmere(_G.EUI_CategoryManager)
    if not raw or #raw == 0 then
        return nil
    end
    local pending = false
    local list, lost, _, plan = ns.Import.ellesmere(raw, API.GetCategories(), function(id)
        local key = API.GetItemCategory(id)
        if key == nil then
            pending = true
        end
        return key
    end)
    if #list == 0 and #plan == 0 then
        return nil
    end
    local trial = copy(db())
    local ok = Logic.import(trial, ELLESMERE, list)
    local left, right, summary = ns.Import.describe(plan, Logic.list(ok and trial or db()))
    return { list = list, lost = lost, left = left, right = right, summary = summary, pending = pending }
end

local function bringOver(offer)
    local added, err = API.AddCategories(ELLESMERE, offer.list)
    if not added then
        message(tostring(err))
        return
    end
    local moved = 0
    for _, entry in ipairs(offer.list) do
        moved = moved + #(entry.items or {})
    end
    message(("Brought your EllesmereUI Bags categories over (%d items placed by hand)."):format(moved))
    if #offer.lost > 0 then
        message("Set these rules again: " .. table.concat(offer.lost, ", ") .. ".")
    end
end

local function decline()
    db().declined[ELLESMERE] = true
    message("EllesmereUI Bags import: you said no. /songbook import or the debug window shows it again.")
end

-- auto: the login check, which asks only while the player has not answered; asked for by hand, it always shows.
local function offerImport(auto, triesLeft)
    if auto and db().declined[ELLESMERE] then
        return
    end
    local offer = ellesmereOffer()
    if not offer then
        if not auto then
            message("No EllesmereUI Bags categories to bring over.")
        end
        return
    end
    if offer.pending and (triesLeft or 0) > 0 then
        C_Timer.After(2, function()
            offerImport(auto, triesLeft - 1)
        end)
        return
    end
    if auto then
        message("EllesmereUI Bags categories found; import not answered yet.")
    end
    ns.UI.ShowImport(offer, function()
        bringOver(offer)
    end, decline)
end

local function count(t)
    local n = 0
    for _ in pairs(t) do
        n = n + 1
    end
    return n
end

local function firstSlotOf(itemID)
    if not (C_Container and C_Container.GetContainerNumSlots) then
        return nil
    end
    for bag = 0, 5 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            if C_Container.GetContainerItemID(bag, slot) == itemID then
                return bag, slot
            end
        end
    end
end

local BIND_NAMES = {
    [0] = "none",
    "when picked up",
    "when equipped",
    "when used",
    "quest",
    [7] = "to your account",
    [8] = "to your Battle.net account",
    [9] = "warbound until equipped",
}

local function className(classID, subClassID)
    local okClass, c = pcall(C_Item.GetItemClassInfo, classID)
    local okSub, sub = pcall(C_Item.GetItemSubClassInfo, classID, subClassID)
    return okClass and c or "", okSub and sub or ""
end

-- The debug window asks through here. An item from a link or a drop has no bag slot, so it uses the first copy
-- in the player's bags, which is what a bag window would pass for it.
ns.Debug = {
    inspect = function(item)
        local itemID = Logic.itemID(item)
        if not itemID then
            return nil
        end
        local info = infoOf(item)
        if missing[itemID] then
            info.loaded = true
        end
        local bag, slot = firstSlotOf(itemID)
        local sInfo = slotInfo(bag, slot)
        local key, why = Logic.explain(db(), itemID, info, sInfo, categorizationOrder())
        if not key then
            waiting[itemID] = true
            if C_Item.RequestLoadItemDataByID then
                C_Item.RequestLoadItemDataByID(itemID)
            end
        end
        local d = db()
        local parent = key and Logic.parent(d, key)
        local pinned = d.pinned[itemID]
        local cName, subName = className(info.classID, info.subClassID)
        local unknown = "\226\128\166"
        local quest = "not a quest item"
        if info.classID == 12 or info.bindType == 4 or (sInfo and sInfo.questItem) then
            quest = "quest item"
        end
        if sInfo and sInfo.questID then
            quest = ("quest %d, %s"):format(
                sInfo.questID,
                sInfo.questDone and "done" or sInfo.questActive and "taken" or "not taken"
            )
        end
        if sInfo then
            quest = quest .. (" (bag %d slot %d)"):format(bag, slot)
        end
        return {
            itemID = itemID,
            loading = not info.loaded,
            rows = {
                { "Item", info.name or unknown },
                { "Item id", tostring(itemID) },
                {
                    "Category",
                    key
                            and ((parent and (Logic.name(d, parent) .. " \194\187 ") or "") .. Logic.name(d, key) .. " (" .. key .. ")")
                        or unknown,
                },
                { "Why", why or unknown },
                {
                    "Placed by hand",
                    pinned
                            and ("Yes, in " .. tostring(Logic.name(d, pinned)) .. ". Remove it with your bag addon's reset.")
                        or "No",
                },
                { "Class", info.classID and (info.classID .. " " .. cName) or unknown },
                { "Subclass", info.subClassID and (info.subClassID .. " " .. subName) or unknown },
                {
                    "Quality",
                    info.quality and (info.quality .. " " .. (_G["ITEM_QUALITY" .. info.quality .. "_DESC"] or ""))
                        or unknown,
                },
                { "Item level", info.ilvl and tostring(info.ilvl) or unknown },
                { "Bind", info.bindType and (BIND_NAMES[info.bindType] or tostring(info.bindType)) or unknown },
                { "Equip slot", info.equipLoc or "none" },
                { "Quest", quest },
                {
                    "Still loading",
                    info.loaded and "No"
                        or "Yes: the server has not sent the item's data yet; this fills in when it does.",
                },
            },
        }
    end,
    stats = function()
        return ("version %d, %d categories, %d items put in by hand, %d listeners, %d items loading."):format(
            VERSION,
            #API.GetCategories(),
            count(db().pinned),
            #listeners,
            count(waiting)
        )
    end,
    messages = function()
        return messages
    end,
    canImport = function()
        local raw = not db().imported[ELLESMERE] and ns.Import.readEllesmere(_G.EUI_CategoryManager)
        return raw and #raw > 0 or false
    end,
    openImport = function()
        offerImport(false, 5)
    end,
}

-- A short command is shared space: Songbook takes /sb only if no other addon has it by the time everything loads.
local function slashTaken(command)
    for name in pairs(SlashCmdList) do
        if name ~= "SONGBOOK" then
            for i = 1, 20 do
                local v = _G["SLASH_" .. name .. i]
                if v == nil then
                    break
                end
                if type(v) == "string" and v:lower() == command then
                    return true
                end
            end
        end
    end
    return false
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("GET_ITEM_INFO_RECEIVED")
-- Taking, finishing or dropping a quest moves items between the quest categories.
for _, event in ipairs({ "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED" }) do
    f:RegisterEvent(event)
end
f:SetScript("OnEvent", function(_, event, itemID, success)
    if event == "PLAYER_LOGIN" then
        db()
        if not slashTaken("/sb") then
            SLASH_SONGBOOK2 = "/sb"
        end
        C_Timer.After(5, function()
            offerImport(true, 5)
        end)
        return
    end
    if event ~= "GET_ITEM_INFO_RECEIVED" then
        notify()
        return
    end
    if waiting[itemID] then
        waiting[itemID] = nil
        if success == false then
            missing[itemID] = true
        end
        notify(itemID)
    end
end)

SLASH_SONGBOOK1 = "/songbook"
SlashCmdList.SONGBOOK = function(input)
    local cmd = ((input or ""):match("^%s*(%S*)") or ""):lower()
    if cmd == "import" then
        ns.Debug.openImport()
    else
        ns.UI.ShowDebug()
    end
end
