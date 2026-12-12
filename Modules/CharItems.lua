local _, UI = ...

local GearStyleByQuality = {
    [2] = { scale = 1.8, extraScale = 1.8,  speed = 1.0, drop = -0.3, pulse = false },
    [3] = { scale = 1.8, extraScale = 1.95, speed = 1.2, drop = -0.4, pulse = true  },
    [4] = { scale = 1.8, extraScale = 2.05, speed = 0.8, drop = -0.5, pulse = true  },
    [5] = { scale = 1.8, extraScale = 2.2,  speed = 0.4, drop = -0.7, pulse = true  },
}

function UI.GetGearStyle(quality)
    if not quality or quality <= 1 then return nil end
    return GearStyleByQuality[quality] or GearStyleByQuality[5]
end

UI.Modules["CharItems"] = function()
    local SimpleRarity = {
        [2] = {0.12, 0.80, 0.00},
        [3] = {0.00, 0.50, 0.90},
        [4] = {0.65, 0.20, 0.90},
        [5] = {1.00, 0.45, 0.00},
    }

    local GearEquipLocs = {
        INVTYPE_HEAD = true, INVTYPE_NECK = true, INVTYPE_SHOULDER = true,
        INVTYPE_CHEST = true, INVTYPE_ROBE = true, INVTYPE_WAIST = true,
        INVTYPE_LEGS = true, INVTYPE_FEET = true, INVTYPE_WRIST = true,
        INVTYPE_HAND = true, INVTYPE_FINGER = true, INVTYPE_TRINKET = true,
        INVTYPE_CLOAK = true, INVTYPE_WEAPON = true, INVTYPE_SHIELD = true,
        INVTYPE_2HWEAPON = true, INVTYPE_WEAPONMAINHAND = true,
        INVTYPE_WEAPONOFFHAND = true, INVTYPE_HOLDABLE = true,
        INVTYPE_RANGED = true, INVTYPE_THROWN = true,
        INVTYPE_RANGEDRIGHT = true, INVTYPE_RELIC = true,
    }

    local function StyleItemIcon(button, link)
        if not button then return end

        if not button.CleanUIGlow then
            local glow = button:CreateTexture(nil, "OVERLAY")
            glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
            glow:SetBlendMode("ADD")
            glow:SetPoint("CENTER")
            button.CleanUIGlow = glow

            local extraGlow = button:CreateTexture(nil, "OVERLAY")
            extraGlow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
            extraGlow:SetBlendMode("ADD")
            extraGlow:SetPoint("CENTER")
            button.CleanUIExtraGlow = extraGlow

            local ag = extraGlow:CreateAnimationGroup()
            
            local a1 = ag:CreateAnimation("Alpha")
            a1:SetOrder(1)
            a1:SetSmoothing("IN_OUT")
            
            local a2 = ag:CreateAnimation("Alpha")
            a2:SetOrder(2)
            a2:SetSmoothing("IN_OUT")
            
            ag:SetLooping("REPEAT")
            
            extraGlow.Anim = ag
            extraGlow.FadeOut = a1
            extraGlow.FadeIn = a2

            local ilvlText = button:CreateFontString(nil, "OVERLAY")
            ilvlText:SetFont("Fonts\\FRIZQT__.TTF", 14, "OUTLINE")
            ilvlText:SetPoint("CENTER", 1, 0)
            button.CleanUI_ILvl = ilvlText
        end

        button.CleanUIGlow:Hide()
        button.CleanUIExtraGlow:Hide()
        button.CleanUIExtraGlow.Anim:Stop()
        button.CleanUI_ILvl:SetText("")
        button.CleanUI_ILvl:SetTextColor(1, 1, 1)
        button.CleanUIGlow:SetAlpha(0.6)
        button.CleanUIExtraGlow:SetAlpha(0.8)

        if link then
            local _, _, quality, ilvl, _, _, _, _, equipLoc = GetItemInfo(link)
            
            if equipLoc and GearEquipLocs[equipLoc] then
                if quality and quality > 1 then
                    local r, g, b
                    if SimpleRarity[quality] then
                        r, g, b = SimpleRarity[quality][1], SimpleRarity[quality][2], SimpleRarity[quality][3]
                    else
                        r, g, b = GetItemQualityColor(quality)
                    end
                    
                    local style = UI.GetGearStyle(quality)
                    local w, h = button:GetWidth(), button:GetHeight()

                    button.CleanUIGlow:SetSize(w * style.scale, h * style.scale)
                    button.CleanUIGlow:SetVertexColor(r, g, b, 0.6)
                    button.CleanUIGlow:Show()

                    if style.pulse then
                        button.CleanUIExtraGlow:SetSize(w * style.extraScale, h * style.extraScale)
                        button.CleanUIExtraGlow:SetVertexColor(r, g, b, 0.8)

                        button.CleanUIExtraGlow.FadeOut:SetChange(style.drop)
                        button.CleanUIExtraGlow.FadeOut:SetDuration(style.speed)

                        button.CleanUIExtraGlow.FadeIn:SetChange(math.abs(style.drop))
                        button.CleanUIExtraGlow.FadeIn:SetDuration(style.speed)

                        button.CleanUIExtraGlow.Anim:Play()
                        button.CleanUIExtraGlow:Show()
                    end
                    
                    button.CleanUI_ILvl:SetTextColor(r, g, b)
                end

                if ilvl and ilvl > 1 then
                    button.CleanUI_ILvl:SetText(ilvl)
                end
            end
        end
    end

    hooksecurefunc("PaperDollItemSlotButton_Update", function(button)
        if not button then return end
        local id = button:GetID()
        local link = GetInventoryItemLink("player", id)
        StyleItemIcon(button, link)
    end)

    local function HookInspect()
        hooksecurefunc("InspectPaperDollItemSlotButton_Update", function(button)
            if not button then return end
            local id = button:GetID()
            local unit = InspectFrame and InspectFrame.unit or "target"
            local link = GetInventoryItemLink(unit, id)
            StyleItemIcon(button, link)
        end)
    end

    UI.OnAddonLoaded("Blizzard_InspectUI", HookInspect)

    local function OnInspectEvent(event, arg1)
        if InspectFrame and InspectFrame:IsShown() and InspectPaperDollFrame_Update then
            if event == "INSPECT_READY" then
                if InspectFrame.unit and arg1 == UnitGUID(InspectFrame.unit) then
                    InspectPaperDollFrame_Update()
                end
            elseif event == "GET_ITEM_INFO_RECEIVED" then
                InspectPaperDollFrame_Update()
            end
        end
    end

    UI.OnEvent("INSPECT_READY", OnInspectEvent)
    UI.OnEvent("GET_ITEM_INFO_RECEIVED", OnInspectEvent)

    local equipmentSlotButtons = {
        [1] = CharacterHeadSlot,
        [2] = CharacterNeckSlot,
        [3] = CharacterShoulderSlot,
        [4] = CharacterShirtSlot,
        [5] = CharacterChestSlot,
        [6] = CharacterWaistSlot,
        [7] = CharacterLegsSlot,
        [8] = CharacterFeetSlot,
        [9] = CharacterWristSlot,
        [10] = CharacterHandsSlot,
        [11] = CharacterFinger0Slot,
        [12] = CharacterFinger1Slot,
        [13] = CharacterTrinket0Slot,
        [14] = CharacterTrinket1Slot,
        [15] = CharacterBackSlot,
        [16] = CharacterMainHandSlot,
        [17] = CharacterSecondaryHandSlot,
        [18] = CharacterRangedSlot,
        [19] = CharacterTabardSlot,
    }

    UI.OnEvent("PLAYER_EQUIPMENT_CHANGED", function(event, slotId)
        local button = equipmentSlotButtons[slotId]
        if button and PaperDollItemSlotButton_Update then
            PaperDollItemSlotButton_Update(button)
        end
    end)
end