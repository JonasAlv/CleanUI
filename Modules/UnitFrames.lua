local _, UI = ...

UI.Modules["UnitFrames"] = function()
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