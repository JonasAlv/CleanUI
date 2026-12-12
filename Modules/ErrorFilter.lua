local _, UI = ...

UI.Modules["ErrorFilter"] = function()
    UIErrorsFrame:UnregisterEvent("UI_ERROR_MESSAGE")

    local ExactBlacklist = {}
    local function SafeAdd(constant)
        if constant then
            ExactBlacklist[constant] = true
        end
    end

    SafeAdd(ERR_OUT_OF_ENERGY)
    SafeAdd(ERR_OUT_OF_MANA)
    SafeAdd(ERR_OUT_OF_RAGE)
    SafeAdd(ERR_NO_ATTACK_TARGET)
    SafeAdd(ERR_INVALID_TARGET)
    SafeAdd(ERR_OUT_OF_RANGE)
    SafeAdd(ERR_SPELL_COOLDOWN)
    SafeAdd(ERR_ABILITY_COOLDOWN)
    SafeAdd(ERR_BADATTACKFACING)
    SafeAdd(ERR_BADATTACKPOS)
    SafeAdd(SPELL_FAILED_NOT_READY)
    SafeAdd(SPELL_FAILED_OUT_OF_RANGE)

    local FallbackKeywords = {
        "moving", "interrupted", "silenced", "stunned", "dead", "reagents", "focus"
    }

    UI.OnEvent("UI_ERROR_MESSAGE", function(event, msg)
        if not msg then return end
        if ExactBlacklist[msg] then return end

        local lowerMsg = msg:lower()
        for _, pattern in ipairs(FallbackKeywords) do
            if lowerMsg:find(pattern, 1, true) then
                return
            end
        end

        UIErrorsFrame:AddMessage(msg, 1.0, 0.1, 0.1, 1.0)
    end)
end
