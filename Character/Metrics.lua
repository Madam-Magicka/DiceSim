local DiceSim = _G.DiceSim

local METRIC_ATLASES = {
    hp = "UI-Frame-Bar-Fill-Red",
    energy = "UI-Frame-Bar-Fill-Yellow",
    armor = "UI-Frame-Bar-Fill-Blue",
}

local BAR_INSET_X = 6
local BAR_INSET_Y = 3

local function Clamp(value, minimum, maximum)
    if value < minimum then
        return minimum
    end

    if value > maximum then
        return maximum
    end

    return value
end

local function UpdateMetricBar(bar)
    if not bar then
        return
    end

    local maximum = math.max(0, tonumber(bar.MetricMax) or 100)
    local current = maximum > 0 and Clamp(tonumber(bar.MetricValue) or maximum, 0, maximum) or (tonumber(bar.MetricValue) or 0)
    bar.MetricValue = current
    bar.MetricMax = maximum
    local fraction = maximum > 0 and (current / maximum) or 0
    local innerWidth = math.max(0, bar:GetWidth() - (BAR_INSET_X * 2))
    if bar.FillTexture then
        bar.FillTexture:SetWidth(innerWidth * fraction)
        bar.FillTexture:SetShown(fraction > 0)
    end
    if bar.BorderTick then
        bar.BorderTick:ClearAllPoints()
        bar.BorderTick:SetPoint("CENTER", bar, "LEFT", BAR_INSET_X + (innerWidth * fraction), 0)
    end

    if bar.Text then
        bar.Text:SetText(string.format("%g/%g", current, maximum))
    end

    if bar.LinkedMetricBars then
        for _, linkedBar in ipairs(bar.LinkedMetricBars) do
            linkedBar.MetricValue = current
            linkedBar.MetricMax = maximum
            UpdateMetricBar(linkedBar)
        end
    end
end

local function GetMetricAtlas(color)
    if color and color.r and color.g and color.b then
        if color.r > 0.7 and color.g > 0.5 then
            return METRIC_ATLASES.energy
        end

        if color.r > color.g and color.r > color.b then
            return METRIC_ATLASES.hp
        end

        if color.b > color.r and color.b > color.g then
            return METRIC_ATLASES.armor
        end
    end

    return METRIC_ATLASES.energy
end

function DiceSim:CreateMetricBar(parent, color)
    local theme = self.Theme
    local bar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    bar:SetHeight(16)
    local metricAtlas = GetMetricAtlas(color)
    local background = bar:CreateTexture(nil, "BACKGROUND")
    background:SetPoint("TOPLEFT", bar, "TOPLEFT", BAR_INSET_X, -BAR_INSET_Y)
    background:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -BAR_INSET_X, BAR_INSET_Y)
    background:SetColorTexture(unpack(theme.colors.insetBg))
    bar.BackgroundTexture = background

    local fillTexture = bar:CreateTexture(nil, "ARTWORK")
    fillTexture:SetAtlas(metricAtlas)
    fillTexture:SetPoint("TOPLEFT", background, "TOPLEFT")
    fillTexture:SetPoint("BOTTOMLEFT", background, "BOTTOMLEFT")
    fillTexture:SetWidth(0)
    bar.FillTexture = fillTexture

    local borderLeft = bar:CreateTexture(nil, "OVERLAY")
    borderLeft:SetAtlas("UI-Frame-Bar-BorderLeft", true)
    borderLeft:SetPoint("LEFT", bar, "LEFT", 0, 0)
    borderLeft:SetPoint("TOP", bar, "TOP", 0, 0)
    borderLeft:SetPoint("BOTTOM", bar, "BOTTOM", 0, 0)
    bar.BorderLeft = borderLeft

    local borderRight = bar:CreateTexture(nil, "OVERLAY")
    borderRight:SetAtlas("UI-Frame-Bar-BorderRight", true)
    borderRight:SetPoint("RIGHT", bar, "RIGHT", 0, 0)
    borderRight:SetPoint("TOP", bar, "TOP", 0, 0)
    borderRight:SetPoint("BOTTOM", bar, "BOTTOM", 0, 0)
    bar.BorderRight = borderRight

    local borderCenter = bar:CreateTexture(nil, "OVERLAY")
    borderCenter:SetAtlas("UI-Frame-Bar-BorderCenter", true)
    borderCenter:SetPoint("TOP", bar, "TOP", 0, 0)
    borderCenter:SetPoint("BOTTOM", bar, "BOTTOM", 0, 0)
    borderCenter:SetPoint("LEFT", borderLeft, "RIGHT", 0, 0)
    borderCenter:SetPoint("RIGHT", borderRight, "LEFT", 0, 0)
    bar.BorderCenter = borderCenter

    local tick = bar:CreateTexture(nil, "OVERLAY", nil, 2)
    tick:SetAtlas("UI-Frame-Bar-BorderTick", true)
    tick:SetPoint("CENTER", bar, "LEFT", 0, 0)
    bar.BorderTick = tick

    local text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("CENTER")
    text:SetText("100")
    self:SetFontColor(text, theme.colors.text)
    bar.Text = text
    bar.Color = color
    bar.MetricAtlas = metricAtlas
    bar.MetricTexture = metricAtlas
    bar.MetricValue = 100
    bar.MetricMax = 100
    bar.MetricStep = 1
    bar:HookScript("OnSizeChanged", function(self)
        UpdateMetricBar(self)
    end)
    UpdateMetricBar(bar)
    return bar
end

function DiceSim:SetMetricBar(bar, value, maximum)
    if not bar then
        return
    end

    bar.MetricMax = maximum or bar.MetricMax or 100
    bar.MetricValue = value
    UpdateMetricBar(bar)
end

function DiceSim:AdjustMetricBar(bar, delta)
    if not bar then
        return
    end

    local step = bar.MetricStep or 1
    self:SetMetricBar(bar, (bar.MetricValue or bar.MetricMax or 0) + (delta * step), bar.MetricMax or 0)

    if self.ScheduleSessionSnapshot then
        self:ScheduleSessionSnapshot()
    end
end

function DiceSim:LinkMetricBars(primary, secondary)
    if not primary or not secondary then
        return
    end

    primary.LinkedMetricBars = primary.LinkedMetricBars or {}
    table.insert(primary.LinkedMetricBars, secondary)
    secondary.MetricValue = primary.MetricValue
    secondary.MetricMax = primary.MetricMax
    secondary.MetricStep = primary.MetricStep
    UpdateMetricBar(secondary)
end
