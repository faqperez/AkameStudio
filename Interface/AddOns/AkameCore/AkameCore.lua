-- ─────────────────────────────────────────────────────────────────────────────
-- AkameCore — Panel de Rasgos del Servidor & Puntos de Lealtad (WoW 3.3.5a)
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"
AkameCore = AkameCore or {}
AkameCore.LatestAkameUIVersion = "3.2.3"
AkameCore.State = {
    points = 0,
    ac = 0,
    total = 0,
    canDaily = 0,
    scaling = 0,
    race = 0,
    class = 0,
    gender = 0,
    hasFe = 0,
}

function AkameCore_Send(payload)
    if payload and payload ~= "" then
        -- Reemplazar '|' por '~' porque WoW 3.3.5a bloquea '|' literal en SendChatMessage
        local safe = payload:gsub("|", "~")
        SendChatMessage("#akameapi " .. safe, "SAY")
    end
end

-- Filtrar mensajes técnicos por defecto de AzerothCore y Playerbots en el chat del sistema
ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", function(self, event, msg)
    if not msg then return false end
    if msg:find("This server runs", 1, true)
        or msg:find("azerothcore.org", 1, true)
        or msg:find("mod-playerbots", 1, true)
        or msg:find("Playerbots:", 1, true)
    then
        return true
    end
    return false
end)

local function BuildTraitList()
    local _, raceFile = UnitRace("player")
    local _, classFile = UnitClass("player")
    local sex = UnitSex("player") -- 2=Male, 3=Female
    local traits = {}

    if raceFile == "Scourge" then
        if classFile == "PALADIN" or classFile == "PRIEST" then
            if AkameCore.State.hasFe == 1 then
                table.insert(traits, {
                    icon = "Interface\\Icons\\Spell_Holy_ArdentDefender",
                    title = "|cff22c55eFe Inquebrantable|r (Desbloqueada)",
                    desc = "Superaste la prueba de la Luz: eres inmune a la vulnerabilidad al daño Sagrado y curar ya no quema tu cuerpo."
                })
            else
                table.insert(traits, {
                    icon = "Interface\\Icons\\Spell_Shadow_RaiseDead",
                    title = "|cffff5555Prueba de la Luz|r (Fe Inquebrantable bloqueada)",
                    desc = "Sufres +10% daño Sagrado y quemadura al curar. Completa 'Redescubriendo la Luz' (Aramis Hammerhand, Camposanto) para desbloquear Fe Inquebrantable."
                })
            end
        else
            table.insert(traits, {
                icon = "Interface\\Icons\\Spell_Shadow_RaiseDead",
                title = "|cffcc99ffMaleficio No-Muerto|r (Racial WC3)",
                desc = "Inmunidad reforzada contra Miedo/Encantamiento, pero recibes +10% de daño Sagrado adicional."
            })
        end
    elseif raceFile == "Dwarf" then
        table.insert(traits, {
            icon = "Interface\\Icons\\Spell_Shadow_UnholyStrength",
            title = "|cff00ccffForma de Piedra — Rey de la Montaña|r (WC3)",
            desc = "Al activar Forma de Piedra obtienes resistencia mágica adicional durante su efecto."
        })
    end

    if classFile == "MAGE" then
        table.insert(traits, {
            icon = "Interface\\Icons\\Spell_Arcane_Arcane04",
            title = "|cffff66ffInestabilidad Arcana|r (Mago Arcano)",
            desc = "Al lanzar hechizos Arcanos con menos del 25% de maná puedes manifestar un Manáfago hostil."
        })
    elseif classFile == "PRIEST" then
        table.insert(traits, {
            icon = "Interface\\Icons\\Spell_Holy_HolySmite",
            title = "|cffffe680Sacerdote Sagrado DPS|r (Spec Alternativa)",
            desc = "Punición y Fuego Sagrado infligen daño Sagrado adicional y devuelven 4% de maná base."
        })
    elseif classFile == "HUNTER" then
        table.insert(traits, {
            icon = "Interface\\Icons\\Ability_MeleeDamage",
            title = "|cff88ff88Cazador Cuerpo a Cuerpo|r (Spec Alternativa)",
            desc = "Golpe de Raptor y Mordedura de Mangosta infligen daño físico adicional."
        })
    end

    if sex == 3 then
        table.insert(traits, {
            icon = "Interface\\Icons\\INV_Misc_Herb_07",
            title = "|cffff99ccAfinidad Artesanal|r (Pasiva de Género)",
            desc = "Probabilidad adicional al subir Herboristería, Cocina y Sastrería."
        })
    else
        table.insert(traits, {
            icon = "Interface\\Icons\\Ability_Warrior_InnerRage",
            title = "|cff99ccffTemple Marcial|r (Pasiva de Género)",
            desc = "Enfoque marcial clásico en combate cuerpo a cuerpo."
        })
    end

    table.insert(traits, {
        icon = "Interface\\Icons\\Achievement_PVP_A_16",
        title = "|cffff5555World PvP — Honor y Líderes|r (Global)",
        desc = "Muertes con Honor otorgan +25 reputación capital (anti-farm 10m). Líderes de facción: +250 rep y misiones repetibles."
    })

    return traits
end

-- Ventana principal
local frame = CreateFrame("Frame", "AkameCoreFrame", UIParent)
frame:SetSize(460, 480)
frame:SetPoint("CENTER")
frame:SetFrameStrata("DIALOG")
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
title:SetText("|cffffd100Akame WoW|r — Rasgos del Servidor y Lealtad")

local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -6, -6)

local statusBox = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
statusBox:SetPoint("TOPLEFT", 20, -48)
statusBox:SetWidth(400)
statusBox:SetJustifyH("LEFT")

local rows = {}
for i = 1, 5 do
    local row = CreateFrame("Frame", nil, frame)
    row:SetSize(400, 56)
    row:SetPoint("TOPLEFT", 20, -96 - (i - 1) * 60)

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(36, 36)
    icon:SetPoint("LEFT", 4, 0)

    local t = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    t:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, 0)
    t:SetWidth(340)
    t:SetJustifyH("LEFT")

    local d = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    d:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -2)
    d:SetWidth(340)
    d:SetJustifyH("LEFT")

    row.icon, row.title, row.desc = icon, t, d
    rows[i] = row
end

-- Botones inferiores (Pase, Guía, Mercado P2P, Tienda, Bug, Sync)
local bpBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
bpBtn:SetSize(82, 26)
bpBtn:SetPoint("BOTTOMLEFT", 12, 16)
bpBtn:SetText("Pase")
bpBtn:SetScript("OnClick", function()
    frame:Hide()
    if AkameBattlePass_Toggle then AkameBattlePass_Toggle() else print("|cffffd100[Akame]:|r Actualiza AkameCore desde el Launcher.") end
end)

local guideBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
guideBtn:SetSize(74, 26)
guideBtn:SetPoint("LEFT", bpBtn, "RIGHT", 3, 0)
guideBtn:SetText("Guía")
guideBtn:SetScript("OnClick", function()
    frame:Hide()
    if AkameGuide_Toggle then AkameGuide_Toggle() else print("|cffffd100[Akame]:|r Actualiza AkameCore desde el Launcher.") end
end)

local p2pBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
p2pBtn:SetSize(82, 26)
p2pBtn:SetPoint("LEFT", guideBtn, "RIGHT", 3, 0)
p2pBtn:SetText("P2P AC")
p2pBtn:SetScript("OnClick", function()
    frame:Hide()
    if AkameMarket_Toggle then AkameMarket_Toggle() else print("|cffffd100[Akame]:|r Actualiza AkameCore desde el Launcher.") end
end)

local storeBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
storeBtn:SetSize(64, 26)
storeBtn:SetPoint("LEFT", p2pBtn, "RIGHT", 3, 0)
storeBtn:SetText("Tienda")
storeBtn:SetScript("OnClick", function()
    frame:Hide()
    if AkameStore_Toggle then AkameStore_Toggle() else print("|cffffd100[Akame]:|r Activa el addon AkameStore.") end
end)

local bugBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
bugBtn:SetSize(62, 26)
bugBtn:SetPoint("LEFT", storeBtn, "RIGHT", 3, 0)
bugBtn:SetText("Bug")
bugBtn:SetScript("OnClick", function()
    frame:Hide()
    if AkameBugReport_Toggle then AkameBugReport_Toggle() else print("|cffffd100[Akame]:|r Activa el addon AkameBugReport.") end
end)

local syncBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
syncBtn:SetSize(60, 26)
syncBtn:SetPoint("LEFT", bugBtn, "RIGHT", 3, 0)
syncBtn:SetText("Sync")
syncBtn:SetScript("OnClick", function() AkameCore_Send("SYNC") end)

function AkameCore_Refresh()
    local st = AkameCore.State
    local modeStr = (st.scaling == 1) and "|cff00ffffEscalado Dinámico|r" or "|cffffffffNormal 3.3.5a|r"
    local dailyStr = (st.canDaily == 1) and "|cff22c55eBono diario disponible|r" or "|cff9ca3afBono diario reclamado|r"
    local faction = UnitFactionGroup("player")
    local npcLoc = (faction == "Alliance")
        and "Emisario: Ventormenta (Mercaderes) / Dalaran"
        or "Emisario: Orgrimmar (Fuerza) / Entrañas / Dalaran"
    statusBox:SetText(string.format(
        "Akame Coins: |cfff59e0b%d AC|r  •  Votos WoW: |cff22c55e%d VP|r  •  %s\nModo: %s (|cff00ffff.modo|r)  •  |cfff59e0b%s|r",
        st.ac or 0, st.points or 0, dailyStr, modeStr, npcLoc
    ))

    local traits = BuildTraitList()
    for i = 1, #rows do
        local tr = traits[i]
        if tr then
            rows[i].icon:SetTexture(tr.icon)
            rows[i].title:SetText(tr.title)
            rows[i].desc:SetText(tr.desc)
            rows[i]:Show()
        else
            rows[i]:Hide()
        end
    end
end

function AkameCore_Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        AkameCore_Send("SYNC")
        AkameCore_Refresh()
        frame:Show()
    end
end

-- Botón redondo oficial en el Minimapa (formato circular WoW 3.3.5a)
local mini = CreateFrame("Button", "AkameCoreMinimapBtn", Minimap)
mini:SetSize(31, 31)
mini:SetFrameStrata("MEDIUM")
mini:SetFrameLevel(8)
mini:SetPoint("TOPLEFT", Minimap, "TOPLEFT", -4, 4)

local miniBg = mini:CreateTexture(nil, "BACKGROUND")
miniBg:SetSize(20, 20)
miniBg:SetPoint("CENTER", 0, 0)
miniBg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

local miniIcon = mini:CreateTexture(nil, "ARTWORK")
miniIcon:SetSize(20, 20)
miniIcon:SetPoint("CENTER", 0, 1)
SetPortraitToTexture(miniIcon, "Interface\\Icons\\Spell_Holy_ArdentDefender")

local miniBorder = mini:CreateTexture(nil, "OVERLAY")
miniBorder:SetSize(53, 53)
miniBorder:SetPoint("TOPLEFT", 0, 0)
miniBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

mini:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")
mini:SetScript("OnClick", AkameCore_Toggle)
mini:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("|cffffd100Akame WoW|r", 1, 1, 1)
    GameTooltip:AddLine("Clic para ver Rasgos del Servidor, Puntos de Lealtad, Tienda y Reporte de Bugs.", 0.85, 0.85, 0.85, true)
    GameTooltip:Show()
end)
mini:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- Verificador automático de actualización de AkameUI (alerta si el jugador sigue en v2.0.0 / < v3.0.0)
local akameUiAlertShown = false
local function ParseSemVer(v)
    if type(v) ~= "string" then return 0 end
    local maj, min, pat = v:match("(%d+)%.(%d+)%.?(%d*)")
    if not maj then return 0 end
    return (tonumber(maj) or 0) * 10000 + (tonumber(min) or 0) * 100 + (tonumber(pat) or 0)
end

local function CheckInstalledAkameUIVersion()
    if akameUiAlertShown then return end
    local curVer = (_G.AkameUI and _G.AkameUI.Version) or (GetAddOnMetadata and GetAddOnMetadata("AkameUI", "Version"))
    if not curVer or curVer == "" then return end
    local latest = AkameCore.LatestAkameUIVersion or "3.0.0"
    if ParseSemVer(curVer) >= ParseSemVer(latest) then return end
    akameUiAlertShown = true

    if _G.AkameUI and _G.AkameUI.TriggerUpdateAlert then
        _G.AkameUI:TriggerUpdateAlert(latest)
        return
    end

    DEFAULT_CHAT_FRAME:AddMessage("|cfff59e0b[Akame WoW - Actualización Disponible]|r: Tu addon |cffdc2626AkameUI|r está en la versión |cffff5555v" .. tostring(curVer) .. "|r y ya está disponible |cff22c55ev" .. latest .. "|r (Suite Completa EllesmereUI). Abre |cffffffffAkame Launcher > Addons|r para actualizarlo.")

    local alert = CreateFrame("Frame", "AkameCore_AddonUpdateBanner", UIParent)
    alert:SetSize(486, 56)
    alert:SetPoint("TOP", UIParent, "TOP", 0, -56)
    alert:SetFrameStrata("DIALOG")
    alert:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = false, edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    alert:SetBackdropColor(0.05, 0.05, 0.08, 0.97)
    alert:SetBackdropBorderColor(0.96, 0.62, 0.04, 1)

    local t1 = alert:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    t1:SetPoint("TOPLEFT", 14, -10)
    t1:SetText("|cfff59e0b¡NUEVA VERSIÓN DE AKAMEUI DISPONIBLE!|r  (|cffff5555v" .. tostring(curVer) .. "|r -> |cff22c55ev" .. latest .. "|r)")

    local t2 = alert:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    t2:SetPoint("BOTTOMLEFT", 14, 10)
    t2:SetText("Abre Akame Launcher > Addons (o vuelve a verificar el juego) para actualizar a la suite completa.")

    local cb = CreateFrame("Button", nil, alert, "UIPanelCloseButton")
    cb:SetPoint("TOPRIGHT", -2, -2)
end

-- Receptor de eventos
local evt = CreateFrame("Frame")
evt:RegisterEvent("PLAYER_ENTERING_WORLD")
evt:RegisterEvent("CHAT_MSG_ADDON")
evt:SetScript("OnEvent", function(self, event, prefix, msg)
    if event == "PLAYER_ENTERING_WORLD" then
        AkameCore_Send("SYNC")
        CheckInstalledAkameUIVersion()
    elseif event == "CHAT_MSG_ADDON" and prefix == PREFIX and msg then
        local cmd = msg:match("^([^|]+)")
        if cmd == "STATE" then
            local _, p, tot, daily, sc, r, c, g, fe, ac = strsplit("|", msg)
            AkameCore.State.points = tonumber(p) or 0
            AkameCore.State.total = tonumber(tot) or 0
            AkameCore.State.canDaily = tonumber(daily) or 0
            AkameCore.State.scaling = tonumber(sc) or 0
            AkameCore.State.race = tonumber(r) or 0
            AkameCore.State.class = tonumber(c) or 0
            AkameCore.State.gender = tonumber(g) or 0
            AkameCore.State.hasFe = tonumber(fe) or 0
            AkameCore.State.ac = tonumber(ac) or 0
            AkameCore_Refresh()
            if AkameStore_OnPointsUpdated then AkameStore_OnPointsUpdated(AkameCore.State.points, AkameCore.State.ac) end
        elseif cmd == "SURNAME" then
            local _, sn = strsplit("|", msg)
            AkameCore.State.surname = sn or ""
            _G.AkameSurnames = _G.AkameSurnames or {}
            local me = UnitName("player")
            if me then _G.AkameSurnames[me] = (sn ~= "" and sn or nil) end
        elseif cmd == "SURNAME_MAP" then
            local _, charName, sn = strsplit("|", msg)
            _G.AkameSurnames = _G.AkameSurnames or {}
            if charName and charName ~= "" then
                _G.AkameSurnames[charName] = (sn and sn ~= "" and sn or nil)
            end
        end
    end
end)

_G.AkameSurnames = _G.AkameSurnames or {}

-- Mostrar Nombre + Apellido en el Tooltip de cualquier jugador con apellido
if GameTooltip then
    GameTooltip:HookScript("OnTooltipSetUnit", function(tip)
        local _, unit = tip:GetUnit()
        if not unit or not UnitIsPlayer(unit) then return end
        local uname = UnitName(unit)
        local sn = (uname and _G.AkameSurnames[uname]) or (UnitIsUnit(unit, "player") and AkameCore.State and AkameCore.State.surname)
        if not sn or sn == "" then return end
        local nameLine = _G["GameTooltipTextLeft1"]
        if nameLine and nameLine.GetText then
            local cur = nameLine:GetText() or ""
            if cur ~= "" and not cur:find(sn, 1, true) then
                nameLine:SetText(cur .. " " .. sn)
            end
        end
    end)
end

-- Inyectar "Nombre Apellido" directamente en el nombre del jugador en TODOS los canales de chat
local function HookChatFrameSurnames(cf)
    if not cf or cf._akameSurnameHooked or not cf.AddMessage then return end
    cf._akameSurnameHooked = true
    local origAdd = cf.AddMessage
    cf.AddMessage = function(self, text, ...)
        if type(text) == "string" and text:find("|Hplayer:", 1, true) then
            local map = _G.AkameSurnames
            if map then
                text = text:gsub("(|Hplayer:([^:|]+)[^|]*|h)(.-)(|h)", function(openTag, rawPlayer, display, closeTag)
                    local baseName = rawPlayer:match("^([^%-]+)") or rawPlayer
                    local sn = map[baseName]
                    if sn and sn ~= "" and not display:find(sn, 1, true) then
                        if display:sub(-2) == "|r" then
                            return openTag .. display:sub(1, -3) .. " " .. sn .. "|r" .. closeTag
                        elseif display:sub(-1) == "]" then
                            return openTag .. display:sub(1, -2) .. " " .. sn .. "]" .. closeTag
                        else
                            return openTag .. display .. " " .. sn .. closeTag
                        end
                    end
                    return openTag .. display .. closeTag
                end)
            end
        end
        return origAdd(self, text, ...)
    end
end

for i = 1, NUM_CHAT_WINDOWS or 7 do
    HookChatFrameSurnames(_G["ChatFrame" .. i])
end

SLASH_AKAMECORE1 = "/akame"
SLASH_AKAMECORE2 = "/rasgos"
SlashCmdList["AKAMECORE"] = AkameCore_Toggle

-- Traductor automático al español del menú del NPC Maestro de Míticas+ (mod-mythic-plus C++)
local MPLUS_ES = {
    { "Choose Mythic Plus level", "Elegir nivel de Míticas+" },
    { "No Mythic Plus level set", "Sin nivel de Míticas+ activo" },
    { "List of all Mythic Plus capable dungeons", "Ver mazmorras compatibles con Míticas+" },
    { "Mythic Plus standings refresh in:", "Ranking de Míticas+ se actualiza en:" },
    { "Mythic Plus standings %-%->", "Ver Ranking de Míticas+ -->" },
    { "Acquire Mythic Plus keystone", "Obtener Piedra Angular de Míticas+" },
    { "AVAILABLE IN", "DISPONIBLE EN" },
    { "See the list of possible random affixes %-%->", "Ver afijos aleatorios posibles -->" },
    { "Nevermind%.%.%.", "Cerrar / Quizás luego" },
    { "minute%(s%)", "min" },
    { "second%(s%)", "seg" },
    { "hour%(s%)", "h" },
    { "Reset Mythic Plus", "Reiniciar nivel de Míticas+" },
    { "Go back", "Volver atrás" },
    { "Back", "Volver" },
}
local mplusEv = CreateFrame("Frame")
mplusEv:RegisterEvent("GOSSIP_SHOW")
mplusEv:RegisterEvent("PLAYER_ENTERING_WORLD")
local mplusAnnounced = false
mplusEv:SetScript("OnEvent", function(_, ev)
    if ev == "PLAYER_ENTERING_WORLD" then
        if not mplusAnnounced then
            mplusAnnounced = true
            DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[AkameCore v1.4.0]|r Comandos: /akame · /bp · /guia · /p2p · /tienda")
        end
        return
    end
    for i = 1, 32 do
        local btn = _G["GossipTitleButton" .. i]
        if btn and btn:IsShown() and btn.GetText then
            local txt = btn:GetText()
            if txt and txt ~= "" then
                local out = txt
                for _, pair in ipairs(MPLUS_ES) do
                    out = out:gsub(pair[1], pair[2])
                end
                if out ~= txt then btn:SetText(out) end
            end
        end
    end
end)
