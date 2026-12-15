local _, UI = ...

local TEXTURE_BASE = "Interface\\AddOns\\CleanUI\\Media\\UnitFrames\\"

local ClassificationTextures = {
    elite = TEXTURE_BASE .. "UI-TargetingFrame-Elite",
    worldboss = TEXTURE_BASE .. "UI-TargetingFrame-Elite",
    rareelite = TEXTURE_BASE .. "UI-TargetingFrame-Rare-Elite",
    rare = TEXTURE_BASE .. "UI-TargetingFrame-Rare",
}

function UI.GetClassificationTexture(classification, forceNormal)
    if forceNormal then
        return TEXTURE_BASE .. "UI-TargetingFrame"
    end
    return ClassificationTextures[classification] or (TEXTURE_BASE .. "UI-TargetingFrame")
end

UI.Modules["UnitFrames"] = function()
    local bigBars = CleanUIPositions and CleanUIPositions.BigHealthBars

    if not bigBars then
        local function CreatePlayerNameBackground()
            if not UI.PlayerNameBG then
                UI.PlayerNameBG = PlayerFrame:CreateTexture(nil, "ARTWORK", nil, -1)
                UI.PlayerNameBG:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-LevelBackground")
                UI.PlayerNameBG:SetPoint("TOPLEFT", PlayerFrame, "TOPLEFT", 106, -22)
                UI.PlayerNameBG:SetPoint("BOTTOMRIGHT", PlayerFrameHealthBar, "TOPRIGHT", 0, 1)
                UI.PlayerNameBG:SetTexCoord(1, 0, 0, 1)
            end

            local _, class = UnitClass("player")
            local color = UI.GetClassColor(class)
            if color then
                UI.PlayerNameBG:SetVertexColor(color.r, color.g, color.b, 1)
                UI.PlayerNameBG:Show()
            else
                UI.PlayerNameBG:Hide()
            end
        end
        CreatePlayerNameBackground()

        if TargetFrame_CheckFaction then
            hooksecurefunc("TargetFrame_CheckFaction", function(self)
                if not self.unit or not self.nameBackground then return end
                if UnitIsPlayer(self.unit) then
                    local _, class = UnitClass(self.unit)
                    local color = UI.GetClassColor(class)
                    if color then
                        self.nameBackground:SetVertexColor(color.r, color.g, color.b, 1)
                    end
                end
            end)
        end
    else
        local function StylePlayerFrame()
            PlayerFrameHealthBar.lockColor = true
            if not InCombatLockdown() then
                PlayerFrameHealthBar:SetWidth(119)
                PlayerFrameHealthBar:SetHeight(29)
                PlayerFrameHealthBar:ClearAllPoints()
                PlayerFrameHealthBar:SetPoint("TOPLEFT", 106, -22)
                if PlayerFrameHealthBarText then
                    PlayerFrameHealthBarText:ClearAllPoints()
                    PlayerFrameHealthBarText:SetPoint("CENTER", 50, 6)
                end
            end
            if PlayerFrameTexture then
                PlayerFrameTexture:SetTexture(TEXTURE_BASE .. "UI-TargetingFrame")
            end
            if PlayerStatusTexture then
                PlayerStatusTexture:SetTexture(TEXTURE_BASE .. "UI-Player-Status")
            end
            local r, g, b = UI.GetUnitColor("player")
            PlayerFrameHealthBar:SetStatusBarColor(r, g, b)
        end

        local function StyleTargetFrame(frame)
            if not frame then return end
            local name = frame:GetName()
            local healthbar = frame.healthbar or (name and _G[name .. "HealthBar"])
            local nameBg = frame.nameBackground or (name and _G[name .. "NameBackground"])
            local deadText = frame.deadText or (name and _G[name .. "TextureFrameDeadText"])

            if healthbar then
                healthbar.lockColor = true
            end
            if not InCombatLockdown() then
                if healthbar then
                    healthbar:SetWidth(119)
                    healthbar:SetHeight(29)
                    healthbar:ClearAllPoints()
                    healthbar:SetPoint("TOPLEFT", 7, -22)
                    if healthbar.TextString then
                        healthbar.TextString:ClearAllPoints()
                        healthbar.TextString:SetPoint("CENTER", -50, 6)
                    end
                end
                if deadText then
                    deadText:ClearAllPoints()
                    deadText:SetPoint("CENTER", -50, 6)
                end
                if nameBg then
                    nameBg:Hide()
                end
            end
        end

        StylePlayerFrame()
        StyleTargetFrame(TargetFrame)
        StyleTargetFrame(FocusFrame)

        if PlayerFrame_ToPlayerArt then
            hooksecurefunc("PlayerFrame_ToPlayerArt", StylePlayerFrame)
        end

        if PlayerFrame_ToVehicleArt then
            hooksecurefunc("PlayerFrame_ToVehicleArt", function()
                if not InCombatLockdown() then
                    PlayerFrameHealthBar:SetHeight(12)
                    if PlayerFrameHealthBarText then
                        PlayerFrameHealthBarText:ClearAllPoints()
                        PlayerFrameHealthBarText:SetPoint("CENTER", 50, 3)
                    end
                end
            end)
        end

        if TargetFrame_CheckClassification then
            hooksecurefunc("TargetFrame_CheckClassification", function(self, forceNormalTexture)
                local name = self:GetName()
                if name and name:match("^Boss%dTargetFrame$") then return end
                local border = self.borderTexture or (name and _G[name .. "TextureFrameTexture"])
                if not border then return end
                local classification = self.unit and UnitClassification(self.unit) or "normal"
                border:SetTexture(UI.GetClassificationTexture(classification, forceNormalTexture))
            end)
        end

        if TargetFrame_Update then
            hooksecurefunc("TargetFrame_Update", function(self)
                local name = self:GetName()
                local healthbar = self.healthbar or (name and _G[name .. "HealthBar"])
                local nameBg = self.nameBackground or (name and _G[name .. "NameBackground"])
                if nameBg then nameBg:Hide() end
                if healthbar and self.unit and UnitExists(self.unit) then
                    healthbar.lockColor = true
                    local r, g, b = UI.GetUnitColor(self.unit)
                    healthbar:SetStatusBarColor(r, g, b)
                end
            end)
        end

        if TargetFrame_CheckFaction then
            hooksecurefunc("TargetFrame_CheckFaction", function(self)
                local name = self:GetName()
                local healthbar = self.healthbar or (name and _G[name .. "HealthBar"])
                if healthbar and self.unit and UnitExists(self.unit) then
                    local r, g, b = UI.GetUnitColor(self.unit)
                    healthbar:SetStatusBarColor(r, g, b)
                end
            end)
        end

        for i = 1, 4 do
            local bossFrame = _G["Boss" .. i .. "TargetFrame"]
            if bossFrame then
                local border = bossFrame.borderTexture or _G["Boss" .. i .. "TargetFrameTextureFrameTexture"]
                if border then border:SetTexture(TEXTURE_BASE .. "UI-UnitFrame-Boss") end
                StyleTargetFrame(bossFrame)
            end
        end

        if BossTargetFrame_OnLoad then
            hooksecurefunc("BossTargetFrame_OnLoad", function(self)
                local name = self:GetName()
                local border = self.borderTexture or (name and _G[name .. "TextureFrameTexture"])
                if border then border:SetTexture(TEXTURE_BASE .. "UI-UnitFrame-Boss") end
                StyleTargetFrame(self)
            end)
        end

        if TextStatusBar_UpdateTextString then
            hooksecurefunc("TextStatusBar_UpdateTextString", function(textStatusBar)
                local textString = textStatusBar and textStatusBar.TextString
                if not textString or not textString:IsShown() then return end
                if textStatusBar ~= PlayerFrameHealthBar and textStatusBar ~= PlayerFrameManaBar
                   and textStatusBar ~= TargetFrameHealthBar and textStatusBar ~= TargetFrameManaBar
                   and textStatusBar ~= FocusFrameHealthBar and textStatusBar ~= FocusFrameManaBar then
                    return
                end
                local value = textStatusBar:GetValue()
                local _, valueMax = textStatusBar:GetMinMaxValues()
                if valueMax and valueMax > 0 then
                    local display = UI.CapNumericValue(value) .. "/" .. UI.CapNumericValue(valueMax)
                    if GetCVar("statusTextPercentage") == "1" then
                        local pct = math.ceil((value / valueMax) * 100)
                        display = display .. " (" .. pct .. "%)"
                    end
                    textString:SetText(display)
                end
            end)
        end
    end

    local function ApplyTextOutline(fontString)
        if not fontString then return end
        local font, size = fontString:GetFont()
        if font and size then
            fontString:SetFont(font, size, "OUTLINE")
            fontString:SetShadowOffset(1, -1)
            fontString:SetShadowColor(0, 0, 0, 1)
        end
    end

    ApplyTextOutline(PlayerName)
    ApplyTextOutline(TargetFrameTextureFrameName)
    ApplyTextOutline(FocusFrameTextureFrameName)
    ApplyTextOutline(TargetFrameToTTextureFrameName)
    ApplyTextOutline(FocusFrameToTTextureFrameName)

    local function OnUnitThemeEvent(event, unit)
        if event == "UNIT_TARGET" or event == "UNIT_PORTRAIT_UPDATE" then
            if unit == "target" then UI.ApplyClassTheme("targettarget")
            elseif unit == "focus" then UI.ApplyClassTheme("focustarget")
            elseif unit and string.match(unit, "^party") then UI.ApplyClassTheme(unit) end
        elseif event == "PLAYER_TARGET_CHANGED" then
            UI.ApplyClassTheme("target")
            UI.ApplyClassTheme("targettarget")
        elseif event == "PLAYER_FOCUS_CHANGED" then
            UI.ApplyClassTheme("focus")
            UI.ApplyClassTheme("focustarget")
        elseif event == "PARTY_MEMBERS_CHANGED" then
            for i = 1, 4 do UI.ApplyClassTheme("party"..i) end
            UI.ApplyClassTheme("player")
        elseif event == "PLAYER_ENTERING_WORLD" then
            UI.ApplyClassTheme("player")
        end
    end

    UI.OnEvent("UNIT_TARGET", OnUnitThemeEvent)
    UI.OnEvent("UNIT_PORTRAIT_UPDATE", OnUnitThemeEvent)
    UI.OnEvent("PLAYER_TARGET_CHANGED", OnUnitThemeEvent)
    UI.OnEvent("PLAYER_FOCUS_CHANGED", OnUnitThemeEvent)
    UI.OnEvent("PARTY_MEMBERS_CHANGED", OnUnitThemeEvent)
    UI.OnEvent("PLAYER_ENTERING_WORLD", OnUnitThemeEvent)

    UI.ProtectFrame(FocusFrameHealthBar)
    UI.ProtectFrame(FocusFrameToTHealthBar)
    UI.ProtectFrame(TargetFrameHealthBar)
    UI.ProtectFrame(TargetFrameToTHealthBar)
    UI.ProtectFrame(PlayerFrameHealthBar)
end