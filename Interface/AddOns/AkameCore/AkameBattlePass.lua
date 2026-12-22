-- ─────────────────────────────────────────────────────────────────────────────
-- AkameBattlePass.lua — Panel In-Game del Pase de Batalla por Cuenta (/bp)
--   * Estilo Obsidiana/Carmesí sincronizado con AkameUI y AkameStore
--   * 50 niveles paginados (10/pág): Carril FREE (cosméticos) + PREMIUM (AC)
--   * Compra de Pase Premium con Akame Coins + Reclamo individual y Reclamar Todo
--   * Pestaña de Retos Diarios y Semanales con barras de progreso en vivo
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"

local bpState = {
    seasonId = 0,
    title = "Pase de Batalla Akame",
    maxLevel = 50,
    xpPerLevel = 1000,
    priceAc = 500,
    daysLeft = 60,
    xp = 0,
    level = 1,
    isPremium = false,
    claimedCount = 0,
    acBalance = 0,
}

local bpPage = 1
local bpTab = "tiers" -- "tiers" | "challenges"
local bpTiers = {}
local bpChallenges = {}

local function SendApi(cmd)
    local encoded = cmd:gsub("|", "~")
    SendChatMessage("#akameapi " .. encoded, "SAY")
end

-- Ventana principal
local frame = CreateFrame("Frame", "AkameBattlePassFrame", UIParent)
frame:SetSize(920, 510)
frame:SetPoint("CENTER")
frame:SetFrameStrata("DIALOG")
frame:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    tile = false, edgeSize = 1,
    insets = { left = 0, right = 0, top = 0, bottom = 0 },
})
frame:SetBackdropColor(0.045, 0.048, 0.070, 0.97)
frame:SetBackdropBorderColor(0.22, 0.24, 0.32, 1)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()
table.insert(UISpecialFrames, "AkameBattlePassFrame")

-- Línea superior carmesí
local topLine = frame:CreateTexture(nil, "OVERLAY")
topLine:SetTexture("Interface\\Buttons\\WHITE8x8")
topLine:SetVertexColor(0.86, 0.16, 0.20, 1)
topLine:SetPoint("TOPLEFT", 1, -1)
topLine:SetPoint("TOPRIGHT", -1, -1)
topLine:SetHeight(2)

-- Título y botón cerrar
local titleFS = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
titleFS:SetPoint("TOPLEFT", 18, -12)
titleFS:SetWidth(520)
titleFS:SetJustifyH("LEFT")
titleFS:SetTextColor(1, 0.85, 0.30)
titleFS:SetText("PASE DE BATALLA — AKAME WOW")

local subFS = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
subFS:SetPoint("TOPLEFT", titleFS, "BOTTOMLEFT", 0, -4)
subFS:SetWidth(540)
subFS:SetJustifyH("LEFT")
subFS:SetTextColor(0.75, 0.78, 0.86)
subFS:SetText("Progreso por cuenta · Login diario (1/día), misiones y mazmorras")

local closeBtn = CreateFrame("Button", nil, frame)
closeBtn:SetSize(24, 24)
closeBtn:SetPoint("TOPRIGHT", -10, -10)
closeBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
closeBtn:SetBackdropColor(0.10, 0.11, 0.16, 1)
closeBtn:SetBackdropBorderColor(0.28, 0.30, 0.40, 1)
local closeX = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
closeX:SetPoint("CENTER", 0, 0)
closeX:SetText("X")
closeBtn:SetScript("OnClick", function() frame:Hide() end)

-- Botón Desbloquear Premium
local buyBtn = CreateFrame("Button", nil, frame)
buyBtn:SetSize(195, 28)
buyBtn:SetPoint("TOPRIGHT", closeBtn, "TOPLEFT", -10, 0)
buyBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
buyBtn:SetBackdropColor(0.78, 0.16, 0.18, 0.95)
buyBtn:SetBackdropBorderColor(1.0, 0.78, 0.28, 1)
local buyFS = buyBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
buyFS:SetPoint("CENTER", 0, 0)
buyFS:SetTextColor(1, 1, 1)
buyFS:SetText("Desbloquear Premium (500 AC)")
buyBtn:SetScript("OnClick", function()
    SendApi("BP_BUY_PREMIUM")
end)

-- Botón Reclamar Todo
local claimAllBtn = CreateFrame("Button", nil, frame)
claimAllBtn:SetSize(120, 28)
claimAllBtn:SetPoint("RIGHT", buyBtn, "LEFT", -8, 0)
claimAllBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
claimAllBtn:SetBackdropColor(0.10, 0.38, 0.22, 0.95)
claimAllBtn:SetBackdropBorderColor(0.22, 0.75, 0.42, 1)
local claimAllFS = claimAllBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
claimAllFS:SetPoint("CENTER", 0, 0)
claimAllFS:SetTextColor(1, 1, 1)
claimAllFS:SetText("Reclamar Todo")
claimAllBtn:SetScript("OnClick", function()
    SendApi("BP_CLAIM_ALL")
end)

-- Barra de XP de Cuenta
local xpBarBg = CreateFrame("Frame", nil, frame)
xpBarBg:SetPoint("TOPLEFT", 18, -54)
xpBarBg:SetPoint("TOPRIGHT", -18, -54)
xpBarBg:SetHeight(22)
xpBarBg:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
xpBarBg:SetBackdropColor(0.08, 0.09, 0.13, 1)
xpBarBg:SetBackdropBorderColor(0.22, 0.24, 0.32, 1)

local xpBar = CreateFrame("StatusBar", nil, xpBarBg)
xpBar:SetPoint("TOPLEFT", 1, -1)
xpBar:SetPoint("BOTTOMRIGHT", -1, 1)
xpBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
xpBar:SetStatusBarColor(0.86, 0.18, 0.22, 0.92)
xpBar:SetMinMaxValues(0, 1000)
xpBar:SetValue(0)

local xpText = xpBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
xpText:SetPoint("CENTER", 0, 0)
xpText:SetText("Nivel 1 / 50 — 0 / 1000 XP")

-- Pestañas (Niveles / Retos) + Paginación
local tabTiers = CreateFrame("Button", nil, frame)
tabTiers:SetSize(130, 24)
tabTiers:SetPoint("TOPLEFT", 18, -84)
tabTiers:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
local tabTiersFS = tabTiers:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
tabTiersFS:SetPoint("CENTER", 0, 0)
tabTiersFS:SetText("Niveles (1-50)")

local tabCh = CreateFrame("Button", nil, frame)
tabCh:SetSize(185, 24)
tabCh:SetPoint("LEFT", tabTiers, "RIGHT", 6, 0)
tabCh:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
local tabChFS = tabCh:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
tabChFS:SetPoint("CENTER", 0, 0)
tabChFS:SetText("Retos Diarios y Semanales")

local statusBanner = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
statusBanner:SetPoint("LEFT", tabCh, "RIGHT", 14, 0)
statusBanner:SetTextColor(1, 0.85, 0.30)
statusBanner:SetText("")

-- Botones de página 1..5
local pageButtons = {}
for p = 1, 5 do
    local pb = CreateFrame("Button", nil, frame)
    pb:SetSize(52, 22)
    pb:SetPoint("TOPRIGHT", -18 - (5 - p) * 56, -85)
    pb:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    local pfs = pb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pfs:SetPoint("CENTER", 0, 0)
    pfs:SetText(((p - 1) * 10 + 1) .. "-" .. (p * 10))
    pb.fs = pfs
    pb:SetScript("OnClick", function()
        bpPage = p
        SendApi("BP_PAGE|" .. p)
    end)
    pageButtons[p] = pb
end

-- Contenedor de Niveles (10 tarjetas en grilla 5x2)
local tiersContainer = CreateFrame("Frame", nil, frame)
tiersContainer:SetPoint("TOPLEFT", 18, -116)
tiersContainer:SetPoint("BOTTOMRIGHT", -18, 16)

local tierCards = {}

local function CreateTrackSlot(parent, yOff, trackName, accentR, accentG, accentB)
    local slot = CreateFrame("Button", nil, parent)
    slot:SetPoint("TOPLEFT", 6, yOff)
    slot:SetPoint("TOPRIGHT", -6, yOff)
    slot:SetHeight(68)
    slot:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    slot:SetBackdropColor(0.07, 0.08, 0.12, 0.95)
    slot:SetBackdropBorderColor(accentR, accentG, accentB, 0.55)

    local tag = slot:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tag:SetPoint("TOPLEFT", 6, -4)
    tag:SetTextColor(accentR, accentG, accentB)
    tag:SetText(trackName)

    local ic = slot:CreateTexture(nil, "ARTWORK")
    ic:SetSize(26, 26)
    ic:SetPoint("TOPLEFT", 6, -20)
    ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    slot.icon = ic

    local lbl = slot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", ic, "TOPRIGHT", 6, 2)
    lbl:SetPoint("RIGHT", slot, "RIGHT", -4, 0)
    lbl:SetJustifyH("LEFT")
    lbl:SetWordWrap(true)
    lbl:SetHeight(28)
    slot.label = lbl

    local st = slot:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    st:SetPoint("BOTTOMRIGHT", -6, 4)
    slot.status = st

    slot:SetScript("OnEnter", function(self)
        if self.itemEntry and self.itemEntry > 0 then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink("item:" .. self.itemEntry)
            GameTooltip:Show()
        end
    end)
    slot:SetScript("OnLeave", function() GameTooltip:Hide() end)

    return slot
end

for i = 1, 10 do
    local col = (i - 1) % 5
    local row = math.floor((i - 1) / 5)
    local card = CreateFrame("Frame", nil, tiersContainer)
    card:SetSize(172, 182)
    card:SetPoint("TOPLEFT", col * 178, -row * 190)
    card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    card:SetBackdropColor(0.055, 0.060, 0.090, 0.95)
    card:SetBackdropBorderColor(0.20, 0.22, 0.30, 1)

    local hdr = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    hdr:SetPoint("TOP", 0, -6)
    hdr:SetTextColor(1, 0.84, 0.28)
    hdr:SetText("NIVEL " .. i)
    card.hdr = hdr

    card.freeSlot = CreateTrackSlot(card, -26, "FREE", 0.35, 0.72, 1.0)
    card.premSlot = CreateTrackSlot(card, -102, "PREMIUM", 0.96, 0.72, 0.20)
    card:Hide()
    tierCards[i] = card
end

-- Contenedor de Retos Diarios y Semanales
local chContainer = CreateFrame("Frame", nil, frame)
chContainer:SetPoint("TOPLEFT", 18, -116)
chContainer:SetPoint("BOTTOMRIGHT", -18, 16)
chContainer:Hide()

local chRows = {}
for i = 1, 8 do
    local row = CreateFrame("Frame", nil, chContainer)
    row:SetPoint("TOPLEFT", 0, -(i - 1) * 46)
    row:SetPoint("TOPRIGHT", 0, -(i - 1) * 46)
    row:SetHeight(40)
    row:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    row:SetBackdropColor(0.065, 0.070, 0.105, 0.95)
    row:SetBackdropBorderColor(0.20, 0.22, 0.30, 1)

    local badge = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    badge:SetPoint("LEFT", 10, 0)
    badge:SetWidth(68)
    badge:SetJustifyH("LEFT")
    row.badge = badge

    local tfs = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    tfs:SetPoint("LEFT", badge, "RIGHT", 6, 7)
    tfs:SetTextColor(0.95, 0.96, 1.0)
    row.title = tfs

    local dfs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    dfs:SetPoint("LEFT", badge, "RIGHT", 6, -8)
    dfs:SetTextColor(0.68, 0.72, 0.80)
    row.desc = dfs

    local xpfs = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    xpfs:SetPoint("RIGHT", -14, 0)
    xpfs:SetTextColor(1, 0.84, 0.28)
    row.xp = xpfs

    local pfs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pfs:SetPoint("RIGHT", xpfs, "LEFT", -18, 0)
    row.prog = pfs

    row:Hide()
    chRows[i] = row
end

local function RefreshHeader()
    titleFS:SetText(string.upper(bpState.title))
    subFS:SetText("|cff38bdf8" .. bpState.daysLeft .. " días restantes|r  •  Progreso por cuenta (login diario, misiones y mazmorras)")
    local xpInLvl = bpState.xp % bpState.xpPerLevel
    xpBar:SetMinMaxValues(0, bpState.xpPerLevel)
    xpBar:SetValue(bpState.level >= bpState.maxLevel and bpState.xpPerLevel or xpInLvl)
    xpText:SetText(string.format(
        "Nivel %d / %d  —  %d / %d XP   |   Saldo: %d AC",
        bpState.level, bpState.maxLevel, xpInLvl, bpState.xpPerLevel, bpState.acBalance
    ))

    if bpState.isPremium then
        buyBtn:SetBackdropColor(0.12, 0.32, 0.20, 0.95)
        buyBtn:SetBackdropBorderColor(0.25, 0.80, 0.45, 1)
        buyFS:SetText("PASE PREMIUM ACTIVO")
        buyBtn:Disable()
    else
        buyBtn:SetBackdropColor(0.78, 0.16, 0.18, 0.95)
        buyBtn:SetBackdropBorderColor(1.0, 0.78, 0.28, 1)
        buyFS:SetText("Desbloquear Premium (" .. bpState.priceAc .. " AC)")
        buyBtn:Enable()
    end

    -- Estilo pestañas y paginación
    local function StyleTab(btn, active)
        if active then
            btn:SetBackdropColor(0.78, 0.16, 0.20, 0.95)
            btn:SetBackdropBorderColor(1, 0.45, 0.45, 1)
        else
            btn:SetBackdropColor(0.08, 0.09, 0.13, 0.95)
            btn:SetBackdropBorderColor(0.22, 0.24, 0.32, 1)
        end
    end
    StyleTab(tabTiers, bpTab == "tiers")
    StyleTab(tabCh, bpTab == "challenges")
    for p = 1, 5 do
        local showPg = (bpTab == "tiers") and ((p - 1) * 10 < bpState.maxLevel)
        if showPg then
            pageButtons[p]:Show()
            StyleTab(pageButtons[p], p == bpPage)
        else
            pageButtons[p]:Hide()
        end
    end
end

local function RenderTiers()
    for i = 1, 10 do
        local card = tierCards[i]
        local t = bpTiers[i]
        if t then
            card:Show()
            local unlocked = (bpState.level >= t.level)
            card.hdr:SetText("NIVEL " .. t.level)
            card:SetBackdropBorderColor(unlocked and 0.86 or 0.20, unlocked and 0.65 or 0.22, unlocked and 0.20 or 0.30, 1)

            local function FillSlot(slot, entry, title, icon, claimed, isPrem)
                slot.itemEntry = entry
                local realIcon = (entry and entry > 0 and GetItemIcon) and GetItemIcon(entry) or nil
                if realIcon then
                    slot.icon:SetTexture(realIcon)
                else
                    slot.icon:SetTexture("Interface\\Icons\\" .. (icon ~= "" and icon or "INV_Misc_Gift_01"))
                end
                slot.label:SetText(title)
                local canClaim = unlocked and (not claimed) and ((not isPrem) or bpState.isPremium)
                if claimed then
                    slot.status:SetText("|cff22c55eReclamado|r")
                    slot:SetScript("OnClick", nil)
                elseif canClaim then
                    slot.status:SetText("|cffffd100Click: Reclamar|r")
                    slot:SetScript("OnClick", function()
                        SendApi("BP_CLAIM|" .. t.level .. "|" .. (isPrem and "premium" or "free"))
                    end)
                elseif isPrem and not bpState.isPremium then
                    slot.status:SetText("|cffef4444Solo Premium|r")
                    slot:SetScript("OnClick", nil)
                else
                    slot.status:SetText("|cff64748bBloqueado|r")
                    slot:SetScript("OnClick", nil)
                end
            end

            FillSlot(card.freeSlot, t.freeEntry, t.freeTitle, t.freeIcon, t.freeClaimed, false)
            FillSlot(card.premSlot, t.premEntry, t.premTitle, t.premIcon, t.premClaimed, true)
        else
            card:Hide()
        end
    end
end

local function RenderChallenges()
    for i = 1, 8 do
        local row = chRows[i]
        local c = bpChallenges[i]
        if c then
            row:Show()
            if c.cadence == "weekly" then
                row.badge:SetText("|cffc084fcSEMANAL|r")
            else
                row.badge:SetText("|cff38bdf8DIARIO|r")
            end
            row.title:SetText(c.title)
            row.desc:SetText(c.desc)
            row.xp:SetText("+" .. c.xp .. " XP")
            if c.completed then
                row.prog:SetText("|cff22c55eCompletado (" .. c.target .. "/" .. c.target .. ")|r")
            else
                row.prog:SetText("|cffffffff" .. c.progress .. " / " .. c.target .. "|r")
            end
        else
            row:Hide()
        end
    end
end

tabTiers:SetScript("OnClick", function()
    bpTab = "tiers"
    tiersContainer:Show()
    chContainer:Hide()
    RefreshHeader()
    SendApi("BP_PAGE|" .. bpPage)
end)

tabCh:SetScript("OnClick", function()
    bpTab = "challenges"
    tiersContainer:Hide()
    chContainer:Show()
    RefreshHeader()
    SendApi("BP_CHALLENGES")
end)

function _G.AkameBattlePass_Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        statusBanner:SetText("")
        SendApi("BP_SYNC")
        if bpTab == "tiers" then
            SendApi("BP_PAGE|" .. bpPage)
        else
            SendApi("BP_CHALLENGES")
        end
    end
end

-- Listener AKAME_API
local ev = CreateFrame("Frame")
ev:RegisterEvent("CHAT_MSG_ADDON")
ev:SetScript("OnEvent", function(_, _, prefix, msg)
    if prefix ~= PREFIX or not msg then return end
    if msg:sub(1, 9) == "BP_STATE|" then
        local parts = { strsplit("|", msg) }
        bpState.seasonId   = tonumber(parts[2]) or 0
        bpState.title      = parts[3] or "Pase de Batalla"
        bpState.maxLevel   = tonumber(parts[4]) or 50
        bpState.xpPerLevel = tonumber(parts[5]) or 1000
        bpState.priceAc    = tonumber(parts[6]) or 500
        bpState.daysLeft   = tonumber(parts[7]) or 60
        bpState.xp         = tonumber(parts[8]) or 0
        bpState.level      = tonumber(parts[9]) or 1
        bpState.isPremium  = (tonumber(parts[10]) == 1)
        bpState.claimedCount = tonumber(parts[11]) or 0
        bpState.acBalance  = tonumber(parts[12]) or 0
        RefreshHeader()
        if #bpTiers > 0 then RenderTiers() end
    elseif msg:sub(1, 14) == "BP_PAGE_CLEAR|" then
        bpTiers = {}
    elseif msg:sub(1, 8) == "BP_TIER|" then
        local p = { strsplit("|", msg) }
        table.insert(bpTiers, {
            level       = tonumber(p[2]) or 1,
            freeEntry   = tonumber(p[3]) or 0,
            freeQty     = tonumber(p[4]) or 1,
            freeTitle   = p[5] or "",
            freeIcon    = p[6] or "INV_Misc_Gift_01",
            freeVp      = tonumber(p[7]) or 0,
            freeClaimed = (tonumber(p[8]) == 1),
            premEntry   = tonumber(p[9]) or 0,
            premQty     = tonumber(p[10]) or 1,
            premTitle   = p[11] or "",
            premIcon    = p[12] or "INV_Misc_Gift_02",
            premVp      = tonumber(p[13]) or 0,
            premClaimed = (tonumber(p[14]) == 1),
        })
    elseif msg:sub(1, 13) == "BP_PAGE_DONE|" then
        RefreshHeader()
        RenderTiers()
    elseif msg == "BP_CH_CLEAR" then
        bpChallenges = {}
    elseif msg:sub(1, 6) == "BP_CH|" then
        local p = { strsplit("|", msg) }
        table.insert(bpChallenges, {
            id        = tonumber(p[2]) or 0,
            cadence   = p[3] or "daily",
            progress  = tonumber(p[4]) or 0,
            target    = tonumber(p[5]) or 1,
            xp        = tonumber(p[6]) or 0,
            completed = (tonumber(p[7]) == 1),
            title     = p[8] or "",
            desc      = p[9] or "",
        })
    elseif msg == "BP_CH_DONE" then
        RenderChallenges()
    elseif msg:sub(1, 10) == "BP_BUY_OK|" then
        statusBanner:SetText("|cff22c55e¡Pase Premium desbloqueado!|r")
        SendApi("BP_PAGE|" .. bpPage)
    elseif msg:sub(1, 12) == "BP_CLAIM_OK|" or msg:sub(1, 16) == "BP_CLAIM_ALL_OK|" then
        statusBanner:SetText("|cff22c55e¡Recompensa entregada!|r")
        SendApi("BP_PAGE|" .. bpPage)
    elseif msg:sub(1, 7) == "BP_ERR|" then
        statusBanner:SetText("|cffef4444" .. msg:sub(8) .. "|r")
    end
end)

SLASH_AKAMEBP1 = "/bp"
SLASH_AKAMEBP2 = "/pase"
SLASH_AKAMEBP3 = "/battlepass"
SlashCmdList["AKAMEBP"] = function()
    _G.AkameBattlePass_Toggle()
end
