local _, UI = ...

UI.Modules["Tooltip"] = function()
    hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tooltip, parent)
        tooltip:SetOwner(parent, "ANCHOR_NONE")
        tooltip:SetClampedToScreen(true)
        tooltip:ClearAllPoints()
        tooltip:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -15, 15)
    end)

    local function IsAllowedInCombat(tooltip)
        local hasItem, hasSpell = tooltip:GetItem(), tooltip:GetSpell()
        if hasItem or hasSpell then return true end
        local owner = tooltip:GetOwner()
        local ownerName = owner and owner:GetName() or ""
        return ownerName:find("Buff") or ownerName:find("Debuff")
    end

    local function ApplyOutline(fontString)
        if not fontString then return end
        local font, size, flags = fontString:GetFont()
        if font and not (flags and flags:find("OUTLINE")) then
            fontString:SetFont(font, size, "OUTLINE")
        end
    end

    local function StyleTooltipAppearance(self)
        if InCombatLockdown() and not IsAllowedInCombat(self) then
            self:Hide()
            return
        end

        if not self:IsShown() then return end

        self:SetBackdropColor(0.01, 0.01, 0.01, 0.92)
        self:SetBackdropBorderColor(0.15, 0.15, 0.15)

        UI.ForEachTooltipLine(self, function(left, right)
            ApplyOutline(left)
            ApplyOutline(right)
        end, true)

        if GameTooltipStatusBar and self == GameTooltip then
            local _, unit = self:GetUnit()
            if unit and UnitIsPlayer(unit) then
                local _, class = UnitClass(unit)
                local color = UI.GetClassColor(class)
                if color then
                    GameTooltipStatusBar:SetStatusBarColor(color.r, color.g, color.b)
                end
            end
        end
    end

    local function UpdateTooltipPosition(self)
        if InCombatLockdown() and not IsAllowedInCombat(self) then
            self:Hide()
            return
        end

        if not self:IsShown() then return end

        if self == GameTooltip and (self:GetItem() or self:GetSpell()) then
            self:ClearAllPoints()
            local x, y = GetCursorPosition()
            local scale = self:GetEffectiveScale()
            self:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", (x / scale) + 15, (y / scale) + 15)
        end
    end

    UI.HookTooltips("OnShow", StyleTooltipAppearance)
    UI.HookTooltips("OnTooltipSetItem", StyleTooltipAppearance)
    UI.HookTooltips("OnTooltipSetSpell", StyleTooltipAppearance)
    UI.HookTooltips("OnTooltipSetUnit", StyleTooltipAppearance)
    UI.HookTooltips("OnUpdate", UpdateTooltipPosition)

    UI.OnEvent("PLAYER_REGEN_DISABLED", function()
        if GameTooltip:IsShown() and not IsAllowedInCombat(GameTooltip) then
            GameTooltip:Hide()
        end
    end)
end