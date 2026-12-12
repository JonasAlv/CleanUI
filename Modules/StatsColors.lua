local _, UI = ...

function UI.ColorizeStatText(text, statColorsHex)
    if not text then return text, false end
    local modified = false
    for stat, hex in pairs(statColorsHex) do
        local escaped = UI.EscapePattern(stat)
        if text:find(stat, 1, true) and not text:find("|cff" .. hex, 1, true) then
            local newText = text:gsub("(%+?%-?%d+)(%s+)(" .. escaped .. ")", "%1%2|cff" .. hex .. "%3|r")
            if newText ~= text then
                text = newText
                modified = true
            end
        end
    end
    return text, modified
end

UI.Modules["StatsColors"] = function()
    local StatColorsHex = {
        [SPELL_STAT1_NAME] = "ff2a2a",
        [SPELL_STAT2_NAME] = "39ff14",
        [SPELL_STAT3_NAME] = "ff9500",
        [SPELL_STAT4_NAME] = "00e5ff",
        [SPELL_STAT5_NAME] = "e040ff",
        ["All Stats"] = "ffea00",
    }

    local StatColorsRGB = {
        [SPELL_STAT1_NAME] = {1.00, 0.16, 0.16},
        [SPELL_STAT2_NAME] = {0.22, 1.00, 0.08},
        [SPELL_STAT3_NAME] = {1.00, 0.58, 0.00},
        [SPELL_STAT4_NAME] = {0.00, 0.90, 1.00},
        [SPELL_STAT5_NAME] = {0.88, 0.25, 1.00},
    }

    local function ColorizeTooltipStats(self)
        UI.ForEachTooltipLine(self, function(left)
            if left then
                local newText, modified = UI.ColorizeStatText(left:GetText(), StatColorsHex)
                if modified then
                    left:SetText(newText)
                end
            end
        end)
    end

    UI.HookTooltips("OnTooltipSetItem", ColorizeTooltipStats)

    local StatMonitor = CreateFrame("Frame", nil, PaperDollFrame)
    local timer = 0

    StatMonitor:SetScript("OnUpdate", function(self, elapsed)
        timer = timer + elapsed
        if timer >= 0.1 then
            timer = 0
            local sides = {"Left", "Right"}
            for _, side in ipairs(sides) do
                for i = 1, 6 do
                    local label = _G["PlayerStatFrame" .. side .. i .. "Label"] or _G["PlayerStat" .. side .. i .. "Label"]
                    if label then
                        local text = label:GetText()
                        if text then
                            local matched = false
                            for statName, color in pairs(StatColorsRGB) do
                                if text:find(statName, 1, true) then
                                    label:SetTextColor(color[1], color[2], color[3])
                                    matched = true
                                    break
                                end
                            end
                            if not matched then
                                label:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
                            end
                        end
                    end
                end
            end
        end
    end)
end