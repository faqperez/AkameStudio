-- ─────────────────────────────────────────────────────────────────────────────
-- AkameBugReport — Reporte de Bugs In-Game con ScrollFrame + ID Misión/Ítem
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"
local categories = { "Mision", "Item", "Hechizo", "NPC", "Mapa", "Tienda", "Otro" }
local selectedIdx = 1

local frame = CreateFrame("Frame", "AkameBugReportFrame", UIParent)
frame:SetSize(460, 355)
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
title:SetPoint("TOP", 0, -14)
title:SetText("|cffdc2626Reportar Bug|r — Akame WoW")

local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -4, -4)

-- Fila 1: Categoría + ID de Misión/Ítem + Botón Detectar Misión
local catBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
catBtn:SetSize(135, 24)
catBtn:SetPoint("TOPLEFT", 18, -46)
catBtn:SetText("Tipo: " .. categories[selectedIdx])
catBtn:SetScript("OnClick", function()
    selectedIdx = (selectedIdx % #categories) + 1
    catBtn:SetText("Tipo: " .. categories[selectedIdx])
end)

local refLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
refLabel:SetPoint("LEFT", catBtn, "RIGHT", 10, 0)
refLabel:SetText("ID (opc.):")

local refBox = CreateFrame("EditBox", "AkameBugRefBox", frame)
refBox:SetSize(74, 22)
refBox:SetPoint("LEFT", refLabel, "RIGHT", 6, 0)
refBox:SetAutoFocus(false)
refBox:SetMaxLetters(10)
refBox:SetNumeric(true)
refBox:SetFontObject("ChatFontNormal")
refBox:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, edgeSize = 8,
    insets = { left = 3, right = 3, top = 2, bottom = 2 },
})
refBox:SetBackdropColor(0.08, 0.08, 0.12, 0.95)
refBox:SetTextInsets(6, 6, 2, 2)
refBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local detectBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
detectBtn:SetSize(128, 24)
detectBtn:SetPoint("LEFT", refBox, "RIGHT", 8, 0)
detectBtn:SetText("Detectar Mision")

local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
hint:SetPoint("TOPLEFT", 18, -78)
hint:SetWidth(424)
hint:SetJustifyH("LEFT")
hint:SetTextColor(0.75, 0.78, 0.84)
hint:SetText("Se adjuntaran mapa, coordenadas, objetivo y el ID de mision/item si lo indicas.")

-- Caja con ScrollFrame real para que el texto NUNCA salga del panel
local scrollBg = CreateFrame("Frame", nil, frame)
scrollBg:SetSize(424, 190)
scrollBg:SetPoint("TOPLEFT", 18, -104)
scrollBg:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, edgeSize = 10,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
scrollBg:SetBackdropColor(0.06, 0.06, 0.09, 0.96)
scrollBg:SetBackdropBorderColor(0.30, 0.30, 0.36, 1)

local scrollFrame = CreateFrame("ScrollFrame", "AkameBugScrollFrame", scrollBg, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", 8, -8)
scrollFrame:SetPoint("BOTTOMRIGHT", -28, 8)

local editBox = CreateFrame("EditBox", "AkameBugEditBox", scrollFrame)
editBox:SetWidth(382)
editBox:SetMultiLine(true)
editBox:SetMaxLetters(480)
editBox:SetAutoFocus(false)
editBox:SetFontObject("ChatFontNormal")
editBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
editBox:SetScript("OnTextChanged", function(self)
    scrollFrame:UpdateScrollChildRect()
end)
scrollFrame:SetScrollChild(editBox)

-- Clic en cualquier parte del área oscura enfoca el EditBox
scrollBg:EnableMouse(true)
scrollBg:SetScript("OnMouseDown", function() editBox:SetFocus() end)

local statusTxt = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
statusTxt:SetPoint("BOTTOMLEFT", 18, 22)
statusTxt:SetWidth(285)
statusTxt:SetJustifyH("LEFT")

-- Auto-detectar misión seleccionada en el Registro de Misiones (o primera rastreada)
local function DetectSelectedQuest()
    local qIdx = GetQuestLogSelection and GetQuestLogSelection() or 0
    if not qIdx or qIdx == 0 then
        local num = GetNumQuestLogEntries and GetNumQuestLogEntries() or 0
        for i = 1, num do
            local qTitle, _, _, _, isHeader = GetQuestLogTitle(i)
            if not isHeader and qTitle then
                qIdx = i
                break
            end
        end
    end
    if qIdx and qIdx > 0 and GetQuestLink then
        local link = GetQuestLink(qIdx)
        local qid = link and link:match("quest:(%d+)")
        local qTitle = GetQuestLogTitle(qIdx)
        if qid then
            refBox:SetText(qid)
            selectedIdx = 1
            catBtn:SetText("Tipo: " .. categories[selectedIdx])
            statusTxt:SetText("|cff22c55eMision detectada: #" .. qid .. " (" .. (qTitle or "") .. ")|r")
            return
        end
    end
    statusTxt:SetText("|cfff59e0bAbre tu Registro de Misiones (L) y selecciona una mision primero.|r")
end

detectBtn:SetScript("OnClick", DetectSelectedQuest)

local sendBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
sendBtn:SetSize(130, 26)
sendBtn:SetPoint("BOTTOMRIGHT", -18, 16)
sendBtn:SetText("Enviar Reporte")
sendBtn:SetScript("OnClick", function()
    local desc = (editBox:GetText() or ""):gsub("|", " "):gsub("~", " "):gsub("\r", " "):gsub("\n", " ")
    if #desc < 5 then
        statusTxt:SetText("|cffff4444Escribe al menos 5 caracteres.|r")
        return
    end
    local refId = (refBox:GetText() or ""):gsub("%D", "")
    local catPayload = categories[selectedIdx]
    if refId ~= "" then
        catPayload = catPayload .. " #" .. refId
    end
    statusTxt:SetText("|cfff59e0bEnviando a Discord...|r")
    AkameCore_Send("BUG|" .. catPayload .. "|" .. desc)
end)

function AkameBugReport_Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        statusTxt:SetText("")
        editBox:SetText("")
        refBox:SetText("")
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
        statusTxt:SetText("|cff22c55e" .. (detail or "Enviado!") .. "|r")
        editBox:SetText("")
        refBox:SetText("")
    elseif cmd == "BUG_ERR" then
        statusTxt:SetText("|cffff4444" .. (detail or "Error al enviar.") .. "|r")
    end
end)

SLASH_AKAMEBUG1 = "/bug"
SLASH_AKAMEBUG2 = "/reportbug"
SlashCmdList["AKAMEBUG"] = AkameBugReport_Toggle
