local _, ns = ...
local UI = {}
ns.UI = UI

-- The only two windows Songbook draws: the import prompt and the debug window. Both are made on first use, so an
-- addon that only asks for categories never pays for them.

local COLORS = { add = "ff9fe3b0", merge = "ffa9c4ff", lost = "ffffb39a" }
local GOLD = "ffffd100"

local function colored(color, text)
    return "|c" .. color .. text .. "|r"
end

local function window(name, width, height, title)
    local f = CreateFrame("Frame", name, UIParent, "BasicFrameTemplateWithInset")
    f:SetSize(width, height)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.title:SetPoint("TOP", 0, -5)
    f.title:SetText(title)
    tinsert(UISpecialFrames, name)
    f:Hide()
    return f
end

local function button(parent, text, width)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 24)
    b:SetText(text)
    return b
end

-- One font string per line, reused between shows; each sits under the one before, so wrapped lines push the rest down.
local function lines(parent, width)
    local pool, used = {}, 0
    local column = {}
    function column.reset()
        used = 0
        for _, fs in ipairs(pool) do
            fs:Hide()
        end
    end
    function column.add(text, indent)
        used = used + 1
        local fs = pool[used]
        if not fs then
            fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            fs:SetJustifyH("LEFT")
            fs:SetWordWrap(true)
            pool[used] = fs
        end
        fs:ClearAllPoints()
        fs:SetWidth(width - (indent or 0))
        if used == 1 then
            fs:SetPoint("TOPLEFT", parent, "TOPLEFT", indent or 0, 0)
        else
            fs:SetPoint("TOPLEFT", pool[used - 1], "BOTTOMLEFT", (indent or 0) - (pool[used - 1].indent or 0), -3)
        end
        fs.indent = indent or 0
        fs:SetText(text)
        fs:Show()
    end
    function column.height()
        local h = 0
        for i = 1, used do
            h = h + pool[i]:GetStringHeight() + 3
        end
        return h
    end
    return column
end

local prompt

local function makePrompt()
    local f = window("SongbookImportFrame", 760, 560, "Songbook: bring over your EllesmereUI Bags categories?")
    f.intro = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.intro:SetPoint("TOPLEFT", 16, -34)
    f.intro:SetWidth(728)
    f.intro:SetJustifyH("LEFT")
    f.intro:SetText(
        "Songbook found categories from EllesmereUI Bags. Bring them over and your bag addons show them; "
            .. "say no and Songbook keeps its own set. You can change your mind later with "
            .. colored(GOLD, "/songbook import")
            .. " or the debug window."
    )

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 16, -80)
    scroll:SetPoint("BOTTOMRIGHT", -34, 110)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(700, 10)
    scroll:SetScrollChild(child)

    local leftHead = child:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    leftHead:SetPoint("TOPLEFT", 0, 0)
    leftHead:SetText("Your EllesmereUI Bags category \194\187 where it goes")
    local rightHead = child:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    rightHead:SetPoint("TOPLEFT", 360, 0)
    rightHead:SetText('Songbook after "Bring them over"')

    local leftBox = CreateFrame("Frame", nil, child)
    leftBox:SetPoint("TOPLEFT", 0, -20)
    leftBox:SetSize(340, 10)
    local rightBox = CreateFrame("Frame", nil, child)
    rightBox:SetPoint("TOPLEFT", 360, -20)
    rightBox:SetSize(340, 10)
    f.left, f.right, f.child = lines(leftBox, 340), lines(rightBox, 340), child

    f.summary = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.summary:SetPoint("BOTTOMLEFT", 16, 44)
    f.summary:SetWidth(728)
    f.summary:SetJustifyH("LEFT")

    f.yes = button(f, "Bring them over", 150)
    f.yes:SetPoint("BOTTOMRIGHT", -16, 12)
    f.no = button(f, "No thanks", 110)
    f.no:SetPoint("RIGHT", f.yes, "LEFT", -8, 0)
    return f
end

function UI.ShowImport(offer, onYes, onNo)
    prompt = prompt or makePrompt()
    prompt.left.reset()
    for _, row in ipairs(offer.left) do
        prompt.left.add(row.name .. "  " .. colored(COLORS[row.kind] or GOLD, "\194\187 " .. row.text))
    end
    prompt.right.reset()
    for _, row in ipairs(offer.right) do
        prompt.right.add(
            row.name .. (row.text and ("  " .. colored(COLORS[row.kind] or GOLD, row.text)) or ""),
            row.depth * 16
        )
    end
    prompt.child:SetHeight(20 + math.max(prompt.left.height(), prompt.right.height()))
    prompt.summary:SetText(table.concat(offer.summary, "\n"))
    prompt.yes:SetScript("OnClick", function()
        prompt:Hide()
        onYes()
    end)
    prompt.no:SetScript("OnClick", function()
        prompt:Hide()
        onNo()
    end)
    prompt:Show()
end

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
    local f = window("SongbookDebugFrame", 480, 600, "Songbook debug")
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

    f.import = button(f, "Show EllesmereUI import", 200)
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

-- Shift-clicking an item anywhere inserts its link into chat; while the window is open it also lands here.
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
    local log = ns.Debug.messages()
    local shown = {}
    for i = math.max(1, #log - 5), #log do
        shown[#shown + 1] = log[i]
    end
    debug.messages:SetText(colored(GOLD, "Messages") .. "\n" .. (#shown > 0 and table.concat(shown, "\n") or "(none)"))
    debug.stats:SetText(ns.Debug.stats())
end
