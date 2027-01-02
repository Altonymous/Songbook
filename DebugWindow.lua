local _, ns = ...
local UI = ns.UI

local debug, current

local ROWS = 13

local function setItem(item)
    current = item
    UI.Refresh()
end

local function takeCursorItem()
    local kind, itemID, link = GetCursorInfo()
    if kind ~= "item" then
        return
    end
    ClearCursor()
    setItem(link or itemID)
end

local function makeDebug()
    local f = UI.window("SongbookDebugFrame", 480, 600, "Songbook debug")
    local slot = CreateFrame("Button", nil, f)
    slot:SetSize(40, 40)
    slot:SetPoint("TOPLEFT", 16, -34)
    slot.bg = slot:CreateTexture(nil, "BACKGROUND")
    slot.bg:SetAllPoints()
    slot.bg:SetTexture("Interface\\Buttons\\UI-EmptySlot-Disabled")
    slot.bg:SetTexCoord(0.15, 0.85, 0.15, 0.85)
    slot.icon = slot:CreateTexture(nil, "ARTWORK")
    slot.icon:SetAllPoints()
    slot:RegisterForClicks("LeftButtonUp")
    slot:SetScript("OnReceiveDrag", takeCursorItem)
    slot:SetScript("OnClick", takeCursorItem)
    f.slot = slot

    local hint = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    hint:SetPoint("LEFT", slot, "RIGHT", 10, 0)
    hint:SetWidth(400)
    hint:SetJustifyH("LEFT")
    hint:SetText("Drop an item here, or shift-click an item link.")

    f.labels, f.values = {}, {}
    for i = 1, ROWS do
        local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        local value = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        label:SetJustifyH("LEFT")
        value:SetJustifyH("LEFT")
        value:SetWidth(320)
        value:SetWordWrap(true)
        if i == 1 then
            value:SetPoint("TOPLEFT", f, "TOPLEFT", 140, -88)
        else
            value:SetPoint("TOPLEFT", f.values[i - 1], "BOTTOMLEFT", 0, -5)
        end
        label:SetPoint("TOPLEFT", value, "TOPLEFT", -124, 0)
        f.labels[i], f.values[i] = label, value
    end

    f.import = UI.button(f, "Show EllesmereUI import", 200)
    f.import:SetPoint("TOPLEFT", f.values[ROWS], "BOTTOMLEFT", -124, -10)
    f.import:SetScript("OnClick", function()
        ns.Debug.openImport()
    end)

    f.messages = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.messages:SetPoint("TOPLEFT", f.import, "BOTTOMLEFT", 0, -10)
    f.messages:SetWidth(448)
    f.messages:SetJustifyH("LEFT")

    f.stats = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    f.stats:SetPoint("BOTTOMLEFT", 16, 12)
    f.stats:SetWidth(448)
    f.stats:SetJustifyH("LEFT")
    return f
end

local function hookLinks()
    local function onLink(link)
        if debug and debug:IsShown() and type(link) == "string" and link:find("|Hitem:", 1, true) then
            setItem(link)
        end
    end
    if ChatEdit_InsertLink then
        hooksecurefunc("ChatEdit_InsertLink", onLink)
    end
    if ChatFrameUtil and ChatFrameUtil.InsertLink then
        hooksecurefunc(ChatFrameUtil, "InsertLink", onLink)
    end
end

function UI.ShowDebug()
    if not debug then
        debug = makeDebug()
        hookLinks()
    end
    debug:Show()
    UI.Refresh()
end

local MESSAGES_SHOWN = 6

local function recentMessagesText()
    local log = ns.Debug.messages()
    local shown = {}
    for i = math.max(1, #log - MESSAGES_SHOWN + 1), #log do
        shown[#shown + 1] = log[i]
    end
    return UI.colored(UI.GOLD, "Messages") .. "\n" .. (#shown > 0 and table.concat(shown, "\n") or "(none)")
end

function UI.Refresh()
    if not (debug and debug:IsShown()) then
        return
    end
    local data = current and ns.Debug.inspect(current)
    for i = 1, ROWS do
        local row = data and data.rows[i]
        debug.labels[i]:SetText(row and row[1] or "")
        debug.values[i]:SetText(row and row[2] or "")
        debug.labels[i]:SetShown(row ~= nil)
        debug.values[i]:SetShown(row ~= nil)
    end
    local icon = data and C_Item.GetItemIconByID and C_Item.GetItemIconByID(data.itemID)
    debug.slot.icon:SetTexture(icon or nil)
    debug.import:SetShown(ns.Debug.canImport())
    debug.messages:SetText(recentMessagesText())
    debug.stats:SetText(ns.Debug.stats())
end
