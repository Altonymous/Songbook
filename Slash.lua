local _, ns = ...

local SHORT_SLASH = "/sb"
local MAX_ALIASES_CHECKED = 20

local function slashTaken(command)
    for name in pairs(SlashCmdList) do
        if name ~= "SONGBOOK" then
            for i = 1, MAX_ALIASES_CHECKED do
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

SLASH_SONGBOOK1 = "/songbook"
SlashCmdList.SONGBOOK = function(input)
    local command = ((input or ""):match("^%s*(%S*)") or ""):lower()
    if command == "import" then
        ns.Debug.openImport()
    else
        ns.UI.ShowDebug()
    end
end

local loginWatcher = CreateFrame("Frame")
loginWatcher:RegisterEvent("PLAYER_LOGIN")
loginWatcher:SetScript("OnEvent", function()
    if not slashTaken(SHORT_SLASH) then
        SLASH_SONGBOOK2 = SHORT_SLASH
    end
end)
