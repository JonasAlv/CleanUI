local _, UI = ...

local WHITE = {r = 1, g = 1, b = 1}

function UI.ColorizeDurabilityText(text, durabilityLabel)
    if not text or not durabilityLabel or not text:find(durabilityLabel, 1, true) then
        return text, false
    end
    local current, max = text:match("(%d+) / (%d+)")
    if not (current and max) then
        return text, false
    end
    local maxNum = tonumber(max)
    if not maxNum or maxNum == 0 then
        return text, false
    end
    local percent = tonumber(current) / maxNum
    local hex = "39ff14"
    if percent <= 0.3 then
        hex = "ff2a2a"
    elseif percent <= 0.7 then
        hex = "ffea00"
    end
    local newText = text:gsub("(%d+) / (%d+)", "|cff" .. hex .. "%1 / %2|r")
    return newText, newText ~= text
end

UI.Modules["TooltipsTheming"] = function()
    local function UpdateCharacterNameColor()
        if CharacterNameText then
            local _, pClass = UnitClass("player")
            local pColor = UI.GetClassColor(pClass, WHITE)
            CharacterNameText:SetTextColor(pColor.r, pColor.g, pColor.b)
        end
    end

    if CharacterFrame then
        CharacterFrame:HookScript("OnShow", UpdateCharacterNameColor)
    end

    UI.OnAddonLoaded("Blizzard_InspectUI", function()
        hooksecurefunc("InspectPaperDollFrame_OnShow", function()
            local unit = InspectFrame and InspectFrame.unit
            if unit and InspectNameText then
                local _, tClass = UnitClass(unit)
                local tColor = UI.GetClassColor(tClass, WHITE)
                InspectNameText:SetTextColor(tColor.r, tColor.g, tColor.b)
            end
        end)
    end)

    local function ColorizeDurability(self)
        UI.ForEachTooltipLine(self, function(left)
            if left then
                local newText, modified = UI.ColorizeDurabilityText(left:GetText(), DURABILITY)
                if modified then
                    left:SetText(newText)
                end
            end
        end)
    end

    UI.HookTooltips("OnTooltipSetItem", ColorizeDurability)
end