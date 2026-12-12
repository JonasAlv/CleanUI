local _, UI = ...

UI.Modules["Party"] = function()
    local UnitExists = UnitExists
    local UnitIsPlayer = UnitIsPlayer
    local UnitClass = UnitClass
    local InCombatLockdown = InCombatLockdown
    local GetNumRaidMembers = GetNumRaidMembers
    local GetCVar = GetCVar
    local _G = _G

    local anchor = CreateFrame("Frame", "CleanUIPartyAnchor", UIParent)
    anchor:SetSize(130, 250)
    anchor:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 15, -150)
    anchor:SetFrameStrata("BACKGROUND")

    if UI.MakeMovableAndSave then
        UI.MakeMovableAndSave(anchor, "PartyAnchor")
    end

    for i = 1, 4 do
        local pf = _G["PartyMemberFrame"..i]
        if pf then
            UI.ProtectFrame(_G["PartyMemberFrame"..i.."HealthBar"])
            local petH = _G["PartyMemberFrame"..i.."PetFrameHealthBar"]
            if petH then UI.ProtectFrame(petH) end
        end
    end

    local needsUpdate = false

    function UI.UpdatePartyLayout()
        if InCombatLockdown() then
            needsUpdate = true
            return
        end

        local cvarValue = GetCVar("useCompactPartyFrames")
        local useRaidStyle = (cvarValue and cvarValue == "1") or false
        
        local isInRaid = GetNumRaidMembers() > 0

        for i = 1, 4 do
            local pf = _G["PartyMemberFrame"..i]
            local pet = _G["PartyMemberFrame"..i.."PetFrame"]
            local unit = "party"..i

            if pf then
                local exists = UnitExists(unit)
                
                if exists and not isInRaid and not useRaidStyle then
                    pf:Show() 
                    pf:SetAlpha(1)

                    pf:ClearAllPoints()
                    if i == 1 then
                        pf:SetPoint("TOPLEFT", anchor, "TOPLEFT", 0, 0)
                    else
                        local prev = _G["PartyMemberFrame"..(i-1)]
                        pf:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -10)
                    end

                    UI.ApplyClassTheme(unit)
                    if pet then
                        if UnitExists("partypet"..i) then
                            pet:Show(); pet:SetAlpha(1)
                            UI.ApplyClassTheme("partypet"..i)
                        else
                            pet:Hide()
                        end
                    end
                else
                    pf:Hide()
                    pf:SetAlpha(0)
                end
            end
        end
        needsUpdate = false
    end

    local function OnPartyEvent(event, arg1)
        if event == "PLAYER_REGEN_ENABLED" then
            if needsUpdate then UI.UpdatePartyLayout() end
        elseif event == "CVAR_UPDATE" then
            if arg1 == "useCompactPartyFrames" then
                UI.UpdatePartyLayout()
            end
        else
            UI.UpdatePartyLayout()
        end
    end

    UI.OnEvent("PARTY_MEMBERS_CHANGED", OnPartyEvent)
    UI.OnEvent("RAID_ROSTER_UPDATE", OnPartyEvent)
    UI.OnEvent("CVAR_UPDATE", OnPartyEvent)
    UI.OnEvent("PLAYER_ENTERING_WORLD", OnPartyEvent)
    UI.OnEvent("UNIT_PET", OnPartyEvent)
    UI.OnEvent("PLAYER_REGEN_ENABLED", OnPartyEvent)
    UI.OnEvent("PLAYER_ROLES_ASSIGNED", OnPartyEvent)
    UI.OnEvent("LFG_ROLE_UPDATE", OnPartyEvent)
end