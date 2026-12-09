-- Dice roll panel UI and behavior.

local DiceSim = _G.DiceSim

function DiceSim:SetDiceOutput(text)
    if self.DiceOutputText then
        self.DiceOutputText:SetText(text)
    end
end

function DiceSim:CreateDicePanel(parent, anchor)
    local panel = CreatePanel(parent, "DiceSimDicePanel", 420, 450)
    panel.TutorialKey = "dice"
    panel:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, 8)

    local closeButton = CreateTrayButton(panel, "DiceSimDicePanelCloseButton", "Interface\\Buttons\\UI-StopButton", "Exit")
    closeButton:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -10, -10)
    WireCloseButton(closeButton, function()
        panel:Hide()
    end)

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
    title:SetPoint("TOP", panel, "TOP", 0, -20)
    title:SetText("Roll Your Dice")

    local diceTypeLabel = CreateLabel(panel, "Dice Type")
    diceTypeLabel:SetPoint("TOPLEFT", panel, "TOPLEFT", 18, -58)

    local modifiersLabel = CreateLabel(panel, "Modifiers")
    modifiersLabel:SetPoint("TOPLEFT", panel, "TOPLEFT", 218, -58)

    local diceType = CreateDropdownField(panel, "D20", DICE_OPTIONS)
    diceType:SetPoint("TOPLEFT", diceTypeLabel, "BOTTOMLEFT", 0, -6)
    diceType:SetWidth(184)
    diceType.Value = "D20"
    self.DiceTypeField = diceType

    local modifiers = CreateInputBox(panel, 184, 34)
    modifiers:SetPoint("TOPLEFT", modifiersLabel, "BOTTOMLEFT", 0, -6)
    modifiers:SetWidth(184)
    modifiers:SetNumeric(false)
    modifiers:SetText("0")
    SetInputPlaceholder(modifiers, "+/- modifier")
    self.ModifierInput = modifiers

    local actionLabel = CreateLabel(panel, "Action")
    actionLabel:SetPoint("TOPLEFT", diceType, "BOTTOMLEFT", 0, -16)

    local targetLabel = CreateLabel(panel, "Target")
    targetLabel:SetPoint("TOPLEFT", modifiers, "BOTTOMLEFT", 0, -16)

    local action = CreateDropdownField(panel, "STR", self:GetActionOptions())
    action:SetPoint("TOPLEFT", actionLabel, "BOTTOMLEFT", 0, -6)
    action:SetWidth(184)
    action.Value = "default:str:melee_attack"
    action.Label:SetText("Melee Attack")
    action.RefreshOptions = function()
        return self:GetActionOptions()
    end
    action.OnSelect = function(value, option)
        self:ApplyActionSelection(action, value, option)
    end
    self.ActionField = action

    local target = CreateDropdownField(panel, "None", self:GetTargetOptions())
    target:SetPoint("TOPLEFT", targetLabel, "BOTTOMLEFT", 0, -6)
    target:SetWidth(184)
    target.Value = "None"
    target.RefreshOptions = function()
        return self:GetTargetOptions()
    end
    self.DiceTargetField = target

    local customLabel = CreateLabel(panel, "Custom Action")
    customLabel:SetPoint("TOPLEFT", action, "BOTTOMLEFT", 0, -14)

    local effectLabel = CreateLabel(panel, "Effect Dice")
    effectLabel:SetPoint("TOPLEFT", target, "BOTTOMLEFT", 0, -14)

    local customAction = CreateTextInputBox(panel, 184, 30, 40, false)
    customAction:SetPoint("TOPLEFT", customLabel, "BOTTOMLEFT", 0, -6)
    customAction:SetText("")
    SetInputPlaceholder(customAction, "Custom action")
    self.CustomActionInput = customAction

    local effectDice = CreateDropdownField(panel, "None", EFFECT_DICE_OPTIONS)
    effectDice:SetPoint("TOPLEFT", effectLabel, "BOTTOMLEFT", 0, -6)
    effectDice:SetWidth(184)
    effectDice.Value = "None"
    self.EffectDiceField = effectDice

    local divider = CreateDivider(panel)
    divider:SetPoint("TOPLEFT", customAction, "BOTTOMLEFT", 0, -18)
    divider:SetPoint("TOPRIGHT", effectDice, "BOTTOMRIGHT", 0, -18)

    local resultArea = CreateFrame("Frame", nil, panel)
    resultArea:SetPoint("TOPLEFT", divider, "BOTTOMLEFT", 0, -16)
    resultArea:SetPoint("RIGHT", panel, "RIGHT", -18, 0)
    resultArea:SetPoint("BOTTOM", panel, "BOTTOM", 0, 18)

    local outputBox = CreateFrame("Frame", nil, resultArea, "BackdropTemplate")
    outputBox:SetPoint("TOPLEFT", resultArea, "TOPLEFT", 10, -10)
    outputBox:SetPoint("RIGHT", resultArea, "RIGHT", -10, 0)
    outputBox:SetHeight(76)
    self:ApplyBackdrop(outputBox, self.Theme.colors.insetBg, self.Theme.colors.insetBorder, 1)

    local outputText = outputBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    outputText:SetPoint("TOPLEFT", outputBox, "TOPLEFT", 8, -7)
    outputText:SetPoint("BOTTOMRIGHT", outputBox, "BOTTOMRIGHT", -8, 7)
    outputText:SetJustifyH("LEFT")
    outputText:SetJustifyV("TOP")
    outputText:SetNonSpaceWrap(true)
    outputText:SetText("Roll results will appear here.")
    self.DiceOutputText = outputText

    local rollButton = CreateTrayButton(resultArea, "DiceSimRollButton", self.Theme.textures.rollDice, "Roll")
    rollButton:SetSize(self.Theme.sizes.toolbarButton, self.Theme.sizes.toolbarButton)
    rollButton:SetIconSize(self.Theme.sizes.toolbarIcon)
    rollButton:SetPoint("BOTTOM", resultArea, "BOTTOM", 0, 18)
    rollButton.AtlasSet = {
        normal = self.Theme.textures.rollDice,
        hover = self.Theme.textures.rollDiceHover,
        pressed = self.Theme.textures.rollDicePressed,
        disabled = self.Theme.textures.rollDice,
    }
    rollButton.IconAtlas = self.Theme.textures.rollDice
    self:ApplyTextureOrAtlas(rollButton.Icon, rollButton.AtlasSet.normal, false)
    rollButton.Icon:Show()
    local function SetRollIconHoverTint(hovered)
        if hovered then
            rollButton.Icon:SetVertexColor(0.48, 0.39, 0.27, 1)
        else
            rollButton.Icon:SetVertexColor(1, 1, 1, 1)
        end
    end
    rollButton:HookScript("OnEnter", function()
        SetRollIconHoverTint(true)
    end)
    rollButton:HookScript("OnLeave", function()
        SetRollIconHoverTint(false)
    end)
    rollButton:HookScript("OnMouseUp", function(self)
        SetRollIconHoverTint(self:IsMouseOver())
    end)

    local rollAnimation = CreateFrame("Frame", nil, resultArea)
    rollAnimation:SetSize(128, 128)
    rollAnimation:SetPoint("CENTER", rollButton, "CENTER", -3, 0)
    rollAnimation:SetScale(1.15)
    rollAnimation:SetFrameLevel(rollButton:GetFrameLevel() + 5)
    rollAnimation:EnableMouse(false)
    rollAnimation:Hide()

    local function CreateRollLayer(atlas, width, height, x, y, layer, subLevel)
        local texture = rollAnimation:CreateTexture(nil, layer or "ARTWORK", nil, subLevel or 0)
        self:ApplyTextureOrAtlas(texture, atlas)
        texture:SetSize(width, height)
        texture:SetPoint("CENTER", rollAnimation, "CENTER", x or 0, y or 0)
        return texture
    end

    local rollNumber = rollAnimation:CreateFontString(nil, "ARTWORK", "Game32Font", 1)
    rollNumber:SetPoint("CENTER", rollAnimation, "CENTER", 0, 0)
    rollNumber:SetTextColor(1, 0.91, 0.63, 1)
    rollNumber:Hide()

    local numberPop = rollAnimation:CreateAnimationGroup()
    local numberScale = numberPop:CreateAnimation("Scale")
    numberScale:SetTarget(rollNumber)
    numberScale:SetDuration(0.18)
    numberScale:SetOrder(1)
    numberScale:SetScaleFrom(0.62, 0.62)
    numberScale:SetScaleTo(1, 1)
    numberScale:SetSmoothing("OUT")
    local numberFade = numberPop:CreateAnimation("Alpha")
    numberFade:SetTarget(rollNumber)
    numberFade:SetDuration(0.16)
    numberFade:SetOrder(1)
    numberFade:SetFromAlpha(0)
    numberFade:SetToAlpha(1)

    local diceGlow = CreateRollLayer("lootroll-animdiceglow", 70, 76, 13, -13, "ARTWORK", 1)
    local revealB1 = CreateRollLayer("lootroll-animreveal-b", 108, 150, 10, 15, "ARTWORK", 2)
    local revealB2 = CreateRollLayer("lootroll-animreveal-b", 108, 150, 23, 15, "ARTWORK", 2)
    local diceRoll = CreateRollLayer("lootroll-animdice", 58, 74, 0, 0, "ARTWORK")
    local revealA = CreateRollLayer("lootroll-animreveal-a", 128, 114, 19.5, -7, "ARTWORK")
    local revealFade = CreateRollLayer("lootroll-animrevealfade", 70, 220, 12.5, 30, "ARTWORK")
    diceGlow:SetBlendMode("ADD")
    diceGlow:SetAlpha(0)
    revealB1:SetAlpha(0)
    revealB2:SetAlpha(0)
    revealA:SetAlpha(0)
    revealFade:SetAlpha(0)

    local animation = rollAnimation:CreateAnimationGroup()
    animation:SetToFinalAlpha(true)

    local function AddFlipBook(target, duration, delay, rows, columns, frames)
        local flipBook = animation:CreateAnimation("FlipBook")
        flipBook:SetTarget(target)
        flipBook:SetDuration(duration)
        flipBook:SetOrder(1)
        flipBook:SetStartDelay(delay or 0)
        flipBook:SetFlipBookRows(rows)
        flipBook:SetFlipBookColumns(columns)
        flipBook:SetFlipBookFrames(frames)
        flipBook:SetFlipBookFrameWidth(0)
        flipBook:SetFlipBookFrameHeight(0)
    end

    local function AddAlpha(target, duration, fromAlpha, toAlpha, delay)
        local alpha = animation:CreateAnimation("Alpha")
        alpha:SetTarget(target)
        alpha:SetDuration(duration)
        alpha:SetOrder(1)
        alpha:SetStartDelay(delay or 0)
        alpha:SetFromAlpha(fromAlpha)
        alpha:SetToAlpha(toAlpha)
    end

    AddFlipBook(diceRoll, 1.47, 0, 9, 5, 44)
    AddFlipBook(diceGlow, 1.67, 1.48, 10, 5, 50)
    AddFlipBook(revealB1, 0.30, 3.15, 2, 5, 10)
    AddFlipBook(revealB2, 0.35, 3.20, 2, 5, 10)
    AddFlipBook(revealA, 0.40, 3.30, 2, 6, 12)
    AddFlipBook(revealFade, 0.70, 3.40, 3, 7, 21)

    AddAlpha(diceRoll, 1.47, 1, 1)
    AddAlpha(diceRoll, 0, 0, 0, 1.48)
    AddAlpha(diceGlow, 1.47, 0, 0)
    AddAlpha(diceGlow, 1.67, 1, 1, 1.48)
    AddAlpha(diceGlow, 0.27, 1, 0, 3.15)
    local glowScale = animation:CreateAnimation("Scale")
    glowScale:SetTarget(diceGlow)
    glowScale:SetDuration(0.27)
    glowScale:SetOrder(1)
    glowScale:SetStartDelay(3.15)
    glowScale:SetScaleFrom(1, 1)
    glowScale:SetScaleTo(1.3, 1.3)

    AddAlpha(revealB1, 3.14, 0, 0)
    AddAlpha(revealB1, 0.30, 1, 1, 3.15)
    AddAlpha(revealB1, 0, 0, 0, 3.46)
    AddAlpha(revealB2, 3.19, 0, 0)
    AddAlpha(revealB2, 0.35, 1, 1, 3.20)
    AddAlpha(revealB2, 0, 0, 0, 3.56)
    AddAlpha(revealA, 3.29, 0, 0)
    AddAlpha(revealA, 0.40, 1, 1, 3.30)
    AddAlpha(revealFade, 3.39, 0, 0)
    AddAlpha(revealFade, 0.70, 1, 1, 3.40)

    local resultResetGeneration = 0
    animation:SetScript("OnFinished", function()
        local generation = resultResetGeneration
        rollNumber:SetText(tostring(rollButton.FinalRoll or ""))
        rollNumber:Show()
        numberPop:Play()
        C_Timer.After(3, function()
            if generation ~= resultResetGeneration or not panel:IsShown() or animation:IsPlaying() then
                return
            end
            numberPop:Stop()
            rollAnimation:Hide()
            rollNumber:Hide()
            local idleAtlas = rollButton:IsMouseOver() and rollButton.AtlasSet.hover or rollButton.AtlasSet.normal
            self:ApplyTextureOrAtlas(rollButton.Icon, idleAtlas, false)
            SetRollIconHoverTint(rollButton:IsMouseOver())
            rollButton.Icon:Show()
        end)
    end)
    rollButton.PlayRollAnimation = function(result)
        resultResetGeneration = resultResetGeneration + 1
        rollButton.FinalRoll = result
        animation:Stop()
        numberPop:Stop()
        rollNumber:Hide()
        rollButton.Icon:Hide()
        rollAnimation:Show()
        diceRoll:SetAlpha(1)
        diceGlow:SetAlpha(0)
        revealB1:SetAlpha(0)
        revealB2:SetAlpha(0)
        revealA:SetAlpha(0)
        revealFade:SetAlpha(0)
        animation:Play()
    end

    rollButton:SetScript("OnClick", function()
        self:RefreshDiceTargets()
        local result = self:RollDice()
        rollButton.PlayRollAnimation(result)
    end)

    panel:HookScript("OnHide", function()
        resultResetGeneration = resultResetGeneration + 1
        animation:Stop()
        numberPop:Stop()
        rollAnimation:Hide()
        rollNumber:Hide()
        self:ApplyTextureOrAtlas(rollButton.Icon, rollButton.AtlasSet.normal, false)
        SetRollIconHoverTint(false)
        rollButton.Icon:Show()
    end)

    self.DicePanel = panel
    panel.LayoutContent = function(_, width)
        width = width or panel:GetWidth()
        local left = math.max(18, (width - 384) / 2)
        diceTypeLabel:ClearAllPoints()
        diceTypeLabel:SetPoint("TOPLEFT", panel, "TOPLEFT", left, -58)
        modifiersLabel:ClearAllPoints()
        modifiersLabel:SetPoint("TOPLEFT", panel, "TOPLEFT", left + 200, -58)
    end
    panel:LayoutContent()
    return panel
end
