local _, ns = ...
ns = ns or {}
local Import = {}
ns.Import = Import

local EUI_SAME = { ilvlMin = true, ilvlMax = true, classID = true, subClassID = true }
local BINDS = { bop = true, boe = true, warbound = true }

-- An EllesmereUI rule set ({ all, any, none }) as one Songbook rule. Returns the rule (nil for none) and
-- whether it came over whole; false when it holds something a Songbook rule cannot say.
function Import.ellesmereRule(set)
    if type(set) ~= "table" then return nil, true end
    if (type(set.any) == "table" and next(set.any)) or (type(set.none) == "table" and next(set.none)) then return nil, false end
    local all = set.all
    if type(all) ~= "table" then return nil, true end
    local rule = {}
    for field, v in pairs(all) do
        local empty = v == false or (type(v) == "table" and next(v) == nil)
        if empty or field == "namesAll" then
        elseif EUI_SAME[field] and type(v) == "number" then
            rule[field] = v
        elseif field == "quality" and type(v) == "table" then
            local lo, hi, n = nil, nil, 0
            for q, on in pairs(v) do
                if on and type(q) == "number" then
                    n = n + 1
                    lo, hi = math.min(lo or q, q), math.max(hi or q, q)
                end
            end
            if n > 0 then
                if hi - lo + 1 ~= n then return nil, false end
                rule.qualityMin, rule.qualityMax = lo, hi
            end
        elseif field == "bind" and BINDS[v] then
            rule.bind = v
        elseif field == "expansion" and type(v) == "number" then
            rule.expansion = v
        elseif field == "name" and type(v) == "string" then
            if rule.name then return nil, false end
            rule.name = v
        elseif field == "names" and type(v) == "table" then
            local list = {}
            for _, n in ipairs(v) do
                if type(n) ~= "table" or n.how or type(n.text) ~= "string" then return nil, false end
                list[#list + 1] = n.text
            end
            if rule.name or (all.namesAll and #list > 1) then return nil, false end
            rule.name = #list == 1 and list[1] or list
        else
            return nil, false
        end
    end
    if next(rule) == nil then return nil, true end
    return rule, true
end

-- EllesmereUI's built-in categories and the Songbook default that took their place
Import.EUI_TO_KEY = {
    ["Junk"] = "junk", ["Camp Items"] = "camp", ["Consumables"] = "potions", ["Gear Enhancements"] = "imbues",
    ["Professions"] = "tools", ["Trade Goods"] = "materials",
    ["Weapons / Trinkets"] = "weapons", ["Armor"] = "armor", ["Miscellaneous"] = "miscellaneous",
}

-- raw: { key, name, icon, user, set, items } per EllesmereUI category. categories: Songbook's list.
-- currentOf(itemID): the item's Songbook key now, or nil while it loads.
-- A player's own category comes over whole, unless a default has its name. An item put by hand in a built-in
-- one (or in such a same-named one) is moved only when Songbook's defaults would leave it in Miscellaneous:
-- the defaults file the rest, quest items and junk among them, by what they are, and pinning would stop that.
-- Quest items are never moved: asked about without a bag slot, some of them land in Miscellaneous, and a pin
-- would keep them out of Quest Starters and Completed.
-- Returns the list for Logic.import, the names whose rule did not come, and the items left to the defaults.
function Import.ellesmere(raw, categories, currentOf)
    local nameOf, keyByName = {}, {}
    for _, c in ipairs(categories) do
        nameOf[c.key] = c.name
        if type(c.name) == "string" then keyByName[c.name:lower()] = c.key end
    end
    local list, lost, leftAlone = {}, {}, {}
    local merged = {}
    for _, c in ipairs(raw) do
        local name = type(c.name) == "string" and c.name:match("^%s*(.-)%s*$") or ""
        local items = type(c.items) == "table" and c.items or {}
        local target = c.user and keyByName[name:lower()] or (not c.user and Import.EUI_TO_KEY[c.key]) or nil
        if c.user and not target and name ~= "" and #name <= 40 then
            local entry = { name = name, icon = type(c.icon) == "number" and c.icon or nil, items = #items > 0 and items or nil }
            local rule, whole = Import.ellesmereRule(c.set)
            entry.rule = rule
            if not whole then lost[#lost + 1] = name end
            list[#list + 1] = entry
        elseif target and nameOf[target] then
            for _, id in ipairs(items) do
                if currentOf(id) == "miscellaneous" then
                    local entry = merged[target]
                    if not entry then
                        entry = { name = nameOf[target], items = {} }
                        merged[target] = entry
                        list[#list + 1] = entry
                    end
                    entry.items[#entry.items + 1] = id
                else
                    leftAlone[#leftAlone + 1] = id
                end
            end
        end
    end
    return list, lost, leftAlone
end

-- What EllesmereUI's category manager holds, as Import.ellesmere takes it. Its own views (set gear, recent,
-- pinned, the catch-all) are not categories, so they stay behind.
function Import.readEllesmere(mgr)
    if not (mgr and mgr.GetCategories) then return nil end
    local ok, cats = pcall(mgr.GetCategories, mgr)
    if not ok or type(cats) ~= "table" then return nil end
    local raw = {}
    for _, c in ipairs(cats) do
        local key = c._defaultName
        if key and not (c.isVirtual or c.isSetGear or c.isReagentBag or c.isSpecialBag or c.isRecent or c.isPinned
            or c.isKeyring or c.isCatchAll) then
            local okSet, set = false, nil
            if mgr.RuleSet then okSet, set = pcall(mgr.RuleSet, mgr, key) end
            local okItems, items = false, nil
            if mgr.AssignedItems then okItems, items = pcall(mgr.AssignedItems, mgr, key) end
            raw[#raw + 1] = { key = key, name = c.name, icon = c.icon, user = c.isUserCreated, set = okSet and set or nil,
                items = okItems and items or nil }
        end
    end
    return raw
end

return Import
