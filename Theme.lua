local addonName, ns = ...

----------------------------------------------------------------------
-- Look of the window: "Épices".
--
-- Colours, the window art (Media\Art: background; Media\Frame: border
-- and ornaments) and two bundled fonts (SIL Open Font License, see
-- Media\Fonts). If a font can't be loaded, the game's font is kept.
----------------------------------------------------------------------

local MEDIA = "Interface\\AddOns\\" .. addonName .. "\\Media\\"

ns.THEME = {
    name = "Épices",
    art = MEDIA .. "Art",
    frame = MEDIA .. "Frame",
    titleFont = MEDIA .. "Fonts\\Fraunces-Bold.ttf",
    bodyFont = MEDIA .. "Fonts\\Inter-Regular.ttf",
    titleScale = 1.02,
    bodyScale = 0.95,
    colors = {
        bg = { 0.431, 0.118, 0.047, 1.0 },
        border = { 0.243, 0.055, 0.016, 1.0 },
        header = { 0.0, 0.0, 0.0, 0 },
        card = { 0.0, 0.0, 0.0, 0.22 },
        cardBorder = { 0.949, 0.663, 0.231, 0.35 },
        banner = { 0.949, 0.663, 0.231, 0.18 },
        gold = { 1.0, 0.839, 0.541, 1.0 },
        sand = { 1.0, 0.839, 0.541, 1.0 },
        text = { 1.0, 0.945, 0.863, 1.0 },
        muted = { 0.941, 0.765, 0.604, 1.0 },
        green = { 0.784, 0.961, 0.604, 1.0 },
        red = { 1.0, 0.706, 0.627, 1.0 },
        barBg = { 0.0, 0.0, 0.0, 0.3 },
        skillBar = { 0.949, 0.663, 0.231, 1.0 },
        goalBar = { 0.949, 0.663, 0.231, 1.0 },
        goalDone = { 0.784, 0.961, 0.604, 1.0 },
        tabOn = { 0.639, 0.227, 0.078, 1.0 },
        tabOff = { 0.0, 0.0, 0.0, 0.2 },
        rowHover = { 1.0, 0.839, 0.541, 0.1 },
    },
}

-- Game font objects that become the title font; every other one
-- becomes the body font. Sizes follow the game's font objects.
local TITLE = {
    GameFontNormalHuge = true, GameFontNormalLarge = true, GameFontHighlightLarge = true,
    GameFontNormal = true, GameFontNormalSmall = true,
}

function ns.ThemeFont(fs, template)
    if not (fs and fs.GetFont and fs.SetFont) then
        return
    end
    local _, size, flags = fs:GetFont()
    if not size then
        return
    end
    local theme = ns.THEME
    local isTitle = TITLE[template]
    local path = isTitle and theme.titleFont or theme.bodyFont
    local scale = isTitle and theme.titleScale or theme.bodyScale
    local ok, done = pcall(fs.SetFont, fs, path, math.floor(size * scale + 0.5), flags or "")
    if not ok or done == false then
        if template then
            fs:SetFontObject(template)
        end
    end
end

local decorated = setmetatable({}, { __mode = "k" })

-- Puts the window art behind the content and the border over it.
function ns.ThemeDecorate(frame)
    if not frame or decorated[frame] then
        return
    end
    decorated[frame] = true
    if frame.SetBackdropColor then
        frame:SetBackdropColor(0, 0, 0, 0)
        frame:SetBackdropBorderColor(0, 0, 0, 0)
    end
    local art = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
    art:SetAllPoints()
    art:SetTexture(ns.THEME.art)
    local holder = CreateFrame("Frame", nil, frame)
    holder:SetAllPoints()
    holder:SetFrameLevel((frame:GetFrameLevel() or 1) + 40)
    if holder.EnableMouse then
        holder:EnableMouse(false)
    end
    local border = holder:CreateTexture(nil, "OVERLAY")
    border:SetAllPoints()
    border:SetTexture(ns.THEME.frame)
end
