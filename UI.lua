local _, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Look and layout
----------------------------------------------------------------------

local WIDTH, HEIGHT = 380, 620
local PAD = 14
local INNER = WIDTH - PAD * 2
local ROW_HEIGHT = 34
local WHITE = "Interface\\Buttons\\WHITE8X8"
local LOGO = "Interface\\AddOns\\CookingAssistant\\Media\\Logo"
ns.OPTIONS = { logo = LOGO, angle = 275, checks = {
    { "AUTO_OPEN", function() return ns.db.autoOpen end, function(v) ns.db.autoOpen = v end },
    { "SHOW_PRICES", function() return ns.db.showPrices ~= false end,
        function(v) ns.db.showPrices = v; ns.QueueRefresh() end },
} }
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

-- Kitchen palette: dark hearth with warm ember accents.
local C = {
    bg         = { 0.075, 0.055, 0.050, 0.97 },
    border     = { 0.66, 0.30, 0.18, 1 },
    header     = { 0.140, 0.090, 0.075, 1 },
    card       = { 0.115, 0.080, 0.070, 0.92 },
    cardBorder = { 0.34, 0.20, 0.15, 1 },
    banner     = { 0.45, 0.17, 0.08, 0.95 },
    gold       = { 1.00, 0.78, 0.42 },
    text       = { 0.95, 0.92, 0.88 },
    muted      = { 0.70, 0.62, 0.56 },
    green      = { 0.42, 0.86, 0.40 },
    red        = { 0.93, 0.42, 0.35 },
    barBg      = { 0, 0, 0, 0.5 },
    skillBar   = { 0.93, 0.44, 0.22 },
    tabOn      = { 0.22, 0.14, 0.11, 1 },
    tabOff     = { 0.10, 0.07, 0.06, 1 },
}
for key, value in pairs(ns.THEME.colors) do
    C[key] = value
end

local frame
local ui = {}
local BuildDishesPage, RefreshDishesPage

----------------------------------------------------------------------
-- Building blocks
----------------------------------------------------------------------

local function Paint(f, bg, border)
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f:SetBackdropColor(unpack(bg))
    f:SetBackdropBorderColor(unpack(border or bg))
end

local function Box(parent, bg, border)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Paint(f, bg, border)
    return f
end

local function Text(parent, font, color, wrapWidth)
    local t = parent:CreateFontString(nil, "OVERLAY", font)
    ns.ThemeFont(t, font)
    t:SetJustifyH("LEFT")
    t:SetTextColor(unpack(color or C.text))
    if wrapWidth then
        t:SetWidth(wrapWidth)
        t:SetWordWrap(true)
    else
        t:SetWordWrap(false)
    end
    return t
end

local function Bar(parent, height, color)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetHeight(height)
    bar:SetStatusBarTexture(WHITE)
    bar:SetStatusBarColor(unpack(color))
    bar:SetMinMaxValues(0, 1)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(unpack(C.barBg))
    return bar
end

-- An icon with a thin border, cropped like modern action buttons.
local function Icon(parent, size)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(size, size)
    local edge = holder:CreateTexture(nil, "BACKGROUND")
    edge:SetAllPoints()
    edge:SetColorTexture(unpack(C.cardBorder))
    local tex = holder:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", 1, -1)
    tex:SetPoint("BOTTOMRIGHT", -1, 1)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    holder.texture = tex
    return holder
end

local function ShowTooltip(owner)
    if not owner.tipID then
        return
    end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    if owner.tipKind == "item" then
        GameTooltip:SetItemByID(owner.tipID)
        if owner.isMaterial and ns.PriceTooltip then
            ns.PriceTooltip(GameTooltip, owner.tipID)
            GameTooltip:Show()
        end
    else
        GameTooltip:SetSpellByID(owner.tipID)
    end
    GameTooltip:Show()
end

local function HideTooltip()
    GameTooltip:Hide()
end

-- Material row: icon, name, have / need, and a thin progress bar.
local function MaterialRow(parent, width)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(width, ROW_HEIGHT)
    row:EnableMouse(true)

    local hover = row:CreateTexture(nil, "BACKGROUND")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.05)
    hover:Hide()

    row.icon = Icon(row, 26)
    row.icon:SetPoint("LEFT", 4, 0)

    row.count = Text(row, "GameFontHighlight")
    row.count:SetPoint("TOPRIGHT", -6, -5)
    row.count:SetJustifyH("RIGHT")

    row.price = Text(row, "GameFontHighlightSmall", C.muted)
    row.price:SetPoint("RIGHT", row.count, "LEFT", -10, 0)
    row.price:SetJustifyH("RIGHT")

    row.name = Text(row, "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, 1)
    row.name:SetPoint("RIGHT", row.price, "LEFT", -8, 0)

    row.bar = Bar(row, 4, C.green)
    row.bar:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 1)
    row.bar:SetPoint("RIGHT", row, "RIGHT", -6, 0)

    row:SetScript("OnEnter", function(self)
        hover:Show()
        ShowTooltip(self)
    end)
    row:SetScript("OnLeave", function()
        hover:Hide()
        HideTooltip()
    end)
    return row
end

local function FillMaterialRow(row, itemID, need, kind)
    local have = ns.GetItemCount(itemID)
    row.icon.texture:SetTexture(ns.GetItemIcon(itemID) or QUESTION)
    row.name:SetText(ns.GetItemName(itemID) or L["LOADING"])
    row.tipKind, row.tipID = "item", itemID
    row.isMaterial = kind ~= "craft"
    row.price:SetText("")
    row:Show()
    if kind ~= "craft" and have < need and ns.AuctionPrice then
        -- Cost of the missing units at the auction house, when known.
        local price = ns.AuctionPrice(itemID)
        if price then
            row.price:SetText("~" .. ns.Money(price * (need - have)))
        end
    end
    if kind == "craft" then
        -- Extra parts to make: "need" already takes the bags into account.
        row.count:SetText(string.format(L["CRAFT_EXTRA"], need))
        row.count:SetTextColor(unpack(C.gold))
        row.bar:SetStatusBarColor(unpack(C.skillBar))
        row.bar:SetValue(0)
        return false
    end
    row.count:SetText(string.format("%d / %d", have, need))
    local done = have >= need
    local color = done and C.green or C.red
    row.count:SetTextColor(unpack(color))
    row.bar:SetStatusBarColor(unpack(done and C.green or C.skillBar))
    row.bar:SetValue(need > 0 and math.min(have / need, 1) or 1)
    return done
end

-- Flat button with a hover highlight.
local function FlatButton(parent, width, height, label)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(width, height)
    Paint(b, C.tabOff, C.cardBorder)
    b.label = Text(b, "GameFontNormal", C.gold)
    b.label:SetPoint("CENTER")
    b.label:SetText(label)
    b:SetScript("OnEnter", function(self) self:SetBackdropColor(unpack(C.tabOn)) end)
    b:SetScript("OnLeave", function(self)
        if not self.selected then
            self:SetBackdropColor(unpack(C.tabOff))
        end
    end)
    return b
end

----------------------------------------------------------------------
-- Window shell: header, skill bar, rank banner, tabs
----------------------------------------------------------------------

-- Saved from the window's screen position, so it is right even when the
-- window was glued to the profession window before being moved.
local function SavePosition()
    local left, top = frame:GetLeft(), frame:GetTop()
    if left and top then
        ns.db.position = { "TOPLEFT", "BOTTOMLEFT", left, top }
    else
        local point, _, relativePoint, x, y = frame:GetPoint()
        ns.db.position = { point, relativePoint, x, y }
    end
end

local function RestorePosition()
    frame:ClearAllPoints()
    local pos = ns.db.position
    if pos then
        frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
    end
end

function ns.ResetPosition()
    ns.db.position = nil
    if frame then
        RestorePosition()
    end
end

local function BuildShell()
    frame = CreateFrame("Frame", "CookingAssistantFrame", UIParent, "BackdropTemplate")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    Paint(frame, C.bg, C.border)
    ns.ThemeDecorate(frame)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePosition()
    end)
    frame:Hide()

    -- Header
    local header = Box(frame, C.header, C.header)
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(58)
    local line = header:CreateTexture(nil, "ARTWORK")
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    line:SetHeight(1)
    line:SetColorTexture(unpack(C.border))

    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(42, 42)
    logo:SetPoint("LEFT", 10, 0)
    logo:SetTexture(LOGO)

    ui.title = Text(header, "GameFontNormalLarge", C.gold)
    ui.title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
    ui.title:SetText(L["TITLE"])

    ui.subtitle = Text(header, "GameFontHighlightSmall", C.muted)
    ui.subtitle:SetPoint("TOPLEFT", ui.title, "BOTTOMLEFT", 0, -4)
    ui.subtitle:SetText(L["SUBTITLE"])

    local close = CreateFrame("Button", nil, header, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)
    close:SetScript("OnClick", function()
        ns.HideWindow()
    end)

    -- Skill bar
    ui.skillBar = Bar(frame, 18, C.skillBar)
    ui.skillBar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", PAD - 1, -12)
    ui.skillBar:SetWidth(INNER)
    ui.skillText = Text(ui.skillBar, "GameFontHighlightSmall", C.text)
    ui.skillText:SetPoint("CENTER")
    -- A dark shadow keeps it readable over the filled part of the bar.
    ui.skillText:SetShadowColor(0, 0, 0, 1)
    ui.skillText:SetShadowOffset(1, -1)

    -- Rank banner (shown only when a new rank can be trained)
    ui.banner = Box(frame, C.banner, C.skillBar)
    ui.banner:SetWidth(INNER)
    ui.bannerText = Text(ui.banner, "GameFontNormal", C.gold, INNER - 16)
    ui.bannerText:SetPoint("TOPLEFT", 8, -7)

    -- Tabs
    ui.tabs = {}
    local order = { "step", "shop", "dishes", "camp" }
    local labels = { step = L["TAB_STEP"], shop = L["TAB_SHOP"], dishes = L["TAB_DISHES"], camp = ns.CAMP_TEXT and ns.CAMP_TEXT.TAB or "Camp" }
    local tabWidth = (INNER - 6 * (#order - 1)) / #order
    for i, key in ipairs(order) do
        local tab = FlatButton(frame, tabWidth, 26, labels[key])
        tab.key = key
        tab.underline = tab:CreateTexture(nil, "OVERLAY")
        tab.underline:SetPoint("BOTTOMLEFT", 1, 1)
        tab.underline:SetPoint("BOTTOMRIGHT", -1, 1)
        tab.underline:SetHeight(2)
        tab.underline:SetColorTexture(unpack(C.gold))
        tab:SetScript("OnClick", function(self)
            ns.SelectTab(self.key)
        end)
        ui.tabs[key] = tab
        if i > 1 then
            tab:SetPoint("LEFT", ui.tabs[order[i - 1]], "RIGHT", 6, 0)
        end
    end

    -- Pages share the space under the tabs.
    ui.pages = {}
    for _, key in ipairs(order) do
        local page = CreateFrame("Frame", nil, frame)
        page:SetPoint("TOPLEFT", ui.tabs.step, "BOTTOMLEFT", 0, -10)
        page:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD)
        ui.pages[key] = page
    end
end

-- Place the tabs under the skill bar, or under the banner when it shows.
local function PlaceTabs(showBanner)
    ui.tabs.step:ClearAllPoints()
    if showBanner then
        ui.banner:ClearAllPoints()
        ui.banner:SetPoint("TOPLEFT", ui.skillBar, "BOTTOMLEFT", 0, -10)
        ui.banner:SetHeight(ui.bannerText:GetStringHeight() + 14)
        ui.banner:Show()
        ui.tabs.step:SetPoint("TOPLEFT", ui.banner, "BOTTOMLEFT", 0, -10)
    else
        ui.banner:Hide()
        ui.tabs.step:SetPoint("TOPLEFT", ui.skillBar, "BOTTOMLEFT", 0, -12)
    end
end

----------------------------------------------------------------------
-- Step page
----------------------------------------------------------------------

local function BuildStepPage()
    local page = ui.pages.step
    local width = INNER

    ui.message = Text(page, "GameFontHighlight", C.text, width)
    ui.message:SetPoint("TOPLEFT", 4, -4)

    -- Card: current step
    local card = Box(page, C.card, C.cardBorder)
    card:SetPoint("TOPLEFT")
    card:SetWidth(width)
    ui.stepCard = card

    ui.stepLabel = Text(card, "GameFontNormalSmall", C.gold)
    ui.stepLabel:SetPoint("TOPLEFT", 10, -9)

    local recipe = CreateFrame("Frame", nil, card)
    recipe:SetPoint("TOPLEFT", 10, -26)
    recipe:SetSize(width - 20, 40)
    recipe:EnableMouse(true)
    recipe:SetScript("OnEnter", ShowTooltip)
    recipe:SetScript("OnLeave", HideTooltip)
    ui.recipe = recipe

    ui.recipeIcon = Icon(recipe, 40)
    ui.recipeIcon:SetPoint("LEFT")
    ui.recipeName = Text(recipe, "GameFontHighlightLarge", C.text)
    ui.recipeName:SetPoint("TOPLEFT", ui.recipeIcon, "TOPRIGHT", 10, -2)
    ui.recipeName:SetPoint("RIGHT", recipe, "RIGHT")
    ui.craftsLeft = Text(recipe, "GameFontHighlightSmall", C.muted)
    ui.craftsLeft:SetPoint("BOTTOMLEFT", ui.recipeIcon, "BOTTOMRIGHT", 10, 2)

    ui.stepBar = Bar(card, 6, C.skillBar)
    ui.stepBar:SetPoint("TOPLEFT", recipe, "BOTTOMLEFT", 0, -10)
    ui.stepBar:SetWidth(width - 20)

    ui.source = Text(card, "GameFontHighlightSmall", C.muted, width - 20)
    ui.source:SetPoint("TOPLEFT", ui.stepBar, "BOTTOMLEFT", 0, -8)

    ui.tools = Text(card, "GameFontHighlightSmall", C.muted, width - 20)
    ui.tools:SetPoint("TOPLEFT", ui.source, "BOTTOMLEFT", 0, -6)

    -- Card: materials
    local mats = Box(page, C.card, C.cardBorder)
    mats:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -10)
    mats:SetWidth(width)
    ui.matsCard = mats

    ui.matsLabel = Text(mats, "GameFontNormalSmall", C.gold)
    ui.matsLabel:SetPoint("TOPLEFT", 10, -9)
    ui.matsLabel:SetText(L["MATERIALS"])

    ui.matRows = {}
    for i = 1, 6 do
        local row = MaterialRow(mats, width - 12)
        row:SetPoint("TOPLEFT", 6, -26 - (i - 1) * ROW_HEIGHT)
        ui.matRows[i] = row
    end

    ui.costNote = Text(mats, "GameFontHighlightSmall", C.gold, width - 20)
    ui.whereNote = Text(mats, "GameFontHighlightSmall", C.text, width - 20)

    ui.nextStep = Text(page, "GameFontHighlightSmall", C.muted, width)
    ui.nextStep:SetPoint("TOPLEFT", mats, "BOTTOMLEFT", 2, -10)

    ui.credit = Text(page, "GameFontDisableSmall", C.muted, width)
    ui.credit:SetPoint("BOTTOMLEFT", 2, 0)
    ui.credit:SetText(L["ROUTE_CREDIT"])
end

local function ShowOnlyMessage(text)
    ui.stepCard:Hide()
    ui.matsCard:Hide()
    ui.nextStep:Hide()
    ui.message:SetText(text)
    ui.message:Show()
end

local function RefreshStepPage(skill)
    if not skill then
        ShowOnlyMessage(L["NOT_LEARNED"] .. "\n\n" .. L["NOT_LEARNED_HINT"])
        return
    end
    local index = ns.FindStepIndex(skill)
    if not index then
        ShowOnlyMessage(L["DONE"])
        return
    end
    ui.message:Hide()

    local step = ns.STEPS[index]
    ui.stepLabel:SetText(string.format(L["CURRENT_STEP"], step.min, step.max))
    ui.recipeIcon.texture:SetTexture((step.product and ns.GetItemIcon(step.product)) or ns.GetSpellIcon(step.spell) or QUESTION)
    ui.recipeName:SetText(ns.GetSpellName(step.spell) or L["LOADING"])
    ui.recipe.tipKind, ui.recipe.tipID = "spell", step.spell

    local mats, crafts = ns.MaterialsLeft(step, skill)
    ui.craftsLeft:SetText(string.format(L["CRAFTS_LEFT"], crafts))
    ui.stepBar:SetValue((math.max(skill, step.min) - step.min) / (step.max - step.min))

    local lines = {}
    if ns.KnowsRecipe(step.spell) or step.source == "known" then
        lines[1] = L["SOURCE_KNOWN"]
    elseif step.source == "trainer" then
        lines[1] = L["SOURCE_TRAINER"]
    else
        local recipe = step.recipeItem and (ns.GetItemName(step.recipeItem) or L["LOADING"]) or ""
        lines[1] = string.format(L["SOURCE_RECIPE"], recipe)
        local where = step.recipeItem and ns.RecipeSourceText(step.recipeItem)
        if where then
            lines[2] = where
        end
    end
    ui.source:SetText(table.concat(lines, "\n"))

    ui.tools:SetText(L["FIRE_TIP"])
    ui.tools:Show()
    local toolsHeight = ui.tools:GetStringHeight() + 6
    ui.stepCard:SetHeight(26 + 40 + 10 + 6 + 8 + ui.source:GetStringHeight() + toolsHeight + 12)
    ui.stepCard:Show()

    for i, row in ipairs(ui.matRows) do
        local mat = mats[i]
        if mat then
            FillMaterialRow(row, mat[1], mat[2])
        else
            row:Hide()
        end
    end
    local y = 26 + #mats * ROW_HEIGHT + 6
    -- Cost of what is still missing for this step, at the auction house.
    local cost, _, unknown = ns.MissingCost(mats)
    if cost > 0 then
        local text = string.format(L["MATERIALS_COST"], ns.Money(cost))
        if unknown > 0 then
            text = text .. " " .. string.format(L["COST_UNKNOWN"], unknown)
        end
        ui.costNote:ClearAllPoints()
        ui.costNote:SetPoint("TOPLEFT", 10, -y)
        ui.costNote:SetText(text)
        ui.costNote:Show()
        ns.RedrawText(ui.costNote)
        y = y + ui.costNote:GetStringHeight() + 8
    else
        ui.costNote:Hide()
    end
    local where = {}
    for _, mat in ipairs(mats) do
        local text = ns.MaterialSourceText(mat[1])
        if text then
            where[#where + 1] = string.format("- %s : %s", ns.GetItemName(mat[1]) or L["LOADING"], text)
        end
    end
    if #where > 0 then
        ui.whereNote:ClearAllPoints()
        ui.whereNote:SetPoint("TOPLEFT", 10, -y)
        ui.whereNote:SetText(L["WHERE_TITLE"] .. "\n" .. table.concat(where, "\n"))
        ui.whereNote:Show()
        y = y + ui.whereNote:GetStringHeight() + 8
    else
        ui.whereNote:Hide()
    end
    ui.matsCard:SetHeight(y + 2)
    ui.matsCard:Show()

    local nextStep = ns.STEPS[index + 1]
    if nextStep then
        local name = ns.GetSpellName(nextStep.spell) or L["LOADING"]
        ui.nextStep:SetText(string.format(L["NEXT_STEP"], nextStep.min, nextStep.max, name))
        ui.nextStep:Show()
    else
        ui.nextStep:Hide()
    end
end

----------------------------------------------------------------------
-- Shopping list page
----------------------------------------------------------------------

local function UpdateScrollThumb()
    local scroll, child = ui.scroll, ui.scrollChild
    local visible = scroll:GetHeight()
    local total = child:GetHeight()
    if total <= visible then
        ui.thumb:Hide()
        return
    end
    local trackHeight = visible
    local thumbHeight = math.max(24, trackHeight * visible / total)
    local maxScroll = total - visible
    local offset = (trackHeight - thumbHeight) * (scroll:GetVerticalScroll() / maxScroll)
    ui.thumb:SetHeight(thumbHeight)
    ui.thumb:ClearAllPoints()
    ui.thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 6, -offset)
    ui.thumb:Show()
end

local function ScrollBy(delta)
    local scroll = ui.scroll
    local maxScroll = math.max(0, ui.scrollChild:GetHeight() - scroll:GetHeight())
    local value = scroll:GetVerticalScroll() - delta * ROW_HEIGHT * 2
    scroll:SetVerticalScroll(math.max(0, math.min(value, maxScroll)))
    UpdateScrollThumb()
end

local function BuildShopPage()
    local page = ui.pages.shop
    local width = INNER

    ui.shopSummary = Text(page, "GameFontHighlight", C.text, width - 130)
    ui.shopSummary:SetPoint("TOPLEFT", 2, -4)

    ui.hideDone = FlatButton(page, 122, 22, "")
    ui.hideDone:SetPoint("TOPRIGHT", 0, 0)
    ui.hideDone:SetScript("OnClick", function()
        ns.db.hideDone = not ns.db.hideDone
        ns.Refresh()
    end)

    local list = Box(page, C.card, C.cardBorder)
    list:SetPoint("TOPLEFT", 0, -32)
    list:SetPoint("BOTTOMRIGHT", 0, 40)

    local scroll = CreateFrame("ScrollFrame", nil, list)
    scroll:SetPoint("TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", -10, 4)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        ScrollBy(delta)
    end)
    ui.scroll = scroll

    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(width - 18, 1)
    scroll:SetScrollChild(child)
    ui.scrollChild = child

    ui.thumb = list:CreateTexture(nil, "OVERLAY")
    ui.thumb:SetWidth(3)
    ui.thumb:SetColorTexture(unpack(C.skillBar))

    ui.shopRows = {}

    ui.shopEmpty = Text(child, "GameFontHighlight", C.muted, width - 30)
    ui.shopEmpty:SetPoint("TOPLEFT", 8, -10)

    ui.shopCost = Text(page, "GameFontHighlightSmall", C.text, width)
    ui.shopCost:SetPoint("BOTTOMLEFT", 2, 20)

    ui.bankNote = Text(page, "GameFontDisableSmall", C.muted, width)
    ui.bankNote:SetPoint("BOTTOMLEFT", 2, 2)
    ui.bankNote:SetText(L["BANK_NOTE"])
end

local function RefreshShopPage(skill)
    ui.hideDone.label:SetText(ns.db.hideDone and L["SHOW_ALL"] or L["HIDE_DONE"])

    local list = skill and ns.ShoppingList(skill) or {}
    local shown, doneCount = 0, 0

    local buyCount = 0
    for _, entry in ipairs(list) do
        local itemID, need, kind = entry[1], entry[2], entry[3]
        local done = kind ~= "craft" and ns.GetItemCount(itemID) >= need
        if kind ~= "craft" then
            buyCount = buyCount + 1
        end
        if done then
            doneCount = doneCount + 1
        end
        if not (done and ns.db.hideDone) then
            shown = shown + 1
            local row = ui.shopRows[shown]
            if not row then
                row = MaterialRow(ui.scrollChild, INNER - 18)
                row:SetPoint("TOPLEFT", 0, -(shown - 1) * ROW_HEIGHT)
                ui.shopRows[shown] = row
            end
            FillMaterialRow(row, itemID, need, kind)
        end
    end
    for i = shown + 1, #ui.shopRows do
        ui.shopRows[i]:Hide()
    end

    -- Nothing to hide while the profession isn't learned.
    ui.hideDone:SetShown(skill ~= nil)
    if not skill then
        ui.shopSummary:SetText(L["NOT_LEARNED"])
    elseif #list == 0 then
        ui.shopSummary:SetText(L["DONE"])
    else
        ui.shopSummary:SetText(string.format(L["SHOP_SUMMARY"], skill, doneCount, buyCount))
    end

    local cost, priced, unknown = ns.MissingCost(list)
    if not skill or #list == 0 or ns.db.showPrices == false then
        ui.shopCost:SetText("")
    elseif priced == 0 and unknown == 0 then
        ui.shopCost:SetText(L["SHOP_COST_NONE"])
    elseif priced == 0 then
        ui.shopCost:SetText(L["SHOP_COST_NO_PRICE"])
    else
        local text = string.format(L["SHOP_COST"], ns.Money(cost))
        if unknown > 0 then
            text = text .. " " .. string.format(L["COST_UNKNOWN"], unknown)
        end
        ui.shopCost:SetText(text)
    end
    ns.RedrawText(ui.shopCost)

    if shown == 0 then
        ui.shopEmpty:SetText(skill and L["SHOPPING_NOTHING"] or L["NOT_LEARNED_HINT"])
        ui.shopEmpty:Show()
    else
        ui.shopEmpty:Hide()
    end

    ui.scrollChild:SetHeight(math.max(1, shown * ROW_HEIGHT))
    ScrollBy(0)
end

----------------------------------------------------------------------
-- Dishes for you: the best dish for each useful stat at your level
----------------------------------------------------------------------

local DISH_GAP = 4

local function DishRow(parent, width)
    local row = CreateFrame("Frame", nil, parent)
    row:SetWidth(width)
    row:EnableMouse(true)

    local hover = row:CreateTexture(nil, "BACKGROUND")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.05)
    hover:Hide()

    row.icon = Icon(row, 30)
    row.icon:SetPoint("TOPLEFT", 4, -4)

    row.buff = Text(row, "GameFontNormalSmall", C.gold)
    row.buff:SetPoint("TOPRIGHT", -6, -5)
    row.buff:SetJustifyH("RIGHT")

    row.name = Text(row, "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, 0)
    row.name:SetPoint("RIGHT", row.buff, "LEFT", -8, 0)

    row.status = Text(row, "GameFontHighlightSmall", C.muted, width - 50)
    row.status:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -3)

    row.mats = Text(row, "GameFontDisableSmall", C.muted, width - 50)
    row.mats:SetPoint("TOPLEFT", row.status, "BOTTOMLEFT", 0, -2)

    row:SetScript("OnEnter", function(self)
        hover:Show()
        ShowTooltip(self)
    end)
    row:SetScript("OnLeave", function()
        hover:Hide()
        HideTooltip()
    end)
    return row
end

local function UpdateDishThumb()
    local scroll, child = ui.dScroll, ui.dChild
    local visible = scroll:GetHeight()
    local total = child:GetHeight()
    if total <= visible then
        ui.dThumb:Hide()
        return
    end
    local thumbHeight = math.max(24, visible * visible / total)
    local offset = (visible - thumbHeight) * (scroll:GetVerticalScroll() / (total - visible))
    ui.dThumb:SetHeight(thumbHeight)
    ui.dThumb:ClearAllPoints()
    ui.dThumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 6, -offset)
    ui.dThumb:Show()
end

local function DishScrollBy(delta)
    local scroll = ui.dScroll
    local maxScroll = math.max(0, ui.dChild:GetHeight() - scroll:GetHeight())
    local value = scroll:GetVerticalScroll() - delta * ROW_HEIGHT * 2
    scroll:SetVerticalScroll(math.max(0, math.min(value, maxScroll)))
    UpdateDishThumb()
end

BuildDishesPage = function()
    local page = ui.pages.dishes
    local width = INNER

    ui.dishSummary = Text(page, "GameFontHighlight", C.text, width - 130)
    ui.dishSummary:SetPoint("TOPLEFT", 2, -4)

    ui.allStats = FlatButton(page, 122, 22, "")
    ui.allStats:SetPoint("TOPRIGHT", 0, 0)
    ui.allStats:SetScript("OnClick", function()
        ns.db.allStats = not ns.db.allStats
        ns.Refresh()
    end)

    local list = Box(page, C.card, C.cardBorder)
    list:SetPoint("TOPLEFT", 0, -32)
    list:SetPoint("BOTTOMRIGHT", 0, 22)

    local scroll = CreateFrame("ScrollFrame", nil, list)
    scroll:SetPoint("TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", -10, 4)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        DishScrollBy(delta)
    end)
    ui.dScroll = scroll

    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(width - 18, 1)
    scroll:SetScrollChild(child)
    ui.dChild = child

    ui.dThumb = list:CreateTexture(nil, "OVERLAY")
    ui.dThumb:SetWidth(3)
    ui.dThumb:SetColorTexture(unpack(C.skillBar))

    ui.dishRows = {}

    ui.dishEmpty = Text(child, "GameFontHighlight", C.muted, width - 30)
    ui.dishEmpty:SetPoint("TOPLEFT", 8, -10)

    ui.dishNote = Text(page, "GameFontDisableSmall", C.muted, width)
    ui.dishNote:SetPoint("BOTTOMLEFT", 2, 2)
    ui.dishNote:SetText(L["DISHES_NOTE"])
end

local function MatsText(dish)
    local parts = {}
    for _, mat in ipairs(dish.mats) do
        local name = ns.GetItemName(mat[1]) or L["LOADING"]
        parts[#parts + 1] = mat[2] > 1 and string.format("%s x%d", name, mat[2]) or name
    end
    return string.format(L["DISH_MATS"], table.concat(parts, ", "))
end

local function StatusText(dish, skill, prefix)
    local status = ns.DishStatus(dish, skill)
    local text, color
    if status == "known" then
        text, color = L["DISH_KNOWN"], C.green
    elseif status == "learn" then
        text, color = string.format(L["DISH_LEARN"], ns.DishSourceText(dish)), C.gold
    else
        text, color = string.format(L["DISH_LATER"], dish.skill, ns.DishSourceText(dish)), C.muted
    end
    if prefix then
        text = prefix .. " " .. text
    end
    return text, color
end

RefreshDishesPage = function(skill)
    ui.allStats.label:SetText(ns.db.allStats and L["CLASS_STATS"] or L["ALL_STATS"])
    local level = UnitLevel("player") or 1
    local className = UnitClass("player") or ""
    ui.dishSummary:SetText(string.format(L["DISHES_SUMMARY"], level, className))

    local shown, y = 0, 0
    local function AddRow(dish, stat, prefix)
        shown = shown + 1
        local row = ui.dishRows[shown]
        if not row then
            row = DishRow(ui.dChild, INNER - 18)
            ui.dishRows[shown] = row
        end
        row.icon.texture:SetTexture(ns.GetItemIcon(dish.product) or QUESTION)
        row.name:SetText(ns.GetItemName(dish.product) or ns.GetSpellName(dish.spell) or L["LOADING"])
        row.tipKind, row.tipID = "item", dish.product
        row.buff:SetText(ns.DishBuffText(dish))
        local status, color = StatusText(dish, skill, prefix)
        row.status:SetText(status)
        row.status:SetTextColor(unpack(color))
        row.mats:SetText(MatsText(dish))
        local height = math.max(40, 6 + 14 + 3 + row.status:GetStringHeight() + 2 + row.mats:GetStringHeight() + 6)
        row:SetHeight(height)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        row:Show()
        y = y + height + DISH_GAP
    end

    local seen = {}
    for _, stat in ipairs(ns.DishStats(ns.db.allStats)) do
        local best, reach = ns.BestDish(stat, level, skill)
        if best and not seen[best] then
            seen[best] = true
            AddRow(best, stat)
            if reach and not seen[reach] then
                seen[reach] = true
                AddRow(reach, stat, L["DISH_MEANWHILE"])
            end
        end
    end
    for i = shown + 1, #ui.dishRows do
        ui.dishRows[i]:Hide()
    end
    if shown == 0 then
        ui.dishEmpty:SetText(L["DISHES_NONE"])
        ui.dishEmpty:Show()
    else
        ui.dishEmpty:Hide()
    end
    ui.dChild:SetHeight(math.max(1, y))
    DishScrollBy(0)
end

----------------------------------------------------------------------
-- Public functions
----------------------------------------------------------------------

function ns.CreateUI()
    if frame then
        return
    end
    BuildShell()
    BuildStepPage()
    BuildShopPage()
    BuildDishesPage()
    ns.BuildCampPage(ui.pages.camp, INNER)
    RestorePosition()
end

function ns.SelectTab(key)
    ns.db.tab = key
    for tabKey, tab in pairs(ui.tabs) do
        local on = tabKey == key
        tab.selected = on
        tab:SetBackdropColor(unpack(on and C.tabOn or C.tabOff))
        tab.label:SetTextColor(unpack(on and C.gold or C.muted))
        if on then
            tab.underline:Show()
            ui.pages[tabKey]:Show()
        else
            tab.underline:Hide()
            ui.pages[tabKey]:Hide()
        end
    end
    ns.Refresh()
end

function ns.ShowWindow(tab)
    ns.CreateUI()
    ns.db.shown = true
    frame:Show()
    ns.SelectTab(tab or ns.db.tab or "step")
end

-- Opens the window glued to the right of another frame (the profession
-- window), or where the player last moved it. Returns true if this call
-- opened it.
function ns.ShowNextTo(anchor)
    ns.CreateUI()
    if frame:IsShown() or not anchor then
        return false
    end
    frame:ClearAllPoints()
    if ns.db.position then
        -- The player has moved the window: open it where they left it.
        RestorePosition()
    else
        frame:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 6, 0)
    end
    frame:Show()
    ns.SelectTab(ns.db.tab or "step")
    return true
end

function ns.HideAutoOpened()
    if frame then
        frame:Hide()
        RestorePosition()
    end
end

function ns.IsWindowShown()
    return frame ~= nil and frame:IsShown()
end

-- Hidden for a while because the profession window shows another
-- profession. Returns true if the window was on screen.
function ns.SuspendWindow()
    if frame and frame:IsShown() then
        frame:Hide()
        return true
    end
    return false
end

-- Shown again where it was, after SuspendWindow.
function ns.ResumeWindow()
    if frame then
        frame:Show()
        ns.Refresh()
    end
end

function ns.HideWindow()
    if frame then
        frame:Hide()
    end
    ns.db.shown = false
end

function ns.ToggleWindow()
    if frame and frame:IsShown() then
        ns.HideWindow()
    else
        ns.ShowWindow()
    end
end

function ns.Refresh()
    if not frame or not frame:IsShown() then
        return
    end

    local skill, maxSkill = ns.GetProfessionSkill()

    if skill then
        ui.skillBar:SetMinMaxValues(0, math.max(maxSkill, 1))
        ui.skillBar:SetValue(skill)
        ui.skillText:SetText(string.format(L["SKILL"], skill, maxSkill))
    else
        ui.skillBar:SetMinMaxValues(0, 1)
        ui.skillBar:SetValue(0)
        ui.skillText:SetText(L["NOT_LEARNED"])
    end

    local rank = skill and ns.NextRankHint(skill, maxSkill)
    if rank then
        if rank.how then
            local book = rank.book and (ns.GetItemName(rank.book) or L["LOADING"]) or ""
            local where = rank.book and ns.SOURCES[rank.book] and ns.VendorText(ns.SOURCES[rank.book].vendors, 1) or ""
            ui.bannerText:SetText(string.format(L[rank.how], L[rank.key], book, where))
        else
            ui.bannerText:SetText(string.format(L["RANK_HINT"], L[rank.key], rank.level))
        end
    end
    PlaceTabs(rank ~= nil)

    if ns.db.tab == "camp" then
        ns.RefreshCampPage(skill)
    elseif ns.db.tab == "shop" then
        RefreshShopPage(skill)
    elseif ns.db.tab == "dishes" then
        RefreshDishesPage(skill)
    else
        RefreshStepPage(skill)
    end
end
