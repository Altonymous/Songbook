local _, ns = ...
local UI = {}
ns.UI = UI

UI.COLORS = { add = "ff9fe3b0", merge = "ffa9c4ff", lost = "ffffb39a" }
UI.GOLD = "ffffd100"

function UI.colored(color, text)
    return "|c" .. color .. text .. "|r"
end

function UI.window(name, width, height, title)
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

function UI.button(parent, text, width)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 24)
    b:SetText(text)
    return b
end

function UI.lines(parent, width)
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
    local f = UI.window("SongbookImportFrame", 760, 560, "Songbook: bring over your EllesmereUI Bags categories?")
    f.intro = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.intro:SetPoint("TOPLEFT", 16, -34)
    f.intro:SetWidth(728)
    f.intro:SetJustifyH("LEFT")
    f.intro:SetText(
        "Songbook found categories from EllesmereUI Bags. Bring them over and your bag addons show them; "
            .. "say no and Songbook keeps its own set. You can change your mind later with "
            .. UI.colored(UI.GOLD, "/songbook import")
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
    f.left, f.right, f.child = UI.lines(leftBox, 340), UI.lines(rightBox, 340), child

    f.summary = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.summary:SetPoint("BOTTOMLEFT", 16, 44)
    f.summary:SetWidth(728)
    f.summary:SetJustifyH("LEFT")

    f.yes = UI.button(f, "Bring them over", 150)
    f.yes:SetPoint("BOTTOMRIGHT", -16, 12)
    f.no = UI.button(f, "No thanks", 110)
    f.no:SetPoint("RIGHT", f.yes, "LEFT", -8, 0)
    return f
end

function UI.ShowImport(offer, onYes, onNo)
    prompt = prompt or makePrompt()
    prompt.left.reset()
    for _, row in ipairs(offer.left) do
        prompt.left.add(row.name .. "  " .. UI.colored(UI.COLORS[row.kind] or UI.GOLD, "\194\187 " .. row.text))
    end
    prompt.right.reset()
    for _, row in ipairs(offer.right) do
        prompt.right.add(
            row.name .. (row.text and ("  " .. UI.colored(UI.COLORS[row.kind] or UI.GOLD, row.text)) or ""),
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
