-- ─────────────────────────────────────────────────────────────────────────────
-- AkameGuide v2.3 — Asistente Paso a Paso de Akame WoW
--   * Rutas 100% reales generadas desde akame_world_335 + WorldMapArea.dbc
--   * 508 pasos Horda + 500 pasos Alianza (8 zonas iniciales por raza + Nvl 12–80)
--   * Auto-avance en vivo (Quest Log + Quests Completadas + detección de abandonos)
--   * Flecha flotante + tira compacta con [ACEPTAR] / [OBJETIVO] / [ENTREGAR] y progreso X/Y
--   * Auto-aceptar / Auto-entregar inteligente (desactiva manteniendo Shift)
--   * Prueba Gratis: Principal 1–20 | Básico: 250 AC (2 PJs) | Pro: 450 AC (5 PJs)
--   Comandos: /guia | /rutas | /akameguia
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"

local gState = {
    plan = "free",
    maxSlots = 0,
    daysLeft = 0,
    usedSlots = 0,
    assigned = false,
    acBalance = 0,
    scaling = 0,
    warmode = 0,
    slow = 0,
    slotList = {},
}

local function SendApi(cmd)
    SendChatMessage("#akameapi " .. cmd:gsub("|", "~"), "SAY")
end

local CLASS_TIPS = {
    PALADIN     = "Rama óptima: Reprensión (o Protección para pulls masivos en Nvl 40+). Prioriza Sentencia, Golpe de Cruzado y Sello de Rectitud/Mando. No-Muerto: completa 'Redescubrir la Luz' con Aramis Hammerhand.",
    WARRIOR     = "Rama óptima: Armas (2M) o Protección (Venganza en mazmorras). Compra Ira Sangrienta, Abrumar, Rajar y Carga en rango máximo apenas subas.",
    HUNTER      = "Rama óptima: Bestias (tu mascota tanquea sin parar). Mantén Alimentar mascota, Marca del Cazador, Disparo Arcano y Disparo Firme. Humano: aprovecha Diplomacia (+10% rep).",
    MAGE        = "Rama óptima: Escarcha (control y AoE seguro). Prioriza Nova de Escarcha, Ventisca, Armadura de Hielo y Comida/Agua conjurada.",
    WARLOCK     = "Rama óptima: Aflicción (drenaje constante sin descansar). Mantén Abisario/Súcubo, Corrupción, Maldición de Agonía y Transfusión de vida.",
    PRIEST      = "Rama óptima: Sombras (Forma de Sombras en Nvl 40). Prioriza Palabra de las Sombras: Dolor, Tortura Mental y mejora siempre tu varita.",
    ROGUE       = "Rama óptima: Combate (Espadas/Mazas). Mantén Hacer picadillo activo, Eviscerar y Veneno mortal/instantáneo desde Nvl 20.",
    SHAMAN      = "Rama óptima: Mejora (cero downtime con Escudo de Agua y Lobo Fantasma en Nvl 20). Mantén Arma Viento Furioso y Lengua de Fuego.",
    DRUID       = "Rama óptima: Feral (Forma Felina en Nvl 20 = +30% vel. de movimiento). Alterna Oso para élites y Feral para misiones rápidas.",
    DEATHKNIGHT = "Rama óptima: Sangre (autosustento total para élites solo). Aplica las 2 enfermedades y usa Golpe Letal para curarte.",
}

local PROFESSIONS_GUIDE = {
    { name = "Herboristería (1–450)", steps = "1–70 Flor de paz (Zonas iniciales) • 70–150 Marregal/Acero (Baldíos/Trabalomas) • 150–230 Espina de oro (Tuercespina) • 230–300 Loto/Soles (Un'Goro) • 300–350 Hierba vil (Fuego Infernal) • 350–450 Trébol de oro/Lirio atigrado (Rasganorte)." },
    { name = "Minería (1–450)",       steps = "1–65 Cobre • 65–125 Estaño/Plata • 125–175 Hierro • 175–245 Mitril (Tierras Inhóspitas/Tanaris) • 245–300 Torio (Un'Goro) • 300–350 Hierro vil (Terrallende) • 350–450 Cobalto/Saronita (Rasganorte)." },
    { name = "Alquimia (1–450)",      steps = "1–60 Poción curación menor • 60–110 Elixir sabiduría • 110–155 Curación • 155–215 Elixir agilidad • 215–265 Maná superior • 265–300 Elixir defensa • 300–350 Poción curación súper • 350–450 Frascos Rasganorte." },
    { name = "Herrería (1–450)",      steps = "Sube con Piedras de afilar y Brazales de cobre/bronce/hierro hasta 200, Botas de mitril 200–250, Brazales de torio 250–300, Hierro vil 300–350 y Cobalto/Saronita 350–450." },
    { name = "Encantamiento (1–450)", steps = "Desencanta todo el botín verde mientras leveas. Alterna Encantar brazal/capa/pecho barato con Polvo extraño -> Polvo sueño -> Polvo arcano -> Polvo infinito." },
    { name = "Ingeniería (1–450)",    steps = "Pólvora/Tornillos de cobre (1–75), Bronce (75–150), Hierro (150–200), Mitril (200–250), Torio (250–300), Hierro vil (300–350) y Cobalto (350–450 + Botas Nitro)." },
    { name = "Sastrería (1–450)",     steps = "Lino (1–75), Lana (75–125), Seda (125–175), Tejido mágico (175–250), Paño rúnico (250–300), Tejido abisal (300–350) y Tejido de Escarcha (350–450)." },
    { name = "Peletería (1–450)",     steps = "Cuero ligero (1–75), Mediano (75–150), Pesado (150–200), Grueso (200–250), Basto (250–300), Pellejo de nudillo (300–350) y Cuero boreal (350–450)." },
    { name = "Joyería (1–450)",       steps = "Alambre cobre/bronce (1–150), Anillos mitril/torio (150–300), Gemas verdes de Terrallende (300–350) y Gemas azules/épicas de Rasganorte (350–450)." },
    { name = "Inscripción (1–450)",   steps = "Pigmentos de hierbas + Vitela de pergamino: Alabastro (1–75), Oscura (75–150), Esmeralda (150–200), Violeta (200–250), Plateada (250–300), Abisal (300–350) y Tinta del mar (350–450)." },
}

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. Filtrado Personalizado por Facción, Raza y Clase
-- ─────────────────────────────────────────────────────────────────────────────
local function RaceMatches(filterStr, playerRace)
    if not filterStr or filterStr == "" then return true end
    for token in filterStr:gmatch("[^,]+") do
        if token == playerRace then return true end
    end
    return false
end

local ZONE_TO_MAPINFO = {
    ["Mulgore"] = "Mulgore",
    ["Durotar"] = "Durotar",
    ["Claros de Tirisfal"] = "Tirisfal",
    ["Bosque Canción Eterna"] = "EversongWoods",
    ["Los Baldíos"] = "Barrens",
    ["Laderas de Trabalomas"] = "Hilsbrad",
    ["Vega de Tuercespina"] = "Stranglethorn",
    ["Tanaris"] = "Tanaris",
    ["Cráter de Un'Goro"] = "UngoroCrater",
    ["Península Fuego Infernal"] = "Hellfire",
    ["Nagrand"] = "Nagrand",
    ["Tundra Boreal"] = "BoreanTundra",
    ["Cuenca de Sholazar"] = "SholazarBasin",
    ["Corona de Hielo"] = "IcecrownGlacier",
    ["Tierras Fantasma"] = "Ghostlands",
    ["Fiordo Aquilonal"] = "HowlingFjord",
    ["Bosque de Argénteos"] = "Silverpine",
    ["Tierras Altas de Arathi"] = "Arathi",
    ["Feralas"] = "Feralas",
    ["Tierras Peste del Oeste"] = "WesternPlaguelands",
    ["Marisma de Zangar"] = "Zangarmarsh",
    ["Cementerio de Dragones"] = "Dragonblight",
    ["Zul'Drak"] = "ZulDrak",
    ["Bosque de Elwynn"] = "Elwynn",
    ["Dun Morogh"] = "DunMorogh",
    ["Teldrassil"] = "Teldrassil",
    ["Isla Bruma Azur"] = "AzuremystIsle",
    ["Páramos de Poniente"] = "Westfall",
    ["Bosque del Ocaso"] = "Duskwood",
    ["Loch Modan"] = "LochModan",
    ["Montañas Crestagrana"] = "Redridge",
    ["Costa Oscura"] = "Darkshore",
    ["Entrañas"] = "Undercity",
    ["Orgrimmar"] = "Ogrimmar",
    ["Ventormenta"] = "Stormwind",
    ["Forjaz"] = "Ironforge",
    ["Cima del Trueno"] = "ThunderBluff",
    ["Darnassus"] = "Darnassis",
    ["Ciudad de Lunargenta"] = "SilvermoonCity",
    ["El Exodar"] = "TheExodar",
    ["Las Estepas Ardientes"] = "BurningSteppes",
    ["Las Mil Agujas"] = "ThousandNeedles",
}

local function IsMapMatchingZone(zoneName)
    if not zoneName then return false end
    local want = ZONE_TO_MAPINFO[zoneName]
    local curMap = (GetMapInfo and GetMapInfo()) or ""
    if want and curMap ~= "" then
        return curMap:lower() == want:lower()
    end
    local curZone = (GetZoneText and GetZoneText()) or (GetRealZoneText and GetRealZoneText()) or ""
    if curZone == "" then return false end
    return curZone:lower():find(zoneName:sub(1, 6):lower(), 1, true) ~= nil
end

local routeMode = "main" -- "main" | "alt_basic" | "alt_pro" | "dungeons"
local cachedRoute = nil
local cachedMode = nil
local function GetActiveRoute()
    if cachedRoute and cachedMode == routeMode then return cachedRoute end
    local isA = (UnitFactionGroup("player") == "Alliance")
    local raw = isA and (_G.AKAME_GUIDE_ALLIANCE or {}) or (_G.AKAME_GUIDE_HORDE or {})
    local alt = isA and (_G.AKAME_GUIDE_ALLIANCE_ALT or {}) or (_G.AKAME_GUIDE_HORDE_ALT or {})
    local dng = _G.AKAME_GUIDE_DUNGEONS or {}
    local _, pRace = UnitRace("player")
    local _, pClass = UnitClass("player")
    local out = {}
    if routeMode == "main" then
        local myTag = isA and "A" or "H"
        local seenQ = {}
        for _, st in ipairs(raw) do
            if RaceMatches(st.f, pRace) and (not st.cl or st.cl == "" or st.cl == pClass) then
                table.insert(out, st)
                if st.q then seenQ[st.q] = true end
            end
        end
        -- Inyectar automáticamente misiones de CLASE y CUSTOM del servidor para esta raza/clase
        local extraList = {}
        for _, cs in ipairs(_G.AKAME_GUIDE_CLASSES or {}) do
            if (not cs.d or cs.d == "B" or cs.d == myTag)
               and RaceMatches(cs.f, pRace)
               and (not cs.cl or cs.cl == "" or cs.cl == pClass)
               and not seenQ[cs.q] then
                table.insert(extraList, cs)
                seenQ[cs.q] = true
            end
        end
        table.sort(extraList, function(a, b) return (a.l or 1) < (b.l or 1) end)
        for _, cs in ipairs(extraList) do
            local insPos = #out + 1
            for i, st in ipairs(out) do
                if (st.l or 1) > (cs.l or 1) then
                    insPos = i
                    break
                end
            end
            table.insert(out, insPos, cs)
        end
    elseif routeMode == "alt_basic" then
        for _, st in ipairs(alt) do
            if st.r == "basic" then table.insert(out, st) end
        end
    elseif routeMode == "dungeons" then
        local myTag = isA and "A" or "H"
        for _, st in ipairs(dng) do
            if not st.d or st.d == "B" or st.d == myTag then
                table.insert(out, st)
            end
        end
    else
        for _, st in ipairs(alt) do
            table.insert(out, st)
        end
    end
    if #out == 0 then out = raw end
    cachedRoute = out
    cachedMode = routeMode
    return out
end

local function CanAccessTier(req)
    local lvl = UnitLevel("player") or 1
    if routeMode == "dungeons" or routeMode == "alt_pro" or req == "pro" then
        return (gState.plan == "pro") and gState.assigned
    end
    if routeMode == "alt_basic" or req == "basic" then
        return (gState.plan == "basic" or gState.plan == "pro") and gState.assigned
    end
    if req == "free" or lvl <= 20 then return true end
    return (gState.plan == "basic" or gState.plan == "pro") and gState.assigned
end

local function RotateTexture(tex, angle)
    local s = math.sin(angle)
    local c = math.cos(angle)
    tex:SetTexCoord(
        0.5 + (-0.5 * c + 0.5 * s), 0.5 + (-0.5 * s - 0.5 * c),
        0.5 + (-0.5 * c - 0.5 * s), 0.5 + (-0.5 * s + 0.5 * c),
        0.5 + ( 0.5 * c + 0.5 * s), 0.5 + ( 0.5 * s - 0.5 * c),
        0.5 + ( 0.5 * c - 0.5 * s), 0.5 + ( 0.5 * s + 0.5 * c)
    )
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. Seguimiento en Vivo del Quest Log + Misiones Completadas (Auto-Avance)
-- ─────────────────────────────────────────────────────────────────────────────
local completedQuests = {}
local sessionCompleted = {} -- [questID] = true para misiones entregadas en esta sesión (evita falso 'ABANDONADA')
local sessionCompletedTitles = {} -- [lower title] = true
local activeLog = {} -- [questID] = { title = string, complete = bool, objs = { "..." } }
local hasLogSnapshot = false
local lastAbandoned = nil -- { q = id, title = string, t = GetTime() }
local abandonedMap = {} -- [questID] = true si el jugador la borró en esta sesión

local function IsQuestCompletedSafe(qID, title)
    if not qID then return false end
    if completedQuests[qID] or sessionCompleted[qID] then return true end
    if title and sessionCompletedTitles[title:lower()] then return true end
    return false
end

local function RefreshQuestState()
    if GetQuestsCompleted then
        pcall(function()
            local tmp = GetQuestsCompleted({})
            if type(tmp) == "table" then completedQuests = tmp end
        end)
    end
    local prev = {}
    if hasLogSnapshot then
        for qID, info in pairs(activeLog) do
            prev[qID] = info.title or ("Misión #" .. qID)
        end
    end
    wipe(activeLog)
    local numEntries = GetNumQuestLogEntries and GetNumQuestLogEntries() or 0
    for i = 1, numEntries do
        local qTitle, _, _, _, isHeader, _, isComplete, _, qID = GetQuestLogTitle(i)
        if not isHeader and qID and qID > 0 then
            local objs = {}
            local nObj = GetNumQuestLeaderBoards and GetNumQuestLeaderBoards(i) or 0
            for j = 1, nObj do
                local txt, _, done = GetQuestLogLeaderBoard(j, i)
                if txt then
                    table.insert(objs, (done and "|cff22c55e✓ " or "|cffffffff• ") .. txt .. "|r")
                end
            end
            activeLog[qID] = { title = qTitle or ("Misión #" .. qID), complete = (isComplete == 1 or isComplete == true), objs = objs }
            abandonedMap[qID] = nil
        end
    end
    if hasLogSnapshot then
        for qID, oldTitle in pairs(prev) do
            if not activeLog[qID] and not IsQuestCompletedSafe(qID, oldTitle) then
                abandonedMap[qID] = true
                lastAbandoned = { q = qID, title = oldTitle }
                if DEFAULT_CHAT_FRAME then
                    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[AkameGuide]|r Misión abandonada: |cffffffff" .. oldTitle .. "|r (#" .. qID .. "). Ruta actualizada.")
                end
            end
        end
    end
    hasLogSnapshot = true
end

local function IsStepDone(st)
    if not st or not st.q then return false end
    local done = IsQuestCompletedSafe(st.q, st.t)
    local log = activeLog[st.q]
    if st.a == "A" then return done or (log ~= nil) end
    if st.a == "C" then return done or (log ~= nil and log.complete) end
    if st.a == "T" then return done end
    return false
end

local ACTION_META = {
    A = { tag = "ACEPTAR",  color = "|cffffd100", bg = { 0.42, 0.30, 0.04 } },
    C = { tag = "OBJETIVO", color = "|cff38bdf8", bg = { 0.05, 0.24, 0.40 } },
    T = { tag = "ENTREGAR", color = "|cff22c55e", bg = { 0.06, 0.34, 0.16 } },
}

local curStepIdx = 1
local activeTab = "route"
local arrowEnabled = true
local autoQuestEnabled = true

local function JumpToNextIncomplete(fromStart)
    RefreshQuestState()
    local route = GetActiveRoute()
    local start = fromStart and 1 or curStepIdx
    local lvl = UnitLevel("player") or 1
    -- 1. Priorizar misiones que el jugador ya tiene aceptadas y sin completar dentro de la ruta
    if fromStart then
        for i, st in ipairs(route) do
            local log = st.q and activeLog[st.q]
            if log and not log.complete and (st.a == "C") then
                curStepIdx = i
                return
            end
            if log and log.complete and (st.a == "T") then
                curStepIdx = i
                return
            end
        end
    end
    for i = start, #route do
        local st = route[i]
        if not IsStepDone(st) and (not fromStart or st.l <= lvl + 2) then
            curStepIdx = i
            return
        end
    end
    for i = 1, #route do
        if not IsStepDone(route[i]) then
            curStepIdx = i
            return
        end
    end
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 3. Flecha Flotante + Tira Compacta
-- ─────────────────────────────────────────────────────────────────────────────
local floatArrow = CreateFrame("Frame", "AkameGuideArrowFrame", UIParent)
floatArrow:SetSize(280, 128)
floatArrow:SetPoint("TOP", UIParent, "TOP", 0, -76)
floatArrow:SetFrameStrata("HIGH")
floatArrow:SetMovable(true); floatArrow:EnableMouse(true); floatArrow:RegisterForDrag("LeftButton")
floatArrow:SetScript("OnDragStart", floatArrow.StartMoving)
floatArrow:SetScript("OnDragStop", floatArrow.StopMovingOrSizing)
floatArrow:Hide()

local floatRing = floatArrow:CreateTexture(nil, "BACKGROUND")
floatRing:SetSize(64, 64); floatRing:SetPoint("TOP", 0, 0)
floatRing:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
floatRing:SetVertexColor(0.05, 0.06, 0.10, 0.65)

local floatArrowTex = floatArrow:CreateTexture(nil, "OVERLAY")
floatArrowTex:SetSize(48, 48); floatArrowTex:SetPoint("CENTER", floatRing, "CENTER", 0, 0)
floatArrowTex:SetTexture("Interface\\Minimap\\MinimapArrow")
floatArrowTex:SetVertexColor(1, 0.84, 0.14, 1)

local floatDistFS = floatArrow:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
floatDistFS:SetPoint("TOP", floatRing, "BOTTOM", 0, 4)
floatDistFS:SetWidth(260); floatDistFS:SetJustifyH("CENTER")
floatDistFS:SetTextColor(1, 0.88, 0.30)

-- Tira compacta de paso actual bajo la flecha
local miniStrip = CreateFrame("Frame", nil, floatArrow)
miniStrip:SetSize(276, 48)
miniStrip:SetPoint("TOP", floatDistFS, "BOTTOM", 0, -3)
miniStrip:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
miniStrip:SetBackdropColor(0.04, 0.045, 0.07, 0.92)
miniStrip:SetBackdropBorderColor(0.28, 0.30, 0.42, 0.95)

local miniPrev = CreateFrame("Button", nil, miniStrip)
miniPrev:SetSize(18, 46); miniPrev:SetPoint("LEFT", 1, 0)
local mpFS = miniPrev:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); mpFS:SetPoint("CENTER"); mpFS:SetText("<")
miniPrev:SetScript("OnClick", function() curStepIdx = math.max(1, curStepIdx - 1); if _G.AkameGuide_Render then _G.AkameGuide_Render() end end)

local miniNext = CreateFrame("Button", nil, miniStrip)
miniNext:SetSize(18, 46); miniNext:SetPoint("RIGHT", -1, 0)
local mnFS = miniNext:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); mnFS:SetPoint("CENTER"); mnFS:SetText(">")
miniNext:SetScript("OnClick", function() local r = GetActiveRoute(); curStepIdx = math.min(#r, curStepIdx + 1); if _G.AkameGuide_Render then _G.AkameGuide_Render() end end)

local miniTitle = miniStrip:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
miniTitle:SetPoint("TOPLEFT", 22, -6); miniTitle:SetWidth(232); miniTitle:SetHeight(16)
miniTitle:SetJustifyH("LEFT"); miniTitle:SetJustifyV("TOP")

local miniSub = miniStrip:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
miniSub:SetPoint("TOPLEFT", 22, -22); miniSub:SetWidth(232); miniSub:SetHeight(24)
miniSub:SetJustifyH("LEFT"); miniSub:SetJustifyV("TOP"); miniSub:SetWordWrap(true)
miniSub:SetTextColor(0.82, 0.86, 0.94)

-- ─────────────────────────────────────────────────────────────────────────────
-- 4. Panel Completo (/guia, /rutas, /akameguia)
-- ─────────────────────────────────────────────────────────────────────────────
local frame = CreateFrame("Frame", "AkameGuideFrame", UIParent)
frame:SetSize(460, 446)
frame:SetPoint("RIGHT", UIParent, "RIGHT", -32, 30)
frame:SetFrameStrata("DIALOG")
frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
frame:SetBackdropColor(0.042, 0.046, 0.068, 0.96)
frame:SetBackdropBorderColor(0.24, 0.26, 0.34, 1)
frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()
table.insert(UISpecialFrames, "AkameGuideFrame")

local accent = frame:CreateTexture(nil, "OVERLAY")
accent:SetTexture("Interface\\Buttons\\WHITE8x8"); accent:SetVertexColor(0.86, 0.16, 0.20, 1)
accent:SetPoint("TOPLEFT", 1, -1); accent:SetPoint("TOPRIGHT", -1, -1); accent:SetHeight(2)

local headerTitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
headerTitle:SetPoint("TOPLEFT", 14, -10); headerTitle:SetTextColor(1, 0.85, 0.30)
headerTitle:SetText("AKAME GUIDE v2.5")

local badgeFS = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
badgeFS:SetPoint("TOPLEFT", headerTitle, "BOTTOMLEFT", 0, -2); badgeFS:SetTextColor(0.70, 0.75, 0.85)

local function MakeTopBtn(xOff, w, label, onClick)
    local b = CreateFrame("Button", nil, frame)
    b:SetSize(w, 20); b:SetPoint("TOPRIGHT", xOff, -8)
    b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    b:SetBackdropColor(0.10, 0.11, 0.16, 1); b:SetBackdropBorderColor(0.28, 0.30, 0.40, 1)
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); fs:SetPoint("CENTER"); fs:SetText(label)
    b.fs = fs
    b:SetScript("OnClick", onClick)
    return b
end

MakeTopBtn(-8, 22, "X", function() frame:Hide() end)
local arrowBtn = MakeTopBtn(-34, 52, "Flecha", function()
    arrowEnabled = not arrowEnabled
    if arrowEnabled then floatArrow:Show() else floatArrow:Hide() end
    if _G.AkameGuide_Render then _G.AkameGuide_Render() end
end)
local autoBtn = MakeTopBtn(-90, 56, "Auto-Q", function()
    autoQuestEnabled = not autoQuestEnabled
    if AkameCoreDB then AkameCoreDB.guideAutoQuest = autoQuestEnabled end
    if _G.AkameGuide_Render then _G.AkameGuide_Render() end
end)

local tabs = {}
local tabDefs = {
    { key = "route",  label = "Ruta Paso a Paso", w = 124 },
    { key = "skills", label = "Skills/Build",     w = 98 },
    { key = "profs",  label = "Profesiones",      w = 98 },
    { key = "plan",   label = "Mi Plan",          w = 96 },
}
local tx = 14
for _, td in ipairs(tabDefs) do
    local tb = CreateFrame("Button", nil, frame)
    tb:SetSize(td.w, 22); tb:SetPoint("TOPLEFT", tx, -44)
    tb:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    local tfs = tb:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); tfs:SetPoint("CENTER"); tfs:SetText(td.label)
    tb:SetScript("OnClick", function() activeTab = td.key; if _G.AkameGuide_Render then _G.AkameGuide_Render() end end)
    tabs[td.key] = tb
    tx = tx + td.w + 4
end

local buffBanner = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
buffBanner:SetPoint("TOPLEFT", 14, -73); buffBanner:SetWidth(432); buffBanner:SetJustifyH("LEFT"); buffBanner:SetTextColor(0.35, 0.85, 0.55)

local bodyBox = CreateFrame("Frame", nil, frame)
bodyBox:SetPoint("TOPLEFT", 14, -92); bodyBox:SetPoint("BOTTOMRIGHT", -14, 14)
bodyBox:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
bodyBox:SetBackdropColor(0.06, 0.065, 0.095, 0.95); bodyBox:SetBackdropBorderColor(0.18, 0.20, 0.28, 1)

-- ── Vista RUTA PASO A PASO + COLA DE PRÓXIMOS PASOS ──
local routeView = CreateFrame("Frame", nil, bodyBox); routeView:SetAllPoints(bodyBox)

local stepBox = CreateFrame("Frame", nil, routeView)
stepBox:SetPoint("TOPLEFT", 10, -10); stepBox:SetSize(412, 118)
stepBox:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
stepBox:SetBackdropColor(0.08, 0.09, 0.13, 0.95); stepBox:SetBackdropBorderColor(0.35, 0.38, 0.50, 0.9)

local stepBadge = stepBox:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
stepBadge:SetPoint("TOPLEFT", 10, -8); stepBadge:SetWidth(392); stepBadge:SetJustifyH("LEFT")

local stepTitle = stepBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
stepTitle:SetPoint("TOPLEFT", 10, -24); stepTitle:SetWidth(392); stepTitle:SetHeight(22)
stepTitle:SetJustifyH("LEFT"); stepTitle:SetJustifyV("TOP"); stepTitle:SetTextColor(1, 0.90, 0.45)

local stepZone = stepBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
stepZone:SetPoint("TOPLEFT", 10, -45); stepZone:SetWidth(392); stepZone:SetHeight(16)
stepZone:SetJustifyH("LEFT"); stepZone:SetTextColor(0.35, 0.78, 1.0)

local stepDesc = stepBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
stepDesc:SetPoint("TOPLEFT", 10, -64); stepDesc:SetWidth(392); stepDesc:SetHeight(48)
stepDesc:SetJustifyH("LEFT"); stepDesc:SetJustifyV("TOP"); stepDesc:SetWordWrap(true)
stepDesc:SetTextColor(0.90, 0.92, 0.96)

local queueHeader = routeView:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
queueHeader:SetPoint("TOPLEFT", 12, -138); queueHeader:SetTextColor(0.75, 0.80, 0.90)
queueHeader:SetText("RUTA:")

local modeBtns = {}
local function SetRouteMode(m)
    routeMode = m
    cachedRoute = nil
    curStepIdx = 1
    JumpToNextIncomplete(true)
    if _G.AkameGuide_Render then _G.AkameGuide_Render() end
end
for idx, md in ipairs({
    { k = "main",      lbl = "Principal",       x = 50,  w = 72 },
    { k = "alt_basic", lbl = "Alt. Básico",     x = 126, w = 84 },
    { k = "alt_pro",   lbl = "Todas (Pro)",     x = 214, w = 86 },
    { k = "dungeons",  lbl = "Mazmorras (Pro)", x = 304, w = 114 },
}) do
    local mb = CreateFrame("Button", nil, routeView)
    mb:SetSize(md.w, 18); mb:SetPoint("TOPLEFT", md.x, -135)
    mb:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    mb:SetBackdropColor(0.10, 0.11, 0.16, 0.95); mb:SetBackdropBorderColor(0.28, 0.30, 0.42, 1)
    local fs = mb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); fs:SetPoint("CENTER"); fs:SetText(md.lbl)
    mb:SetScript("OnClick", function() SetRouteMode(md.k) end)
    modeBtns[md.k] = mb
end

-- Pin visual en el Mapa del Mundo (WorldMapDetailFrame)
local mapPin = nil
local function EnsureWorldMapPin()
    if mapPin or not _G.WorldMapDetailFrame then return end
    local parent = _G.WorldMapDetailFrame
    local p = CreateFrame("Button", "AkameGuideWorldMapPin", parent)
    p:SetSize(26, 26)
    p:SetFrameLevel(parent:GetFrameLevel() + 12)
    local bg = p:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(26, 26); bg:SetPoint("CENTER")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetVertexColor(0.05, 0.05, 0.08, 0.85)
    local ic = p:CreateTexture(nil, "OVERLAY")
    ic:SetSize(20, 20); ic:SetPoint("CENTER")
    ic:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
    p.ring = bg; p.ic = ic
    p:SetScript("OnEnter", function(self)
        local st = GetActiveRoute()[curStepIdx]
        if not st then return end
        local tip = _G.WorldMapTooltip or GameTooltip
        tip:SetOwner(self, "ANCHOR_RIGHT")
        local m = ACTION_META[st.a] or ACTION_META.A
        tip:AddLine(string.format("%s[%s]|r %s", m.color, m.tag, st.t or ""), 1, 1, 1)
        tip:AddLine(st.n or "", 0.85, 0.90, 0.98, true)
        tip:AddLine(string.format("%s (%.1f, %.1f) — AkameGuide", st.z or "", st.x or 0, st.y or 0), 1, 0.82, 0.25)
        tip:Show()
    end)
    p:SetScript("OnLeave", function()
        if _G.WorldMapTooltip then _G.WorldMapTooltip:Hide() end
        GameTooltip:Hide()
    end)
    p:Hide()
    mapPin = p
end

local wasOpenBeforeMap = false
local lastFrameHideTime = 0
frame:HookScript("OnHide", function()
    lastFrameHideTime = GetTime and GetTime() or 0
end)
local function UpdateWorldMapPin()
    if not _G.WorldMapFrame or not _G.WorldMapFrame:IsShown() then return end
    EnsureWorldMapPin()
    if not mapPin then return end
    local st = GetActiveRoute()[curStepIdx]
    if not st or not st.x or not st.y or routeMode == "dungeons" or not CanAccessTier(st.r) then mapPin:Hide(); return end
    local parent = _G.WorldMapDetailFrame
    local w, h = parent:GetWidth(), parent:GetHeight()
    if not w or w <= 0 or not h or h <= 0 or not IsMapMatchingZone(st.z) then mapPin:Hide(); return end
    mapPin:SetSize(30, 30)
    mapPin:SetFrameLevel(parent:GetFrameLevel() + 25)
    local px = (st.x / 100.0) * w
    local py = -(st.y / 100.0) * h
    mapPin:ClearAllPoints()
    mapPin:SetPoint("CENTER", parent, "TOPLEFT", px, py)
    if st.a == "A" then
        mapPin.ic:SetTexture("Interface\\GossipFrame\\AvailableQuestIcon")
    elseif st.a == "T" then
        mapPin.ic:SetTexture("Interface\\GossipFrame\\ActiveQuestIcon")
    else
        mapPin.ic:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_8")
    end
    mapPin:Show()
end
if _G.WorldMapFrame then
    _G.WorldMapFrame:HookScript("OnShow", function()
        local now = GetTime and GetTime() or 0
        wasOpenBeforeMap = frame:IsShown() or ((now - lastFrameHideTime) < 0.25)
        UpdateWorldMapPin()
    end)
    _G.WorldMapFrame:HookScript("OnHide", function()
        if wasOpenBeforeMap then
            wasOpenBeforeMap = false
            frame:Show()
        end
    end)
end

local qRows = {}
for i = 1, 5 do
    local b = CreateFrame("Button", nil, routeView)
    b:SetSize(412, 26); b:SetPoint("TOPLEFT", 10, -156 - (i - 1) * 28)
    b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    b:SetBackdropColor(0.075, 0.08, 0.115, 0.92); b:SetBackdropBorderColor(0.16, 0.18, 0.25, 1)
    b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.fs:SetPoint("LEFT", 8, 0); b.fs:SetWidth(396); b.fs:SetJustifyH("LEFT")
    b:Hide()
    qRows[i] = b
end

local function MakeNavBtn(parent, anchor, x, w, label, r, g, b, fn)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(w, 26); btn:SetPoint(anchor, x, 10)
    btn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    btn:SetBackdropColor(r, g, b, 0.95); btn:SetBackdropBorderColor(0.45, 0.48, 0.60, 0.9)
    local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); fs:SetPoint("CENTER"); fs:SetText(label)
    btn:SetScript("OnClick", fn)
    return btn
end

MakeNavBtn(routeView, "BOTTOMLEFT",  10, 96,  "< Anterior",  0.10, 0.11, 0.16, function() curStepIdx = math.max(1, curStepIdx - 1); _G.AkameGuide_Render() end)
MakeNavBtn(routeView, "BOTTOM",       0, 150, "Auto-Sincronizar PJ", 0.12, 0.34, 0.20, function() JumpToNextIncomplete(true); _G.AkameGuide_Render() end)
MakeNavBtn(routeView, "BOTTOMRIGHT", -10, 96, "Siguiente >", 0.78, 0.16, 0.20, function() local r = GetActiveRoute(); curStepIdx = math.min(#r, curStepIdx + 1); _G.AkameGuide_Render() end)

-- ── Vista SKILLS / BUILDS ──
local skillsView = CreateFrame("Frame", nil, bodyBox); skillsView:SetAllPoints(bodyBox); skillsView:Hide()
local skillsText = skillsView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
skillsText:SetPoint("TOPLEFT", 14, -14); skillsText:SetWidth(404); skillsText:SetHeight(290)
skillsText:SetJustifyH("LEFT"); skillsText:SetJustifyV("TOP"); skillsText:SetWordWrap(true)

-- ── Vista PROFESIONES 1–450 (Plan Pro) ──
local profsView = CreateFrame("Frame", nil, bodyBox); profsView:SetAllPoints(bodyBox); profsView:Hide()
local profIdx = 1
local profHeader = profsView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
profHeader:SetPoint("TOPLEFT", 14, -14); profHeader:SetTextColor(1, 0.85, 0.30)
local profBody = profsView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
profBody:SetPoint("TOPLEFT", 14, -40); profBody:SetWidth(404); profBody:SetHeight(220)
profBody:SetJustifyH("LEFT"); profBody:SetJustifyV("TOP"); profBody:SetWordWrap(true)
MakeNavBtn(profsView, "BOTTOMLEFT", 12, 108, "< Profesión", 0.10, 0.11, 0.16, function() profIdx = (profIdx > 1) and (profIdx - 1) or #PROFESSIONS_GUIDE; _G.AkameGuide_Render() end)
MakeNavBtn(profsView, "BOTTOMRIGHT", -12, 108, "Profesión >", 0.78, 0.16, 0.20, function() profIdx = (profIdx < #PROFESSIONS_GUIDE) and (profIdx + 1) or 1; _G.AkameGuide_Render() end)

-- ── Vista MI PLAN & CUPOS ──
local planView = CreateFrame("Frame", nil, bodyBox); planView:SetAllPoints(bodyBox); planView:Hide()
local planInfoFS = planView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
planInfoFS:SetPoint("TOPLEFT", 14, -12); planInfoFS:SetWidth(404); planInfoFS:SetHeight(72)
planInfoFS:SetJustifyH("LEFT"); planInfoFS:SetJustifyV("TOP"); planInfoFS:SetWordWrap(true)
local planStatusFS = planView:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
planStatusFS:SetPoint("BOTTOM", 0, 12); planStatusFS:SetWidth(400); planStatusFS:SetJustifyH("CENTER")

local function MakePlanBtn(x, y, w, h, label, r, g, b, fn)
    local btn = CreateFrame("Button", nil, planView)
    btn:SetSize(w, h); btn:SetPoint("TOPLEFT", x, y)
    btn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    btn:SetBackdropColor(r, g, b, 0.95); btn:SetBackdropBorderColor(1, 0.80, 0.28, 0.8)
    local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); fs:SetPoint("CENTER"); fs:SetText(label)
    btn:SetScript("OnClick", fn)
end
MakePlanBtn(14, -96,  196, 30, "Básico: 2 PJs (250 AC/30d)", 0.14, 0.34, 0.58, function() SendApi("GUIDE_BUY|basic") end)
MakePlanBtn(222, -96, 196, 30, "Pro: 5 PJs (450 AC/30d)",    0.78, 0.16, 0.20, function() SendApi("GUIDE_BUY|pro") end)
MakePlanBtn(14, -136, 196, 26, "Asignar este PJ al cupo",    0.12, 0.42, 0.24, function() SendApi("GUIDE_ASSIGN") end)
MakePlanBtn(222,-136, 196, 26, "Liberar cupo de este PJ",    0.22, 0.22, 0.28, function() SendApi("GUIDE_UNASSIGN|0") end)
local slotsListFS = planView:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
slotsListFS:SetPoint("TOPLEFT", 14, -176); slotsListFS:SetWidth(404); slotsListFS:SetHeight(110)
slotsListFS:SetJustifyH("LEFT"); slotsListFS:SetJustifyV("TOP"); slotsListFS:SetWordWrap(true)

-- ─────────────────────────────────────────────────────────────────────────────
-- 5. Actualización de Flecha y Render Principal
-- ─────────────────────────────────────────────────────────────────────────────
local arrowT = 0
local lastMapSyncT = 0
local lastFailWant = ""
local lastFailT = 0
local MAPINFO_TO_CZ = {} -- [lower mapInfo] = { cont, zone }

local function FindMapCZ(wantMap)
    if not wantMap or not SetMapZoom or not GetMapInfo or not GetMapZones then return nil end
    local key = wantMap:lower()
    if MAPINFO_TO_CZ[key] ~= nil then
        return MAPINFO_TO_CZ[key] or nil
    end
    local oldC = GetCurrentMapContinent and GetCurrentMapContinent() or 0
    local oldZ = GetCurrentMapZone and GetCurrentMapZone() or 0
    local found = false
    for c = 1, 4 do
        local zones = { GetMapZones(c) }
        for z = 1, #zones do
            SetMapZoom(c, z)
            local mi = GetMapInfo()
            if mi and mi ~= "" then
                local mk = mi:lower()
                MAPINFO_TO_CZ[mk] = { c, z }
                if mk == key then
                    found = { c, z }
                    break
                end
            end
        end
        if found then break end
    end
    if not found then
        MAPINFO_TO_CZ[key] = false
        if oldC and oldC > 0 then SetMapZoom(oldC, oldZ or 0) end
        return nil
    end
    return found
end

floatArrow:SetScript("OnUpdate", function(_, elapsed)
    arrowT = arrowT + (elapsed or 0)
    if arrowT < 0.05 then return end
    arrowT = 0
    local route = GetActiveRoute()
    local st = route[curStepIdx]
    if not st then return end

    if not CanAccessTier(st.r) then
        local needPro = (routeMode == "dungeons" or routeMode == "alt_pro" or st.r == "pro")
        floatArrowTex:SetVertexColor(0.55, 0.58, 0.68, 0.7)
        floatDistFS:SetText(needPro and "|cffffd100Exclusivo Plan Pro|r" or "|cffff5555Requiere Plan Básico / Pro|r")
        miniTitle:SetText(needPro and "|cffffd100[BLOQUEADO — PRO]|r" or "|cffff5555[BLOQUEADO — BÁSICO / PRO]|r")
        miniSub:SetText("Mejora tu suscripción en 'Mi Plan'.")
        return
    end

    local meta = ACTION_META[st.a] or ACTION_META.A
    local wantMap = ZONE_TO_MAPINFO[st.z or ""]
    local curMap = (GetMapInfo and GetMapInfo()) or ""
    local px, py = GetPlayerMapPosition("player")
    local mapClosed = (not _G.WorldMapFrame or not _G.WorldMapFrame:IsShown())
    local now = GetTime and GetTime() or 0

    -- Si el cliente está en un submapa (ej. DeathknellStart) u otro mapa, saltar directo al mapa padre wantMap
    if mapClosed and wantMap and curMap:lower() ~= wantMap:lower() and (now - lastMapSyncT) >= 0.5 then
        local wantKey = wantMap:lower()
        if lastFailWant ~= wantKey or (now - lastFailT) >= 3.0 then
            lastMapSyncT = now
            local cz = FindMapCZ(wantMap)
            if cz then
                SetMapZoom(cz[1], cz[2])
                px, py = GetPlayerMapPosition("player")
                curMap = (GetMapInfo and GetMapInfo()) or ""
                if not px or not py or (px == 0 and py == 0) then
                    -- El jugador realmente no está en esa zona: volver a su zona actual
                    lastFailWant = wantKey
                    lastFailT = now
                    if SetMapToCurrentZone then SetMapToCurrentZone() end
                    curMap = (GetMapInfo and GetMapInfo()) or ""
                    px, py = GetPlayerMapPosition("player")
                else
                    lastFailWant = ""
                end
            elseif SetMapToCurrentZone then
                SetMapToCurrentZone()
                curMap = (GetMapInfo and GetMapInfo()) or ""
                px, py = GetPlayerMapPosition("player")
            end
        end
    end
    local rz = (GetRealZoneText and GetRealZoneText()) or ""
    local zt = (GetZoneText and GetZoneText()) or ""
    local wantZoneLow = (st.z or ""):lower()
    local sameZone = (wantMap and curMap ~= "" and curMap:lower() == wantMap:lower())
        or (curMap == "" and ((rz ~= "" and rz:lower() == wantZoneLow) or (zt ~= "" and zt:lower() == wantZoneLow)))
        or (not wantMap and routeMode ~= "dungeons")

    if sameZone and px and py and (px > 0 or py > 0) then
        local dx = (st.x / 100) - px
        local dy = py - (st.y / 100)
        local pct = math.floor(math.sqrt(dx * dx + dy * dy) * 100 + 0.5)
        local rel = math.atan2(-dx, dy) - (GetPlayerFacing and GetPlayerFacing() or 0)
        RotateTexture(floatArrowTex, rel)
        if pct <= 3 then
            floatArrowTex:SetVertexColor(0.20, 1.0, 0.45, 1)
            floatDistFS:SetText("¡Aquí mismo! (" .. pct .. "%)")
        else
            floatArrowTex:SetVertexColor(1, 0.84, 0.14, 1)
            floatDistFS:SetText(string.format("%s · %.1f, %.1f · %d%%", st.z, st.x, st.y, pct))
        end
    else
        RotateTexture(floatArrowTex, 0)
        floatArrowTex:SetVertexColor(0.35, 0.78, 1.0, 1)
        local tag = (curMap ~= "" and curMap) or (rz ~= "" and rz) or "?"
        floatDistFS:SetText(string.format("Ir a: %s (%.1f, %.1f) [%s]", st.z or "", st.x or 0, st.y or 0, tag))
    end

    miniTitle:SetText(string.format("%s[%s]|r %s", meta.color, meta.tag, st.t or ""))
    if not CanAccessTier(st.r) then
        miniSub:SetText((routeMode == "dungeons" or st.r == "pro") and "|cffffd100Requiere Plan Pro|r" or "|cffff5555Requiere Plan Básico o Pro|r")
    else
        local log = activeLog[st.q]
        if st.a == "C" and log and log.objs and #log.objs > 0 then
            miniSub:SetText(log.objs[1])
        else
            miniSub:SetText((st.n or ""):sub(1, 70))
        end
    end
end)

function _G.AkameGuide_Render()
    RefreshQuestState()
    local lvl = UnitLevel("player") or 1
    local route = GetActiveRoute()
    local planTxt = (gState.plan == "pro") and "|cffffd100PLAN PRO|r" or ((gState.plan == "basic") and "|cff38bdf8PLAN BÁSICO|r" or "|cff94a3b8PRUEBA GRATIS (1–20)|r")
    badgeFS:SetText(string.format("%s • %d/%d cupos • %dd • %d AC", planTxt, gState.usedSlots, gState.maxSlots, gState.daysLeft, gState.acBalance))

    arrowBtn:SetBackdropColor(arrowEnabled and 0.22 or 0.08, arrowEnabled and 0.16 or 0.09, arrowEnabled and 0.04 or 0.13, 0.95)
    autoBtn:SetBackdropColor(autoQuestEnabled and 0.08 or 0.08, autoQuestEnabled and 0.32 or 0.09, autoQuestEnabled and 0.16 or 0.13, 0.95)

    local tips = {}
    if GetXPExhaustion and (GetXPExhaustion() or 0) > 0 then table.insert(tips, "Descanso 200%") end
    if gState.scaling == 1 then table.insert(tips, "Escalado") end
    if gState.warmode == 1 then table.insert(tips, "Warmode +15% XP") end
    if gState.slow == 1 then table.insert(tips, "Lento 0.5x") end
    table.insert(tips, "Auto-Q: " .. (autoQuestEnabled and "|cff22c55eON|r" or "|cff94a3b8OFF|r"))
    buffBanner:SetText(table.concat(tips, " · ") .. " · " .. #route .. " pasos cargados")

    for k, tb in pairs(tabs) do
        tb:SetBackdropColor(k == activeTab and 0.78 or 0.08, k == activeTab and 0.16 or 0.09, k == activeTab and 0.20 or 0.13, 0.95)
    end
    routeView:Hide(); skillsView:Hide(); profsView:Hide(); planView:Hide()

    if activeTab == "route" then
        routeView:Show()
        for k, mb in pairs(modeBtns) do
            mb:SetBackdropColor(k == routeMode and 0.78 or 0.10, k == routeMode and 0.16 or 0.11, k == routeMode and 0.20 or 0.16, 0.95)
        end
        local st = route[curStepIdx] or route[1]
        if not st then return end
        local allowed = CanAccessTier(st.r)
        local meta = ACTION_META[st.a] or ACTION_META.A
        if allowed then
            local abTag = (st.q and abandonedMap[st.q]) and "  |cffff5555[ABANDONADA]|r" or ""
            local kTag = (st.k == "custom") and "  |cffe879f9[CUSTOM]|r" or ((st.k == "class") and "  |cff38bdf8[CLASE]|r" or "")
            stepBadge:SetText(string.format("%s[%s]|r%s  Paso %d / %d  •  Misión #%d  •  Nvl %d+%s", meta.color, meta.tag, kTag, curStepIdx, #route, st.q or 0, st.l or 1, abTag))
            stepTitle:SetText(st.t or "")
            stepZone:SetText(string.format("%s  (%.1f, %.1f)", st.z or "", st.x or 0, st.y or 0))
            local log = activeLog[st.q]
            local extra = ""
            if st.q and abandonedMap[st.q] then
                extra = "|cffffaa00Abandonaste esta misión — Retómala aquí o pulsa Siguiente > para saltarla.|r\n"
            elseif st.a == "A" and log == nil and lastAbandoned and lastAbandoned.q ~= st.q then
                extra = "|cffffaa00Nota: Abandonaste '" .. lastAbandoned.title .. "'|r\n"
            end
            if st.a == "C" and log and log.objs and #log.objs > 0 then
                stepDesc:SetText(extra .. table.concat(log.objs, "\n") .. "\n|cff94a3b8" .. (st.n or "") .. "|r")
            else
                -- Mostrar aviso si el jugador tiene una misión activa en el registro que no es este paso
                local activeCnt = 0
                local sampleTitle = nil
                for qID, info in pairs(activeLog) do
                    if qID ~= st.q and not info.complete then
                        activeCnt = activeCnt + 1
                        if not sampleTitle then sampleTitle = info.title end
                    end
                end
                local activeHint = ""
                if activeCnt > 0 and st.a == "A" then
                    activeHint = "\n|cff38bdf8Tienes " .. activeCnt .. " misión(es) activa(s) (ej: " .. tostring(sampleTitle) .. "). Usa Auto-Sincronizar PJ o complétala primero.|r"
                end
                stepDesc:SetText(extra .. (st.n or "") .. activeHint)
            end
        else
            local needPro = (routeMode == "dungeons" or routeMode == "alt_pro" or st.r == "pro")
            stepBadge:SetText(needPro and "|cffffd100[BLOQUEADO — PLAN PRO]|r" or "|cffff5555[BLOQUEADO — PLAN BÁSICO / PRO]|r")
            stepTitle:SetText(needPro and "Contenido Exclusivo Plan Pro" or "Contenido Exclusivo Plan Básico o Pro")
            stepZone:SetText("Activa tu suscripción en la pestaña 'Mi Plan'")
            if routeMode == "dungeons" then
                stepDesc:SetText("|cffffd100Rutas de Mazmorras Exclusivas Plan Pro.|r Activa el Plan Pro (450 AC / 5 PJs) en 'Mi Plan' para ver todas las misiones de mazmorras.")
            elseif needPro then
                stepDesc:SetText("|cffffd100Rutas Completas / Alternativas Exclusivas Plan Pro.|r Activa el Plan Pro (450 AC / 5 PJs) en 'Mi Plan' para desbloquear todas las zonas.")
            else
                stepDesc:SetText("|cffff5555Ruta Alternativa o Nvl 21+ bloqueado.|r Activa el Plan Básico (250 AC / 2 PJs) o Pro (450 AC / 5 PJs) en la pestaña 'Mi Plan'.")
            end
        end
        if allowed then
            UpdateWorldMapPin()
        elseif mapPin then
            mapPin:Hide()
        end

        for i = 1, 5 do
            local idx = curStepIdx + i
            local ns = route[idx]
            local row = qRows[i]
            if ns then
                if CanAccessTier(ns.r) then
                    local nm = ACTION_META[ns.a] or ACTION_META.A
                    local doneTag = IsStepDone(ns) and " |cff22c55e(Hecha)|r" or ((ns.q and abandonedMap[ns.q]) and " |cffff5555(Aband.)|r" or "")
                    local kPre = (ns.k == "custom") and "|cffe879f9★|r " or ((ns.k == "class") and "|cff38bdf8◆|r " or "")
                    row.fs:SetText(string.format("%s%s[%s]|r %s |cff64748b(%s)|r%s", kPre, nm.color, nm.tag:sub(1,1), (ns.t or ""):sub(1, 32), ns.z or "", doneTag))
                    row:SetScript("OnClick", function() curStepIdx = idx; _G.AkameGuide_Render() end)
                else
                    row.fs:SetText("|cff64748b[BLOQ] Paso protegido — Mejora tu plan en 'Mi Plan'|r")
                    row:SetScript("OnClick", function() activeTab = "plan"; _G.AkameGuide_Render() end)
                end
                row:Show()
            else
                row:Hide()
            end
        end
    elseif activeTab == "skills" then
        skillsView:Show()
        local _, cls = UnitClass("player")
        local cTip = CLASS_TIPS[cls or "PALADIN"] or CLASS_TIPS.PALADIN
        if lvl > 20 and not CanAccessTier("basic") then
            skillsText:SetText("|cffff5555Bloqueado desde Nivel 21.|r Activa el |cff38bdf8Plan Básico (250 AC)|r o |cffffd100Plan Pro (450 AC)|r en 'Mi Plan'.")
        else
            skillsText:SetText("|cffffd100RECOMENDACIÓN DE CLASE (NIVEL " .. lvl .. ")|r\n\n" .. cTip .. "\n\n|cff38bdf8Hitos de Instructor:|r\n• Nvl 10: Elige tu rama de talentos.\n• Nvl 20: Equitación 60% + skills clave.\n• Nvl 40: Montura rápida 100% + talento cumbre.\n• Nvl 60/70: Vuelo Terrallende / Rasganorte.\n• Nvl 77: Vuelo en Clima Frío (Dalaran).")
        end
    elseif activeTab == "profs" then
        profsView:Show()
        local pf = PROFESSIONS_GUIDE[profIdx]
        profHeader:SetText(string.format("PROFESIONES 1–450 (%d/%d): %s", profIdx, #PROFESSIONS_GUIDE, pf.name))
        profBody:SetText(CanAccessTier("pro")
            and (pf.steps .. "\n\n|cff22c55eTip Akame:|r Aprovecha las Bolsas y Packs de /tienda o /p2p.")
            or "|cffff5555Exclusivo Plan Pro (5 PJs — 450 AC / 30 días).|r\n\nDesbloquea las 10 guías 1–450 desde 'Mi Plan'.")
    elseif activeTab == "plan" then
        planView:Show()
        planInfoFS:SetText(string.format(
            "Estado: %s  |  Días: |cffffffff%d|r\nCupos: |cffffffff%d / %d|r  |  Este PJ: %s\nSaldo: |cffffd100%d Akame Coins|r",
            planTxt, gState.daysLeft, gState.usedSlots, gState.maxSlots,
            gState.assigned and "|cff22c55eASIGNADO|r" or "|cffef4444No asignado|r",
            gState.acBalance
        ))
        local lines = { "|cffffd100Personajes asignados:|r" }
        if #gState.slotList == 0 then table.insert(lines, "  (Ninguno aún — pulsa 'Asignar este PJ al cupo')")
        else for _, s in ipairs(gState.slotList) do table.insert(lines, "  • " .. s) end end
        slotsListFS:SetText(table.concat(lines, "\n"))
    end
end

function _G.AkameGuide_Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        if AkameCoreDB and AkameCoreDB.guideAutoQuest ~= nil then
            autoQuestEnabled = AkameCoreDB.guideAutoQuest
        end
        if QueryQuestsCompleted then pcall(QueryQuestsCompleted) end
        JumpToNextIncomplete(curStepIdx == 1)
        frame:Show()
        if arrowEnabled then floatArrow:Show() end
        planStatusFS:SetText("")
        SendApi("GUIDE_SYNC")
        _G.AkameGuide_Render()
    end
end

-- ─────────────────────────────────────────────────────────────────────────────
-- 6. Eventos de Auto-Avance y Auto-Quest
-- ─────────────────────────────────────────────────────────────────────────────
local ev = CreateFrame("Frame")
ev:RegisterEvent("CHAT_MSG_ADDON")
ev:RegisterEvent("CHAT_MSG_SYSTEM")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("QUEST_LOG_UPDATE")
ev:RegisterEvent("QUEST_ACCEPTED")
ev:RegisterEvent("QUEST_QUERY_COMPLETE")
ev:RegisterEvent("QUEST_DETAIL")
ev:RegisterEvent("QUEST_PROGRESS")
ev:RegisterEvent("QUEST_COMPLETE")
ev:RegisterEvent("WORLD_MAP_UPDATE")
ev:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "CHAT_MSG_SYSTEM" and arg1 then
        local doneTitle = arg1:match("^(.+) completada%.$") or arg1:match("^(.+) completed%.$")
        if doneTitle then
            sessionCompletedTitles[doneTitle:lower()] = true
            for qID, info in pairs(activeLog) do
                if info.title and info.title:lower() == doneTitle:lower() then
                    sessionCompleted[qID] = true
                    abandonedMap[qID] = nil
                end
            end
            for _, rs in ipairs(GetActiveRoute()) do
                if rs.t and rs.t:lower() == doneTitle:lower() and rs.q then
                    sessionCompleted[rs.q] = true
                    abandonedMap[rs.q] = nil
                end
            end
            if QueryQuestsCompleted then pcall(QueryQuestsCompleted) end
            RefreshQuestState()
            local st = GetActiveRoute()[curStepIdx]
            if st and IsStepDone(st) then JumpToNextIncomplete(false) end
            if frame:IsShown() then _G.AkameGuide_Render() end
        end
        return
    end
    if event == "WORLD_MAP_UPDATE" then
        UpdateWorldMapPin()
        return
    end
    if event == "QUEST_DETAIL" then
        if autoQuestEnabled and not IsShiftKeyDown() and floatArrow:IsShown() then
            local qID = GetQuestID and GetQuestID() or 0
            local st = GetActiveRoute()[curStepIdx]
            if st and st.a == "A" and (qID == 0 or qID == st.q) then
                AcceptQuest()
            end
        end
        return
    elseif event == "QUEST_PROGRESS" then
        if autoQuestEnabled and not IsShiftKeyDown() and IsQuestCompletable and IsQuestCompletable() and floatArrow:IsShown() then
            CompleteQuest()
        end
        return
    elseif event == "QUEST_COMPLETE" then
        local qID = GetQuestID and GetQuestID() or 0
        if qID and qID > 0 then
            sessionCompleted[qID] = true
            abandonedMap[qID] = nil
        end
        if autoQuestEnabled and not IsShiftKeyDown() and GetNumQuestChoices and GetNumQuestChoices() <= 1 and floatArrow:IsShown() then
            GetQuestReward(GetNumQuestChoices() == 1 and 1 or nil)
        end
        return
    elseif event == "QUEST_LOG_UPDATE" or event == "QUEST_ACCEPTED" or event == "QUEST_QUERY_COMPLETE" or event == "PLAYER_LEVEL_UP" then
        if frame:IsShown() or floatArrow:IsShown() then
            local prevAb = lastAbandoned
            RefreshQuestState()
            local route = GetActiveRoute()
            local st = route[curStepIdx]
            if lastAbandoned and lastAbandoned ~= prevAb then
                -- Si el jugador abandonó la misión actual o una del recorrido, volver a su paso [ACEPTAR]
                local foundIdx = nil
                for i, rs in ipairs(route) do
                    if rs.q == lastAbandoned.q and rs.a == "A" then
                        foundIdx = i
                        break
                    end
                end
                if foundIdx and st and st.q == lastAbandoned.q then
                    curStepIdx = foundIdx
                end
            elseif st and IsStepDone(st) then
                JumpToNextIncomplete(false)
            end
            if frame:IsShown() then _G.AkameGuide_Render() end
        end
        return
    end

    if event ~= "CHAT_MSG_ADDON" or arg1 ~= PREFIX or not arg2 then return end
    local msg = arg2
    if msg:sub(1, 12) == "GUIDE_STATE|" then
        local p = { strsplit("|", msg) }
        gState.plan      = p[2] or "free"
        gState.maxSlots  = tonumber(p[3]) or 0
        gState.daysLeft  = tonumber(p[4]) or 0
        gState.usedSlots = tonumber(p[5]) or 0
        gState.assigned  = (tonumber(p[6]) == 1)
        gState.acBalance = tonumber(p[7]) or 0
        gState.scaling   = tonumber(p[8]) or 0
        gState.warmode   = tonumber(p[9]) or 0
        gState.slow      = tonumber(p[10]) or 0
        gState.slotList  = {}
        local raw = p[11] or ""
        if raw ~= "" then
            for item in raw:gmatch("[^,]+") do
                local _, nm = item:match("^(%d+):(.+)$")
                table.insert(gState.slotList, nm or item)
            end
        end
        if frame:IsShown() then _G.AkameGuide_Render() end
    elseif msg:sub(1, 9) == "GUIDE_OK|" then
        planStatusFS:SetText("|cff22c55e" .. msg:sub(10) .. "|r")
    elseif msg:sub(1, 10) == "GUIDE_ERR|" then
        planStatusFS:SetText("|cffef4444" .. msg:sub(11) .. "|r")
    end
end)

SLASH_AKAMEGUIDE1 = "/guia"
SLASH_AKAMEGUIDE2 = "/rutas"
SLASH_AKAMEGUIDE3 = "/akameguia"
SlashCmdList["AKAMEGUIDE"] = function() _G.AkameGuide_Toggle() end

SLASH_AKAMEGUIDEDBG1 = "/guiadebug"
SlashCmdList["AKAMEGUIDEDBG"] = function()
    local px, py = GetPlayerMapPosition("player")
    local st = GetActiveRoute()[curStepIdx]
    local c = GetCurrentMapContinent and GetCurrentMapContinent() or -1
    local z = GetCurrentMapZone and GetCurrentMapZone() or -1
    local mi = GetMapInfo and GetMapInfo() or "nil"
    local rz = GetRealZoneText and GetRealZoneText() or "nil"
    local zt = GetZoneText and GetZoneText() or "nil"
    local f = GetPlayerFacing and GetPlayerFacing() or -1
    DEFAULT_CHAT_FRAME:AddMessage(string.format("|cffffd100[GuideDebug]|r cont=%s zone=%s mapInfo=%s rz=%s zt=%s p=%.3f,%.3f face=%.2f", tostring(c), tostring(z), tostring(mi), tostring(rz), tostring(zt), px or 0, py or 0, f or -1))
    if st then
        DEFAULT_CHAT_FRAME:AddMessage(string.format("|cffffd100[GuideDebug]|r step=#%d %s (%.1f,%.1f) want=%s", st.q or 0, tostring(st.z), st.x or 0, st.y or 0, tostring(ZONE_TO_MAPINFO[st.z or ""])))
    end
end
