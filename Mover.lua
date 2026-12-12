local _, UI = ...

local GridFrame
local function ShowAlignmentGrid()
    if not GridFrame then
        GridFrame = CreateFrame("Frame", "CleanUIGrid", UIParent)
        GridFrame:SetAllPoints(UIParent)
        GridFrame:SetFrameStrata("BACKGROUND")

        local size = 64
        local width = GetScreenWidth()
        local height = GetScreenHeight()
        local centerX = width / 2
        local centerY = height / 2

        local vCenter = GridFrame:CreateTexture(nil, "ARTWORK")
        vCenter:SetTexture(0, 1, 0, 0.8)
        vCenter:SetWidth(1)
        vCenter:SetPoint("TOP", GridFrame, "TOP", 0, 0)
        vCenter:SetPoint("BOTTOM", GridFrame, "BOTTOM", 0, 0)

        local hCenter = GridFrame:CreateTexture(nil, "ARTWORK")
        hCenter:SetTexture(0, 1, 0, 0.8)
        hCenter:SetHeight(1)
        hCenter:SetPoint("LEFT", GridFrame, "LEFT", 0, 0)
        hCenter:SetPoint("RIGHT", GridFrame, "RIGHT", 0, 0)

        local numCols = math.ceil(centerX / size)
        for i = -numCols, numCols do
            if i ~= 0 then
                local line = GridFrame:CreateTexture(nil, "BACKGROUND")
                line:SetTexture(0, 0, 0, 0.6)
                line:SetWidth(1)
                line:SetPoint("TOPLEFT", GridFrame, "TOPLEFT", centerX + (i * size), 0)
                line:SetPoint("BOTTOMLEFT", GridFrame, "BOTTOMLEFT", centerX + (i * size), 0)
            end
        end

        local numRows = math.ceil(centerY / size)
        for i = -numRows, numRows do
            if i ~= 0 then
                local line = GridFrame:CreateTexture(nil, "BACKGROUND")
                line:SetTexture(0, 0, 0, 0.6)
                line:SetHeight(1)
                line:SetPoint("TOPLEFT", GridFrame, "TOPLEFT", 0, -(centerY + (i * size)))
                line:SetPoint("TOPRIGHT", GridFrame, "TOPRIGHT", 0, -(centerY + (i * size)))
            end
        end
    end
    GridFrame:Show()
end

local function HideAlignmentGrid()
    if GridFrame then GridFrame:Hide() end
end

local WelcomeMessageShown = false
local registeredFrames = {}

function UI.MakeMovableAndSave(frame, name)
    if not frame or frame.isMovableSet then return end
    CleanUIPositions = CleanUIPositions or {}
    table.insert(registeredFrames, { frame = frame, name = name })

    if not WelcomeMessageShown then
        print("|cff00ff00CleanUI:|r Hold Shift + Control + Left-Click to move frames.")
        WelcomeMessageShown = true
    end

    frame:SetMovable(true)
    frame:SetClampedToScreen(true)

    if not InCombatLockdown() then frame:EnableMouse(true) end
    frame:RegisterForDrag("LeftButton")

    if not InCombatLockdown() then
        if CleanUIPositions[name] then
            local p = CleanUIPositions[name]
            frame:ClearAllPoints()
            frame:SetPoint(p.pt, UIParent, p.rel or "UIParent", p.x or 0, p.y or 0)
            frame:SetUserPlaced(true)
        else
            frame:SetUserPlaced(false)
        end
    end

    local originalStrata = frame:GetFrameStrata()

    frame:HookScript("OnUpdate", function(self)
        if InCombatLockdown() then return end
        if (IsShiftKeyDown() and IsControlKeyDown()) or self.isCleanUIMoving then
            if self:GetFrameStrata() ~= "DIALOG" then
                self:SetFrameStrata("DIALOG")
            end
        elseif not self.isCleanUIMoving and self:GetFrameStrata() ~= originalStrata then
            self:SetFrameStrata(originalStrata)
        end
    end)

    frame:HookScript("OnMouseDown", function(self, btn)
        if not InCombatLockdown() and IsShiftKeyDown() and IsControlKeyDown() and btn == "LeftButton" then
            self:StartMoving()
            self.isCleanUIMoving = true
            ShowAlignmentGrid()
        end
    end)

    frame:HookScript("OnMouseUp", function(self)
        if self.isCleanUIMoving then
            self:StopMovingOrSizing()
            self.isCleanUIMoving = false
            HideAlignmentGrid()

            local pt, _, rel, x, y = self:GetPoint()
            if pt then
                CleanUIPositions = CleanUIPositions or {}
                CleanUIPositions[name] = {pt = pt, rel = rel or "UIParent", x = x or 0, y = y or 0}
                self:SetUserPlaced(true)
                print("|cff00ff00CleanUI:|r " .. name .. " position saved.")
            end
        end
    end)

    frame.isMovableSet = true
end

function UI.ResetPositions()
    if InCombatLockdown() then return end

    local function ResetFrame(f)
        if not f then return end
        if f.SetMovable then f:SetMovable(true) end
        f:SetUserPlaced(false)
        f:ClearAllPoints()
    end

    for _, entry in ipairs(registeredFrames) do
        ResetFrame(entry.frame)
    end

    for i = 1, 4 do
        ResetFrame(_G["PartyMemberFrame"..i])
        ResetFrame(_G["PartyMemberFrame"..i.."PetFrame"])
    end
end

UI.OnEvent("PLAYER_LOGIN", function()
    if PlayerFrame then UI.MakeMovableAndSave(PlayerFrame, "PlayerFrame") end
    if TargetFrame then UI.MakeMovableAndSave(TargetFrame, "TargetFrame") end
    if FocusFrame then UI.MakeMovableAndSave(FocusFrame, "FocusFrame") end
end)