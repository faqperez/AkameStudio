-- ─────────────────────────────────────────────────────────────────────────────
-- AkameBugReport — Reporte de Bugs In-Game (WoW 3.3.5a)
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"
local categories = { "Misión", "Hechizo", "NPC", "Mapa", "Otro" }
local selectedIdx = 1

local frame = CreateFrame("Frame", "AkameBugReportFrame", UIParent)
frame:SetSize(430, 300)
frame:SetPoint("CENTER")
frame:SetFrameStrata("FULLSCREEN_DIALOG")
frame:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
frame:SetBackdropColor(0.04, 0.04, 0.06, 0.98)
frame:SetBackdropBorderColor(0.725, 0.11, 0.11, 1)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOP", 0, -16)
title:SetText("|cffffd100Reportar Bug|r — Akame WoW")

local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -6, -6)

local catBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
catBtn:SetSize(180, 24)
catBtn:SetPoint("TOPLEFT", 20, -48)
catBtn:SetText("Categoría: " .. categories[selectedIdx])
catBtn:SetScript("OnClick", function()
    selectedIdx = (selectedIdx % #categories) + 1
    catBtn:SetText("Categoría: " .. categories[selectedIdx])
end)

local infoTxt = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
infoTxt:SetPoint("TOPLEFT", 20, -78)
infoTxt:SetText("Se adjuntarán automáticamente tu mapa, coordenadas y objetivo.")

local editBg = CreateFrame("Frame", nil, frame)
editBg:SetSize(360, 120)
editBg:SetPoint("TOPLEFT", 20, -98)
editBg:SetBackdrop({
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
editBg:SetBackdropColor(0.05, 0.05, 0.08, 0.9)

local editBox = CreateFrame("EditBox", "AkameBugEditBox", editBg)
editBox:SetMultiLine(true)
editBox:SetMaxLetters(450)
editBox:SetFontObject(ChatFontNormal)
editBox:SetSize(344, 108)
editBox:SetPoint("TOPLEFT", 8, -6)
editBox:SetAutoFocus(false)
editBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local statusTxt = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
statusTxt:SetPoint("BOTTOMLEFT", 20, 22)
statusTxt:SetWidth(230)
statusTxt:SetJustifyH("LEFT")

local sendBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
sendBtn:SetSize(120, 26)
sendBtn:SetPoint("BOTTOMRIGHT", -20, 16)
sendBtn:SetText("Enviar Reporte")
sendBtn:SetScript("OnClick", function()
    local desc = (editBox:GetText() or ""):gsub("|", " "):gsub("\n", " ")
    if #desc < 5 then
        statusTxt:SetText("|cffff4444Escribe al menos 5 caracteres.|r")
        return
    end
    statusTxt:SetText("|cffffd100Enviando...|r")
    AkameCore_Send("BUG|" .. categories[selectedIdx] .. "|" .. desc)
end)

function AkameBugReport_Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        statusTxt:SetText("")
        editBox:SetText("")
        frame:Show()
        editBox:SetFocus()
    end
end

local evt = CreateFrame("Frame")
evt:RegisterEvent("CHAT_MSG_ADDON")
evt:SetScript("OnEvent", function(self, event, prefix, msg)
    if prefix ~= PREFIX or not msg then return end
    local cmd, detail = strsplit("|", msg)
    if cmd == "BUG_OK" then
        statusTxt:SetText("|cff00ff00" .. (detail or "¡Enviado!") .. "|r")
        editBox:SetText("")
    elseif cmd == "BUG_ERR" then
        statusTxt:SetText("|cffff4444" .. (detail or "Error al enviar.") .. "|r")
    end
end)

SLASH_AKAMEBUG1 = "/bug"
SLASH_AKAMEBUG2 = "/report"
SlashCmdList["AKAMEBUG"] = AkameBugReport_Toggle
