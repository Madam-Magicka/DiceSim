local DiceSim = _G.DiceSim

local RESIZE_GRIP_SIZE = 26
local RESIZE_GRIP_LEVEL_OFFSET = 130
local BASE_PANEL_LEVEL = 40
local RESIZE_GRIP_COLOR = DiceSim.IsForeverClient and { 1, 1, 1 } or { 0.90, 0.77, 0.42 }
local RESIZE_GRIP_HOVER_COLOR = DiceSim.IsForeverClient and { 1, 1, 1 } or { 1.00, 0.93, 0.60 }
DiceSim.ResizeGripLevelOffset = RESIZE_GRIP_LEVEL_OFFSET

function DiceSim:BringWindowToFront(frame)
    self.WindowZIndex = (self.WindowZIndex or BASE_PANEL_LEVEL) + 10
    frame:SetFrameLevel(self.WindowZIndex)

    if frame.ResizeGrip then
        frame.ResizeGrip:SetFrameLevel(self.WindowZIndex + RESIZE_GRIP_LEVEL_OFFSET)
    end

    if frame.SheetTab then
        frame.SheetTab:SetFrameLevel(self.WindowZIndex + 1)
    end
end

function DiceSim:MakeWindowInteractive(frame, options)
    options = options or {}

    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton", "RightButton")
    frame:SetClampedToScreen(true)
    frame:SetScript("OnDragStart", function(self)
        DiceSim:BringWindowToFront(self)
        self:StartMoving()
    end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
    end)
    frame:HookScript("OnMouseDown", function(self)
        DiceSim:BringWindowToFront(self)
    end)
    frame:HookScript("OnShow", function(self)
        DiceSim:BringWindowToFront(self)
    end)

    if options.resizable == false then
        return
    end

    frame:SetResizable(true)

    if frame.SetResizeBounds then
        frame:SetResizeBounds(options.minWidth or 220, options.minHeight or 160, options.maxWidth or 1200, options.maxHeight or 900)
    else
        frame:SetMinResize(options.minWidth or 220, options.minHeight or 160)
        frame:SetMaxResize(options.maxWidth or 1200, options.maxHeight or 900)
    end

    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(RESIZE_GRIP_SIZE, RESIZE_GRIP_SIZE)
    grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
    grip:SetFrameLevel(frame:GetFrameLevel() + RESIZE_GRIP_LEVEL_OFFSET)
    grip:EnableMouse(true)

    local texture = grip:CreateTexture(nil, "ARTWORK")
    texture:SetAllPoints(grip)
    if not DiceSim:ApplyTextureOrAtlas(texture, DiceSim.Theme.textures.resizeGrip) then
        texture:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    end
    texture:SetVertexColor(unpack(RESIZE_GRIP_COLOR))
    grip.Texture = texture

    local highlight = grip:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(grip)
    if not DiceSim:ApplyTextureOrAtlas(highlight, DiceSim.Theme.textures.resizeGripHighlight or DiceSim.Theme.textures.resizeGrip) then
        highlight:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    end
    highlight:SetVertexColor(1.00, 0.93, 0.60, 0.75)
    grip:SetHighlightTexture(highlight, "ADD")

    local function SetGripState(self, hovered)
        if self.Texture then
            self.Texture:SetVertexColor(unpack(hovered and RESIZE_GRIP_HOVER_COLOR or RESIZE_GRIP_COLOR))
        end
    end

    grip:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then
            return
        end
        DiceSim:BringWindowToFront(frame)
        SetGripState(self, true)
        frame:StartSizing("BOTTOMRIGHT")
    end)

    grip:SetScript("OnMouseUp", function(self)
        SetGripState(self, self:IsMouseOver())
        frame:StopMovingOrSizing()

        if options.onResize then
            options.onResize(frame)
        end
    end)

    grip:SetScript("OnEnter", function(self)
        SetGripState(self, true)
    end)

    grip:SetScript("OnLeave", function(self)
        SetGripState(self, false)
    end)

    frame.ResizeGrip = grip
end
