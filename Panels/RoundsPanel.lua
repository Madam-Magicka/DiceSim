local DiceSim = _G.DiceSim

local DEFAULT_ROUND = 1

function DiceSim:GetRoundNumber()
    self.RoundNumber = math.max(1, math.floor(tonumber(self.RoundNumber) or DEFAULT_ROUND))
    return self.RoundNumber
end

function DiceSim:RefreshRoundsTracker()
    if not self.RoundsTracker then
        return
    end

    self.RoundsTracker.Label:SetText("Round " .. self:GetRoundNumber())

    local canManage = self:CanManageTools()
    self.RoundsTracker.MinusButton:SetShown(canManage)
    self.RoundsTracker.PlusButton:SetShown(canManage)
end

function DiceSim:SetRoundNumber(value, shouldBroadcast)
    self.RoundNumber = math.max(1, math.floor(tonumber(value) or DEFAULT_ROUND))
    self:RefreshRoundsTracker()
    self:SaveSessionSnapshot()

    if shouldBroadcast then
        self:SendSessionMessage("RND:" .. self.RoundNumber .. ":" .. (self.RoundsTracker and self.RoundsTracker:IsShown() and "1" or "0"))
        self:AddEventLogEntry("Round set to " .. self.RoundNumber .. ".")
    end
end

function DiceSim:SetRoundsTrackerShown(isShown, shouldBroadcast)
    if not self.RoundsTracker then
        return
    end

    self.RoundsTracker:SetShown(isShown and true or false)
    self:RefreshRoundsTracker()
    self:SaveSessionSnapshot()

    if shouldBroadcast then
        self:SendSessionMessage("RND:" .. self:GetRoundNumber() .. ":" .. (isShown and "1" or "0"))
    end
end

function DiceSim:ToggleRoundsTracker()
    if not self:CanManageTools() then
        return
    end

    self:SetRoundsTrackerShown(not self.RoundsTracker:IsShown(), true)
end

function DiceSim:AdjustRound(delta)
    if not self:CanManageTools() then
        return
    end

    self:SetRoundNumber(self:GetRoundNumber() + (tonumber(delta) or 0), true)
end

function DiceSim:CreateRoundsTracker(parent)
    local tracker = CreateFrame("Frame", "DiceSimRoundsTracker", parent)
    tracker:SetSize(230, 64)
    tracker:SetPoint("TOP", parent, "TOP", 0, -34)
    tracker:SetFrameLevel(parent:GetFrameLevel() + 18)
    tracker:Hide()

    local background = tracker:CreateTexture(nil, "BACKGROUND")
    background:SetPoint("CENTER")
    background:SetSize(180, 54)
    self:ApplyTextureOrAtlas(background, self.Theme.textures.roundTrackerBg)
    tracker.Background = background

    local label = tracker:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    label:SetPoint("CENTER", background, "CENTER", 0, 0)
    label:SetTextColor(0.78, 0.94, 1.0, 1)
    label:SetShadowColor(0, 0, 0, 0.95)
    label:SetShadowOffset(1, -1)
    tracker.Label = label

    local minus = CreateTrayButton(tracker, "DiceSimRoundsMinusButton", "Interface\\Buttons\\UI-MinusButton-Up", "Previous Round")
    minus:SetPoint("RIGHT", background, "LEFT", -4, 0)
    minus:SetSize(34, 34)
    minus:SetIconSize(24)
    minus:SetScript("OnClick", function()
        DiceSim:AdjustRound(-1)
    end)
    tracker.MinusButton = minus

    local plus = CreateTrayButton(tracker, "DiceSimRoundsPlusButton", "Interface\\Buttons\\UI-PlusButton-Up", "Next Round")
    plus:SetPoint("LEFT", background, "RIGHT", 4, 0)
    plus:SetSize(34, 34)
    plus:SetIconSize(24)
    plus:SetScript("OnClick", function()
        DiceSim:AdjustRound(1)
    end)
    tracker.PlusButton = plus

    self.RoundsTracker = tracker
    self.RoundNumber = self.RoundNumber or DEFAULT_ROUND
    self:RefreshRoundsTracker()
    return tracker
end

function DiceSim:RefreshProgressTracker()
    local tracker = self.ProgressTracker
    if not tracker then
        return
    end

    self.ProgressValue = math.max(0, math.min(100, math.floor(tonumber(self.ProgressValue) or 0)))
    tracker.ProgressBar:SetValue(self.ProgressValue)
    tracker.Label:SetText(self.ProgressValue .. "%")

    local canManage = self:CanManageTools()
    tracker.MinusButton:SetShown(canManage)
    tracker.PlusButton:SetShown(canManage)
end

function DiceSim:SetProgressValue(value, shouldBroadcast)
    self.ProgressValue = math.max(0, math.min(100, math.floor(tonumber(value) or 0)))
    self:RefreshProgressTracker()
    self:SaveSessionSnapshot()

    if shouldBroadcast then
        self:SendSessionMessage("PBR:" .. self.ProgressValue .. ":" .. (self.ProgressTracker and self.ProgressTracker:IsShown() and "1" or "0"))
    end
end

function DiceSim:SetProgressTrackerShown(isShown, shouldBroadcast)
    if not self.ProgressTracker then
        return
    end

    self.ProgressTracker:SetShown(isShown and true or false)
    self:RefreshProgressTracker()
    self:SaveSessionSnapshot()

    if shouldBroadcast then
        self:SendSessionMessage("PBR:" .. (self.ProgressValue or 0) .. ":" .. (isShown and "1" or "0"))
    end
end

function DiceSim:ToggleProgressTracker()
    if not self:CanManageTools() then
        return
    end

    self:SetProgressTrackerShown(not self.ProgressTracker:IsShown(), true)
end

function DiceSim:AdjustProgressValue(delta)
    if not self:CanManageTools() then
        return
    end

    self:SetProgressValue((self.ProgressValue or 0) + ((tonumber(delta) or 0) * 5), true)
end

function DiceSim:CreateProgressTracker(parent)
    local tracker = CreateFrame("Frame", "DiceSimProgressTracker", parent)
    tracker:SetPoint("TOP", self.RoundsTracker or parent, "BOTTOM", 0, -2)
    tracker:SetFrameLevel(parent:GetFrameLevel() + 19)
    tracker:Hide()

    local backgroundAtlas = "UI-Journeys-renown-progressbar-BG"
    local frameAtlas = "UI-Journeys-renown-progressbar-frame"
    local fillAtlas = "UI-Journeys-renown-progressbar-fill"
    local atlasScale = 0.85
    local function SetScaledAtlas(texture, atlas, fallbackWidth, fallbackHeight)
        local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)
        texture:SetAtlas(atlas)
        if info and info.width and info.height then
            texture:SetSize(info.width * atlasScale, info.height * atlasScale)
        else
            texture:SetSize(fallbackWidth, fallbackHeight)
        end
    end

    local progressBar = CreateFrame("StatusBar", nil, tracker)
    progressBar:SetSize(335 * atlasScale, 18 * atlasScale)
    progressBar:SetPoint("CENTER")
    progressBar:SetMinMaxValues(0, 100)
    progressBar:SetStatusBarTexture(fillAtlas)
    tracker.ProgressBar = progressBar

    local barWidth = progressBar:GetWidth()
    tracker:SetSize(barWidth + 102, 50)

    local barBackground = progressBar:CreateTexture(nil, "BACKGROUND")
    barBackground:SetPoint("CENTER", progressBar, "CENTER")
    SetScaledAtlas(barBackground, backgroundAtlas, barWidth + 18, 26)
    tracker.BarBackground = barBackground

    local frameArt = progressBar:CreateTexture(nil, "OVERLAY")
    frameArt:SetPoint("CENTER", progressBar, "CENTER")
    SetScaledAtlas(frameArt, frameAtlas, barWidth + 18, 26)
    tracker.FrameArt = frameArt

    local label = tracker:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("CENTER", progressBar, "CENTER", 0, 0)
    label:SetTextColor(1, 0.92, 0.68, 1)
    label:SetShadowColor(0, 0, 0, 1)
    label:SetShadowOffset(1, -1)
    tracker.Label = label

    local minus = CreateTrayButton(tracker, "DiceSimProgressMinusButton", "Interface\\Buttons\\UI-MinusButton-Up", "Decrease Progress")
    minus:SetPoint("RIGHT", progressBar, "LEFT", -8, 0)
    minus:SetSize(32, 32)
    minus:SetIconSize(22)
    minus:SetScript("OnClick", function()
        self:AdjustProgressValue(-1)
    end)
    tracker.MinusButton = minus

    local plus = CreateTrayButton(tracker, "DiceSimProgressPlusButton", "Interface\\Buttons\\UI-PlusButton-Up", "Increase Progress")
    plus:SetPoint("LEFT", progressBar, "RIGHT", 8, 0)
    plus:SetSize(32, 32)
    plus:SetIconSize(22)
    plus:SetScript("OnClick", function()
        self:AdjustProgressValue(1)
    end)
    tracker.PlusButton = plus

    self.ProgressTracker = tracker
    self.ProgressValue = self.ProgressValue or 0
    self:RefreshProgressTracker()
    return tracker
end
