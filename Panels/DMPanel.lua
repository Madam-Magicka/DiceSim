local DiceSim = _G.DiceSim

local ANNOUNCEMENT_POPUP_WIDTH = 586
local ANNOUNCEMENT_POPUP_MIN_HEIGHT = 300
local ANNOUNCEMENT_POPUP_MAX_HEIGHT = 560
local ANNOUNCEMENT_PAGE_BYTE_LIMIT = 180
local ANNOUNCEMENT_MAX_BYTES = ANNOUNCEMENT_PAGE_BYTE_LIMIT * 3

local function SetDMButtonAtlas(button, normal, pressed, hover, disabled)
    button.UseGoldHoverTint = true
    button.ShrinkOnPress = true
    button.AtlasSet = { normal = normal, hover = hover or normal, pressed = pressed or normal, disabled = disabled or normal }
    button.IconAtlas = normal
    DiceSim:ApplyTextureOrAtlas(button.Icon, normal, false)
    button:SetSize(DiceSim.Theme.sizes.toolbarButton, DiceSim.Theme.sizes.toolbarButton)
    button:SetIconSize(DiceSim.Theme.sizes.toolbarIcon)
    if button.SyncIconHover then
        button:SyncIconHover()
    end
end

local function SplitAnnouncement(text)
    local words, pages, current = {}, {}, ""
    for word in string.gmatch(text, "%S+") do
        if #word <= ANNOUNCEMENT_PAGE_BYTE_LIMIT then
            table.insert(words, word)
        else
            local piece, index = "", 1
            while index <= #word do
                local firstByte = string.byte(word, index)
                local charBytes = firstByte < 0x80 and 1
                    or firstByte < 0xE0 and 2
                    or firstByte < 0xF0 and 3
                    or 4
                local character = string.sub(word, index, index + charBytes - 1)
                if #piece + #character > ANNOUNCEMENT_PAGE_BYTE_LIMIT then
                    table.insert(words, piece)
                    piece = ""
                end
                piece = piece .. character
                index = index + charBytes
            end
            if piece ~= "" then table.insert(words, piece) end
        end
    end
    return words, pages, current
end

function DiceSim:ShowAnnouncementPopup(text)
    text = string.match(text or "", "^%s*(.-)%s*$")
    if text == "" then
        return
    end

    local popup = self.AnnouncementPopup
    if not popup then
        popup = CreateFrame("Frame", "DiceSimAnnouncementPopup", UIParent)
        popup:SetSize(ANNOUNCEMENT_POPUP_WIDTH, ANNOUNCEMENT_POPUP_MIN_HEIGHT)
        popup:SetPoint("TOP", UIParent, "TOP", 0, -150)
        popup:SetFrameStrata("FULLSCREEN_DIALOG")
        popup:EnableMouse(true)
        popup:Hide()

        local parchmentTop = popup:CreateTexture(nil, "BACKGROUND")
        parchmentTop:SetPoint("TOP", popup, "TOP", 0, -18)
        self:ApplyTextureOrAtlas(parchmentTop, "Glues-AnnouncementPopup-Parchment-Top", true)
        popup.ParchmentTop = parchmentTop

        local closeButton = CreateFrame("Button", nil, popup)
        closeButton:SetSize(30, 30)
        closeButton:SetPoint("TOPRIGHT", popup, "TOPRIGHT", -37, -25)
        local closeIcon = closeButton:CreateTexture(nil, "ARTWORK")
        closeIcon:SetAllPoints()
        self:ApplyTextureOrAtlas(closeIcon, "uitools-icon-close")
        closeButton:SetScript("OnClick", function()
            popup:StopAnnouncement()
            popup:Hide()
        end)
        popup.CloseButton = closeButton

        local title = popup:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        title:SetPoint("TOP", popup, "TOP", 0, -56)
        title:SetText("Raid Announcement")
        title:SetTextColor(0.32, 0.19, 0.07, 1)
        popup.Title = title

        local label = popup:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("TOPLEFT", popup, "TOPLEFT", 100, -104)
        label:SetPoint("TOPRIGHT", popup, "TOPRIGHT", -100, -104)
        label:SetWordWrap(true)
        label:SetNonSpaceWrap(true)
        label:SetJustifyH("CENTER")
        label:SetJustifyV("TOP")
        label:SetSpacing(3)
        label:SetTextColor(0.08, 0.055, 0.035, 1)
        label:SetShadowColor(1, 0.88, 0.54, 0.45)
        label:SetShadowOffset(1, -1)
        popup.Label = label

        function popup:StopAnnouncement()
            if self.RevealTicker then self.RevealTicker:Cancel(); self.RevealTicker = nil end
            if self.DismissTimer then self.DismissTimer:Cancel(); self.DismissTimer = nil end
            if self.Intro then self.Intro:Stop() end
        end

        local intro = popup:CreateAnimationGroup()
        local scale = intro:CreateAnimation("Scale")
        scale:SetScale(1.14, 1.14)
        scale:SetOrigin("CENTER", 0, 0)
        scale:SetDuration(0.35)
        scale:SetSmoothing("OUT")
        local fadeIn = intro:CreateAnimation("Alpha")
        fadeIn:SetFromAlpha(0)
        fadeIn:SetToAlpha(1)
        fadeIn:SetDuration(0.35)
        fadeIn:SetSmoothing("OUT")
        intro:SetScript("OnFinished", function()
            popup:SetAlpha(1)
            popup:SetScale(1)
        end)
        popup.Intro = intro
        popup:HookScript("OnHide", function(selfPopup)
            selfPopup:StopAnnouncement()
        end)

        self.AnnouncementPopup = popup
    end

    popup:StopAnnouncement()
    popup:SetScale(0.88)
    popup:SetAlpha(0)
    popup:SetHeight(ANNOUNCEMENT_POPUP_MAX_HEIGHT)
    popup.Pages = nil
    popup.PageIndex = 1
    popup.Arrow = popup.Arrow or CreateFrame("Button", nil, popup)
    popup.Arrow:SetSize(36, 36)
    popup.Arrow:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -58, 42)
    if not popup.Arrow.Icon then
        popup.Arrow.Icon = popup.Arrow:CreateTexture(nil, "OVERLAY")
        popup.Arrow.Icon:SetAllPoints()
        self:ApplyTextureOrAtlas(popup.Arrow.Icon, "glueannouncementpopup-arrow")
        popup.Arrow:SetScript("OnClick", function()
            if popup.Pages and popup.PageIndex < #popup.Pages then
                popup.PageIndex = popup.PageIndex + 1
                popup.Arrow:SetShown(popup.PageIndex < #popup.Pages)
                popup:RevealAnnouncementPage()
            end
        end)
    end

    local maxTextHeight = ANNOUNCEMENT_POPUP_MAX_HEIGHT - 170
    popup.Label:SetText("")
    popup.Label:SetHeight(maxTextHeight)
    local words, pages, current = SplitAnnouncement(text)
    for _, word in ipairs(words) do
        local candidate = current == "" and word or (current .. " " .. word)
        popup.Label:SetText(candidate)
        if current ~= "" and (#candidate > ANNOUNCEMENT_PAGE_BYTE_LIMIT or popup.Label:GetStringHeight() > maxTextHeight) then
            table.insert(pages, current)
            current = word
        else
            current = candidate
        end
    end
    if current ~= "" then table.insert(pages, current) end
    local tallestPage = 0
    for _, page in ipairs(pages) do
        popup.Label:SetText(page)
        tallestPage = math.max(tallestPage, popup.Label:GetStringHeight())
    end
    popup.Label:SetText("")
    popup:SetHeight(math.min(ANNOUNCEMENT_POPUP_MAX_HEIGHT, math.max(ANNOUNCEMENT_POPUP_MIN_HEIGHT, tallestPage + 185)))
    popup.Pages = pages
    popup.Arrow:SetShown(#pages > 1)
    popup.Label:SetText("")
    popup.RevealAnnouncementPage = function(selfPopup)
        if selfPopup.RevealTicker then selfPopup.RevealTicker:Cancel() end
        if selfPopup.DismissTimer then selfPopup.DismissTimer:Cancel() end
        local pageText = selfPopup.Pages[selfPopup.PageIndex] or ""
        local pageWords, visible = {}, {}
        for word in string.gmatch(pageText, "%S+") do table.insert(pageWords, word) end
        local index = 0
        selfPopup.Label:SetText("")
        selfPopup.RevealTicker = C_Timer.NewTicker(0.09, function()
            index = index + 1
            if pageWords[index] then
                table.insert(visible, pageWords[index])
                selfPopup.Label:SetText(table.concat(visible, " "))
            else
                selfPopup.RevealTicker:Cancel()
                selfPopup.RevealTicker = nil
            end
        end)
    end
    popup:Show()
    popup.Intro:Play()
    popup:RevealAnnouncementPage()
end

function DiceSim:CreateDMPanel(parent, anchor)
    local panel = CreatePanel(parent, "DiceSimDMPanel", 390, 450)
    panel.TutorialKey = "dm"
    panel:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, 8)

    local closeButton = CreateTrayButton(panel, "DiceSimDMPanelCloseButton", "Interface\\Buttons\\UI-StopButton", "Exit")
    closeButton:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -10, -10)
    WireCloseButton(closeButton, function()
        panel:Hide()
    end)

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
    title:SetPoint("TOP", panel, "TOP", 0, -20)
    title:SetText("DM Panel")

    local toolRow = CreateFrame("Frame", nil, panel)
    toolRow:SetSize(224, 40)
    toolRow:SetPoint("TOP", title, "BOTTOM", 0, -18)

    local announce = CreateTrayButton(toolRow, "DiceSimRaidAnnounceButton", self.Theme.textures.raidAnnounce, "Raid Announce")
    announce:SetSize(40, 40)
    announce:SetIconSize(34)
    SetDMButtonAtlas(announce, self.Theme.textures.raidAnnounce)
    announce:SetPoint("LEFT", toolRow, "LEFT", 0, 0)
    announce:SetScript("OnClick", function()
        panel.AnnounceInput:SetShown(not panel.AnnounceInput:IsShown())
        if panel.AnnounceInput:IsShown() then
            panel.AnnounceInput:SetFocus()
        end
    end)

    local announceInput = CreateTextInputBox(panel, 340, 32, 220, false)
    announceInput:SetPoint("TOPLEFT", panel, "TOPLEFT", 18, -104)
    announceInput:SetPoint("RIGHT", panel, "RIGHT", -18, 0)
    announceInput:SetMaxLetters(ANNOUNCEMENT_MAX_BYTES)
    SetInputPlaceholder(announceInput, "Raid warning text")
    announceInput:SetScript("OnEnterPressed", function(self)
        DiceSim:AnnounceRaidWarning(self:GetText())
        self:SetText("")
        self:ClearFocus()
        self:Hide()
    end)
    announceInput:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        self:Hide()
    end)
    announceInput:Hide()
    panel.AnnounceInput = announceInput

    local player = CreateTrayButton(toolRow, "DiceSimDMRosterButton", self.Theme.textures.roster, "Add/Remove Player")
    player:SetSize(40, 40)
    player:SetIconSize(34)
    SetDMButtonAtlas(player, self.Theme.textures.roster, self.Theme.textures.rosterInactive, self.Theme.textures.roster, self.Theme.textures.rosterInactive)
    player:SetPoint("LEFT", announce, "RIGHT", 6, 0)
    player:EnableMouse(true)
    player:SetScript("OnClick", function()
        self:ToggleDMRosterMenu(player, "player")
    end)

    local rank = CreateTrayButton(toolRow, "DiceSimDMAssistantButton", self.Theme.textures.promote, "Promote/Demote")
    rank:SetSize(40, 40)
    rank:SetIconSize(34)
    SetDMButtonAtlas(rank, self.Theme.textures.promote)
    rank:SetPoint("LEFT", player, "RIGHT", 6, 0)
    rank:EnableMouse(true)
    rank:SetScript("OnClick", function()
        self:ToggleDMRosterMenu(rank, "assistant")
    end)

    local rounds = CreateTrayButton(toolRow, "DiceSimDMRoundsButton", self.Theme.textures.rounds, "Rounds")
    rounds:SetPoint("LEFT", rank, "RIGHT", 6, 0)
    rounds:SetSize(40, 40)
    rounds:SetIconSize(34)
    SetDMButtonAtlas(rounds, "GM-icon-countdown", "GM-icon-countdown-hover", "GM-icon-countdown-hover")
    rounds:SetScript("OnClick", function()
        self:ToggleRoundsTracker()
    end)

    local progress = CreateTrayButton(toolRow, "DiceSimDMProgressButton", "Flag-2", "Progress Bar")
    progress:SetPoint("LEFT", rounds, "RIGHT", 6, 0)
    progress:SetSize(40, 40)
    progress:SetIconSize(34)
    SetDMButtonAtlas(progress, self.Theme.textures.progress)
    progress:SetScript("OnClick", function()
        self:ToggleProgressTracker()
    end)

    local divider = CreateDivider(panel)
    divider:SetPoint("TOPLEFT", panel, "TOPLEFT", 18, -150)
    divider:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -18, -150)

    local sectionTitle = CreateLabel(panel, "Initiative List")
    sectionTitle:SetFontObject(GameFontNormalLarge)
    sectionTitle:SetPoint("TOP", divider, "BOTTOM", 0, -14)
    sectionTitle:SetWidth(280)
    sectionTitle:SetJustifyH("CENTER")

    local scrollBox = CreateScrollBox(panel)
    scrollBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 18, -188)
    scrollBox:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -18, 18)

    self.InitiativeScrollBox = scrollBox
    self.DMPanel = panel
    self:RefreshInitiativeList()
    return panel
end

function DiceSim:GetGroupMemberOptions()
    local options = {}
    local seen = {}

    local function addUnit(unit)
        if UnitExists and not UnitExists(unit) then
            return
        end

        local name = UnitName and UnitName(unit) or unit
        if not name or seen[name] then
            return
        end

        seen[name] = true
        table.insert(options, { label = name, value = name, unit = unit })
    end

    addUnit("player")

    if IsInRaid and IsInRaid() then
        for index = 1, 40 do
            addUnit("raid" .. index)
        end
    elseif IsInGroup and IsInGroup() then
        for index = 1, 4 do
            addUnit("party" .. index)
        end
    end

    return options
end

function DiceSim:GetSessionMemberKey(name)
    name = self.GetUnitSheetSyncKey and self:GetUnitSheetSyncKey(name) or name
    return name
end

local function GetShortSessionName(name)
    name = tostring(name or "")
    return string.lower(string.match(name, "^[^-]+") or name)
end

function DiceSim:IsSelfSessionMember(name)
    local key = self:GetSessionMemberKey(name)
    local playerKey = self:GetSessionMemberKey("player")
    local playerName = UnitName and UnitName("player") or self.PlayerKey or "player"

    local keyShort = GetShortSessionName(key)
    return keyShort ~= "" and (
        keyShort == GetShortSessionName(playerKey)
        or keyShort == GetShortSessionName(playerName)
    )
end

function DiceSim:InitializeSessionRosterFromGroup()
    self.SessionPlayers = self.SessionPlayers or {}

    for _, member in ipairs(self:GetGroupMemberOptions()) do
        local key = self:GetSessionMemberKey(member.value)
        self.SessionPlayers[key] = true
    end

    self.SessionRosterLocked = true
end

function DiceSim:ToggleSessionMember(name)
    local key = self:GetSessionMemberKey(name)
    self.SessionHiddenPlayers = self.SessionHiddenPlayers or {}
    self.SessionHiddenPlayers[key] = not self.SessionHiddenPlayers[key] or nil
    self:AddEventLogEntry((self.SessionHiddenPlayers[key] and "Hid " or "Showed ") .. key .. " on the character frame.")
    if self.ActiveSessionId then
        self:SendSessionMessage("HIDE:" .. self.ActiveSessionId .. ":" .. key .. ":" .. (self.SessionHiddenPlayers[key] and "1" or "0"))
    end
    self:SaveSessionSnapshot()
    if self.RefreshCharacterTabs then
        self:RefreshCharacterTabs()
    end
end

function DiceSim:InviteSessionMember(name)
    if not self.ActiveSessionId or self.SessionMode ~= "host" then
        print("DiceSim: host a session before inviting players.")
        return
    end

    local key = self:GetSessionMemberKey(name)
    if self:IsSelfSessionMember(key) then
        print("DiceSim: you are already in your own session.")
        return
    end
    self.SessionPlayers = self.SessionPlayers or {}
    if not self.SessionRosterLocked then
        self:InitializeSessionRosterFromGroup()
    end
    self.SessionRosterLocked = true
    self.SessionPendingInvites = self.SessionPendingInvites or {}
    self.SessionPendingInvites[key] = true
    self:SendSessionMessage("INVITE:" .. self.ActiveSessionId .. ":" .. key)
    self:SendSessionMessageTo("INVITE:" .. self.ActiveSessionId .. ":" .. key, key)
    self:AddEventLogEntry("Invited " .. key .. " to the session.")
    self:RefreshSessionPanel()
end

function DiceSim:KickSessionMember(name)
    if not self.ActiveSessionId or self.SessionMode ~= "host" then
        print("DiceSim: only the host can kick session members.")
        return
    end

    if not self.SessionRosterLocked then
        self:InitializeSessionRosterFromGroup()
    end

    local key = self:GetSessionMemberKey(name)
    if self:IsSelfSessionMember(key) then
        print("DiceSim: you cannot kick yourself from your own session.")
        return
    end
    self.SessionPlayers = self.SessionPlayers or {}
    self.SessionPlayers[key] = nil
    self.SessionAssistants = self.SessionAssistants or {}
    self.SessionAssistants[key] = nil
    self.SessionPendingInvites = self.SessionPendingInvites or {}
    self.SessionPendingInvites[key] = nil
    self:SendSessionMessage("KICK:" .. self.ActiveSessionId .. ":" .. key)
    self:SendSessionMessageTo("KICK:" .. self.ActiveSessionId .. ":" .. key, key)
    self:AddEventLogEntry("Kicked " .. key .. " from the session.")
    self:SaveSessionSnapshot()
    if self.RefreshCharacterTabs then
        self:RefreshCharacterTabs()
    end
end

function DiceSim:ToggleAssistant(name)
    name = self:GetSessionMemberKey(name)
    if self:IsSelfSessionMember(name) then
        return
    end

    self.SessionAssistants = self.SessionAssistants or {}
    self.SessionAssistants[name] = not self.SessionAssistants[name] or nil
    self:AddEventLogEntry(name .. (self.SessionAssistants[name] and " promoted to DM assistant." or " demoted from DM assistant."))
    self:SaveSessionSnapshot()
    self:RefreshPermissions()
end

function DiceSim:ToggleDMRosterMenu(anchor, mode)
    if self.DMRosterMenu and self.DMRosterMenu:IsMenuOpen() and self.DMRosterMenu.Mode == mode then
        self.DMRosterMenu:CloseMenu()
        return
    end

    local menu = self.DMRosterMenu
    if not menu then
        menu = CreateFrame("DropdownButton", "DiceSimDMRosterMenu", UIParent, "WowStyle1DropdownTemplate")
        menu:SetSize(1, 1)
        menu:SetAlpha(0)
        menu:EnableMouse(false)
        self.DMRosterMenu = menu
    end

    if menu:IsMenuOpen() then menu:CloseMenu() end

    local members = {}
    for _, member in ipairs(self:GetGroupMemberOptions()) do
        if mode ~= "assistant" or not self:IsSelfSessionMember(member.value) then
            table.insert(members, member)
        end
    end
    menu:SetSize(math.max(anchor:GetWidth(), 220), 1)
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    menu.Mode = mode
    menu:SetupMenu(function(_, rootDescription)
        rootDescription:SetTag("DICESIM_DM_ROSTER")
        for _, member in ipairs(members) do
            local memberKey = self:GetSessionMemberKey(member.value)
            local active = mode == "assistant" and self.SessionAssistants and self.SessionAssistants[memberKey]
                or mode == "player" and not (self.SessionHiddenPlayers and self.SessionHiddenPlayers[memberKey])
            local dot = active and "|cff43e46a\226\151\143|r" or "|cffff5757\226\151\143|r"
            rootDescription:CreateButton(dot .. "  " .. member.label, function()
                if mode == "assistant" then
                    DiceSim:ToggleAssistant(member.value)
                else
                    DiceSim:ToggleSessionMember(member.value)
                end
                if menu:IsMenuOpen() then menu:CloseMenu() end
            end)
        end
    end)
    menu:OpenMenu()
end

function DiceSim:AnnounceRaidWarning(text)
    text = string.match(text or "", "^%s*(.-)%s*$")
    if text == "" then
        return
    end

    self:ShowAnnouncementPopup(text)
    self:SendAnnouncementMessage(text)

    if SendChatMessage and IsInRaid and IsInRaid() then
        SendChatMessage(text, "RAID_WARNING")
    elseif SendChatMessage and IsInGroup and IsInGroup() then
        SendChatMessage(text, "PARTY")
    else
        print("DiceSim announcement: " .. text)
    end

    self:AddEventLogEntry("Raid Announce: " .. text)
end
