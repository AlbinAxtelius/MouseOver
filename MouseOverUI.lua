--[[
    MouseOver UI - Create mouseover macros via a graphical interface
]]

local ADDON_NAME = "MouseOver"

local function CreateUI()
    if MouseOverUIFrame then
        return MouseOverUIFrame
    end

    local frame = CreateFrame("Frame", "MouseOverUIFrame", UIParent, "BackdropTemplate")
    frame:SetSize(320, 220)
    frame:SetPoint("CENTER", 0, 0)
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true,
        tileSize = 32,
        edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetFrameStrata("DIALOG")
    frame:Hide()

    -- Title
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -18)
    title:SetText("|cff00ff00" .. ADDON_NAME .. "|r - Mouseover Macros")

    -- Spell input label
    local spellLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    spellLabel:SetPoint("TOPLEFT", 24, -50)
    spellLabel:SetText("Spell name or ID:")

    -- Spell input
    local spellInput = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
    spellInput:SetSize(260, 24)
    spellInput:SetPoint("TOPLEFT", spellLabel, "BOTTOMLEFT", 0, -6)
    spellInput:SetAutoFocus(false)
    spellInput:SetMaxLetters(64)

    -- Friendly/Hostile checkbox
    local harmCheck = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
    harmCheck:SetPoint("TOPLEFT", spellInput, "BOTTOMLEFT", 0, -12)
    harmCheck.text:SetText("Hostile (damage) macro")
    harmCheck.text:SetTextColor(1, 1, 1)

    -- Create single macro button
    local createBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    createBtn:SetSize(140, 24)
    createBtn:SetPoint("TOPLEFT", harmCheck, "BOTTOMLEFT", 0, -16)
    createBtn:SetText("Create Macro")
    createBtn:SetScript("OnClick", function()
        if MouseOver.IsInCombat() then
            MouseOver.PrintError("Cannot create macros in combat.")
            return
        end
        local text = strtrim(spellInput:GetText() or "")
        if text == "" then
            MouseOver.Print("Enter a spell name or ID.")
            return
        end
        local spellName, spellID, iconID = MouseOver.GetSpellInfo(text)
        if not spellName then
            MouseOver.PrintError("Spell not found: " .. text)
            return
        end
        local ok, wasUpdate, err = MouseOver.CreateMacro(spellName, spellID, iconID, harmCheck:GetChecked())
        if ok then
            MouseOver.Print("Macro created for |cffffcc00" .. spellName .. "|r" .. (wasUpdate and " (updated)." or "."))
        else
            MouseOver.PrintError(err or "Failed to create macro.")
        end
    end)

    -- Create All Healing button
    local createAllHealBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    createAllHealBtn:SetSize(140, 24)
    createAllHealBtn:SetPoint("TOPLEFT", createBtn, "BOTTOMLEFT", 0, -10)
    createAllHealBtn:SetText("Create All Healing")
    createAllHealBtn:SetScript("OnClick", function()
        MouseOver.CmdCreateAll(false)
    end)

    -- Create All Damage button
    local createAllHarmBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    createAllHarmBtn:SetSize(140, 24)
    createAllHarmBtn:SetPoint("LEFT", createAllHealBtn, "RIGHT", 10, 0)
    createAllHarmBtn:SetText("Create All Damage")
    createAllHarmBtn:SetScript("OnClick", function()
        MouseOver.CmdCreateAll(true)
    end)

    -- Status text (macro slots)
    local statusText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusText:SetPoint("BOTTOM", 0, 16)
    statusText:SetTextColor(0.8, 0.8, 0.8)

    local function UpdateStatus()
        if MouseOver and MouseOver.HasMacroSlots then
            local numGlobal, numPerChar = GetNumMacros()
            statusText:SetText("Macro slots: " .. numPerChar .. "/18 per-char, " .. numGlobal .. "/120 account")
        end
    end

    frame:SetScript("OnShow", UpdateStatus)
    frame:SetScript("OnUpdate", function(self, elapsed)
        self.updateAccum = (self.updateAccum or 0) + elapsed
        if self.updateAccum > 1 then
            self.updateAccum = 0
            UpdateStatus()
        end
    end)

    -- Close button
    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", 4, 4)
    closeBtn:SetScript("OnClick", function()
        frame:Hide()
    end)

    -- Drag handle (title bar)
    local drag = CreateFrame("Frame", nil, frame)
    drag:SetPoint("TOPLEFT", 0, 0)
    drag:SetPoint("TOPRIGHT", 0, 0)
    drag:SetHeight(40)
    drag:EnableMouse(true)
    drag:SetScript("OnMouseDown", function() frame:StartMoving() end)
    drag:SetScript("OnMouseUp", function() frame:StopMovingOrSizing() end)

    return frame
end

-- Open the UI (called from slash or API)
function MouseOver_ShowUI()
    local frame = CreateUI()
    frame:Show()
end

-- Slash to open UI
SLASH_MOUSEOVERUI1 = "/moui"
SLASH_MOUSEOVERUI2 = "/mouseoverui"
SlashCmdList["MOUSEOVERUI"] = function()
    MouseOver_ShowUI()
end
