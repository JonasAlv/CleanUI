local _, UI = ...
UI.Modules = {}

local standardClasses = {
    WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true,
    PRIEST = true, DEATHKNIGHT = true, SHAMAN = true, MAGE = true,
    WARLOCK = true, DRUID = true,
    BARBARIAN = true, REAPER = true, CHRONOMANCER = true, CULTIST = true, DEMONHUNTER = true,
    FLESHWARDEN = true, GUARDIAN = true, HERO = true, MONK = true, NECROMANCER = true, PROPHET = true, PYROMANCER = true,
    RANGER = true, SONOFARUGAL = true, SPIRITMAGE = true, STARCALLER = true, STORMBRINGER = true, SUNCLERIC = true, TINKER = true, WILDWALKER = true, WITCHDOCTOR = true, WITCHHUNTER = true
}

function UI.GetClassColor(class, fallback)
    return (class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]) or fallback
end

function UI.EscapePattern(str)
    return (str:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"))
end

function UI.CapNumericValue(value)
    if not value then return "0" end
    if value >= 1e9 then
        return ("%.1fG"):format(value / 1e9)
    elseif value >= 1e6 then
        return ("%.1fM"):format(value / 1e6)
    elseif value >= 1e3 then
        return ("%.1fk"):format(value / 1e3)
    end
    return tostring(value)
end

-- Centralized event & addon-load dispatcher
local EventFrame = CreateFrame("Frame")
local EventHandlers = {}
local AddonCallbacks = {}

EventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        local addon = ...
        local callbacks = AddonCallbacks[addon]
        if callbacks then
            AddonCallbacks[addon] = nil
            for _, fn in ipairs(callbacks) do
                fn(addon)
            end
        end
    end

    local handlers = EventHandlers[event]
    if handlers then
        for _, fn in ipairs(handlers) do
            fn(event, ...)
        end
    end
end)

function UI.OnEvent(event, handler)
    if not EventHandlers[event] then
        EventHandlers[event] = {}
        EventFrame:RegisterEvent(event)
    end
    table.insert(EventHandlers[event], handler)
end

function UI.OnAddonLoaded(addonName, handler)
    if IsAddOnLoaded and IsAddOnLoaded(addonName) then
        handler(addonName)
        return
    end
    if not AddonCallbacks[addonName] then
        AddonCallbacks[addonName] = {}
        EventFrame:RegisterEvent("ADDON_LOADED")
    end
    table.insert(AddonCallbacks[addonName], handler)
end

-- Shared tooltip hook and line-scanning seam
function UI.GetTooltips()
    return { GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2 }
end

function UI.HookTooltips(scriptName, handler)
    for _, tt in ipairs(UI.GetTooltips()) do
        if tt then
            tt:HookScript(scriptName, handler)
        end
    end
end

function UI.ForEachTooltipLine(tooltip, visitor, includeRight)
    local name = tooltip and tooltip:GetName()
    if not name then return end
    for i = 1, tooltip:NumLines() do
        local left = _G[name .. "TextLeft" .. i]
        local right = includeRight and _G[name .. "TextRight" .. i] or nil
        if left or right then
            visitor(left, right, i)
        end
    end
end

function UI.GetUnitColor(unit)
    if not unit or not UnitExists(unit) then return 0, 1, 0 end
    if UnitIsPlayer(unit) then
        local _, class = UnitClass(unit)
        local color = UI.GetClassColor(class)
        if color then return color.r, color.g, color.b end
    end
    if UnitIsTapped(unit) and not UnitIsTappedByPlayer(unit) then
        return 0.5, 0.5, 0.5
    end
    if (UnitIsDead(unit) or UnitIsGhost(unit) or not UnitIsConnected(unit)) and not UnitIsPlayer(unit) then
        return 0.5, 0.5, 0.5
    end
    if UnitSelectionColor then
        return UnitSelectionColor(unit)
    end
    return 0, 1, 0
end

function UI.ProtectFrame(healthBar)
    if not healthBar or healthBar.hooked then return end

    hooksecurefunc(healthBar, "SetStatusBarColor", function(self, r, g, b)
        if self.isCleanUI_Updating then return end
        local parent = self:GetParent()
        local unit = parent.unit or (parent:GetParent() and parent:GetParent().unit)
        if not unit then return end

        if UnitIsPlayer(unit) then
            local _, tClass = UnitClass(unit)
            if tClass and standardClasses[tClass] then
                local color = UI.GetClassColor(tClass)
                if color then
                    self.isCleanUI_Updating = true
                    self:SetStatusBarColor(color.r, color.g, color.b)
                    self.isCleanUI_Updating = false
                end
            end
        elseif CleanUIPositions and CleanUIPositions.BigHealthBars then
            local ur, ug, ub = UI.GetUnitColor(unit)
            self.isCleanUI_Updating = true
            self:SetStatusBarColor(ur, ug, ub)
            self.isCleanUI_Updating = false
        end
    end)
    healthBar.hooked = true
end

function UI.ApplyClassTheme(unit)
    if not (unit and UnitExists(unit)) then return end

    if not UnitIsPlayer(unit) then 
        local p = (unit == "player" and PlayerPortrait) or 
                  (unit == "target" and TargetFramePortrait) or 
                  (unit == "focus" and FocusFramePortrait)
        if p and UI.SetClassPortrait then UI.SetClassPortrait(p, unit) end
        return 
    end

    local main, p
    if unit == "player" then main, p = PlayerFrame, PlayerPortrait
    elseif unit == "target" then main, p = TargetFrame, TargetFramePortrait
    elseif unit == "focus" then main, p = FocusFrame, FocusFramePortrait
    elseif unit == "targettarget" then main, p = TargetFrameToT, TargetFrameToTPortrait
    elseif unit == "focustarget" then main, p = FocusFrameToT, FocusFrameToTPortrait
    elseif unit == "pet" then main, p = PetFrame, PetPortrait
    else
        local partyId = string.match(unit, "^party(%d)$")
        if partyId then
            main, p = _G["PartyMemberFrame"..partyId], _G["PartyMemberFrame"..partyId.."Portrait"]
        end
    end

    if not (CleanUIPositions and CleanUIPositions.BigHealthBars) then
        local _, classToUse = UnitClass(unit)
        if classToUse and standardClasses[classToUse] then
            local color = UI.GetClassColor(classToUse)
            if color then
                if unit == "player" and UI.PlayerNameBG then
                    UI.PlayerNameBG:SetVertexColor(color.r, color.g, color.b, 1)
                elseif main and main.nameBackground then
                    main.nameBackground:SetVertexColor(color.r, color.g, color.b, 1)
                end
            end
        end
    end

    if UI.SetClassPortrait then
        UI.SetClassPortrait(p, unit)
    end
end

local function OnCoreLifecycle(event)
    CleanUIPositions = CleanUIPositions or {}
    
    if CleanUIClassPortraits == nil then 
        CleanUIClassPortraits = true 
    end
    
    if CleanUIPositions.HideBarBg == nil then 
        CleanUIPositions.HideBarBg = true 
    end

    if event == "PLAYER_LOGIN" then
        if CleanUIPositions.EnableCharItems == nil then CleanUIPositions.EnableCharItems = true end
        if CleanUIPositions.EnableStatsColors == nil then CleanUIPositions.EnableStatsColors = true end
        if CleanUIPositions.EnableTooltipsTheming == nil then CleanUIPositions.EnableTooltipsTheming = true end
        if CleanUIPositions.EnableParty == nil then CleanUIPositions.EnableParty = true end
        if CleanUIPositions.EnableTooltip == nil then CleanUIPositions.EnableTooltip = true end
        if CleanUIPositions.EnableErrorFilter == nil then CleanUIPositions.EnableErrorFilter = true end
        if CleanUIPositions.EnableUnitFrames == nil then CleanUIPositions.EnableUnitFrames = true end
        if CleanUIPositions.BigHealthBars == nil then CleanUIPositions.BigHealthBars = true end

        if CleanUIPositions.EnableCharItems and UI.Modules["CharItems"] then UI.Modules["CharItems"]() end
        if CleanUIPositions.EnableStatsColors and UI.Modules["StatsColors"] then UI.Modules["StatsColors"]() end
        if CleanUIPositions.EnableTooltipsTheming and UI.Modules["TooltipsTheming"] then UI.Modules["TooltipsTheming"]() end
        if CleanUIPositions.EnableParty and UI.Modules["Party"] then UI.Modules["Party"]() end
        if CleanUIPositions.EnableTooltip and UI.Modules["Tooltip"] then UI.Modules["Tooltip"]() end
        if CleanUIPositions.EnableErrorFilter and UI.Modules["ErrorFilter"] then UI.Modules["ErrorFilter"]() end
        if CleanUIPositions.EnableUnitFrames and UI.Modules["UnitFrames"] then UI.Modules["UnitFrames"]() end
        
        -- Portraits always load as a core utility tool when UI is active
        if UI.Modules["Portraits"] then UI.Modules["Portraits"]() end
    end

    if TargetFrameToTHealthBar then UI.ProtectFrame(TargetFrameToTHealthBar) end
    if FocusFrameToTHealthBar then UI.ProtectFrame(FocusFrameToTHealthBar) end
    
    if UI.RefreshPortraits then 
        UI.RefreshPortraits() 
    end
end

UI.OnEvent("PLAYER_LOGIN", OnCoreLifecycle)
UI.OnEvent("PLAYER_ENTERING_WORLD", OnCoreLifecycle)

SLASH_CLEANUI1 = "/cleanui"
SlashCmdList["CLEANUI"] = function(msg)
    msg = (msg or ""):lower()
    
    if msg == "reset" then
        CleanUIPositions = {} 
        CleanUIPositions.HideBarBg = true 
        CleanUIPositions.BigHealthBars = true
        CleanUIPositions.MinimapIcon = { hide = false }
        CleanUIClassPortraits = true

        if UI.ResetPositions then
            UI.ResetPositions()
        end

        print("|cff00ff00CleanUI:|r UI reset to defaults. Reloading...")
        ReloadUI()

    elseif msg == "portrait" then
        CleanUIClassPortraits = not CleanUIClassPortraits
        if UI.RefreshPortraits then UI.RefreshPortraits() end
        print("|cff00ff00CleanUI:|r Portraits set to " .. (CleanUIClassPortraits and "|cff00ff00Class Icons|r" or "|cffff00003D Faces|r"))
    
    else
        InterfaceOptionsFrame_OpenToCategory("CleanUI")
        InterfaceOptionsFrame_OpenToCategory("CleanUI")
    end
end

hooksecurefunc("TargetofTarget_Update", function(self)
    if InCombatLockdown() then return end
    if self ~= TargetFrameToT and self ~= FocusFrameToT then return end
    local name = (self == TargetFrameToT) and "TargetFrameToT" or "FocusFrameToT"
    local parent = (self == TargetFrameToT) and TargetFrame or FocusFrame

    if not CleanUIPositions or not CleanUIPositions[name] then
        self:ClearAllPoints()
        self:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -10, -10)
    end
end)