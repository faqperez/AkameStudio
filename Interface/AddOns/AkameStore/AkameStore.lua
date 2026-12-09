-- ─────────────────────────────────────────────────────────────────────────────
-- AkameStore — Tienda In-Game 2 Columnas (Estilo PWA Donaciones, WoW 3.3.5a)
--   * Sidebar izquierdo: categorías con íconos y contadores + saldo VP abajo
--   * Panel derecho: Tarjeta Destacada arriba + Grilla 2x3 de productos abajo
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"
local catalog = {}
local selectedCat = "Inicio"

local CATEGORIES = {
    { key = "Inicio",      label = "Inicio",      icon = "Interface\\Icons\\INV_Misc_Coin_02" },
    { key = "Bolsas",      label = "Bolsas",      icon = "Interface\\Icons\\INV_Misc_Bag_10" },
    { key = "Consumibles", label = "Consumibles", icon = "Interface\\Icons\\INV_Potion_93" },
    { key = "Cosméticos",  label = "Cosméticos",  icon = "Interface\\Icons\\INV_Misc_Toy_07" },
    { key = "Monturas",    label = "Monturas",    icon = "Interface\\Icons\\Ability_Mount_SpectralTiger" },
    { key = "Progreso",    label = "Progreso",    icon = "Interface\\Icons\\Spell_Holy_ChampionsBond" },
}

local frame = CreateFrame("Frame", "AkameStoreFrame", UIParent)
frame:SetSize(700, 480)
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

-- Encabezado superior dorado/oscuro estilo PWA
local headerTab = CreateFrame("Frame", nil, frame)
headerTab:SetSize(210, 30)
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

-- Sidebar izquierdo (180px)
local sidebar = CreateFrame("Frame", nil, frame)
sidebar:SetSize(180, 456)
sidebar:SetPoint("TOPLEFT", 10, -12)
sidebar:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    tile = false, edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 },
})
sidebar:SetBackdropColor(0.06, 0.06, 0.09, 0.96)
sidebar:SetBackdropBorderColor(0.18, 0.18, 0.24, 1)

-- Bloque saldo en esquina inferior izquierda del sidebar
local balHeader = sidebar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
balHeader:SetPoint("BOTTOMLEFT", 12, 62)
balHeader:SetText("|cfff59e0bTus Puntos (VP / Lealtad)|r")

local balanceText = sidebar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
balanceText:SetPoint("BOTTOMLEFT", 12, 40)
balanceText:SetText("|cff22c55e0 VP|r")

local charNote = sidebar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
charNote:SetPoint("BOTTOMLEFT", 12, 12)
charNote:SetWidth(156)
charNote:SetJustifyH("LEFT")
charNote:SetTextColor(0.62, 0.65, 0.72)
charNote:SetText("Gana VP votando, jugando y en el Emisario de tu capital.")

-- Panel derecho (490px)
local content = CreateFrame("Frame", nil, frame)
content:SetSize(492, 444)
content:SetPoint("TOPRIGHT", -12, -20)

local sectionTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
sectionTitle:SetPoint("TOPLEFT", 4, -4)
sectionTitle:SetText("|cfff59e0bDestacado de Akame WoW|r")

local refreshBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
refreshBtn:SetSize(90, 22)
refreshBtn:SetPoint("TOPRIGHT", -24, -2)
refreshBtn:SetText("Actualizar")
refreshBtn:SetScript("OnClick", function()
    AkameCore_Send("SYNC")
    AkameCore_Send("STORE_LIST")
end)

-- Tarjeta Destacada superior (484 x 110)
local featCard = CreateFrame("Frame", nil, content)
featCard:SetSize(484, 108)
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

local featPrice = featCard:CreateFontString(nil, "OVERLAY", "GameFontNormal")
featPrice:SetPoint("BOTTOMLEFT", featIcon, "BOTTOMRIGHT", 14, -4)

local featBtn = CreateFrame("Button", nil, featCard, "UIPanelButtonTemplate")
featBtn:SetSize(102, 28)
featBtn:SetPoint("RIGHT", -14, 0)
featBtn:SetText("Canjear")

-- Grilla 2x3 de tarjetas (6 slots)
local cards = {}
for i = 1, 6 do
    local col = (i - 1) % 2
    local rowIdx = math.floor((i - 1) / 2)
    local card = CreateFrame("Frame", nil, content)
    card:SetSize(236, 86)
    card:SetPoint("TOPLEFT", 4 + col * 248, -154 - rowIdx * 94)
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
    icon:SetPoint("TOPLEFT", 10, -12)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local nameTxt = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nameTxt:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, 2)
    nameTxt:SetWidth(174)
    nameTxt:SetJustifyH("LEFT")

    local descTxt = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    descTxt:SetPoint("TOPLEFT", nameTxt, "BOTTOMLEFT", 0, -2)
    descTxt:SetWidth(174)
    descTxt:SetJustifyH("LEFT")
    descTxt:SetTextColor(0.72, 0.74, 0.80)

    local priceTxt = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    priceTxt:SetPoint("BOTTOMLEFT", 10, 10)

    local buyBtn = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
    buyBtn:SetSize(84, 22)
    buyBtn:SetPoint("BOTTOMRIGHT", -8, 8)
    buyBtn:SetText("Canjear")

    card.icon, card.nameTxt, card.descTxt, card.priceTxt, card.buyBtn = icon, nameTxt, descTxt, priceTxt, buyBtn
    card:Hide()
    cards[i] = card
end

local emptyText = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
emptyText:SetPoint("CENTER", content, "CENTER", 0, 0)
emptyText:SetText("|cff9ca3afCargando catálogo de la tienda...|r")

local feedbackText = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
feedbackText:SetPoint("BOTTOMLEFT", 4, 2)
feedbackText:SetWidth(480)
feedbackText:SetJustifyH("LEFT")

-- Botones de categoría en el sidebar
local catButtons = {}
local RenderCatalog

for idx, cat in ipairs(CATEGORIES) do
    local btn = CreateFrame("Button", nil, sidebar)
    btn:SetSize(164, 34)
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

RenderCatalog = function()
    local pts = (AkameCore and AkameCore.State and AkameCore.State.points) or 0
    balanceText:SetText(string.format("|cff22c55e%d VP|r", pts))

    -- Actualizar contadores del sidebar y estado activo
    for _, btn in ipairs(catButtons) do
        local count = 0
        for _, it in ipairs(catalog) do
            if btn.catKey == "Inicio" or it.cat == btn.catKey then
                count = count + 1
            end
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

    -- Filtrar artículos
    local list = {}
    for _, it in ipairs(catalog) do
        if selectedCat == "Inicio" or it.cat == selectedCat then
            table.insert(list, it)
        end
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

    -- Primer artículo como Tarjeta Destacada (en Inicio elegimos el más épico/caro)
    local featIdx = 1
    if selectedCat == "Inicio" then
        for idx, it in ipairs(list) do
            if it.price > list[featIdx].price then featIdx = idx end
        end
    end
    local feat = list[featIdx]
    featIcon:SetTexture("Interface\\Icons\\" .. feat.icon)
    featTitle:SetText("|cfff59e0b" .. feat.name .. "|r")
    featDesc:SetText(feat.desc)
    featPrice:SetText(string.format("|cfff59e0b%d VP|r  |cff9ca3af(%s)|r", feat.price, feat.cat))
    featBtn:SetScript("OnClick", function()
        feedbackText:SetText("|cfff59e0bProcesando canje...|r")
        AkameCore_Send("STORE_BUY|" .. feat.id)
    end)
    featCard:Show()

    -- Resto en grilla 2x3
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
            cards[i].priceTxt:SetText(string.format("|cfff59e0b%d VP|r", item.price))
            cards[i].buyBtn:SetScript("OnClick", function()
                feedbackText:SetText("|cfff59e0bProcesando canje...|r")
                AkameCore_Send("STORE_BUY|" .. item.id)
            end)
            cards[i]:Show()
        else
            cards[i]:Hide()
        end
    end
end

function AkameStore_OnPointsUpdated(pts)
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
        local _, id, entry, name, cat, price, qty, icon, desc = strsplit("|", msg)
        table.insert(catalog, {
            id = tonumber(id),
            entry = tonumber(entry),
            name = name or "Artículo",
            cat = cat or "Tienda",
            price = tonumber(price) or 0,
            qty = tonumber(qty) or 1,
            icon = icon or "INV_Misc_Bag_08",
            desc = desc or "",
        })
    elseif cmd == "STORE_DONE" then
        RenderCatalog()
    elseif cmd == "BUY_OK" then
        local _, name, newPts = strsplit("|", msg)
        feedbackText:SetText("|cff22c55e¡Canje exitoso! Recibiste: " .. (name or "") .. "|r")
        if AkameCore and AkameCore.State then
            AkameCore.State.points = tonumber(newPts) or AkameCore.State.points
        end
        RenderCatalog()
    elseif cmd == "BUY_ERR" then
        local _, err = strsplit("|", msg)
        feedbackText:SetText("|cffff4444Error: " .. (err or "No se pudo completar el canje.") .. "|r")
    end
end)

SLASH_AKAMESTORE1 = "/tienda"
SLASH_AKAMESTORE2 = "/store"
SlashCmdList["AKAMESTORE"] = AkameStore_Toggle
