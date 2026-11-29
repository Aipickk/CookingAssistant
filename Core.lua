local addonName, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Small wrappers so the addon works with both the modern C_ APIs and
-- the older global functions.
----------------------------------------------------------------------

function ns.GetSpellName(spellID)
    if C_Spell and C_Spell.GetSpellName then
        return C_Spell.GetSpellName(spellID)
    elseif GetSpellInfo then
        return (GetSpellInfo(spellID))
    end
end

function ns.GetSpellIcon(spellID)
    if C_Spell and C_Spell.GetSpellTexture then
        return C_Spell.GetSpellTexture(spellID)
    elseif GetSpellTexture then
        return GetSpellTexture(spellID)
    end
end

-- Item names can be missing until the client has loaded them. In that
-- case we ask the server for the data and return nil; the window refreshes
-- when the data arrives (GET_ITEM_INFO_RECEIVED or ITEM_DATA_LOAD_RESULT,
-- depending on the client), and also retries by itself every second for a
-- while in case neither event comes.
local waiting, retries = false, 0

local function WaitForItems()
    if waiting or retries >= 30 then
        return
    end
    waiting = true
    C_Timer.After(1, function()
        waiting = false
        retries = retries + 1
        if ns.Refresh then
            ns.Refresh()
        end
    end)
end

function ns.OnItemDataReceived()
    retries = 0
end

function ns.GetItemName(itemID)
    local name
    if C_Item and C_Item.GetItemNameByID then
        name = C_Item.GetItemNameByID(itemID)
    end
    if not name and GetItemInfo then
        -- On older clients this call also asks the server for the item.
        name = GetItemInfo(itemID)
    end
    if not name then
        if C_Item and C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
        WaitForItems()
    end
    return name
end

function ns.GetItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then
        return C_Item.GetItemIconByID(itemID)
    elseif GetItemIcon then
        return GetItemIcon(itemID)
    end
end

-- Count in bags and bank (the bank only counts once it has been opened).
function ns.GetItemCount(itemID)
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, true) or 0
    elseif GetItemCount then
        return GetItemCount(itemID, true) or 0
    end
    return 0
end

----------------------------------------------------------------------
-- Cooking skill
----------------------------------------------------------------------

-- Returns skill, maxSkill, or nil if Cooking is not learned.
-- GetProfessions lists Cooking after the two main professions (and may
-- not list it at all on some clients), so every entry is checked, then
-- the skill list.
function ns.GetProfessionSkill()
    if GetProfessions and GetProfessionInfo then
        local list = { GetProfessions() }
        for i = 1, select("#", GetProfessions()) do
            local index = list[i]
            if index then
                local _, _, rank, maxRank, _, _, skillLine = GetProfessionInfo(index)
                if skillLine == ns.SKILL_LINE then
                    return rank, maxRank
                end
            end
        end
    end

    -- Skill list: match the localized name.
    if GetNumSkillLines and GetSkillLineInfo then
        local wanted = ns.GetSpellName(ns.PROFESSION_SPELL)
        for i = 1, GetNumSkillLines() do
            local name, isHeader, _, rank, _, _, maxRank = GetSkillLineInfo(i)
            if not isHeader and wanted and name == wanted then
                return rank, maxRank
            end
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Route logic (no UI here, so it can be tested on its own)
----------------------------------------------------------------------

-- Index of the step to work on at this skill, or nil once at 300.
function ns.FindStepIndex(skill)
    for i, step in ipairs(ns.STEPS) do
        if skill < step.max then
            return i
        end
    end
    return nil
end

-- Crafts still needed to finish a step, assuming each craft gives
-- about the same number of points as the guide plans.
function ns.CraftsLeft(step, skill)
    local from = math.max(skill, step.min)
    if from >= step.max then
        return 0
    end
    local share = (step.max - from) / (step.max - step.min)
    return math.ceil(step.crafts * share)
end

-- Materials still needed for the rest of a step: { { itemID, need }, ... }
function ns.MaterialsLeft(step, skill)
    local crafts = ns.CraftsLeft(step, skill)
    local result = {}
    for _, mat in ipairs(step.mats) do
        local perCraft = mat[2] / step.crafts
        result[#result + 1] = { mat[1], math.ceil(perCraft * crafts) }
    end
    return result, crafts
end

-- Shopping list from the current skill to 300.
-- Parts the route makes itself (bolts, blasting powder, tubes...) are not
-- bought: their materials are already counted in the step that makes them.
-- When the route uses more of a part than it makes, the list adds a
-- "craft" entry for the extra parts and counts their materials too.
-- Returns { { itemID, need, kind }, ... } with kind "craft" or "buy",
-- extra crafts first, then materials in route order.
function ns.ShoppingList(skill)
    local list = {}
    local first = ns.FindStepIndex(skill)
    if not first then
        return list
    end

    local needs, order, made = {}, {}, {}
    local function Add(itemID, count)
        if count <= 0 then
            return
        end
        if not needs[itemID] then
            needs[itemID] = 0
            order[#order + 1] = itemID
        end
        needs[itemID] = needs[itemID] + count
    end

    for i = first, #ns.STEPS do
        local step = ns.STEPS[i]
        local mats, crafts = ns.MaterialsLeft(step, skill)
        for _, mat in ipairs(mats) do
            Add(mat[1], mat[2])
        end
        if step.product then
            made[step.product] = (made[step.product] or 0) + crafts
        end
    end

    local isPart = {}
    for _, part in ipairs(ns.PARTS or {}) do
        isPart[part.item] = true
        local missing = (needs[part.item] or 0) - (made[part.item] or 0) - ns.GetItemCount(part.item)
        if missing > 0 then
            list[#list + 1] = { part.item, missing, "craft" }
            for _, mat in ipairs(part.mats) do
                Add(mat[1], mat[2] * missing)
            end
        end
    end

    -- Extra crafts in the order the route first uses each part.
    local position = {}
    for i, itemID in ipairs(order) do
        position[itemID] = i
    end
    table.sort(list, function(a, b)
        return (position[a[1]] or 0) < (position[b[1]] or 0)
    end)

    for _, itemID in ipairs(order) do
        if not isPart[itemID] then
            list[#list + 1] = { itemID, needs[itemID], "buy" }
        end
    end
    return list
end

-- Tools the player should carry at this skill: { { itemID, owned }, ... }
function ns.ToolsNeeded(skill)
    local result = {}
    for _, tool in ipairs(ns.TOOLS or {}) do
        if skill >= tool.from then
            result[#result + 1] = { tool.item, ns.GetItemCount(tool.item) > 0 }
        end
    end
    return result
end

-- Zone name in the player's language, from an area ID.
function ns.ZoneName(areaID)
    if not areaID or areaID <= 0 then
        return nil
    end
    local info = C_Map and C_Map.GetAreaInfo and C_Map.GetAreaInfo(areaID)
    if type(info) == "table" then
        info = info.name
    end
    return info
end

local function SideOK(side)
    if not side or side == "AH" then
        return true
    end
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if not faction then
        return true
    end
    return (side == "A" and faction == "Alliance") or (side == "H" and faction == "Horde")
end

local function ZoneList(zones, max)
    local names = {}
    for _, id in ipairs(zones or {}) do
        local name = ns.ZoneName(id)
        if name and #names < (max or 3) then
            names[#names + 1] = name
        end
    end
    return table.concat(names, ", ")
end

-- "Name (Zone)" for up to "max" vendors of the player's faction.
function ns.VendorText(vendors, max)
    local parts = {}
    for _, v in ipairs(vendors or {}) do
        if SideOK(v[3]) and #parts < (max or 2) then
            local zone = ZoneList(v[2], 1)
            parts[#parts + 1] = zone ~= "" and string.format("%s (%s)", v[1], zone) or v[1]
        end
    end
    return table.concat(parts, ns.L["OR"])
end

-- "Monster (Zone, level 20-21)" for up to "max" monsters.
function ns.DropText(source, max)
    local parts = {}
    for _, d in ipairs(source.drops or {}) do
        if #parts < (max or 2) then
            local zone = ZoneList(d[2], 1)
            local level = d[3] ~= "" and string.format(ns.L["LEVEL_RANGE"], d[3]) or nil
            local extra = {}
            if zone ~= "" then extra[#extra + 1] = zone end
            if level then extra[#extra + 1] = level end
            parts[#parts + 1] = #extra > 0 and string.format("%s (%s)", d[1], table.concat(extra, ", ")) or d[1]
        end
    end
    local text = table.concat(parts, ns.L["OR"])
    if (source.dropCount or 0) > #parts then
        text = text .. string.format(ns.L["AND_MORE"], source.dropCount - #parts)
    end
    return text
end

function ns.QuestText(source)
    local q = source.quests and source.quests[1]
    if not q then
        return nil
    end
    local zone = ZoneList({ q[3] }, 1)
    return zone ~= "" and string.format("%s (%s)", q[1], zone) or q[1]
end

-- Lines describing where to get a recipe item, or nil.
function ns.RecipeSourceText(itemID)
    local src = ns.SOURCES and ns.SOURCES[itemID]
    if not src then
        return nil
    end
    local lines = {}
    local vendors = ns.VendorText(src.vendors, 2)
    if vendors ~= "" then
        lines[#lines + 1] = string.format(ns.L["SOLD_BY"], vendors)
    end
    if src.drops then
        lines[#lines + 1] = string.format(ns.L["DROPPED_BY"], ns.DropText(src, 2))
    end
    local quest = ns.QuestText(src)
    if quest then
        lines[#lines + 1] = string.format(ns.L["FROM_QUEST"], quest)
    end
    return #lines > 0 and table.concat(lines, "\n") or nil
end

-- One line saying where to get a material (fishing, vendors, monsters), or nil.
function ns.MaterialSourceText(itemID)
    local src = ns.SOURCES and ns.SOURCES[itemID]
    if not src then
        return nil
    end
    local parts = {}
    if src.fished then
        local zones = ZoneList(src.fished, 3)
        if zones ~= "" then
            parts[#parts + 1] = string.format(ns.L["FISHED_IN"], zones)
        end
    end
    local vendors = ns.VendorText(src.vendors, 2)
    if vendors ~= "" then
        parts[#parts + 1] = string.format(ns.L["SOLD_BY_SHORT"], vendors)
    end
    if src.drops then
        parts[#parts + 1] = string.format(ns.L["DROPPED_BY_SHORT"], ns.DropText(src, 1))
    end
    if src.note then
        parts[#parts + 1] = ns.L[src.note]
    end
    return #parts > 0 and table.concat(parts, " ; ") or nil
end

function ns.KnowsRecipe(spellID)
    if IsPlayerSpell and IsPlayerSpell(spellID) then
        return true
    end
    return IsSpellKnown and IsSpellKnown(spellID) or false
end

----------------------------------------------------------------------
-- Open next to the profession window
----------------------------------------------------------------------

local function ProfessionFrame()
    return _G.ProfessionsFrame or _G.TradeSkillFrame
end

local function IsOurProfessionOpen()
    if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo then
        local info = C_TradeSkillUI.GetBaseProfessionInfo()
        if info then
            if info.professionID == ns.SKILL_LINE or info.skillLineID == ns.SKILL_LINE then
                return true
            end
            local name = ns.GetSpellName(ns.PROFESSION_SPELL)
            if name and info.professionName == name then
                return true
            end
            return false
        end
    end
    if GetTradeSkillLine then
        local name = GetTradeSkillLine()
        return name ~= nil and name == ns.GetSpellName(ns.PROFESSION_SPELL)
    end
    return false
end

local autoOpened = false
local watcher, seenOpen

local function StopWatching()
    if watcher then
        watcher:Cancel()
        watcher = nil
    end
    seenOpen = false
end

local function OnProfessionClosed()
    if autoOpened and ns.HideAutoOpened then
        ns.HideAutoOpened()
    end
    autoOpened = false
    StopWatching()
end

-- The profession window can switch from one profession to another with
-- its own tabs without closing. So while it is open, the window follows
-- the profession it shows: it opens next to it for our profession, and
-- the copy we opened ourselves closes for any other profession.
local function SyncWithProfession()
    local anchor = ProfessionFrame()
    local shown = anchor and anchor:IsShown()
    if not shown then
        if seenOpen then
            OnProfessionClosed()
        end
        return
    end
    seenOpen = true
    if ns.db.autoOpen and IsOurProfessionOpen() then
        if not autoOpened and ns.ShowNextTo then
            autoOpened = ns.ShowNextTo(anchor)
        end
    elseif autoOpened then
        if ns.HideAutoOpened then
            ns.HideAutoOpened()
        end
        autoOpened = false
    end
end

local function OnProfessionShown()
    SyncWithProfession()
    if not watcher and C_Timer and C_Timer.NewTicker then
        watcher = C_Timer.NewTicker(0.25, SyncWithProfession)
    end
end

ns.OnProfessionShown, ns.OnProfessionClosed = OnProfessionShown, OnProfessionClosed

-- The rank to train next, if the player is close to their current cap
-- and allowed to train it. Returns the rank table or nil.
function ns.NextRankHint(skill, maxSkill)
    if maxSkill >= ns.MAX_SKILL then
        return nil
    end
    for _, rank in ipairs(ns.RANKS) do
        if rank.max > maxSkill then
            if skill >= rank.learnAt then
                return rank
            end
            return nil
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Saved settings
----------------------------------------------------------------------

local defaults = {
    shown = true,
    tab = "step",
    hideDone = false,
    autoOpen = true,
}

local function InitDB()
    CookingAssistantDB = CookingAssistantDB or {}
    for key, value in pairs(defaults) do
        if CookingAssistantDB[key] == nil then
            CookingAssistantDB[key] = value
        end
    end
    ns.db = CookingAssistantDB
end

----------------------------------------------------------------------
-- Chat output
----------------------------------------------------------------------

function ns.Print(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffff7a45" .. L["TITLE"] .. "|r: " .. text)
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
local refreshQueued = false

-- Many events can fire at once (looting, crafting); refresh once.
function ns.QueueRefresh()
    if refreshQueued then
        return
    end
    refreshQueued = true
    C_Timer.After(0.2, function()
        refreshQueued = false
        if ns.Refresh then
            ns.Refresh()
        end
    end)
end

-- Some events do not exist in every client; skip those quietly.
local function SafeRegister(event)
    pcall(eventFrame.RegisterEvent, eventFrame, event)
end

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
        ns.OnItemDataReceived()
        ns.QueueRefresh()
        return
    end
    if event == "TRADE_SKILL_SHOW" then
        C_Timer.After(0, OnProfessionShown)
        ns.QueueRefresh()
        return
    elseif event == "TRADE_SKILL_CLOSE" then
        OnProfessionClosed()
        return
    end
    if event == "ADDON_LOADED" and arg1 == addonName then
        InitDB()
    elseif event == "PLAYER_LOGIN" then
        ns.CreateUI()
        if ns.db.shown then
            ns.ShowWindow()
        end
    else
        ns.QueueRefresh()
    end
end)

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
SafeRegister("SKILL_LINES_CHANGED")
SafeRegister("CHAT_MSG_SKILL")
SafeRegister("BAG_UPDATE_DELAYED")
SafeRegister("BANKFRAME_OPENED")
SafeRegister("GET_ITEM_INFO_RECEIVED")
SafeRegister("ITEM_DATA_LOAD_RESULT")
SafeRegister("TRADE_SKILL_LIST_UPDATE")
SafeRegister("PLAYER_LEVEL_UP")
SafeRegister("TRADE_SKILL_SHOW")
SafeRegister("TRADE_SKILL_CLOSE")

----------------------------------------------------------------------
-- Slash commands and addon compartment
----------------------------------------------------------------------

SLASH_COOKINGASSISTANT1 = "/cka"
SLASH_COOKINGASSISTANT2 = "/cuisine"
SlashCmdList["COOKINGASSISTANT"] = function(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "list" or msg == "courses" or msg == "shop" then
        ns.ShowWindow("shop")
    elseif msg == "reset" then
        ns.ResetPosition()
        ns.Print(L["RESET_DONE"])
    elseif msg == "minimap" or msg == "minicarte" then
        local m = ns.db.minimap or {}
        ns.SetMinimapButtonShown(m.hide == true)
    elseif msg == "help" or msg == "aide" or msg == "?" then
        ns.Print(L["HELP"])
    else
        ns.ToggleWindow()
    end
end

function CookingAssistant_OnAddonCompartmentClick()
    ns.ToggleWindow()
end
