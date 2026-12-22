-- ─────────────────────────────────────────────────────────────────────────────
-- AkameGuide.lua — Asistente de Rutas, Skills y Profesiones estilo Zygor
--   * Prueba gratuita: Niveles 1–20 para todos los personajes
--   * Plan Básico (250 AC / 30d / 2 PJs): Rutas 1–80 adaptativas + Skills/Builds
--   * Plan Pro    (450 AC / 30d / 5 PJs): + Profesiones 1–450 y farmeo
--   * Flecha direccional rotativa, detección de XP de descanso / Warmode / .modo
--   Comandos: /guia | /rutas | /zygor
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"

local gState = {
    plan = "free",       -- "free" | "basic" | "pro"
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

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. Rutas Curadas (Alianza / Horda 1–80) + Clases Custom + Profesiones 1–450
-- ─────────────────────────────────────────────────────────────────────────────
local HORDE_ROUTE = {
    { minL = 1,  maxL = 6,  zone = "Zona Inicial (Tirisfal / Durotar / Mulgore / Eversong)", x = 31.2, y = 66.0, req = "free",
      title = "Arranque rápido Nvl 1–6",
      desc = "Toma todas las misiones del campamento inicial. Si eres No-Muerto Paladín, habla con Aramis Hammerhand en Camposanto para tu cadena de clase." },
    { minL = 6,  maxL = 12, zone = "Rémol / Cerrotajo / Poblado Pezuña de Sangre", x = 60.5, y = 51.8, req = "free",
      title = "Consolidación Nvl 6–12",
      desc = "Fija tu Piedra de Hogar en la posada y limpia las misiones en círculo. A nivel 10 visita a tu instructor y elige tu rama de talentos." },
    { minL = 12, maxL = 20, zone = "Los Baldíos (El Cruce) / Bosque Argénteo", x = 51.5, y = 30.3, req = "free",
      title = "Cadenas de Alto Rendimiento Nvl 12–20",
      desc = "Agrupa las misiones de caza y correos. Usa el Buscador de Mazmorras (Sima Ígnea / Cuevas de los Lamentos) para subir rápido." },
    { minL = 20, maxL = 30, zone = "Laderas de Trabalomas / Vallefresno", x = 61.5, y = 19.2, req = "basic",
      title = "Ruta Rápida Nvl 20–30 + Montura 60%",
      desc = "Aprende Equitación (60%) en nivel 20. Prioriza misiones de grupo y mazmorras de Monasterio Escarlata / Castillo Colmillo Oscuro." },
    { minL = 30, maxL = 40, zone = "Tuercespina Norte / Tierras Altas de Arathi", x = 32.0, y = 28.5, req = "basic",
      title = "Ruta Rápida Nvl 30–40 (Campamento Grom'gol)",
      desc = "Encadena todas las misiones de caza de Nesingwary en paralelo. En nivel 40 compra tu montura rápida (100%)." },
    { minL = 40, maxL = 50, zone = "Tanaris (Gadgetzan) / Feralas", x = 51.5, y = 26.8, req = "basic",
      title = "Ruta Rápida Nvl 40–50 + Zul'Farrak",
      desc = "Reúne las misiones de Zul'Farrak en Gadgetzan antes de entrar (1 sola pasada otorga casi 2 niveles completos)." },
    { minL = 50, maxL = 58, zone = "Cráter de Un'Goro / Tierras de la Peste", x = 45.2, y = 5.8, req = "basic",
      title = "Sprint hacia Terrallende Nvl 50–58",
      desc = "Un'Goro tiene la mejor densidad de misiones de Azeroth clásico. Al llegar a 58 cruza directo el Portal Oscuro." },
    { minL = 58, maxL = 64, zone = "Península del Fuego Infernal / Marisma de Zangar", x = 55.4, y = 37.5, req = "basic",
      title = "Terrallende I (Thrallmar) Nvl 58–64",
      desc = "Las recompensas verdes de Fuego Infernal superan casi todo el equipo clásico. Suma XP con Murallas y Horno de Sangre." },
    { minL = 64, maxL = 68, zone = "Nagrand (Garadar)", x = 55.7, y = 37.2, req = "basic",
      title = "Terrallende II (Círculo de Sangre) Nvl 64–68",
      desc = "Completa la arena Círculo de Sangre (Nvl 65) y las misiones de caza en Nagrand. A nivel 68 salta a Rasganorte." },
    { minL = 68, maxL = 74, zone = "Tundra Boreal (Bastión Grito de Guerra) / Cementerio de Dragones", x = 41.5, y = 53.5, req = "basic",
      title = "Rasganorte I Nvl 68–74",
      desc = "Aprende Vuelo en Clima Frío apenas llegues a 77. Encadena El Nexo y Fortaleza de Utgarde con misiones diarias de Pase." },
    { minL = 74, maxL = 80, zone = "Cuenca de Sholazar / Corona de Hielo", x = 27.1, y = 59.0, req = "basic",
      title = "Recta Final Nvl 74–80",
      desc = "Sholazar (76–78) y Corona de Hielo (78–80) te llevan al 80 en tiempo récord. Activa .warmode si buscas +15% XP extra." },
}

local ALLIANCE_ROUTE = {
    { minL = 1,  maxL = 6,  zone = "Zona Inicial (Elwynn / Dun Morogh / Teldrassil / Isla Bruma Azur)", x = 48.2, y = 42.0, req = "free",
      title = "Arranque rápido Nvl 1–6",
      desc = "Limpia todo el primer campamento. Si eres Humano Cazador, domestica tu mascota al nivel 10 para duplicar tu velocidad de leveo." },
    { minL = 6,  maxL = 12, zone = "Villadorada / Kharanos / Dolanaar", x = 43.2, y = 65.8, req = "free",
      title = "Consolidación Nvl 6–12",
      desc = "Fija tu Piedra de Hogar y haz las misiones en círculo. En nivel 10 visita a tu instructor y asigna tus primeros talentos." },
    { minL = 12, maxL = 20, zone = "Páramos de Poniente / Loch Modan / Costa Oscura", x = 56.5, y = 47.4, req = "free",
      title = "Cadenas de Alto Rendimiento Nvl 12–20",
      desc = "Cierra las cadenas de Minas de la Muerte (Páramos) y aprovecha los jefes de mazmorra para sumar XP del Pase de Batalla." },
    { minL = 20, maxL = 30, zone = "Montañas Crestagrana / Bosque del Ocaso", x = 73.9, y = 46.5, req = "basic",
      title = "Ruta Rápida Nvl 20–30 + Montura 60%",
      desc = "Compra Equitación (60%) en nivel 20. Bosque del Ocaso ofrece misiones rápidas agrupadas en Villa Oscura." },
    { minL = 30, maxL = 40, zone = "Tuercespina Norte / Costasur", x = 35.6, y = 10.6, req = "basic",
      title = "Ruta Rápida Nvl 30–40 (Nesingwary)",
      desc = "Lleva todas las misiones de caza juntas y combina con Monasterio Escarlata. En nivel 40 compra tu montura rápida (100%)." },
    { minL = 40, maxL = 50, zone = "Tanaris (Gadgetzan) / Feralas", x = 51.5, y = 26.8, req = "basic",
      title = "Ruta Rápida Nvl 40–50 + Zul'Farrak",
      desc = "Junta todas las misiones de Zul'Farrak en Gadgetzan antes de entrar (1 pasada equivale a casi 2 niveles)." },
    { minL = 50, maxL = 58, zone = "Cráter de Un'Goro / Tierras de la Peste", x = 45.2, y = 5.8, req = "basic",
      title = "Sprint hacia Terrallende Nvl 50–58",
      desc = "Un'Goro es la zona más eficiente pre-TBC. Al llegar a 58 cruza el Portal Oscuro sin demorar." },
    { minL = 58, maxL = 64, zone = "Península del Fuego Infernal (Bastión del Honor)", x = 54.0, y = 63.0, req = "basic",
      title = "Terrallende I Nvl 58–64",
      desc = "Reemplaza rápido tu equipo con las recompensas verdes de Bastión del Honor y anota en Murallas/Horno de Sangre." },
    { minL = 64, maxL = 68, zone = "Nagrand (Telaar)", x = 54.2, y = 75.0, req = "basic",
      title = "Terrallende II (Círculo de Sangre) Nvl 64–68",
      desc = "Haz Círculo de Sangre (Nvl 65) y misiones de caza de Nagrand. Al llegar a 68 salta directo a Rasganorte." },
    { minL = 68, maxL = 74, zone = "Tundra Boreal (Fortaleza Denuedo) / Fiordo Aquilonal", x = 58.2, y = 67.5, req = "basic",
      title = "Rasganorte I Nvl 68–74",
      desc = "Combina misiones de Tundra Boreal con El Nexo y Fortaleza de Utgarde. En nivel 77 compra Vuelo en Clima Frío." },
    { minL = 74, maxL = 80, zone = "Cuenca de Sholazar / Corona de Hielo", x = 27.1, y = 59.0, req = "basic",
      title = "Recta Final Nvl 74–80",
      desc = "Sholazar (76–78) y Corona de Hielo (78–80) completan el camino al 80. Usa .warmode si quieres +15% XP extra." },
}

local CLASS_TIPS = {
    PALADIN     = "Rama óptima: Reprensión (o Protección para pulls masivos en Nvl 40+). Prioriza Sentencia, Golpe de Cruzado y Sello de Rectitud/Mando. No-Muerto: completa 'Fe Inquebrantable'.",
    WARRIOR     = "Rama óptima: Armas (2M) o Protección (Venganza en mazmorras). Compra Ira Sangrienta, Abrumar, Rajar y Carga en rango máximo apenas subas.",
    HUNTER      = "Rama óptima: Bestias (tu mascota tanquea sin parar). Mantén Alimentar mascota, Marca del Cazador, Disparo Arcano y Disparo Firme. Humano Cazador: aprovecha Diplomacia (+10% rep).",
    MAGE        = "Rama óptima: Escarcha (control y AoE seguro). Prioriza Nova de Escarcha, Ventisca, Armadura de Hielo y Comida/Agua conjurada.",
    WARLOCK     = "Rama óptima: Aflicción (drenaje constante sin descansar). Mantén Abisario/Súcubo, Corrupción, Maldición de Agonía y Transfusión de vida.",
    PRIEST      = "Rama óptima: Sombras (con Forma de Sombras en Nvl 40). Prioriza Palabra de las Sombras: Dolor, Tortura Mental y compra siempre la mejor varita.",
    ROGUE       = "Rama óptima: Combate (Espadas/Mazas). Mantén Hacer picadillo activo, Eviscerar y Veneno mortal/instantáneo desde Nvl 20.",
    SHAMAN      = "Rama óptima: Mejora (cero downtime con Escudo de Agua/Lobo Fantasma en Nvl 20). Mantén Arma Viento Furioso y Lengua de Fuego.",
    DRUID       = "Rama óptima: Feral (Forma Felina en Nvl 20 = +30% vel. de movimiento). Alterna Oso para élites y Feral para misiones rápidas.",
    DEATHKNIGHT = "Rama óptima: Sangre (autosustento total para élites y misiones de grupo solo). Aplica las 2 enfermedades y usa Golpe Letal para curarte.",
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

local function GetStartOverrides(lvl)
    local _, race = UnitRace("player")
    if race == "Tauren" then
        if lvl < 6 then return { zone = "Mulgore — Campamento Narache", x = 44.9, y = 77.2, desc = "Toma todas las misiones del Campamento Narache (Jefe Viento Ligero). Limpia el valle en círculo hacia el norte antes de salir hacia Pezuña de Sangre." } end
        if lvl < 12 then return { zone = "Mulgore — Poblado Pezuña de Sangre", x = 46.8, y = 60.2, desc = "Fija tu Piedra de Hogar en Poblado Pezuña de Sangre. Completa las misiones de caza de Mulgore y a nivel 10 visita a tu instructor de clase." } end
    elseif race == "Orc" or race == "Troll" then
        if lvl < 6 then return { zone = "Durotar — Valle de los Retos", x = 42.9, y = 69.1, desc = "Toma las misiones iniciales de Kaltunk y Gornek. Limpia jabalíes y escorpiones en círculo; si eres Troll Druida, revisa tus habilidades de clase." } end
        if lvl < 12 then return { zone = "Durotar — Cerrotajo", x = 52.0, y = 43.5, desc = "Fija Piedra de Hogar en Cerrotajo y completa la costa + Isla del Eco. A nivel 10 elige tu rama de talentos." } end
    elseif race == "Scourge" then
        if lvl < 6 then return { zone = "Claros de Tirisfal — Camposanto", x = 31.2, y = 66.0, desc = "Toma todas las misiones en Camposanto. Si eres No-Muerto Paladín, habla con Aramis Hammerhand en la capilla para tu cadena de clase ('Fe Inquebrantable')." } end
        if lvl < 12 then return { zone = "Claros de Tirisfal — Rémol", x = 60.6, y = 51.8, desc = "Fija tu Piedra de Hogar en la Taberna de la Horca (Rémol) y limpia las granjas y el campamento escarlata. A nivel 10 visita tu instructor." } end
    elseif race == "BloodElf" then
        if lvl < 6 then return { zone = "Bosque Canción Eterna — Isla Caminante del Sol", x = 38.2, y = 21.0, desc = "Limpia la Isla del Caminante del Sol en círculo. Si eres Elfo de Sangre Chamán o Druida, revisa tu instructor local." } end
        if lvl < 12 then return { zone = "Bosque Canción Eterna — Plaza Alalcón", x = 48.2, y = 46.0, desc = "Fija Piedra de Hogar en Plaza Alalcón y avanza hacia Tierras Fantasma en nivel 12 para subir rapidísimo." } end
    elseif race == "Human" then
        if lvl < 6 then return { zone = "Bosque de Elwynn — Villanorte", x = 48.2, y = 42.0, desc = "Completa el campamento de Villanorte. Si eres Humano Cazador, domestica tu mascota en nivel 10 para duplicar tu velocidad de leveo." } end
        if lvl < 12 then return { zone = "Bosque de Elwynn — Villadorada", x = 43.2, y = 65.8, desc = "Fija Piedra de Hogar en la posada de Villadorada y limpia las minas de Fargodeep y Jasperlode." } end
    elseif race == "Dwarf" or race == "Gnome" then
        if lvl < 6 then return { zone = "Dun Morogh — Valle de Crestanevada", x = 29.8, y = 71.2, desc = "Completa todas las misiones del Valle de Crestanevada y cruza el túnel hacia Kharanos al nivel 5–6." } end
        if lvl < 12 then return { zone = "Dun Morogh — Kharanos", x = 46.8, y = 52.5, desc = "Fija tu Piedra de Hogar en Kharanos y limpia las misiones de los troggs y enanos Hierro Negro." } end
    elseif race == "NightElf" then
        if lvl < 6 then return { zone = "Teldrassil — Aldea Sombra", x = 58.7, y = 44.3, desc = "Completa las misiones iniciales de Aldea Sombra y toma la ruta hacia Dolanaar." } end
        if lvl < 12 then return { zone = "Teldrassil — Dolanaar", x = 55.5, y = 57.5, desc = "Fija tu Piedra de Hogar en Dolanaar y combina misiones de lago y túmulo hasta nivel 12." } end
    elseif race == "Draenei" then
        if lvl < 6 then return { zone = "Isla Bruma Azur — Lugar del Accidente", x = 79.5, y = 51.4, desc = "Completa el campamento del Valle de Ammen y avanza al oeste hacia Avanzada Azur." } end
        if lvl < 12 then return { zone = "Isla Bruma Azur — Avanzada Azur", x = 48.5, y = 50.8, desc = "Fija Piedra de Hogar en Avanzada Azur y haz todas las misiones agrupadas." } end
    end
    return nil
end

local function ResolveStep(route, idx)
    local st = route[idx] or route[1]
    if not st then return nil end
    if idx == 1 or idx == 2 then
        local ov = GetStartOverrides(idx == 1 and 1 or 6)
        if ov then
            return { minL = st.minL, maxL = st.maxL, req = st.req, title = st.title, zone = ov.zone, x = ov.x, y = ov.y, desc = ov.desc }
        end
    end
    return st
end

local function RotateTexture(tex, angle)
    local s = math.sin(angle)
    local c = math.cos(angle)
    local ulx = 0.5 + (-0.5 * c - (-0.5) * s)
    local uly = 0.5 + (-0.5 * s + (-0.5) * c)
    local llx = 0.5 + (-0.5 * c - ( 0.5) * s)
    local lly = 0.5 + (-0.5 * s + ( 0.5) * c)
    local urx = 0.5 + ( 0.5 * c - (-0.5) * s)
    local ury = 0.5 + ( 0.5 * s + (-0.5) * c)
    local lrx = 0.5 + ( 0.5 * c - ( 0.5) * s)
    local lry = 0.5 + ( 0.5 * s + ( 0.5) * c)
    tex:SetTexCoord(ulx, uly, llx, lly, urx, ury, lrx, lry)
end

local function GetActiveRoute()
    return (UnitFactionGroup("player") == "Alliance") and ALLIANCE_ROUTE or HORDE_ROUTE
end

local function CanAccessTier(req)
    local lvl = UnitLevel("player") or 1
    if req == "free" or lvl <= 20 then return true end
    if req == "basic" then
        return (gState.plan == "basic" or gState.plan == "pro") and gState.assigned
    end
    if req == "pro" then
        return (gState.plan == "pro") and gState.assigned
    end
    return false
end

local curStepIdx = 1
local activeTab = "route" -- "route" | "skills" | "profs" | "plan"

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. Panel Flotante Compacto + Flecha Direccional Rotativa
-- ─────────────────────────────────────────────────────────────────────────────
local frame = CreateFrame("Frame", "AkameGuideFrame", UIParent)
frame:SetSize(440, 390)
frame:SetPoint("RIGHT", UIParent, "RIGHT", -36, 40)
frame:SetFrameStrata("DIALOG")
frame:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    tile = false, edgeSize = 1,
})
frame:SetBackdropColor(0.042, 0.046, 0.068, 0.96)
frame:SetBackdropBorderColor(0.24, 0.26, 0.34, 1)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()
table.insert(UISpecialFrames, "AkameGuideFrame")

local accent = frame:CreateTexture(nil, "OVERLAY")
accent:SetTexture("Interface\\Buttons\\WHITE8x8")
accent:SetVertexColor(0.86, 0.16, 0.20, 1)
accent:SetPoint("TOPLEFT", 1, -1)
accent:SetPoint("TOPRIGHT", -1, -1)
accent:SetHeight(2)

local headerTitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
headerTitle:SetPoint("TOPLEFT", 14, -10)
headerTitle:SetTextColor(1, 0.85, 0.30)
headerTitle:SetText("AKAME GUIDE — RUTAS ESTILO ZYGOR")

local badgeFS = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
badgeFS:SetPoint("TOPLEFT", headerTitle, "BOTTOMLEFT", 0, -2)
badgeFS:SetTextColor(0.70, 0.75, 0.85)
badgeFS:SetText("Prueba Gratis (Nvl 1–20)")

local arrowEnabled = true

-- ── Flecha Direccional Flotante Independiente (estilo Zygor) ──
local floatArrow = CreateFrame("Frame", "AkameGuideArrowFrame", UIParent)
floatArrow:SetSize(86, 86)
floatArrow:SetPoint("TOP", UIParent, "TOP", 0, -92)
floatArrow:SetFrameStrata("HIGH")
floatArrow:SetMovable(true)
floatArrow:EnableMouse(true)
floatArrow:RegisterForDrag("LeftButton")
floatArrow:SetScript("OnDragStart", floatArrow.StartMoving)
floatArrow:SetScript("OnDragStop", floatArrow.StopMovingOrSizing)
floatArrow:Hide()

local floatRing = floatArrow:CreateTexture(nil, "BACKGROUND")
floatRing:SetSize(72, 72)
floatRing:SetPoint("CENTER", 0, 8)
floatRing:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
floatRing:SetVertexColor(0.05, 0.06, 0.10, 0.55)

local floatArrowTex = floatArrow:CreateTexture(nil, "OVERLAY")
floatArrowTex:SetSize(56, 56)
floatArrowTex:SetPoint("CENTER", 0, 8)
floatArrowTex:SetTexture("Interface\\Minimap\\MinimapArrow")
floatArrowTex:SetVertexColor(1, 0.84, 0.14, 1)

local floatDistFS = floatArrow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
floatDistFS:SetPoint("TOP", floatArrowTex, "BOTTOM", 0, 2)
floatDistFS:SetWidth(220)
floatDistFS:SetJustifyH("CENTER")
floatDistFS:SetTextColor(1, 0.88, 0.30)

local floatSubFS = floatArrow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
floatSubFS:SetPoint("TOP", floatDistFS, "BOTTOM", 0, -1)
floatSubFS:SetWidth(240)
floatSubFS:SetJustifyH("CENTER")
floatSubFS:SetTextColor(0.85, 0.90, 0.98)

local arrowToggleBtn = CreateFrame("Button", nil, frame)
arrowToggleBtn:SetSize(54, 20)
arrowToggleBtn:SetPoint("TOPRIGHT", -34, -8)
arrowToggleBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
arrowToggleBtn:SetBackdropColor(0.18, 0.14, 0.05, 0.95)
arrowToggleBtn:SetBackdropBorderColor(0.96, 0.72, 0.20, 0.85)
local atFS = arrowToggleBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
atFS:SetPoint("CENTER", 0, 0)
atFS:SetTextColor(1, 0.88, 0.35)
atFS:SetText("Flecha")
arrowToggleBtn:SetScript("OnClick", function()
    arrowEnabled = not arrowEnabled
    if arrowEnabled then
        floatArrow:Show()
        arrowToggleBtn:SetBackdropColor(0.18, 0.14, 0.05, 0.95)
    else
        floatArrow:Hide()
        arrowToggleBtn:SetBackdropColor(0.08, 0.09, 0.13, 0.95)
    end
end)

local closeBtn = CreateFrame("Button", nil, frame)
closeBtn:SetSize(20, 20)
closeBtn:SetPoint("TOPRIGHT", -8, -8)
closeBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
closeBtn:SetBackdropColor(0.10, 0.11, 0.16, 1)
closeBtn:SetBackdropBorderColor(0.28, 0.30, 0.40, 1)
local cx = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
cx:SetPoint("CENTER", 0, 0)
cx:SetText("X")
closeBtn:SetScript("OnClick", function() frame:Hide() end)

-- Pestañas
local tabs = {}
local tabDefs = {
    { key = "route",  label = "Ruta 1-80",   w = 96 },
    { key = "skills", label = "Skills/Build", w = 104 },
    { key = "profs",  label = "Profesiones", w = 104 },
    { key = "plan",   label = "Mi Plan",     w = 94 },
}
local tx = 14
for _, td in ipairs(tabDefs) do
    local tb = CreateFrame("Button", nil, frame)
    tb:SetSize(td.w, 22)
    tb:SetPoint("TOPLEFT", tx, -44)
    tb:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    local tfs = tb:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tfs:SetPoint("CENTER", 0, 0)
    tfs:SetText(td.label)
    tb.fs = tfs
    tb:SetScript("OnClick", function()
        activeTab = td.key
        if _G.AkameGuide_Render then _G.AkameGuide_Render() end
    end)
    tabs[td.key] = tb
    tx = tx + td.w + 4
end

-- Banner adaptativo XP / Buffs
local buffBanner = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
buffBanner:SetPoint("TOPLEFT", 14, -74)
buffBanner:SetPoint("RIGHT", -14, 0)
buffBanner:SetJustifyH("LEFT")
buffBanner:SetTextColor(0.35, 0.85, 0.55)

-- Contenedor principal
local bodyBox = CreateFrame("Frame", nil, frame)
bodyBox:SetPoint("TOPLEFT", 14, -96)
bodyBox:SetPoint("BOTTOMRIGHT", -14, 14)
bodyBox:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
bodyBox:SetBackdropColor(0.06, 0.065, 0.095, 0.95)
bodyBox:SetBackdropBorderColor(0.18, 0.20, 0.28, 1)

-- ── Vista: RUTA 1-80 + FLECHA DIRECCIONAL ──
local routeView = CreateFrame("Frame", nil, bodyBox)
routeView:SetAllPoints(bodyBox)

local arrowFrame = CreateFrame("Frame", nil, routeView)
arrowFrame:SetSize(44, 44)
arrowFrame:SetPoint("TOPLEFT", 12, -12)
arrowFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
arrowFrame:SetBackdropColor(0.09, 0.10, 0.15, 0.95)
arrowFrame:SetBackdropBorderColor(0.96, 0.72, 0.20, 0.85)

local arrowTex = arrowFrame:CreateTexture(nil, "OVERLAY")
arrowTex:SetSize(32, 32)
arrowTex:SetPoint("CENTER", 0, 0)
arrowTex:SetTexture("Interface\\Minimap\\MinimapArrow")
arrowTex:SetVertexColor(1, 0.84, 0.14, 1)

local distFS = arrowFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
distFS:SetPoint("TOP", arrowFrame, "BOTTOM", 0, -3)
distFS:SetTextColor(1, 0.85, 0.30)
distFS:SetText("--")

local stepTitle = routeView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
stepTitle:SetPoint("TOPLEFT", arrowFrame, "TOPRIGHT", 12, 0)
stepTitle:SetWidth(324)
stepTitle:SetHeight(24)
stepTitle:SetJustifyH("LEFT")
stepTitle:SetJustifyV("TOP")
stepTitle:SetWordWrap(true)
stepTitle:SetTextColor(1, 0.88, 0.35)

local stepZone = routeView:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
stepZone:SetPoint("TOPLEFT", stepTitle, "BOTTOMLEFT", 0, -2)
stepZone:SetWidth(324)
stepZone:SetHeight(28)
stepZone:SetJustifyH("LEFT")
stepZone:SetJustifyV("TOP")
stepZone:SetWordWrap(true)
stepZone:SetTextColor(0.35, 0.78, 1.0)

local stepDesc = routeView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
stepDesc:SetPoint("TOPLEFT", 14, -84)
stepDesc:SetWidth(382)
stepDesc:SetHeight(112)
stepDesc:SetJustifyH("LEFT")
stepDesc:SetJustifyV("TOP")
stepDesc:SetWordWrap(true)
stepDesc:SetTextColor(0.88, 0.90, 0.95)

local lockOverlayFS = routeView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
lockOverlayFS:SetPoint("BOTTOM", 0, 52)
lockOverlayFS:SetWidth(370)
lockOverlayFS:SetJustifyH("CENTER")
lockOverlayFS:SetTextColor(1, 0.45, 0.45)

local prevStepBtn = CreateFrame("Button", nil, routeView)
prevStepBtn:SetSize(96, 26)
prevStepBtn:SetPoint("BOTTOMLEFT", 14, 12)
prevStepBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
prevStepBtn:SetBackdropColor(0.10, 0.11, 0.16, 1)
prevStepBtn:SetBackdropBorderColor(0.28, 0.30, 0.40, 1)
local psFS = prevStepBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
psFS:SetPoint("CENTER", 0, 0); psFS:SetText("< Anterior")
prevStepBtn:SetScript("OnClick", function()
    curStepIdx = math.max(1, curStepIdx - 1)
    _G.AkameGuide_Render()
end)

local autoStepBtn = CreateFrame("Button", nil, routeView)
autoStepBtn:SetSize(130, 26)
autoStepBtn:SetPoint("BOTTOM", 0, 12)
autoStepBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
autoStepBtn:SetBackdropColor(0.12, 0.32, 0.20, 0.95)
autoStepBtn:SetBackdropBorderColor(0.25, 0.80, 0.45, 1)
local asFS = autoStepBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
asFS:SetPoint("CENTER", 0, 0); asFS:SetText("Ir a mi Nivel")
autoStepBtn:SetScript("OnClick", function()
    local lvl = UnitLevel("player") or 1
    local route = GetActiveRoute()
    for i, st in ipairs(route) do
        if lvl >= st.minL and lvl <= st.maxL then curStepIdx = i; break end
    end
    _G.AkameGuide_Render()
end)

local nextStepBtn = CreateFrame("Button", nil, routeView)
nextStepBtn:SetSize(96, 26)
nextStepBtn:SetPoint("BOTTOMRIGHT", -14, 12)
nextStepBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
nextStepBtn:SetBackdropColor(0.78, 0.16, 0.20, 0.95)
nextStepBtn:SetBackdropBorderColor(1, 0.45, 0.45, 1)
local nsFS = nextStepBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
nsFS:SetPoint("CENTER", 0, 0); nsFS:SetText("Siguiente >")
nextStepBtn:SetScript("OnClick", function()
    local route = GetActiveRoute()
    curStepIdx = math.min(#route, curStepIdx + 1)
    _G.AkameGuide_Render()
end)

-- ── Vista: SKILLS / BUILDS ──
local skillsView = CreateFrame("Frame", nil, bodyBox)
skillsView:SetAllPoints(bodyBox)
skillsView:Hide()

local skillsText = skillsView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
skillsText:SetPoint("TOPLEFT", 14, -14)
skillsText:SetPoint("BOTTOMRIGHT", -14, 14)
skillsText:SetJustifyH("LEFT")
skillsText:SetJustifyV("TOP")
skillsText:SetWordWrap(true)

-- ── Vista: PROFESIONES 1-450 (Plan Pro) ──
local profsView = CreateFrame("Frame", nil, bodyBox)
profsView:SetAllPoints(bodyBox)
profsView:Hide()

local profIdx = 1
local profHeader = profsView:CreateFontString(nil, "OVERLAY", "GameFontNormal")
profHeader:SetPoint("TOPLEFT", 14, -14)
profHeader:SetTextColor(1, 0.85, 0.30)

local profBody = profsView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
profBody:SetPoint("TOPLEFT", 14, -40)
profBody:SetWidth(382)
profBody:SetHeight(165)
profBody:SetJustifyH("LEFT")
profBody:SetJustifyV("TOP")
profBody:SetWordWrap(true)

local profPrev = CreateFrame("Button", nil, profsView)
profPrev:SetSize(96, 24)
profPrev:SetPoint("BOTTOMLEFT", 14, 12)
profPrev:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
profPrev:SetBackdropColor(0.10, 0.11, 0.16, 1); profPrev:SetBackdropBorderColor(0.28, 0.30, 0.40, 1)
local ppFS = profPrev:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
ppFS:SetPoint("CENTER", 0, 0); ppFS:SetText("< Profesión")
profPrev:SetScript("OnClick", function() profIdx = (profIdx > 1) and (profIdx - 1) or #PROFESSIONS_GUIDE; _G.AkameGuide_Render() end)

local profNext = CreateFrame("Button", nil, profsView)
profNext:SetSize(96, 24)
profNext:SetPoint("BOTTOMRIGHT", -14, 12)
profNext:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
profNext:SetBackdropColor(0.78, 0.16, 0.20, 0.95); profNext:SetBackdropBorderColor(1, 0.45, 0.45, 1)
local pnFS = profNext:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
pnFS:SetPoint("CENTER", 0, 0); pnFS:SetText("Profesión >")
profNext:SetScript("OnClick", function() profIdx = (profIdx < #PROFESSIONS_GUIDE) and (profIdx + 1) or 1; _G.AkameGuide_Render() end)

-- ── Vista: MI PLAN & CUPOS (Básico 2 PJs / Pro 5 PJs) ──
local planView = CreateFrame("Frame", nil, bodyBox)
planView:SetAllPoints(bodyBox)
planView:Hide()

local planInfoFS = planView:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
planInfoFS:SetPoint("TOPLEFT", 14, -12)
planInfoFS:SetPoint("RIGHT", -14, 0)
planInfoFS:SetJustifyH("LEFT")
planInfoFS:SetWordWrap(true)

local planStatusFS = planView:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
planStatusFS:SetPoint("BOTTOM", 0, 10)
planStatusFS:SetWidth(380)
planStatusFS:SetJustifyH("CENTER")

local function MakePlanBtn(parent, x, y, w, h, label, r, g, b, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(w, h)
    btn:SetPoint("TOPLEFT", x, y)
    btn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    btn:SetBackdropColor(r, g, b, 0.95)
    btn:SetBackdropBorderColor(1, 0.80, 0.28, 0.8)
    local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetPoint("CENTER", 0, 0); fs:SetTextColor(1, 1, 1); fs:SetText(label)
    btn:SetScript("OnClick", onClick)
    return btn
end

MakePlanBtn(planView, 14, -108, 186, 30, "Básico: 2 PJs (250 AC/30d)", 0.14, 0.34, 0.58, function() SendApi("GUIDE_BUY|basic") end)
MakePlanBtn(planView, 212, -108, 186, 30, "Pro: 5 PJs (450 AC/30d)", 0.78, 0.16, 0.20, function() SendApi("GUIDE_BUY|pro") end)
MakePlanBtn(planView, 14, -148, 186, 26, "Asignar este PJ al cupo", 0.12, 0.42, 0.24, function() SendApi("GUIDE_ASSIGN") end)
MakePlanBtn(planView, 212, -148, 186, 26, "Liberar cupo de este PJ", 0.22, 0.22, 0.28, function() SendApi("GUIDE_UNASSIGN|0") end)

local slotsListFS = planView:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
slotsListFS:SetPoint("TOPLEFT", 14, -186)
slotsListFS:SetWidth(382)
slotsListFS:SetHeight(65)
slotsListFS:SetJustifyH("LEFT")
slotsListFS:SetJustifyV("TOP")
slotsListFS:SetWordWrap(true)

-- Rotación en vivo de ambas flechas (panel + flotante estilo Zygor)
local arrowUpdateTimer = 0
local function UpdateArrows(_, elapsed)
    arrowUpdateTimer = arrowUpdateTimer + (elapsed or 0)
    if arrowUpdateTimer < 0.05 then return end
    arrowUpdateTimer = 0
    if not frame:IsShown() and not floatArrow:IsShown() then return end

    local route = GetActiveRoute()
    local st = ResolveStep(route, curStepIdx)
    if not st then return end
    local px, py = GetPlayerMapPosition("player")
    if not px or not py or (px == 0 and py == 0) then
        distFS:SetText("Mapa")
        floatDistFS:SetText("Abre el mapa")
        floatSubFS:SetText(st.zone or "")
        return
    end

    local dx = (st.x / 100) - px
    local dy = py - (st.y / 100) -- +dy = Norte
    local d = math.sqrt(dx * dx + dy * dy)
    local pct = math.floor(d * 100 + 0.5)
    local facing = GetPlayerFacing and GetPlayerFacing() or 0
    local rel = math.atan2(-dx, dy) - facing

    RotateTexture(arrowTex, rel)
    RotateTexture(floatArrowTex, rel)

    if pct <= 5 then
        arrowTex:SetVertexColor(0.20, 1.0, 0.45, 1)
        floatArrowTex:SetVertexColor(0.20, 1.0, 0.45, 1)
        distFS:SetText("¡AQUÍ!")
        floatDistFS:SetText("¡Llegaste! (" .. pct .. "%)")
    else
        arrowTex:SetVertexColor(1, 0.84, 0.14, 1)
        floatArrowTex:SetVertexColor(1, 0.84, 0.14, 1)
        distFS:SetText(pct .. "%")
        floatDistFS:SetText(string.format("%.1f, %.1f  •  %d%%", st.x, st.y, pct))
    end
    floatSubFS:SetText(st.zone or "")
end
floatArrow:SetScript("OnUpdate", UpdateArrows)
arrowFrame:SetScript("OnUpdate", function(self, elapsed)
    if not floatArrow:IsShown() then UpdateArrows(self, elapsed) end
end)

function _G.AkameGuide_Render()
    local lvl = UnitLevel("player") or 1
    local planTxt = (gState.plan == "pro") and "|cffffd100PLAN PRO|r" or ((gState.plan == "basic") and "|cff38bdf8PLAN BÁSICO|r" or "|cff94a3b8PRUEBA GRATIS (1–20)|r")
    badgeFS:SetText(string.format("%s  •  Cupos: %d/%d  •  %d días  •  Saldo: %d AC", planTxt, gState.usedSlots, gState.maxSlots, gState.daysLeft, gState.acBalance))

    local tips = {}
    if GetXPExhaustion and (GetXPExhaustion() or 0) > 0 then table.insert(tips, "Descanso 200%") end
    if gState.scaling == 1 then table.insert(tips, "Escalado (.modo)") end
    if gState.warmode == 1 then table.insert(tips, "Warmode +15% XP") end
    if gState.slow == 1 then table.insert(tips, "Lento 0.5x") end
    buffBanner:SetText("Detectado: " .. (#tips > 0 and table.concat(tips, " · ") or "Modo Clásico x1 estándar"))

    for k, tb in pairs(tabs) do
        if k == activeTab then
            tb:SetBackdropColor(0.78, 0.16, 0.20, 0.95)
            tb:SetBackdropBorderColor(1, 0.45, 0.45, 1)
        else
            tb:SetBackdropColor(0.08, 0.09, 0.13, 0.95)
            tb:SetBackdropBorderColor(0.22, 0.24, 0.32, 1)
        end
    end

    routeView:Hide(); skillsView:Hide(); profsView:Hide(); planView:Hide()

    if activeTab == "route" then
        routeView:Show()
        local route = GetActiveRoute()
        local st = ResolveStep(route, curStepIdx)
        stepTitle:SetText(string.format("[%d/%d] %s", curStepIdx, #route, st.title))
        stepZone:SetText(string.format("Zona: %s  (%.1f, %.1f)", st.zone, st.x, st.y))
        if CanAccessTier(st.req) then
            stepDesc:SetText(st.desc)
            lockOverlayFS:SetText("")
        else
            stepDesc:SetText("Esta ruta de nivel " .. st.minL .. "–" .. st.maxL .. " requiere tener un Plan Básico (2 PJs) o Pro (5 PJs) activo con este personaje asignado.")
            lockOverlayFS:SetText("Abre la pestaña 'Mi Plan' para activar con Akame Coins.")
        end
    elseif activeTab == "skills" then
        skillsView:Show()
        local _, cls = UnitClass("player")
        local cTip = CLASS_TIPS[cls or "PALADIN"] or CLASS_TIPS.PALADIN
        if lvl > 20 and not CanAccessTier("basic") then
            skillsText:SetText("|cffff5555Bloqueado desde Nivel 21.|r Activa el |cff38bdf8Plan Básico (250 AC)|r o |cffffd100Plan Pro (450 AC)|r en 'Mi Plan' para desbloquear builds y guía completa de habilidades.")
        else
            skillsText:SetText("|cffffd100RECOMENDACIÓN PARA TU CLASE (NIVEL " .. lvl .. ")|r\n\n" .. cTip .. "\n\n|cff38bdf8Hitos de Instructor:|r\n• Nvl 10: Elige tu rama de talentos principal.\n• Nvl 20: Equitación 60% + habilidades clave.\n• Nvl 40: Montura rápida 100% + talento cumbre.\n• Nvl 60/70: Vuelo Terrallende y Rasganorte.\n• Nvl 77: Vuelo en Clima Frío (Dalaran).")
        end
    elseif activeTab == "profs" then
        profsView:Show()
        local pf = PROFESSIONS_GUIDE[profIdx]
        profHeader:SetText(string.format("PROFESIONES 1–450  (%d/%d): %s", profIdx, #PROFESSIONS_GUIDE, pf.name))
        if CanAccessTier("pro") then
            profBody:SetText(pf.steps .. "\n\n|cff22c55eTip Akame:|r Aprovecha las Bolsas y Packs de la Tienda (/tienda) para ahorrar tiempo de farmeo.")
        else
            profBody:SetText("|cffff5555Exclusivo Plan Pro (5 PJs — 450 AC / 30 días).|r\n\nDesbloquea las 10 guías paso a paso de Profesiones 1–450 y rutas de farmeo desde la pestaña 'Mi Plan'.")
        end
    elseif activeTab == "plan" then
        planView:Show()
        planInfoFS:SetText(string.format(
            "Estado: %s  |  Días restantes: |cffffffff%d|r\nCupos usados: |cffffffff%d / %d|r  |  Este PJ: %s\nSaldo disponible: |cffffd100%d Akame Coins|r",
            planTxt, gState.daysLeft, gState.usedSlots, gState.maxSlots,
            gState.assigned and "|cff22c55eASIGNADO|r" or "|cffef4444No asignado|r",
            gState.acBalance
        ))
        local lines = { "|cffffd100Personajes asignados:|r" }
        if #gState.slotList == 0 then
            table.insert(lines, "  (Ninguno todavía — haz clic en 'Asignar este PJ al cupo')")
        else
            for _, s in ipairs(gState.slotList) do
                table.insert(lines, "  • " .. s)
            end
        end
        slotsListFS:SetText(table.concat(lines, "\n"))
    end
end

function _G.AkameGuide_Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        local lvl = UnitLevel("player") or 1
        local route = GetActiveRoute()
        for i, st in ipairs(route) do
            if lvl >= st.minL and lvl <= st.maxL then curStepIdx = i; break end
        end
        frame:Show()
        if arrowEnabled then floatArrow:Show() end
        planStatusFS:SetText("")
        SendApi("GUIDE_SYNC")
        _G.AkameGuide_Render()
    end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("CHAT_MSG_ADDON")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:SetScript("OnEvent", function(_, event, prefix, msg)
    if event == "PLAYER_LEVEL_UP" and frame:IsShown() then
        _G.AkameGuide_Render()
        return
    end
    if prefix ~= PREFIX or not msg then return end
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
SLASH_AKAMEGUIDE3 = "/zygor"
SlashCmdList["AKAMEGUIDE"] = function()
    _G.AkameGuide_Toggle()
end
