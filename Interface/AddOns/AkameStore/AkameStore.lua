-- ─────────────────────────────────────────────────────────────────────────────
-- AkameStore — Tienda In-Game 2 Columnas sincronizada 1:1 con akamestudio.com
--   * Muestra ambos saldos reales de tu Cuenta Maestra: Akame Coins (AC) y Votos WoW (VP)
--   * Cada producto muestra exactamente los mismos precios AC y/o VP que la web
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"
local catalog = {}
local selectedCat = "Inicio"

local CATEGORIES = {
    { key = "Inicio",      label = "Inicio",      icon = "Interface\\Icons\\INV_Misc_Coin_02" },
    { key = "Monturas",    label = "Monturas",    icon = "Interface\\Icons\\Ability_Mount_SpectralTiger" },
    { key = "Mascotas",    label = "Mascotas",    icon = "Interface\\Icons\\Achievement_Boss_KelThuzad_01" },
    { key = "Juguetes",    label = "Juguetes",    icon = "Interface\\Icons\\INV_Misc_Idol_02" },
    { key = "Tabardos",    label = "Tabardos",    icon = "Interface\\Icons\\INV_Shirt_GuildTabard_01" },
    { key = "VIP / Packs", label = "VIP / Packs", icon = "Interface\\Icons\\INV_Misc_Bag_28_Halloween" },
}

local frame = CreateFrame("Frame", "AkameStoreFrame", UIParent)
frame:SetSize(720, 490)
frame:SetPoint("CENTER")
frame:SetFrameStrata("DIALOG")
frame:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
frame:SetBackdropColor(0.04, 0.04, 0.06, 0.98)
frame:SetBackdropBorderColor(0.68, 0.52, 0.24, 0.95)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()

local headerTab = CreateFrame("Frame", nil, frame)
headerTab:SetSize(220, 30)
headerTab:SetPoint("TOP", frame, "TOP", 0, 10)
headerTab:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, edgeSize = 10,
    insets = { left = 2, right = 2, top = 2, bottom = 2 },
})
headerTab:SetBackdropColor(0.55, 0.42, 0.18, 0.98)
headerTab:SetBackdropBorderColor(0.85, 0.68, 0.32, 1)

local headerTitle = headerTab:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
headerTitle:SetPoint("CENTER", 0, 0)
headerTitle:SetText("|cffffffffTienda Akame WoW|r")

local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -4, -4)

-- Sidebar izquierdo (186px)
local sidebar = CreateFrame("Frame", nil, frame)
sidebar:SetSize(186, 466)
sidebar:SetPoint("TOPLEFT", 10, -12)
sidebar:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    tile = false, edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 },
})
sidebar:SetBackdropColor(0.06, 0.06, 0.09, 0.96)
sidebar:SetBackdropBorderColor(0.18, 0.18, 0.24, 1)

-- Bloque saldos reales Cuenta Maestra (AC + VP)
local balHeader = sidebar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
balHeader:SetPoint("BOTTOMLEFT", 12, 102)
balHeader:SetText("|cfff59e0bTu Cuenta Maestra|r")

local acText = sidebar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
acText:SetPoint("BOTTOMLEFT", 12, 82)
acText:SetText("Akame Coins: |cfff59e0b0 AC|r")

local vpText = sidebar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
vpText:SetPoint("BOTTOMLEFT", 12, 62)
vpText:SetText("Votos WoW: |cff22c55e0 VP|r")

local charNote = sidebar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
charNote:SetPoint("BOTTOMLEFT", 12, 12)
charNote:SetWidth(162)
charNote:SetJustifyH("LEFT")
charNote:SetTextColor(0.62, 0.65, 0.72)
charNote:SetText("Sincronizado en vivo con akamestudio.com/tienda")

-- Panel derecho (506px)
local content = CreateFrame("Frame", nil, frame)
content:SetSize(506, 454)
content:SetPoint("TOPRIGHT", -12, -20)

local sectionTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
sectionTitle:SetPoint("TOPLEFT", 4, -4)
sectionTitle:SetText("|cfff59e0bDestacados de Akame WoW|r")

local refreshBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
refreshBtn:SetSize(90, 22)
refreshBtn:SetPoint("TOPRIGHT", -24, -2)
refreshBtn:SetText("Actualizar")
refreshBtn:SetScript("OnClick", function()
    AkameCore_Send("SYNC")
    AkameCore_Send("STORE_LIST")
end)

-- Tarjeta Destacada superior
local featCard = CreateFrame("Frame", nil, content)
featCard:SetSize(498, 108)
featCard:SetPoint("TOPLEFT", 4, -34)
featCard:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, edgeSize = 10,
    insets = { left = 2, right = 2, top = 2, bottom = 2 },
})
featCard:SetBackdropColor(0.14, 0.10, 0.06, 0.95)
featCard:SetBackdropBorderColor(0.75, 0.56, 0.22, 0.95)
featCard:Hide()

local featIcon = featCard:CreateTexture(nil, "ARTWORK")
featIcon:SetSize(56, 56)
featIcon:SetPoint("LEFT", 16, 0)
featIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local featTitle = featCard:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
featTitle:SetPoint("TOPLEFT", featIcon, "TOPRIGHT", 14, 2)
featTitle:SetWidth(275)
featTitle:SetJustifyH("LEFT")

local featDesc = featCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
featDesc:SetPoint("TOPLEFT", featTitle, "BOTTOMLEFT", 0, -4)
featDesc:SetWidth(275)
featDesc:SetJustifyH("LEFT")
featDesc:SetTextColor(0.82, 0.82, 0.86)

local featPrice = featCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
featPrice:SetPoint("BOTTOMLEFT", featIcon, "BOTTOMRIGHT", 14, -4)

local featBtnAc = CreateFrame("Button", nil, featCard, "UIPanelButtonTemplate")
featBtnAc:SetSize(108, 24)
featBtnAc:SetPoint("TOPRIGHT", -12, -26)

local featBtnVp = CreateFrame("Button", nil, featCard, "UIPanelButtonTemplate")
featBtnVp:SetSize(108, 24)
featBtnVp:SetPoint("BOTTOMRIGHT", -12, 22)

-- Grilla 2x3 de tarjetas (6 slots)
local cards = {}
for i = 1, 6 do
    local col = (i - 1) % 2
    local rowIdx = math.floor((i - 1) / 2)
    local card = CreateFrame("Frame", nil, content)
    card:SetSize(244, 90)
    card:SetPoint("TOPLEFT", 4 + col * 254, -152 - rowIdx * 96)
    card:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = false, edgeSize = 8,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    card:SetBackdropColor(0.10, 0.09, 0.12, 0.95)
    card:SetBackdropBorderColor(0.45, 0.34, 0.18, 0.85)

    local icon = card:CreateTexture(nil, "ARTWORK")
    icon:SetSize(34, 34)
    icon:SetPoint("TOPLEFT", 10, -10)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local nameTxt = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nameTxt:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, 2)
    nameTxt:SetWidth(182)
    nameTxt:SetJustifyH("LEFT")

    local descTxt = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    descTxt:SetPoint("TOPLEFT", nameTxt, "BOTTOMLEFT", 0, -2)
    descTxt:SetWidth(182)
    descTxt:SetJustifyH("LEFT")
    descTxt:SetTextColor(0.72, 0.74, 0.80)

    local btnAc = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
    btnAc:SetSize(104, 22)
    btnAc:SetPoint("BOTTOMLEFT", 10, 8)

    local btnVp = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
    btnVp:SetSize(104, 22)
    btnVp:SetPoint("BOTTOMRIGHT", -10, 8)

    card.icon, card.nameTxt, card.descTxt, card.btnAc, card.btnVp = icon, nameTxt, descTxt, btnAc, btnVp
    card:Hide()
    cards[i] = card
end

local emptyText = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
emptyText:SetPoint("CENTER", content, "CENTER", 0, 0)
emptyText:SetText("|cff9ca3afCargando catálogo de la tienda...|r")

local feedbackText = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
feedbackText:SetPoint("BOTTOMLEFT", 4, 2)
feedbackText:SetWidth(494)
feedbackText:SetJustifyH("LEFT")

local catButtons = {}
local RenderCatalog

for idx, cat in ipairs(CATEGORIES) do
    local btn = CreateFrame("Button", nil, sidebar)
    btn:SetSize(170, 34)
    btn:SetPoint("TOPLEFT", 8, -14 - (idx - 1) * 38)
    btn:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        tile = false, edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })

    local ic = btn:CreateTexture(nil, "ARTWORK")
    ic:SetSize(22, 22)
    ic:SetPoint("LEFT", 8, 0)
    ic:SetTexture(cat.icon)
    ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local lbl = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lbl:SetPoint("LEFT", ic, "RIGHT", 8, 0)
    lbl:SetText(cat.label)

    local cnt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cnt:SetPoint("RIGHT", -8, 0)
    cnt:SetTextColor(0.65, 0.65, 0.72)

    btn:SetScript("OnClick", function()
        selectedCat = cat.key
        RenderCatalog()
    end)

    btn.catKey, btn.lbl, btn.cnt = cat.key, lbl, cnt
    catButtons[idx] = btn
end

local function ConfigureBuyButtons(btnAc, btnVp, item)
    if item.priceAc > 0 then
        btnAc:SetText(string.format("%d AC", item.priceAc))
        btnAc:SetScript("OnClick", function()
            feedbackText:SetText("|cfff59e0bProcesando compra con Akame Coins...|r")
            AkameCore_Send("STORE_BUY|" .. item.id .. "|ac")
        end)
        btnAc:Show()
    else
        btnAc:Hide()
    end

    if item.priceVp > 0 then
        btnVp:SetText(string.format("%d VP", item.priceVp))
        btnVp:SetScript("OnClick", function()
            feedbackText:SetText("|cff22c55eProcesando canje con Votos WoW...|r")
            AkameCore_Send("STORE_BUY|" .. item.id .. "|vp")
        end)
        btnVp:Show()
    else
        btnVp:Hide()
    end
end

RenderCatalog = function()
    local vp = (AkameCore and AkameCore.State and AkameCore.State.points) or 0
    local ac = (AkameCore and AkameCore.State and AkameCore.State.ac) or 0
    acText:SetText(string.format("Akame Coins: |cfff59e0b%d AC|r", ac))
    vpText:SetText(string.format("Votos WoW: |cff22c55e%d VP|r", vp))

    for _, btn in ipairs(catButtons) do
        local count = 0
        for _, it in ipairs(catalog) do
            if btn.catKey == "Inicio" or it.cat == btn.catKey then count = count + 1 end
        end
        btn.cnt:SetText(tostring(count))
        if btn.catKey == selectedCat then
            btn:SetBackdropColor(0.16, 0.24, 0.42, 0.95)
            btn:SetBackdropBorderColor(0.32, 0.52, 0.85, 1)
            btn.lbl:SetTextColor(1, 1, 1)
        else
            btn:SetBackdropColor(0.08, 0.08, 0.11, 0.85)
            btn:SetBackdropBorderColor(0.16, 0.16, 0.22, 0.8)
            btn.lbl:SetTextColor(0.92, 0.78, 0.42)
        end
    end

    local list = {}
    for _, it in ipairs(catalog) do
        if selectedCat == "Inicio" or it.cat == selectedCat then table.insert(list, it) end
    end

    sectionTitle:SetText(selectedCat == "Inicio"
        and "|cfff59e0bDestacados de Akame WoW|r"
        or ("|cfff59e0bCategoría: " .. selectedCat .. "|r"))

    if #list == 0 then
        emptyText:Show()
        featCard:Hide()
        for i = 1, #cards do cards[i]:Hide() end
        return
    end
    emptyText:Hide()

    local featIdx = 1
    if selectedCat == "Inicio" then
        for idx, it in ipairs(list) do
            if it.priceAc > list[featIdx].priceAc then featIdx = idx end
        end
    end
    local feat = list[featIdx]
    featIcon:SetTexture("Interface\\Icons\\" .. feat.icon)
    featTitle:SetText("|cfff59e0b" .. feat.name .. "|r")
    featDesc:SetText(feat.desc)
    local priceStr = ""
    if feat.priceAc > 0 then priceStr = string.format("|cfff59e0b%d AC|r", feat.priceAc) end
    if feat.priceVp > 0 then
        priceStr = (priceStr ~= "" and (priceStr .. "  /  ") or "") .. string.format("|cff22c55e%d VP|r", feat.priceVp)
    end
    featPrice:SetText(priceStr .. "  |cff9ca3af(" .. feat.cat .. ")|r")
    ConfigureBuyButtons(featBtnAc, featBtnVp, feat)
    featCard:Show()

    local gridItems = {}
    for idx, it in ipairs(list) do
        if idx ~= featIdx then table.insert(gridItems, it) end
    end

    for i = 1, #cards do
        local item = gridItems[i]
        if item then
            cards[i].icon:SetTexture("Interface\\Icons\\" .. item.icon)
            cards[i].nameTxt:SetText("|cfff59e0b" .. item.name .. "|r")
            cards[i].descTxt:SetText(item.desc)
            ConfigureBuyButtons(cards[i].btnAc, cards[i].btnVp, item)
            cards[i]:Show()
        else
            cards[i]:Hide()
        end
    end
end

function AkameStore_OnPointsUpdated(vp, ac)
    if frame:IsShown() then RenderCatalog() end
end

function AkameStore_Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        feedbackText:SetText("")
        RenderCatalog()
        AkameCore_Send("SYNC")
        AkameCore_Send("STORE_LIST")
        frame:Show()
    end
end

local evt = CreateFrame("Frame")
evt:RegisterEvent("CHAT_MSG_ADDON")
evt:SetScript("OnEvent", function(self, event, prefix, msg)
    if prefix ~= PREFIX or not msg then return end
    local cmd = msg:match("^([^|]+)")
    if cmd == "STORE_CLEAR" then
        catalog = {}
    elseif cmd == "STORE_ITEM" then
        local _, id, entry, name, cat, priceAc, priceVp, qty, icon, desc = strsplit("|", msg)
        table.insert(catalog, {
            id = tonumber(id),
            entry = tonumber(entry),
            name = name or "Artículo",
            cat = cat or "VIP / Packs",
            priceAc = tonumber(priceAc) or 0,
            priceVp = tonumber(priceVp) or 0,
            qty = tonumber(qty) or 1,
            icon = icon or "INV_Misc_Coin_02",
            desc = desc or "",
        })
    elseif cmd == "STORE_DONE" then
        RenderCatalog()
    elseif cmd == "BUY_OK" then
        local _, name, newVp, newAc = strsplit("|", msg)
        feedbackText:SetText("|cff22c55e¡Compra exitosa! Recibiste: " .. (name or "") .. "|r")
        if AkameCore and AkameCore.State then
            AkameCore.State.points = tonumber(newVp) or AkameCore.State.points
            AkameCore.State.ac = tonumber(newAc) or AkameCore.State.ac
        end
        RenderCatalog()
    elseif cmd == "BUY_ERR" then
        local _, err = strsplit("|", msg)
        feedbackText:SetText("|cffff4444Error: " .. (err or "No se pudo completar la compra.") .. "|r")
    end
end)

SLASH_AKAMESTORE1 = "/tienda"
SLASH_AKAMESTORE2 = "/store"
SlashCmdList["AKAMESTORE"] = AkameStore_Toggle
