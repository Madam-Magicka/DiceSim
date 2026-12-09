local DiceSim = _G.DiceSim

DiceSim.UITextures = {
    dropdownNormal = DiceSim.Theme.textures.dropdownNormal,
    dropdownDisabled = DiceSim.Theme.textures.dropdownNormal,
    dropdownHover = DiceSim.Theme.textures.dropdownHover,
    dropdownOpen = DiceSim.Theme.textures.dropdownOpen,
    dropdownPressed = DiceSim.Theme.textures.dropdownPressed,
    dropdownPressedHover = DiceSim.Theme.textures.dropdownPressedHover,
    output = DiceSim.Theme.textures.output,
    minus = DiceSim.Theme.textures.minus,
    minusPressed = DiceSim.Theme.textures.minusHover,
    plus = DiceSim.Theme.textures.plus,
    plusPressed = DiceSim.Theme.textures.plusHover,
}

function DiceSim:SetFieldTexture(field, state)
    if not field then
        return
    end

    local theme = self.Theme
    local isLeafItem = field.IsDropdownLeafItem
    local isDropdown = field.IsDropdownField or field.IsDropdownMenuRow or isLeafItem
    local texture = isLeafItem and theme.textures.dropdownItem or theme.textures.dropdownNormal
    local bg = theme.colors.controlBg
    local border = theme.colors.controlBorder

    if state == "disabled" then
        texture = isLeafItem and theme.textures.dropdownItem or theme.textures.dropdownNormal
        bg = theme.colors.insetBg
        border = theme.colors.insetBorder
    elseif state == "hover" then
        texture = isLeafItem and theme.textures.dropdownItem or theme.textures.dropdownHover
        bg = theme.colors.controlHover
        border = theme.colors.controlBorderHover
    elseif state == "open" then
        texture = isLeafItem and theme.textures.dropdownItem or theme.textures.dropdownOpen
        bg = theme.colors.controlHover
        border = theme.colors.accent
    elseif state == "pressed" then
        texture = isLeafItem and theme.textures.dropdownItem or theme.textures.dropdownPressed
        bg = theme.colors.controlPressed
        border = theme.colors.accent
    elseif state == "pressedhover" then
        texture = isLeafItem and theme.textures.dropdownItem or theme.textures.dropdownPressedHover
        bg = theme.colors.controlPressed
        border = theme.colors.controlBorderHover
    end

    if isDropdown then
        if field.BackgroundTexture then
            field.BackgroundTexture:SetTexture(theme.textures.solid)
            field.BackgroundTexture:SetVertexColor(unpack(bg))
            field.BackgroundTexture:SetAlpha(state == "hover" and isLeafItem and 0.92 or 1)
        end

        if field.SetBackdropColor then
            field:SetBackdropColor(unpack(bg))
            field:SetBackdropBorderColor(unpack(border))
        end

        return
    end

    if field.BackgroundTexture then
        self:ApplyTextureOrAtlas(field.BackgroundTexture, texture)
        if isLeafItem and state == "hover" then
            field.BackgroundTexture:SetVertexColor(unpack(theme.colors.controlBorderHover))
        else
            field.BackgroundTexture:SetVertexColor(1, 1, 1, 1)
        end
        field.BackgroundTexture:SetAlpha(1)
    elseif field.SetBackdropColor then
        field:SetBackdropColor(unpack(bg))
        field:SetBackdropBorderColor(unpack(border))
    end
end

local PLUS_BUTTON_TEXTURE = "Interface\\Buttons\\UI-PlusButton-Up"
local MINUS_BUTTON_TEXTURE = "Interface\\Buttons\\UI-MinusButton-Up"
local GetModernButtonSymbol
local DELVE_BUTTON_EXTRA_WIDTH = 8
local DELVE_BUTTON_MIN_WIDTH = 104
local DELVE_BUTTON_HEIGHT = 30
local DELVE_BUTTON_GLOW_EXTRA_WIDTH = 4
local DELVE_BUTTON_GLOW_HEIGHT = 34
local CUSTOM_BLUE_BUTTON = {
    normal = { 0.06, 0.18, 0.34, 0.90 },
    hover = { 0.10, 0.34, 0.62, 0.68 },
    pushed = { 0.03, 0.10, 0.22, 0.96 },
    disabled = { 0.04, 0.06, 0.09, 0.56 },
    edge = { 0.84, 0.68, 0.34, 0.72 },
    edgeLow = { 0.60, 0.48, 0.24, 0.58 },
}

local function SetTextureGroupShown(textures, shown)
    if type(textures) ~= "table" then
        return
    end

    for _, texture in ipairs(textures) do
        if shown then
            texture:Show()
        else
            texture:Hide()
        end
    end
end

local function CreateChamferedFill(button, layer, color, corner)
    local pieces = {}

    local center = button:CreateTexture(nil, layer)
    center:SetPoint("TOPLEFT", button, "TOPLEFT", corner, 0)
    center:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -corner, 0)
    center:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    table.insert(pieces, center)

    local top = button:CreateTexture(nil, layer)
    top:SetPoint("TOPLEFT", button, "TOPLEFT", corner, 0)
    top:SetPoint("TOPRIGHT", button, "TOPRIGHT", -corner, 0)
    top:SetHeight(corner)
    top:SetColorTexture(color[1] * 1.18, color[2] * 1.18, color[3] * 1.18, color[4] or 1)
    table.insert(pieces, top)

    local bottom = button:CreateTexture(nil, layer)
    bottom:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", corner, 0)
    bottom:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -corner, 0)
    bottom:SetHeight(corner)
    bottom:SetColorTexture(color[1] * 0.76, color[2] * 0.76, color[3] * 0.76, color[4] or 1)
    table.insert(pieces, bottom)

    local left = button:CreateTexture(nil, layer)
    left:SetPoint("TOPLEFT", button, "TOPLEFT", 0, -corner)
    left:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 0, corner)
    left:SetWidth(corner)
    left:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    table.insert(pieces, left)

    local right = button:CreateTexture(nil, layer)
    right:SetPoint("TOPRIGHT", button, "TOPRIGHT", 0, -corner)
    right:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, corner)
    right:SetWidth(corner)
    right:SetColorTexture(color[1] * 0.86, color[2] * 0.86, color[3] * 0.86, color[4] or 1)
    table.insert(pieces, right)

    return pieces
end

local function CreateChamferedLine(button, startPoint, startX, startY, endPoint, endX, endY, alpha)
    if not button.CreateLine then
        return
    end

    local line = button:CreateLine(nil, "BORDER")
    line:SetStartPoint(startPoint, button, startX, startY)
    line:SetEndPoint(endPoint, button, endX, endY)
    line:SetThickness(1)
    line:SetColorTexture(CUSTOM_BLUE_BUTTON.edge[1], CUSTOM_BLUE_BUTTON.edge[2], CUSTOM_BLUE_BUTTON.edge[3], alpha or CUSTOM_BLUE_BUTTON.edge[4])
end

local function SkinBlueChamferedButton(button, corner)
    if not button or button.DiceSimBlueButton then
        return
    end

    corner = corner or 6
    button.DiceSimBlueButton = true

    button.NormalFill = CreateChamferedFill(button, "BACKGROUND", CUSTOM_BLUE_BUTTON.normal, corner)
    button.HoverFill = CreateChamferedFill(button, "BORDER", CUSTOM_BLUE_BUTTON.hover, corner)
    SetTextureGroupShown(button.HoverFill, false)
    button.PushedFill = CreateChamferedFill(button, "BORDER", CUSTOM_BLUE_BUTTON.pushed, corner)
    SetTextureGroupShown(button.PushedFill, false)
    button.DisabledFill = CreateChamferedFill(button, "BORDER", CUSTOM_BLUE_BUTTON.disabled, corner)
    SetTextureGroupShown(button.DisabledFill, false)

    local top = button:CreateTexture(nil, "BORDER")
    top:SetPoint("TOPLEFT", button, "TOPLEFT", corner + 1, -1)
    top:SetPoint("TOPRIGHT", button, "TOPRIGHT", -(corner + 1), -1)
    top:SetHeight(1)
    top:SetColorTexture(unpack(CUSTOM_BLUE_BUTTON.edge))

    local bottom = button:CreateTexture(nil, "BORDER")
    bottom:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", corner + 1, 1)
    bottom:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -(corner + 1), 1)
    bottom:SetHeight(1)
    bottom:SetColorTexture(unpack(CUSTOM_BLUE_BUTTON.edgeLow))

    local left = button:CreateTexture(nil, "BORDER")
    left:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -(corner + 1))
    left:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 1, corner + 1)
    left:SetWidth(1)
    left:SetColorTexture(CUSTOM_BLUE_BUTTON.edgeLow[1], CUSTOM_BLUE_BUTTON.edgeLow[2], CUSTOM_BLUE_BUTTON.edgeLow[3], 0.52)

    local right = button:CreateTexture(nil, "BORDER")
    right:SetPoint("TOPRIGHT", button, "TOPRIGHT", -1, -(corner + 1))
    right:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, corner + 1)
    right:SetWidth(1)
    right:SetColorTexture(CUSTOM_BLUE_BUTTON.edgeLow[1], CUSTOM_BLUE_BUTTON.edgeLow[2], CUSTOM_BLUE_BUTTON.edgeLow[3], 0.52)

    CreateChamferedLine(button, "TOPLEFT", 1, -corner, "TOPLEFT", corner, -1, 0.72)
    CreateChamferedLine(button, "TOPRIGHT", -corner, -1, "TOPRIGHT", -1, -corner, 0.72)
    CreateChamferedLine(button, "BOTTOMLEFT", 1, corner, "BOTTOMLEFT", corner, 1, 0.58)
    CreateChamferedLine(button, "BOTTOMRIGHT", -corner, 1, "BOTTOMRIGHT", -1, corner, 0.58)

    button:HookScript("OnEnter", function(self)
        if self:IsEnabled() then
            SetTextureGroupShown(self.HoverFill, true)
        end
    end)
    button:HookScript("OnLeave", function(self)
        SetTextureGroupShown(self.HoverFill, false)
        SetTextureGroupShown(self.PushedFill, false)
    end)
    button:HookScript("OnMouseDown", function(self)
        if self:IsEnabled() then
            SetTextureGroupShown(self.PushedFill, true)
        end
    end)
    button:HookScript("OnMouseUp", function(self)
        SetTextureGroupShown(self.PushedFill, false)
    end)
    button:HookScript("OnDisable", function(self)
        SetTextureGroupShown(self.DisabledFill, true)
    end)
    button:HookScript("OnEnable", function(self)
        SetTextureGroupShown(self.DisabledFill, false)
    end)
end

local function GetTrayButtonAtlasSet(theme, icon, tooltip)
    if tooltip == "Exit" then
        return {
            normal = theme.textures.redExit,
            hover = theme.textures.redExit,
            pressed = theme.textures.redExitPressed,
            disabled = theme.textures.redExitDisabled,
        }
    end

    if tooltip == "Minimize" then
        local normal = DiceSim.IsForeverClient and theme.textures.redMiniCondense or theme.textures.redCondense
        local pressed = DiceSim.IsForeverClient and theme.textures.redMiniCondensePressed or theme.textures.redCondensePressed
        local disabled = DiceSim.IsForeverClient and theme.textures.redMiniCondenseDisabled or theme.textures.redCondenseDisabled
        return { normal = normal, hover = normal, pressed = pressed, disabled = disabled }
    end

    if tooltip == "Expand" or tooltip == "Fit Screen" then
        return {
            normal = theme.textures.redExpand,
            hover = theme.textures.redExpand,
            pressed = theme.textures.redExpandPressed,
            disabled = theme.textures.redExpandDisabled,
        }
    end

    if icon == PLUS_BUTTON_TEXTURE then
        return {
            normal = theme.textures.plus,
            hover = theme.textures.plusHover,
            pressed = theme.textures.plusHover,
            disabled = theme.textures.plusDisabled,
        }
    end

    if icon == MINUS_BUTTON_TEXTURE then
        return {
            normal = theme.textures.minus,
            hover = theme.textures.minusHover,
            pressed = theme.textures.minusHover,
            disabled = theme.textures.minusDisabled,
        }
    end

    return nil
end

local function GetTrayButtonSymbol(icon, tooltip)
    if tooltip == "Exit" or tooltip == "Remove" then
        return "x"
    end

    if tooltip == "Minimize" then
        return "minus"
    end

    if tooltip == "Expand" or tooltip == "Fit Screen" then
        return "expand"
    end

    if tooltip == "Settings" then
        return "gear"
    end

    return GetModernButtonSymbol(icon)
end

local function GetAzeriteControlAtlas(theme, tooltip)
    if tooltip == "Settings" then
        return theme.textures.toolSettings
    end
    if tooltip == "Exit" then
        return theme.textures.toolClose
    end
    if tooltip == "Minimize" then
        return theme.textures.toolCollapseWindow
    end
    if tooltip == "Expand" or tooltip == "Fit Screen" then
        return theme.textures.toolExternalWindow
    end
end

local function SetTrayButtonAtlasState(button, state)
    if not button.AtlasSet or not button.Icon then
        return false
    end

    local atlas = button.AtlasSet[state] or button.AtlasSet.normal
    DiceSim:ApplyTextureOrAtlas(button.Icon, atlas, false)
    button.Icon:SetVertexColor(1, 1, 1, 1)
    button.Icon:SetAlpha(1)
    if button.SyncIconHover then
        button:SyncIconHover()
    end
    return true
end

GetModernButtonSymbol = function(icon)
    if icon == PLUS_BUTTON_TEXTURE then
        return "plus"
    end

    if icon == MINUS_BUTTON_TEXTURE then
        return "minus"
    end

    return nil
end

local function SetTrayButtonIconColor(button, r, g, b, a)
    if button.AzeriteControl then
        return
    end
    if button.SymbolLines then
        for _, line in ipairs(button.SymbolLines) do
            line:SetVertexColor(r, g, b, a)
        end
        return
    end

    if button.Icon then
        button.Icon:SetVertexColor(r, g, b, a)
    end
end

local AZERITE_BUTTON_COLORS = {
    blue = { 0.08, 0.36, 0.62, 1 },
    gold = { 0.94, 0.66, 0.22, 1 },
    white = { 1.00, 0.97, 0.84, 1 },
    edge = { 0.62, 0.42, 0.17, 0.78 },
}

function DiceSim:SkinAzeriteControl(button)
    if not button or button.AzeriteControl then
        return
    end

    button.AzeriteControl = true
    local top = button:CreateTexture(nil, "BORDER")
    top:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -1)
    top:SetPoint("TOPRIGHT", button, "TOPRIGHT", -2, -1)
    top:SetHeight(1)
    top:SetColorTexture(1.00, 0.94, 0.72, 0.62)
    local bottom = button:CreateTexture(nil, "BORDER")
    bottom:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 2, 1)
    bottom:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 1)
    bottom:SetHeight(1)
    bottom:SetColorTexture(0.35, 0.20, 0.08, 0.9)
    local leftEdge = button:CreateTexture(nil, "BORDER")
    leftEdge:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -3)
    leftEdge:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 1, 3)
    leftEdge:SetWidth(1)
    leftEdge:SetColorTexture(unpack(AZERITE_BUTTON_COLORS.edge))
    local rightEdge = button:CreateTexture(nil, "BORDER")
    rightEdge:SetPoint("TOPRIGHT", button, "TOPRIGHT", -1, -3)
    rightEdge:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 3)
    rightEdge:SetWidth(1)
    rightEdge:SetColorTexture(unpack(AZERITE_BUTTON_COLORS.edge))
    button.AzeriteBorder = { top, bottom, leftEdge, rightEdge }
end

function DiceSim:SetAzeriteControlState(button, state)
    if not button or not button.AzeriteControl then
        return
    end
    for _, pulse in ipairs(button.AzeriteGoldPulses or {}) do
        if state == "hover" then
            if not pulse:IsPlaying() then
                pulse:Play()
            end
        else
            pulse:Stop()
        end
    end
    for _, glow in ipairs(button.SymbolGlows or {}) do
        glow:SetAlpha(state == "pressed" and 0.82 or 0)
    end
end

local LayoutTrayButtonIcon

local function ApplyAzeriteAtlasGradientIcon(button, atlas)
    button.IconAtlas = atlas
    button.Icon:SetAlpha(0)
    button.AzeriteGradientSlices = {}

    for index = 1, 3 do
        local texture = button:CreateTexture(nil, "ARTWORK")
        DiceSim:ApplyTextureOrAtlas(texture, atlas, false)
        local ulx, uly, llx, lly, urx, ury, lrx, lry = texture:GetTexCoord()
        local x0, x1 = (index - 1) / 3, index / 3
        local function mix(a, b, amount)
            return a + ((b - a) * amount)
        end
        texture:SetTexCoord(
            mix(ulx, urx, x0), mix(uly, ury, x0),
            mix(llx, lrx, x0), mix(lly, lry, x0),
            mix(ulx, urx, x1), mix(uly, ury, x1),
            mix(llx, lrx, x1), mix(lly, lry, x1)
        )
        local fromColor, toColor
        if index == 1 then
            fromColor, toColor = AZERITE_BUTTON_COLORS.blue, AZERITE_BUTTON_COLORS.gold
        elseif index == 2 then
            fromColor, toColor = AZERITE_BUTTON_COLORS.gold, { 0.98, 0.87, 0.62, 1 }
        else
            fromColor, toColor = { 0.98, 0.87, 0.62, 1 }, AZERITE_BUTTON_COLORS.white
        end
        texture:SetGradient("HORIZONTAL", CreateColor(unpack(fromColor)), CreateColor(unpack(toColor)))
        table.insert(button.AzeriteGradientSlices, texture)
    end
    LayoutTrayButtonIcon(button)
end

function DiceSim:ApplyAzeriteAtlasGradientIcon(button, atlas)
    return ApplyAzeriteAtlasGradientIcon(button, atlas)
end

local function GetTrayButtonOffset(button)
    local offsetX = button and button.IconOffsetX or 0
    local offsetY = button and button.IconOffsetY or 0

    local parent = button and button:GetParent()
    while parent do
        if parent.TrayButtonIconOffsetX ~= nil or parent.TrayButtonIconOffsetY ~= nil then
            offsetX = offsetX + (parent.TrayButtonIconOffsetX or 0)
            offsetY = offsetY + (parent.TrayButtonIconOffsetY or 0)
            break
        end
        parent = parent:GetParent()
    end

    return offsetX, offsetY
end

local function LayoutSymbolLine(button, line, width, height, x, y, rotation)
    if not line then
        return
    end
    line:ClearAllPoints()
    line:SetPoint("CENTER", button, "CENTER", x, y)
    line:SetSize(width, height)
    line:SetRotation(rotation or 0)
    line.AzeriteRotation = rotation or 0
end

local function SyncAzeriteSymbolGlows(button)
    for _, line in ipairs(button.SymbolLines or {}) do
        local glow = line.AzeriteGlow
        if glow then
            glow:ClearAllPoints()
            glow:SetPoint("CENTER", line, "CENTER")
            glow:SetSize(line:GetSize())
            glow:SetRotation(line.AzeriteRotation or 0)
        end
    end
end

LayoutTrayButtonIcon = function(button, offsetX, offsetY)
    local baseOffsetX, baseOffsetY = GetTrayButtonOffset(button)
    offsetX = (offsetX or 0) + baseOffsetX
    offsetY = (offsetY or 0) + baseOffsetY

    if button.AzeriteGradientSlices then
        local size = button.IconSize or DiceSim.Theme.sizes.icon
        local width = size / 3
        for index, slice in ipairs(button.AzeriteGradientSlices) do
            local x = offsetX - (size / 2) + ((index - 1) * width)
            slice:ClearAllPoints()
            slice:SetPoint("TOPLEFT", button, "CENTER", x, offsetY + (size / 2))
            slice:SetPoint("BOTTOMLEFT", button, "CENTER", x, offsetY - (size / 2))
            slice:SetWidth(index == 3 and (size - ((index - 1) * width)) or width)
        end
        if button.Icon then
            button.Icon:ClearAllPoints()
            button.Icon:SetPoint("CENTER", button, "CENTER", offsetX, offsetY)
            button.Icon:SetSize(size, size)
        end
        SyncAzeriteSymbolGlows(button)
        return
    end

    if button.SymbolLines then
        local size = button.IconSize or DiceSim.Theme.sizes.icon
        local lineLength = math.max(12, math.floor(size * 0.72))
        local lineThickness = math.max(2, math.floor(size * 0.12))

        if button.SymbolSegments then
            for _, segment in ipairs(button.SymbolSegments) do
                local x1, y1 = segment.x1 * size, segment.y1 * size
                local x2, y2 = segment.x2 * size, segment.y2 * size
                local dx, dy = x2 - x1, y2 - y1
                LayoutSymbolLine(button, segment.texture, math.sqrt(dx * dx + dy * dy), math.max(1.5, size * 0.085), offsetX + (x1 + x2) / 2, offsetY + (y1 + y2) / 2, math.atan2(dy, dx))
            end
            SyncAzeriteSymbolGlows(button)
            return
        end

        if button.SymbolHorizontal then
            LayoutSymbolLine(button, button.SymbolHorizontal, lineLength, lineThickness, offsetX, offsetY)
        end

        if button.SymbolVertical then
            LayoutSymbolLine(button, button.SymbolVertical, lineThickness, lineLength, offsetX, offsetY)
        end

        if button.SymbolSlashA then
            LayoutSymbolLine(button, button.SymbolSlashA, lineLength, lineThickness, offsetX, offsetY, 0.785398)
        end

        if button.SymbolSlashB then
            LayoutSymbolLine(button, button.SymbolSlashB, lineLength, lineThickness, offsetX, offsetY, -0.785398)
        end

        if button.SymbolArrowA then
            LayoutSymbolLine(button, button.SymbolArrowA, lineLength * 0.55, lineThickness, offsetX - math.floor(size * 0.11), offsetY - math.floor(size * 0.11), 0.785398)
        end

        if button.SymbolArrowB then
            LayoutSymbolLine(button, button.SymbolArrowB, lineLength * 0.55, lineThickness, offsetX + math.floor(size * 0.11), offsetY + math.floor(size * 0.11), 0.785398)
        end
        SyncAzeriteSymbolGlows(button)
        return
    end

    if button.Icon then
        button.Icon:ClearAllPoints()
        button.Icon:SetPoint("CENTER", offsetX, offsetY)
        local size = button.IconSize or DiceSim.Theme.sizes.icon
        local scale = button.IconScale or 1
        button.Icon:SetSize(size * scale, size * scale)
    end
end

local function CreateAzeriteIconGlow(button)
    if not button.AzeriteControl or (not button.SymbolLines and not button.IconAtlas) then
        return
    end

    local pulse = button:CreateAnimationGroup()
    pulse:SetLooping("REPEAT")
    button.AzeriteGoldPulses = { pulse }
    button.SymbolGlows = {}

    local function addPulseTarget(glow)
        local brighten = pulse:CreateAnimation("Alpha")
        brighten:SetTarget(glow)
        brighten:SetFromAlpha(0.06)
        brighten:SetToAlpha(0.92)
        brighten:SetDuration(0.48)
        brighten:SetOrder(1)
        local fade = pulse:CreateAnimation("Alpha")
        fade:SetTarget(glow)
        fade:SetFromAlpha(0.92)
        fade:SetToAlpha(0.06)
        fade:SetDuration(0.62)
        fade:SetOrder(2)
    end

    if button.IconAtlas and button.Icon then
        local glow = button:CreateTexture(nil, "OVERLAY")
        DiceSim:ApplyTextureOrAtlas(glow, button.IconAtlas, false)
        glow:SetAllPoints(button.Icon)
        glow:SetVertexColor(unpack(AZERITE_BUTTON_COLORS.gold))
        glow:SetBlendMode("ADD")
        glow:SetAlpha(0)
        button.IconGlow = glow
        table.insert(button.SymbolGlows, glow)
        addPulseTarget(glow)
    end

    for _, line in ipairs(button.SymbolLines or {}) do
        local glow = button:CreateTexture(nil, "OVERLAY")
        glow:SetTexture(DiceSim.Theme.textures.solid)
        glow:SetVertexColor(unpack(AZERITE_BUTTON_COLORS.gold))
        glow:SetBlendMode("ADD")
        glow:SetAlpha(0)
        line.AzeriteGlow = glow
        table.insert(button.SymbolGlows, glow)
        addPulseTarget(glow)
    end

    LayoutTrayButtonIcon(button)
end

function DiceSim:CreateAzeriteIconGlow(button)
    return CreateAzeriteIconGlow(button)
end

local function SetTrayButtonIconSize(button, size)
    button.IconSize = size
    LayoutTrayButtonIcon(button)
    if button.HoverTexture then
        button.HoverTexture:SetSize(size, size)
    end
end

function DiceSim:CreateTrayButton(parent, name, icon, tooltip)
    local theme = self.Theme
    local button = CreateFrame("Button", name, parent, "BackdropTemplate")
    button:SetSize(theme.sizes.iconButton, theme.sizes.iconButton)
    button:SetBackdrop(nil)
    button.SetIconSize = SetTrayButtonIconSize

    local texture = button:CreateTexture(nil, "ARTWORK")
    texture:SetPoint("CENTER")
    texture:SetSize(theme.sizes.icon, theme.sizes.icon)
    button.Icon = texture
    button.IconSize = theme.sizes.icon

    local isWindowControl = tooltip == "Exit" or tooltip == "Minimize" or tooltip == "Expand" or tooltip == "Fit Screen" or tooltip == "Settings"
    if isWindowControl and tooltip ~= "Settings" then
        button:SetHighlightAtlas(theme.textures.redButtonHighlight, "ADD")
        button.HasNativeHoverHighlight = true
    end
    local azeriteControl = false
    local atlasSet
    if not azeriteControl then
        atlasSet = GetTrayButtonAtlasSet(theme, icon, tooltip)
    end
    local symbol = not azeriteControl and not atlasSet and GetTrayButtonSymbol(icon, tooltip)
    if tooltip == "Settings" then
        symbol = nil
    end
    if azeriteControl then
        self:SkinAzeriteControl(button)
        local iconAtlas = GetAzeriteControlAtlas(theme, tooltip)
        ApplyAzeriteAtlasGradientIcon(button, iconAtlas)
    end

    if azeriteControl then
        -- The white atlas supplies the icon shape; the code-built slices color it.
    elseif atlasSet then
        button.AtlasSet = atlasSet
        SetTrayButtonAtlasState(button, "normal")
    elseif symbol then
        texture:SetTexture(theme.textures.solid)
        texture:SetAlpha(0)

        button.SymbolLines = {}

        local function createSymbolLine(index)
            local line = button:CreateTexture(nil, "ARTWORK")
            line:SetTexture(theme.textures.solid)
            local fromColor, toColor
            if index % 2 == 1 then
                fromColor, toColor = AZERITE_BUTTON_COLORS.blue, AZERITE_BUTTON_COLORS.gold
            else
                fromColor, toColor = AZERITE_BUTTON_COLORS.gold, AZERITE_BUTTON_COLORS.white
            end
            line:SetGradient("HORIZONTAL", CreateColor(unpack(fromColor)), CreateColor(unpack(toColor)))
            table.insert(button.SymbolLines, line)
            return line
        end

        if symbol == "plus" or symbol == "minus" then
            local horizontal = createSymbolLine(1)
            button.SymbolHorizontal = horizontal
        end

        if symbol == "plus" then
            local vertical = createSymbolLine(2)
            button.SymbolVertical = vertical
        end

        if symbol == "x" then
            local slashA = createSymbolLine(1)
            local slashB = createSymbolLine(2)
            button.SymbolSlashA = slashA
            button.SymbolSlashB = slashB
        end

        if symbol == "expand" then
            local arrowA = createSymbolLine(1)
            local arrowB = createSymbolLine(2)
            button.SymbolArrowA = arrowA
            button.SymbolArrowB = arrowB
        end

        if symbol == "gear" then
            button.SymbolSegments = {}
            local function addSegment(x1, y1, x2, y2)
                local line = createSymbolLine(#button.SymbolLines + 1)
                table.insert(button.SymbolSegments, {
                    texture = line,
                    x1 = x1,
                    y1 = y1,
                    x2 = x2,
                    y2 = y2,
                })
            end
            for index = 0, 7 do
                local angleA = index * math.pi / 4
                local angleB = (index + 1) * math.pi / 4
                addSegment(math.cos(angleA) * 0.32, math.sin(angleA) * 0.32, math.cos(angleB) * 0.32, math.sin(angleB) * 0.32)
                addSegment(math.cos(angleA) * 0.17, math.sin(angleA) * 0.17, math.cos(angleB) * 0.17, math.sin(angleB) * 0.17)
                addSegment(math.cos(angleA) * 0.34, math.sin(angleA) * 0.34, math.cos(angleA) * 0.49, math.sin(angleA) * 0.49)
            end
        end

        LayoutTrayButtonIcon(button)
    else
        if type(icon) == "string" and not string.find(icon, "\\", 1, true) and not string.find(icon, "/", 1, true) then
            button.IconAtlas = icon
        end
        self:ApplyTextureOrAtlas(texture, icon)
    end

    LayoutTrayButtonIcon(button)
    if azeriteControl then
        CreateAzeriteIconGlow(button)
    end

    local hover = button:CreateTexture(nil, "ARTWORK", nil, -1)
    hover:SetPoint("CENTER", texture, "CENTER", 1, -1)
    hover:SetSize(theme.sizes.icon, theme.sizes.icon)
    hover:SetTexture(texture:GetTexture())
    hover:SetTexCoord(texture:GetTexCoord())
    hover:SetVertexColor(0.12, 0.08, 0.04, 1)
    hover:SetAlpha(0)
    button.HoverTexture = hover
    button.SyncIconHover = function(self)
        if self.IconAtlas then
            DiceSim:ApplyTextureOrAtlas(self.HoverTexture, self.IconAtlas, false)
        elseif self.Icon.GetAtlas then
            local atlas = self.Icon:GetAtlas()
            if atlas then
                DiceSim:ApplyTextureOrAtlas(self.HoverTexture, atlas, false)
            else
                self.HoverTexture:SetTexture(self.Icon:GetTexture())
                self.HoverTexture:SetTexCoord(self.Icon:GetTexCoord())
            end
        else
            self.HoverTexture:SetTexture(self.Icon:GetTexture())
            self.HoverTexture:SetTexCoord(self.Icon:GetTexCoord())
        end
        self.HoverTexture:SetVertexColor(0.12, 0.08, 0.04, 1)
    end
    button:SyncIconHover()
    button:SetScript("OnEnter", function(self)
        if not self.IsAssetButton then
            if self.AzeriteControl then
                DiceSim:SetAzeriteControlState(self, "hover")
            elseif not SetTrayButtonAtlasState(self, "hover") then
                if not self.SymbolLines then
                    self.HoverTexture:SetAlpha(0.42)
                end
                SetTrayButtonIconColor(self, unpack(theme.colors.accent))
            elseif self.UseGoldHoverTint then
                SetTrayButtonIconColor(self, unpack(theme.colors.accent))
            end
        end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(tooltip)
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function(self)
        if not self.IsAssetButton then
            self.HoverTexture:SetAlpha(0)
            if self.AzeriteControl then
                DiceSim:SetAzeriteControlState(self, "normal")
            elseif not SetTrayButtonAtlasState(self, self.IsAtlasActive and "active" or "normal") then
                SetTrayButtonIconColor(self, 1, 1, 1, 1)
            end
            if self.UseGoldHoverTint then
                SetTrayButtonIconColor(self, 1, 1, 1, 1)
            end
            self.IconScale = 1
            LayoutTrayButtonIcon(self)
        end
        GameTooltip:Hide()
    end)

    button:SetScript("OnMouseDown", function(self)
        if self.IsAssetButton then
            return
        end

        if self.AzeriteControl then
            DiceSim:SetAzeriteControlState(self, "pressed")
            LayoutTrayButtonIcon(self, 1, -1)
        elseif not SetTrayButtonAtlasState(self, "pressed") then
            LayoutTrayButtonIcon(self, 1, -1)
            if not self.SymbolLines then
                self.HoverTexture:SetAlpha(0.62)
            end
        else
            if self.UseGoldHoverTint then
                SetTrayButtonIconColor(self, unpack(theme.colors.accent))
            end
            if self.ShrinkOnPress then
                self.IconScale = 0.92
                LayoutTrayButtonIcon(self, 1, -1)
            end
        end
    end)

    button:SetScript("OnMouseUp", function(self)
        if self.IsAssetButton then
            return
        end

        if self.AzeriteControl then
            LayoutTrayButtonIcon(self)
            DiceSim:SetAzeriteControlState(self, self:IsMouseOver() and "hover" or "normal")
        elseif not SetTrayButtonAtlasState(self, self:IsMouseOver() and "hover" or (self.IsAtlasActive and "active" or "normal")) then
            LayoutTrayButtonIcon(self)
            if not self.SymbolLines then
                self.HoverTexture:SetAlpha(0.42)
            end
        else
            self.IconScale = 1
            LayoutTrayButtonIcon(self)
            if self.UseGoldHoverTint then
                if self:IsMouseOver() then
                    SetTrayButtonIconColor(self, unpack(theme.colors.accent))
                else
                    SetTrayButtonIconColor(self, 1, 1, 1, 1)
                end
            end
        end
    end)

    button:HookScript("OnSizeChanged", function(self, width, height)
        if self.HoverTexture then
            local iconSize = self.IconSize or theme.sizes.icon
            self.HoverTexture:SetSize(iconSize, iconSize)
        end
        LayoutTrayButtonIcon(self)
    end)
    button:HookScript("OnDisable", function(self)
        SetTrayButtonAtlasState(self, "disabled")
        if self.HoverTexture then
            self.HoverTexture:SetAlpha(0)
        end
        self.IconScale = 1
        LayoutTrayButtonIcon(self)
    end)
    button:HookScript("OnEnable", function(self)
        SetTrayButtonAtlasState(self, self.IsAtlasActive and "active" or "normal")
    end)

    return button
end

function DiceSim:CreateEditButton(parent, name, size)
    size = size or self.Theme.sizes.smallIconButton
    local button = self:CreateTrayButton(parent, name, self.EditIcon, "Edit")
    button:SetSize(size, size)
    SetTrayButtonIconSize(button, math.max(16, size - 8))
    if button.HoverTexture then
        button.HoverTexture:SetSize(size - 4, size - 4)
    end
    return button
end

function DiceSim:CreateContainerInfoButton(parent, tooltip)
    if parent.InfoButton then
        return parent.InfoButton
    end

    local button = self:CreateTrayButton(parent, nil, self.Theme.textures.info, tooltip or "Information")
    local buttonSize = self.Theme.sizes.smallIconButton + 8
    local iconSize = self.Theme.sizes.smallIcon + 8
    button:SetSize(buttonSize, buttonSize)
    SetTrayButtonIconSize(button, iconSize)
    if button.HoverTexture then
        button.HoverTexture:SetSize(buttonSize - 4, buttonSize - 4)
    end
    button:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, -10)
    parent.InfoButton = button
    return button
end

function DiceSim:WireCloseButton(button, onClose)
    button:SetFrameLevel(button:GetParent():GetFrameLevel() + 30)
    button:SetScript("OnMouseDown", function(_, mouseButton)
        if mouseButton == "LeftButton" then
            DiceSim:SetAzeriteControlState(button, "pressed")
            onClose()
        end
    end)
    button:SetScript("OnClick", nil)
end

function DiceSim:CreateTray(parent, name, width, height)
    local tray = CreateFrame("Frame", name, parent, "BackdropTemplate")
    tray:SetSize(width, height)
    tray:SetBackdrop(nil)
    return tray
end

function DiceSim:CreatePanelButton(parent, text)
    local theme = self.Theme
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(110, theme.sizes.textButtonHeight)
    button:SetBackdrop(nil)

    SkinBlueChamferedButton(button, 6)

    local label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.Label = label

    if label then
        label:ClearAllPoints()
        label:SetPoint("LEFT", button, "LEFT", 8, 0)
        label:SetPoint("RIGHT", button, "RIGHT", -8, 0)
        label:SetHeight(18)
        label:SetJustifyH("CENTER")
        label:SetJustifyV("MIDDLE")
        label:SetWordWrap(false)
        label:SetText(text or "")
        self:SetFontColor(label, theme.colors.text)
    end

    button.SetText = function(self, value)
        if self.Label then
            self.Label:SetText(value or "")
        end
    end

    button:HookScript("OnDisable", function(self)
        if self.Label then
            self.Label:SetAlpha(0.65)
        end
    end)
    button:HookScript("OnEnable", function(self)
        if self.Label then
            self.Label:SetAlpha(1)
        end
    end)

    button:HookScript("OnSizeChanged", function(self)
        if self.Label then
            self.Label:ClearAllPoints()
            self.Label:SetPoint("LEFT", self, "LEFT", 8, 0)
            self.Label:SetPoint("RIGHT", self, "RIGHT", -8, 0)
            self.Label:SetHeight(18)
            self.Label:SetJustifyH("CENTER")
            self.Label:SetJustifyV("MIDDLE")
            self.Label:SetWordWrap(false)
        end
    end)

    return button
end

function DiceSim:FitPanelButtonLabel(button)
    local label = button and button.Label or button and button.GetFontString and button:GetFontString()
    if not label then
        return
    end

    label:ClearAllPoints()
    label:SetPoint("LEFT", button, "LEFT", 8, 0)
    label:SetPoint("RIGHT", button, "RIGHT", -8, 0)
    label:SetHeight(18)
    label:SetJustifyH("CENTER")
    label:SetJustifyV("MIDDLE")
    label:SetWordWrap(false)
end

function DiceSim:CreatePanel(parent, name, width, height)
    local theme = self.Theme
    local panel = CreateFrame("Frame", name, parent, "BackdropTemplate")
    panel:SetSize(width, height)
    panel:SetFrameLevel(parent:GetFrameLevel() + 12)
    panel:SetFrameStrata("DIALOG")
    panel:Hide()
    panel:SetClipsChildren(true)
    panel:SetBackdrop({
        bgFile = theme.textures.solid,
        insets = { left = 7, right = 7, top = 7, bottom = 7 },
    })
    panel:SetBackdropColor(theme.colors.panelBg[1], theme.colors.panelBg[2], theme.colors.panelBg[3], 0.76)
    panel.NineSliceBorder = self:CreateNineSliceBorder(panel, "OVERLAY")
    panel:HookScript("OnShow", function(self)
        if DiceSim.ApplyFontScaleToFrame then
            DiceSim:ApplyFontScaleToFrame(self)
        end
    end)

    local backgroundArt = panel:CreateTexture(nil, "BORDER")
    backgroundArt:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -8)
    backgroundArt:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -8, 8)
    backgroundArt:SetAlpha(0.46)
    backgroundArt:SetHorizTile(false)
    backgroundArt:SetVertTile(false)
    self:ApplyTextureOrAtlas(backgroundArt, theme.textures.genericPanelBg)
    panel.BackgroundArt = backgroundArt

    self:MakeWindowInteractive(panel, {
        minWidth = width,
        minHeight = height,
        maxWidth = 900,
        maxHeight = 800,
    })
    panel:HookScript("OnSizeChanged", function(self, panelWidth, panelHeight)
        if self.LayoutContent then
            self:LayoutContent(panelWidth, panelHeight)
        end
    end)
    self:CreateContainerInfoButton(panel)
    panel.InfoButton:SetScript("OnClick", function()
        DiceSim:OpenTutorial(panel.TutorialKey or "general")
    end)
    return panel
end

function DiceSim:CreateLabel(parent, text)
    local label = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    label:SetText(text)
    self:SetFontColor(label, self.Theme.colors.text)
    return label
end

function DiceSim:CreateBox(parent, height)
    local theme = self.Theme
    local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    box:SetHeight(height)
    self:ApplyBackdrop(box, theme.colors.insetBg, theme.colors.insetBorder, 1)
    return box
end

function DiceSim:CreateField(parent, text)
    local theme = self.Theme
    local field = CreateFrame("Button", nil, parent, "BackdropTemplate")
    field:SetHeight(theme.sizes.fieldHeight)
    field:SetBackdrop(nil)

    local background = field:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(field)
    field.BackgroundTexture = background
    self:SetFieldTexture(field, "normal")

    local label = field:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("LEFT", field, "LEFT", 10, 0)
    label:SetPoint("RIGHT", field, "RIGHT", -10, 0)
    label:SetJustifyH("LEFT")
    label:SetJustifyV("MIDDLE")
    label:SetWordWrap(false)
    label:SetText(text or "")
    self:SetFontColor(label, theme.colors.text)
    field.Label = label

    return field
end

function DiceSim:CreateDropdownField(parent, text, options, onSelect)
    local field = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    field:SetHeight(self.Theme.sizes.fieldHeight)
    field.Value = text
    field.Options = options or {}
    field.OnSelect = onSelect
    field.InitialText = text or ""
    field.IsDropdownField = true
    field:SetDefaultText(field.InitialText)

    field.Label = {}
    function field.Label:SetText(value)
        field:SetText(value or "")
    end
    function field.Label:GetText()
        return field:GetText()
    end

    local function SelectOption(option, label, value)
        field.Value = value
        field.SelectedOption = option
        field:SetText(label or "")
        if field.OnSelect then
            field.OnSelect(value, option)
        end
    end

    local function AddMenuOptions(description, optionList)
        for _, option in ipairs(optionList or {}) do
            local label = type(option) == "table" and (option.label or option.value) or option
            local value = type(option) == "table" and option.value or option
            if value == nil then
                value = label
            end
            local children = type(option) == "table" and option.children or nil

            if children then
                local branch = description:CreateButton(label or "")
                AddMenuOptions(branch, children)
            else
                local selectedOption = option
                local selectedLabel = label
                local selectedValue = value
                description:CreateRadio(selectedLabel or "", function()
                    return field.Value == selectedValue
                end, function()
                    SelectOption(selectedOption, selectedLabel, selectedValue)
                end)
            end
        end
    end

    field:SetupMenu(function(_, rootDescription)
        if field.RefreshOptions then
            field.Options = field.RefreshOptions() or {}
        end
        rootDescription:SetTag("DICESIM_DROPDOWN")
        AddMenuOptions(rootDescription, field.Options)
    end)

    return field
end
local function CreateBlizzardSearchStyledInput(DiceSim, parent, width, height, multiLine)
    local input = CreateFrame("EditBox", nil, parent, "SearchBoxNineSliceTemplate")
    input:SetSize(width, height)
    input:SetAutoFocus(false)
    input:SetMultiLine(multiLine and true or false)
    input:SetTextInsets(10, 10, 0, 0)
    input:SetTextColor(unpack(DiceSim.Theme.colors.text))

    if input.searchIcon then
        input.searchIcon:Hide()
    end
    if input.clearButton then
        input.clearButton:Hide()
    end
    if input.Instructions then
        input.Instructions:SetText("")
        input.Instructions:Hide()
    end
    if input.Background then
        input.Background:SetVertexColor(1, 1, 1, 1)
    end

    input:HookScript("OnEditFocusGained", function(editBox)
        if editBox.Background then
            editBox.Background:SetVertexColor(1, 0.90, 0.70, 1)
        end
        if editBox.clearButton then
            editBox.clearButton:Hide()
        end
    end)
    input:HookScript("OnEditFocusLost", function(editBox)
        if editBox.Background then
            editBox.Background:SetVertexColor(1, 1, 1, 1)
        end
        if editBox.clearButton then
            editBox.clearButton:Hide()
        end
    end)
    input:HookScript("OnTextChanged", function(editBox)
        if editBox.clearButton then
            editBox.clearButton:Hide()
        end
    end)

    return input
end

function DiceSim:CreateInputBox(parent, width, height)
    local input = CreateBlizzardSearchStyledInput(self, parent, width, height, false)
    input:SetNumeric(false)
    input:SetMaxLetters(32)
    input:SetJustifyH("CENTER")
    input:SetFontObject(GameFontHighlight)
    input:SetText("0")
    input:SetScript("OnEscapePressed", input.ClearFocus)
    return input
end

function DiceSim:SetInputPlaceholder(input, text)
    if not input then
        return
    end

    if input.Instructions then
        local placeholder = input.Instructions
        placeholder:ClearAllPoints()
        placeholder:SetPoint("LEFT", input, "LEFT", 10, 0)
        placeholder:SetPoint("RIGHT", input, "RIGHT", -10, 0)
        placeholder:SetJustifyH("LEFT")
        placeholder:SetText(text or "")
        self:SetFontColor(placeholder, self.Theme.colors.textMuted)
        input.Placeholder = placeholder

        input:HookScript("OnTextChanged", function(self)
            self.Placeholder:SetShown((self:GetText() or "") == "")
        end)
        placeholder:SetShown((input:GetText() or "") == "")
        return
    end

    local placeholder = input:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    placeholder:SetPoint("LEFT", input, "LEFT", 8, 0)
    placeholder:SetPoint("RIGHT", input, "RIGHT", -8, 0)
    placeholder:SetJustifyH("LEFT")
    placeholder:SetText(text or "")
    self:SetFontColor(placeholder, self.Theme.colors.textMuted)
    input.Placeholder = placeholder

    input:HookScript("OnTextChanged", function(self)
        if self.Placeholder then
            self.Placeholder:SetShown((self:GetText() or "") == "")
        end
    end)
    placeholder:SetShown((input:GetText() or "") == "")
end

function DiceSim:CreateTextInputBox(parent, width, height, maxLetters, multiLine)
    local theme = self.Theme
    local input = CreateBlizzardSearchStyledInput(self, parent, width, height, multiLine)
    input:SetSize(width, height)
    input:SetAutoFocus(false)
    input:SetMaxLetters(maxLetters or 64)
    input:SetFontObject(multiLine and GameFontHighlightSmall or GameFontHighlight)
    input:SetTextColor(unpack(theme.colors.text))
    input:SetText("")
    if multiLine then
        input:SetScript("OnEnterPressed", nil)
    end
    return input
end

function DiceSim:CreateDivider(parent)
    local divider = CreateFrame("Frame", nil, parent)
    divider:SetSize(180, 10)
    return divider
end

function DiceSim:CreateScrollBox(parent)
    local border = self:CreateBox(parent, 120)

    local scrollFrame = CreateFrame("ScrollFrame", nil, border, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", border, "TOPLEFT", 8, -8)
    scrollFrame:SetPoint("BOTTOMRIGHT", border, "BOTTOMRIGHT", -28, 8)
    self:ApplyScrollBarSkin(scrollFrame)

    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(1, 1)
    scrollFrame:SetScrollChild(content)

    border.ScrollFrame = scrollFrame
    border.Content = content
    return border
end

function DiceSim:ApplyScrollBarSkin(scrollFrame)
    local scrollBar = scrollFrame and (scrollFrame.ScrollBar or scrollFrame.Scrollbar)

    if not scrollBar then
        return
    end

    local theme = self.Theme
    local thumb = scrollBar.GetThumbTexture and scrollBar:GetThumbTexture()

    if scrollBar.SetWidth then
        scrollBar:SetWidth(theme.sizes.scrollbarWidth)
    end

    if thumb then
        if not self:ApplyTextureOrAtlas(thumb, theme.textures.scrollbarThumb, true) then
            self:ApplyTextureOrAtlas(thumb, theme.textures.scrollbarThumbFallback, true)
        end
        thumb:SetSize(theme.sizes.scrollbarThumbWidth, theme.sizes.scrollbarThumbHeight)
        thumb:SetVertexColor(1, 1, 1, 1)
        thumb:SetAlpha(0.95)
    end

    local upButton = scrollBar.ScrollUpButton or scrollBar.UpButton or scrollFrame.ScrollBarScrollUpButton
    local downButton = scrollBar.ScrollDownButton or scrollBar.DownButton or scrollFrame.ScrollBarScrollDownButton

    local function SkinArrowButton(button, atlas, fallbackAtlas)
        if not button then
            return
        end

        if button.SetSize then
            button:SetSize(theme.sizes.scrollbarArrow, theme.sizes.scrollbarArrow)
        end

        local normal = button.GetNormalTexture and button:GetNormalTexture()
        local pushed = button.GetPushedTexture and button:GetPushedTexture()
        local highlight = button.GetHighlightTexture and button:GetHighlightTexture()
        local disabled = button.GetDisabledTexture and button:GetDisabledTexture()

        if normal then
            if not DiceSim:ApplyTextureOrAtlas(normal, atlas, true) then
                DiceSim:ApplyTextureOrAtlas(normal, fallbackAtlas, true)
            end
            normal:SetVertexColor(1, 1, 1, 1)
        end

        if pushed then
            if not DiceSim:ApplyTextureOrAtlas(pushed, atlas, true) then
                DiceSim:ApplyTextureOrAtlas(pushed, fallbackAtlas, true)
            end
            pushed:SetVertexColor(1, 1, 1, 1)
        end

        if highlight then
            if not DiceSim:ApplyTextureOrAtlas(highlight, atlas, true) then
                DiceSim:ApplyTextureOrAtlas(highlight, fallbackAtlas, true)
            end
            highlight:SetVertexColor(1, 1, 1, 1)
            highlight:SetAlpha(0.95)
        end

        if disabled then
            if not DiceSim:ApplyTextureOrAtlas(disabled, atlas, true) then
                DiceSim:ApplyTextureOrAtlas(disabled, fallbackAtlas, true)
            end
            disabled:SetVertexColor(0.45, 0.45, 0.45, 0.8)
        end
    end

    SkinArrowButton(upButton, theme.textures.scrollbarArrowTop, theme.textures.scrollbarArrowTopFallback)
    SkinArrowButton(downButton, theme.textures.scrollbarArrowBottom, theme.textures.scrollbarArrowBottomFallback)

    if scrollBar.Track then
        scrollBar.Track:SetAlpha(0.35)
    end

    if scrollBar.Background then
        scrollBar.Background:SetAlpha(0.25)
    end
end

function DiceSim:CreateProfileAdjustButton(parent, icon, tooltip)
    local button = self:CreateTrayButton(parent, nil, icon, tooltip)
    button:SetSize(self.Theme.sizes.smallIconButton, self.Theme.sizes.smallIconButton)
    SetTrayButtonIconSize(button, self.Theme.sizes.smallIcon)
    if button.HoverTexture then
        button.HoverTexture:SetSize(self.Theme.sizes.smallIconButton - 4, self.Theme.sizes.smallIconButton - 4)
    end
    button:Hide()
    return button
end

function DiceSim:CreateHorizontalIconStrip(parent)
    local theme = self.Theme
    local strip = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    strip:SetSize(164, 42)
    strip:SetClipsChildren(true)
    strip:SetBackdrop(nil)

    local scrollFrame = CreateFrame("ScrollFrame", nil, strip)
    scrollFrame:SetPoint("TOPLEFT", strip, "TOPLEFT", 0, -3)
    scrollFrame:SetPoint("BOTTOMRIGHT", strip, "BOTTOMRIGHT", 0, 12)

    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(260, 26)
    scrollFrame:SetScrollChild(content)

    local scrollBar = CreateFrame("Slider", nil, strip, "BackdropTemplate")
    scrollBar:SetOrientation("HORIZONTAL")
    scrollBar:SetPoint("BOTTOMLEFT", strip, "BOTTOMLEFT", 3, 1)
    scrollBar:SetPoint("BOTTOMRIGHT", strip, "BOTTOMRIGHT", -3, 1)
    scrollBar:SetHeight(10)
    local function CreateRoundedBar(parent, layer, color, height)
        local bar = {}
        bar.Left = parent:CreateTexture(nil, layer)
        bar.Left:SetTexture("Interface\\COMMON\\Indicator-Green")
        bar.Left:SetSize(height, height)
        bar.Left:SetVertexColor(unpack(color))
        bar.Left:SetAlpha(0.9)

        bar.Right = parent:CreateTexture(nil, layer)
        bar.Right:SetTexture("Interface\\COMMON\\Indicator-Green")
        bar.Right:SetSize(height, height)
        bar.Right:SetVertexColor(unpack(color))
        bar.Right:SetAlpha(0.9)

        bar.Middle = parent:CreateTexture(nil, layer)
        bar.Middle:SetTexture(theme.textures.solid)
        bar.Middle:SetVertexColor(unpack(color))
        bar.Middle:SetAlpha(0.9)
        return bar
    end

    local track = CreateRoundedBar(scrollBar, "BACKGROUND", { 0.20, 0.15, 0.08, 1 }, 8)
    track.Left:SetPoint("LEFT", scrollBar, "LEFT", 0, 0)
    track.Right:SetPoint("RIGHT", scrollBar, "RIGHT", 0, 0)
    track.Middle:SetPoint("LEFT", track.Left, "CENTER", 0, 0)
    track.Middle:SetPoint("RIGHT", track.Right, "CENTER", 0, 0)
    track.Middle:SetHeight(8)

    scrollBar:SetThumbTexture("Interface\\AddOns\\DiceSim\\UI\\Textures\\DiceSimSliderThumb.tga")
    local thumb = scrollBar:GetThumbTexture()
    if thumb then
        thumb:SetSize(24, 12)
        thumb:SetVertexColor(1, 1, 1, 1)
        thumb:SetAlpha(1)
    end
    scrollBar:SetMinMaxValues(0, 96)
    scrollBar:SetValueStep(8)
    scrollBar:SetObeyStepOnDrag(true)
    scrollBar:SetValue(0)
    scrollBar:SetScript("OnValueChanged", function(_, value)
        scrollFrame:SetHorizontalScroll(value)
    end)

    strip.ScrollFrame = scrollFrame
    strip.ScrollBar = scrollBar
    strip.Content = content
    return strip
end

function CreateTrayButton(...)
    return DiceSim:CreateTrayButton(...)
end

function CreateEditButton(...)
    return DiceSim:CreateEditButton(...)
end

function CreateContainerInfoButton(...)
    return DiceSim:CreateContainerInfoButton(...)
end

function WireCloseButton(...)
    return DiceSim:WireCloseButton(...)
end

function CreateTray(...)
    return DiceSim:CreateTray(...)
end

function CreatePanelButton(...)
    return DiceSim:CreatePanelButton(...)
end

function FitPanelButtonLabel(...)
    return DiceSim:FitPanelButtonLabel(...)
end

function CreatePanel(...)
    return DiceSim:CreatePanel(...)
end

function CreateLabel(...)
    return DiceSim:CreateLabel(...)
end

function CreateBox(...)
    return DiceSim:CreateBox(...)
end

function CreateField(...)
    return DiceSim:CreateField(...)
end

function CreateDropdownField(...)
    return DiceSim:CreateDropdownField(...)
end

function CreateInputBox(...)
    return DiceSim:CreateInputBox(...)
end

function SetInputPlaceholder(...)
    return DiceSim:SetInputPlaceholder(...)
end

function CreateTextInputBox(...)
    return DiceSim:CreateTextInputBox(...)
end

function CreateDivider(...)
    return DiceSim:CreateDivider(...)
end

function CreateScrollBox(...)
    return DiceSim:CreateScrollBox(...)
end

function ApplyScrollBarSkin(...)
    return DiceSim:ApplyScrollBarSkin(...)
end

function CreateProfileAdjustButton(...)
    return DiceSim:CreateProfileAdjustButton(...)
end

function CreateHorizontalIconStrip(...)
    return DiceSim:CreateHorizontalIconStrip(...)
end
