-- ─────────────────────────────────────────────────────────────────────────────
-- AkameWelcome.lua — Pantalla de Bienvenida estilo Ascension (Nivel 1-3)
--   Permite elegir en 1 clic al iniciar tu personaje:
--     1. Modo de Mundo: Clásico 3.3.5a vs Escalado Dinámico
--     2. Desafío Opcional: Estándar / Hardcore (1 Vida) / Hierro / Lento 0.5x
--     3. Warmode / High-Risk: PvE vs Warmode (+15% XP, +15% Oro, +50% Pase)
--   Comandos: /bienvenida | /desafios
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"

local selScaling = 1      -- 0 = Clasico, 1 = Escalado Dinamico
local selChallenge = "none" -- "none" | "hardcore" | "ironman" | "slow"
local selWarmode = 0      -- 0 = Off, 1 = On

local wf = CreateFrame("Frame", "AkameWelcomeFrame", UIParent)
wf:SetSize(690, 445)
wf:SetPoint("CENTER")
wf:SetFrameStrata("FULLSCREEN_DIALOG")
wf:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    tile = false, edgeSize = 1,
})
wf:SetBackdropColor(0.042, 0.046, 0.068, 0.98)
wf:SetBackdropBorderColor(0.86, 0.18, 0.22, 1)
wf:SetMovable(true)
wf:EnableMouse(true)
wf:RegisterForDrag("LeftButton")
wf:SetScript("OnDragStart", wf.StartMoving)
wf:SetScript("OnDragStop", wf.StopMovingOrSizing)
wf:Hide()
table.insert(UISpecialFrames, "AkameWelcomeFrame")

local topAccent = wf:CreateTexture(nil, "OVERLAY")
topAccent:SetTexture("Interface\\Buttons\\WHITE8x8")
topAccent:SetVertexColor(0.86, 0.16, 0.20, 1)
topAccent:SetPoint("TOPLEFT", 1, -1)
topAccent:SetPoint("TOPRIGHT", -1, -1)
topAccent:SetHeight(3)

local title = wf:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOP", 0, -16)
title:SetTextColor(1, 0.85, 0.28)
title:SetText("BIENVENIDO A AKAME WOW — CONFIGURA TU AVENTURA")

local sub = wf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
sub:SetPoint("TOP", title, "BOTTOM", 0, -4)
sub:SetTextColor(0.75, 0.78, 0.86)
sub:SetText("Elige cómo quieres vivir tu viaje hasta Nivel 80 (los desafíos son opcionales y NO borran tu personaje si mueres)")

local closeBtn = CreateFrame("Button", nil, wf)
closeBtn:SetSize(22, 22)
closeBtn:SetPoint("TOPRIGHT", -10, -10)
closeBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
closeBtn:SetBackdropColor(0.10, 0.11, 0.16, 1)
closeBtn:SetBackdropBorderColor(0.28, 0.30, 0.40, 1)
local cx = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
cx:SetPoint("CENTER", 0, 0)
cx:SetText("X")
closeBtn:SetScript("OnClick", function() wf:Hide() end)

local function MakeSectionTitle(text, y)
    local fs = wf:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("TOPLEFT", 22, y)
    fs:SetTextColor(0.95, 0.96, 1.0)
    fs:SetText(text)
    return fs
end

local function MakeOptionCard(x, y, w, h, heading, desc, onClick)
    local b = CreateFrame("Button", nil, wf)
    b:SetSize(w, h)
    b:SetPoint("TOPLEFT", x, y)
    b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    local hfs = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    hfs:SetPoint("TOPLEFT", 10, -8)
    hfs:SetPoint("RIGHT", -8, 0)
    hfs:SetJustifyH("LEFT")
    hfs:SetText(heading)
    b.hfs = hfs

    local dfs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    dfs:SetPoint("TOPLEFT", hfs, "BOTTOMLEFT", 0, -4)
    dfs:SetPoint("BOTTOMRIGHT", -8, 6)
    dfs:SetJustifyH("LEFT")
    dfs:SetJustifyV("TOP")
    dfs:SetWordWrap(true)
    dfs:SetTextColor(0.74, 0.78, 0.86)
    dfs:SetText(desc)
    b.dfs = dfs

    b:SetScript("OnClick", onClick)
    return b
end

local function StyleCard(b, selected)
    if selected then
        b:SetBackdropColor(0.22, 0.07, 0.09, 0.98)
        b:SetBackdropBorderColor(0.96, 0.74, 0.22, 1)
    else
        b:SetBackdropColor(0.07, 0.08, 0.12, 0.95)
        b:SetBackdropBorderColor(0.22, 0.24, 0.32, 1)
    end
end

local scalingBtns = {}
local challengeBtns = {}
local warmodeBtns = {}

local function RefreshSelection()
    StyleCard(scalingBtns[0], selScaling == 0)
    StyleCard(scalingBtns[1], selScaling == 1)
    for k, btn in pairs(challengeBtns) do
        StyleCard(btn, selChallenge == k)
    end
    StyleCard(warmodeBtns[0], selWarmode == 0)
    StyleCard(warmodeBtns[1], selWarmode == 1)
end

-- Sección 1: Modo de Mundo
MakeSectionTitle("1. Modo de Escalado del Mundo (cambiables luego con .modo)", -64)
scalingBtns[1] = MakeOptionCard(22, -86, 316, 62, "|cff38bdf8Escalado Dinámico (Recomendado)|r",
    "Las zonas y misiones escalan a tu nivel para que puedas explorar cualquier mapa sin quedarte atrás.",
    function() selScaling = 1; RefreshSelection() end)
scalingBtns[0] = MakeOptionCard(352, -86, 316, 62, "|cffffffffModo Clásico 3.3.5a|r",
    "Niveles originales de cada zona y criatura tal cual Wrath of the Lich King clásico.",
    function() selScaling = 0; RefreshSelection() end)

-- Sección 2: Desafíos Opcionales
MakeSectionTitle("2. Desafío Opcional (solo Nivel 1 a 3 — recompensas al llegar a Nivel 80)", -164)
challengeBtns["none"] = MakeOptionCard(22, -186, 154, 92, "|cffffffffEstándar|r",
    "Sin restricciones. Juega a tu ritmo normal.",
    function() selChallenge = "none"; RefreshSelection() end)
challengeBtns["hardcore"] = MakeOptionCard(186, -186, 154, 92, "|cffef4444Hardcore (1 Vida)|r",
    "0 muertes hasta 80. Si mueres NO pierdes tu PJ. Premio: Montura + 500 VP.",
    function() selChallenge = "hardcore"; RefreshSelection() end)
challengeBtns["ironman"] = MakeOptionCard(350, -186, 154, 92, "|cff94a3b8Modo Hierro|r",
    "Autosuficiente sin Subasta. Premio Nvl 80: Tabardo + 400 VP.",
    function() selChallenge = "ironman"; RefreshSelection() end)
challengeBtns["slow"] = MakeOptionCard(514, -186, 154, 92, "|cff38bdf8Modo Lento 0.5x|r",
    "Mitad de XP para leveo clásico. Premio Nvl 80: 350 VP + 1.500 Pase.",
    function() selChallenge = "slow"; RefreshSelection() end)

-- Sección 3: Warmode / High-Risk
MakeSectionTitle("3. Warmode / World PvP Voluntario (cambiable en ciudades con .warmode)", -294)
warmodeBtns[0] = MakeOptionCard(22, -316, 316, 62, "|cff22c55ePvE Tranquilo (Desactivado)|r",
    "Explora y sube de nivel sin bonificaciones ni riesgo extra de World PvP.",
    function() selWarmode = 0; RefreshSelection() end)
warmodeBtns[1] = MakeOptionCard(352, -316, 316, 62, "|cffef4444Warmode ACTIVO (+15% XP / +15% Oro)|r",
    "Activa PvP en mundo abierto y gana +15% XP, +15% Oro y +50% XP del Pase de Batalla.",
    function() selWarmode = 1; RefreshSelection() end)

-- Botón Confirmar
local confirmBtn = CreateFrame("Button", nil, wf)
confirmBtn:SetSize(280, 34)
confirmBtn:SetPoint("BOTTOM", 0, 16)
confirmBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
confirmBtn:SetBackdropColor(0.78, 0.16, 0.20, 0.98)
confirmBtn:SetBackdropBorderColor(1, 0.80, 0.28, 1)
local cFS = confirmBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
cFS:SetPoint("CENTER", 0, 0)
cFS:SetTextColor(1, 1, 1)
cFS:SetText("Confirmar y Comenzar Aventura")
confirmBtn:SetScript("OnClick", function()
    local cmd = string.format("#akameapi WELCOME_SETUP~%d~%s~%d", selScaling, selChallenge, selWarmode)
    SendChatMessage(cmd, "SAY")
    wf:Hide()
end)

RefreshSelection()

function _G.AkameWelcome_Show()
    RefreshSelection()
    wf:Show()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("CHAT_MSG_ADDON")
ev:SetScript("OnEvent", function(_, _, prefix, msg)
    if prefix ~= PREFIX or not msg then return end
    if msg == "WELCOME_SHOW" then
        _G.AkameWelcome_Show()
    elseif msg == "WELCOME_OK" then
        wf:Hide()
    end
end)

SLASH_AKAMEWELCOME1 = "/bienvenida"
SLASH_AKAMEWELCOME2 = "/desafios"
SlashCmdList["AKAMEWELCOME"] = function()
    _G.AkameWelcome_Show()
end
