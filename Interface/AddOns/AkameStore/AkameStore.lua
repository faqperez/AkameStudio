-- ─────────────────────────────────────────────────────────────────────────────
-- AkameStore v2.0 — Tienda In-Game 3 Columnas sincronizada con akamestudio.com
--   * Izquierda: Categorías + Saldos reales Cuenta Maestra (AC + VP)
--   * Centro: Buscador en vivo + Destacado + Grilla 2x3 con paginación
--   * Derecha: Vista Previa 3D (DressUpModel) + Ficha del artículo
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"
local catalog = {}
local selectedCat = "Inicio"
local searchQuery = ""
local currentPage = 1
local selectedItem = nil

local CATEGORIES = {
    { key = "Inicio",      label = "Inicio",      icon = "Interface\\Icons\\INV_Misc_Coin_02" },
    { key = "Monturas",    label = "Monturas",    icon = "Interface\\Icons\\Ability_Mount_SpectralTiger" },
    { key = "Mascotas",    label = "Mascotas",    icon = "Interface\\Icons\\Achievement_Boss_KelThuzad_01" },
    { key = "Juguetes",    label = "Juguetes",    icon = "Interface\\Icons\\INV_Misc_Idol_02" },
    { key = "Tabardos",    label = "Tabardos",    icon = "Interface\\Icons\\INV_Shirt_GuildTabard_01" },
    { key = "Bolsas",      label = "Bolsas",      icon = "Interface\\Icons\\INV_Misc_Bag_10" },
    { key = "Sets",        label = "Sets (Nvl/Spec)", icon = "Interface\\Icons\\INV_Chest_Plate06" },
    { key = "VIP / Packs", label = "VIP / Packs", icon = "Interface\\Icons\\INV_Misc_Bag_28_Halloween" },
}

local frame = CreateFrame("Frame", "AkameStoreFrame", UIParent)
frame:SetSize(890, 515)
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
headerTab:SetSize(230, 30)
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

-- ── COLUMNA 1: Sidebar izquierdo (174px) ─────────────────────────────────────
local sidebar = CreateFrame("Frame", nil, frame)
sidebar:SetSize(174, 490)
sidebar:SetPoint("TOPLEFT", 10, -12)
sidebar:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    tile = false, edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 },
})
sidebar:SetBackdropColor(0.06, 0.06, 0.09, 0.96)
sidebar:SetBackdropBorderColor(0.18, 0.18, 0.24, 1)

local balHeader = sidebar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
balHeader:SetPoint("BOTTOMLEFT", 10, 96)
balHeader:SetText("|cfff59e0bTu Cuenta Maestra|r")

local acText = sidebar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
acText:SetPoint("BOTTOMLEFT", 10, 76)
acText:SetText("Akame Coins: |cfff59e0b0 AC|r")

local vpText = sidebar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
vpText:SetPoint("BOTTOMLEFT", 10, 56)
vpText:SetText("Votos WoW: |cff22c55e0 VP|r")

local charNote = sidebar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
charNote:SetPoint("BOTTOMLEFT", 10, 10)
charNote:SetWidth(154)
charNote:SetJustifyH("LEFT")
charNote:SetTextColor(0.62, 0.65, 0.72)
charNote:SetText("Sincronizado en vivo con akamestudio.com/tienda")

-- ── COLUMNA 2: Panel central con Buscador + Grilla (474px) ───────────────────
local content = CreateFrame("Frame", nil, frame)
content:SetSize(474, 480)
content:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 10, -8)

local sectionTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
sectionTitle:SetPoint("TOPLEFT", 2, -2)
sectionTitle:SetText("|cfff59e0bDestacados|r")

-- Buscador en vivo
local searchBox = CreateFrame("EditBox", "AkameStoreSearchBox", content)
searchBox:SetSize(185, 22)
searchBox:SetPoint("TOPRIGHT", -96, 0)
searchBox:SetAutoFocus(false)
searchBox:SetMaxLetters(40)
searchBox:SetFontObject("ChatFontNormal")
searchBox:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, edgeSize = 8,
    insets = { left = 3, right = 3, top = 2, bottom = 2 },
})
searchBox:SetBackdropColor(0.08, 0.08, 0.12, 0.96)
searchBox:SetTextInsets(6, 6, 2, 2)
searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local searchPlaceholder = searchBox:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
searchPlaceholder:SetPoint("LEFT", 8, 0)
searchPlaceholder:SetText("Buscar montura, item...")

local refreshBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
refreshBtn:SetSize(88, 22)
refreshBtn:SetPoint("TOPRIGHT", -2, 0)
refreshBtn:SetText("Actualizar")
refreshBtn:SetScript("OnClick", function()
    AkameCore_Send("SYNC")
    AkameCore_Send("STORE_LIST")
end)

-- Grilla 2x4 (8 tarjetas por página)
local cards = {}
for i = 1, 8 do
    local col = (i - 1) % 2
    local rowIdx = math.floor((i - 1) / 2)
    local card = CreateFrame("Button", nil, content)
    card:SetSize(230, 96)
    card:SetPoint("TOPLEFT", 2 + col * 240, -34 - rowIdx * 102)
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
    icon:SetPoint("TOPLEFT", 8, -10)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local nameTxt = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nameTxt:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, 2)
    nameTxt:SetWidth(172)
    nameTxt:SetJustifyH("LEFT")

    local descTxt = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    descTxt:SetPoint("TOPLEFT", nameTxt, "BOTTOMLEFT", 0, -2)
    descTxt:SetWidth(172)
    descTxt:SetJustifyH("LEFT")
    descTxt:SetTextColor(0.72, 0.74, 0.80)

    local btnAc = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
    btnAc:SetSize(102, 22)
    btnAc:SetPoint("BOTTOMLEFT", 8, 8)

    local btnVp = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
    btnVp:SetSize(102, 22)
    btnVp:SetPoint("BOTTOMRIGHT", -8, 8)

    card.icon, card.nameTxt, card.descTxt, card.btnAc, card.btnVp = icon, nameTxt, descTxt, btnAc, btnVp
    card:Hide()
    cards[i] = card
end

local emptyText = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
emptyText:SetPoint("CENTER", content, "CENTER", 0, 10)
emptyText:SetText("|cff9ca3afSin resultados...|r")

-- Paginación + feedback inferior
local prevBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
prevBtn:SetSize(74, 22)
prevBtn:SetPoint("BOTTOMLEFT", 2, 22)
prevBtn:SetText("< Ant.")

local pageTxt = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
pageTxt:SetPoint("LEFT", prevBtn, "RIGHT", 10, 0)
pageTxt:SetText("Pag. 1 / 1")

local nextBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
nextBtn:SetSize(74, 22)
nextBtn:SetPoint("LEFT", pageTxt, "RIGHT", 10, 0)
nextBtn:SetText("Sig. >")

local feedbackText = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
feedbackText:SetPoint("BOTTOMLEFT", 2, 2)
feedbackText:SetWidth(468)
feedbackText:SetJustifyH("LEFT")

-- ── COLUMNA 3: Panel de Vista Previa 3D (204px) ──────────────────────────────
local previewPanel = CreateFrame("Frame", nil, frame)
previewPanel:SetSize(204, 480)
previewPanel:SetPoint("TOPRIGHT", -10, -20)
previewPanel:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, edgeSize = 10,
    insets = { left = 2, right = 2, top = 2, bottom = 2 },
})
previewPanel:SetBackdropColor(0.06, 0.06, 0.09, 0.96)
previewPanel:SetBackdropBorderColor(0.55, 0.42, 0.20, 0.9)

local prevHeader = previewPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
prevHeader:SetPoint("TOP", 0, -10)
prevHeader:SetText("|cfff59e0bVista Previa 3D|r")

local model = CreateFrame("DressUpModel", "AkameStorePreviewModel", previewPanel)
model:SetSize(188, 250)
model:SetPoint("TOP", 0, -32)
model:SetUnit("player")
local modelFacing = 0

local ApplyItemTo3DModel

local rotLeft = CreateFrame("Button", nil, previewPanel, "UIPanelButtonTemplate")
rotLeft:SetSize(56, 20)
rotLeft:SetPoint("TOPLEFT", 10, -288)
rotLeft:SetText("< Rotar")
rotLeft:SetScript("OnClick", function()
    modelFacing = modelFacing - 0.5
    model:SetFacing(modelFacing)
end)

local rotReset = CreateFrame("Button", nil, previewPanel, "UIPanelButtonTemplate")
rotReset:SetSize(56, 20)
rotReset:SetPoint("TOP", 0, -288)
rotReset:SetText("Reset")
rotReset:SetScript("OnClick", function()
    modelFacing = 0
    if selectedItem and ApplyItemTo3DModel then
        ApplyItemTo3DModel(selectedItem)
    else
        model:SetUnit("player")
        model:SetFacing(0)
    end
end)

local rotRight = CreateFrame("Button", nil, previewPanel, "UIPanelButtonTemplate")
rotRight:SetSize(56, 20)
rotRight:SetPoint("TOPRIGHT", -10, -288)
rotRight:SetText("Rotar >")
rotRight:SetScript("OnClick", function()
    modelFacing = modelFacing + 0.5
    model:SetFacing(modelFacing)
end)

local prevIcon = previewPanel:CreateTexture(nil, "ARTWORK")
prevIcon:SetSize(32, 32)
prevIcon:SetPoint("TOPLEFT", 12, -320)
prevIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local prevName = previewPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
prevName:SetPoint("TOPLEFT", prevIcon, "TOPRIGHT", 8, 2)
prevName:SetWidth(142)
prevName:SetJustifyH("LEFT")
prevName:SetText("Selecciona un item")

local prevDesc = previewPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
prevDesc:SetPoint("TOPLEFT", 12, -360)
prevDesc:SetWidth(180)
prevDesc:SetJustifyH("LEFT")
prevDesc:SetTextColor(0.75, 0.78, 0.84)
prevDesc:SetText("Haz clic en cualquier producto para probarlo en el visor 3D y ver sus detalles.")

local prevHint = previewPanel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
prevHint:SetPoint("BOTTOM", 0, 12)
prevHint:SetWidth(184)
prevHint:SetJustifyH("CENTER")
prevHint:SetText("Pasa el mouse sobre una tarjeta para ver el tooltip oficial del item.")

-- Mapeo de Item ID -> Creature ID 3D para monturas, mascotas y disfraces en WoW 3.3.5a
-- (Evita llamar TryOn() sobre objetos no equipables que disparan "No puedes equipar eso")
local PREVIEW_CREATURES = {
    [50818] = 38545, -- Riendas de Invencible -> Invincible
    [49284] = 24004, -- Riendas del Tigre Espectral Presto -> Swift Spectral Tiger
    [32458] = 19514, -- Cenizas de Al'ar -> Al'ar
    [49290] = 34655, -- Huevo de Gallo Mágico -> Magic Rooster
    [49286] = 26164, -- Cohete Abisal X-51 X-TREMO -> X-51 Nether-Rocket X-TREME
    [49282] = 28363, -- Gran Oso de Batalla -> Big Battle Bear
    [49343] = 36511, -- Cachorro de Tigre Espectral -> Spectral Tiger Cub
    [49693] = 36979, -- Mini K.T. -> Lil' K.T.
    [49665] = 36911, -- Monje Pandaren -> Pandaren Monk
    [38050] = 27914, -- Traficante de Almas Etéreo -> Ethereal Soul-Trader
    [33079] = 23754, -- Disfraz de Múrloc -> Murloc Costume
    [49704] = 11443, -- Ídolo de Ogro Tallado -> Gordok Ogre
}

local KNOWN_EQUIPPABLES = {
    [23705] = true, -- Tabardo de la Llama
    [23709] = true, -- Tabardo de Escarcha
    [38312] = true, -- Tabardo de Esplendor
}

ApplyItemTo3DModel = function(item)
    model:ClearModel()
    local entry = item and tonumber(item.entry) or 0
    local creatureId = PREVIEW_CREATURES[entry]
    if creatureId and model.SetCreature then
        pcall(function() model:SetCreature(creatureId) end)
        model:SetFacing(modelFacing)
        prevHeader:SetText("|cfff59e0bVista Previa 3D (Modelo)|r")
        return
    end

    model:SetUnit("player")
    model:SetFacing(modelFacing)

    if entry > 0 and model.TryOn then
        local _, _, _, _, _, _, _, _, equipLoc = GetItemInfo(entry)
        local isEquippable = KNOWN_EQUIPPABLES[entry] or (equipLoc and equipLoc ~= "" and equipLoc ~= "INVTYPE_BAG" and equipLoc ~= "INVTYPE_NON_EQUIP")
        if isEquippable then
            prevHeader:SetText("|cfff59e0bVista Previa 3D (Equipado)|r")
            pcall(function() model:TryOn(entry) end)
            return
        end
    end
    prevHeader:SetText("|cfff59e0bVista Previa 3D|r")
end

local function SelectPreviewItem(item)
    if not item then return end
    selectedItem = item
    prevIcon:SetTexture("Interface\\Icons\\" .. item.icon)
    prevName:SetText("|cfff59e0b" .. item.name .. "|r")
    prevDesc:SetText(item.desc .. "\n\n|cff9ca3afID Item: #" .. tostring(item.entry or 0) .. "|r")
    ApplyItemTo3DModel(item)
end

-- Botones de categoría en el sidebar
local catButtons = {}
local RenderCatalog

for idx, cat in ipairs(CATEGORIES) do
    local btn = CreateFrame("Button", nil, sidebar)
    btn:SetSize(158, 32)
    btn:SetPoint("TOPLEFT", 8, -12 - (idx - 1) * 36)
    btn:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        tile = false, edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })

    local ic = btn:CreateTexture(nil, "ARTWORK")
    ic:SetSize(20, 20)
    ic:SetPoint("LEFT", 6, 0)
    ic:SetTexture(cat.icon)
    ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local lbl = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetPoint("LEFT", ic, "RIGHT", 6, 0)
    lbl:SetText(cat.label)

    local cnt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cnt:SetPoint("RIGHT", -6, 0)
    cnt:SetTextColor(0.65, 0.65, 0.72)

    btn:SetScript("OnClick", function()
        selectedCat = cat.key
        currentPage = 1
        RenderCatalog()
    end)

    btn.catKey, btn.lbl, btn.cnt = cat.key, lbl, cnt
    catButtons[idx] = btn
end

searchBox:SetScript("OnTextChanged", function(self)
    searchQuery = (self:GetText() or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if searchQuery == "" then searchPlaceholder:Show() else searchPlaceholder:Hide() end
    currentPage = 1
    if RenderCatalog then RenderCatalog() end
end)

prevBtn:SetScript("OnClick", function()
    if currentPage > 1 then currentPage = currentPage - 1; RenderCatalog() end
end)
nextBtn:SetScript("OnClick", function()
    currentPage = currentPage + 1; RenderCatalog()
end)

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
        local catOk = (selectedCat == "Inicio" or it.cat == selectedCat)
        local qOk = (searchQuery == "" or it.name:lower():find(searchQuery, 1, true) or it.desc:lower():find(searchQuery, 1, true))
        if catOk and qOk then table.insert(list, it) end
    end

    sectionTitle:SetText(selectedCat == "Inicio"
        and "|cfff59e0bCatálogo Akame WoW|r"
        or ("|cfff59e0b" .. selectedCat .. "|r"))

    local totalPages = math.max(1, math.ceil(#list / 8))
    if currentPage > totalPages then currentPage = totalPages end
    pageTxt:SetText(string.format("Pag. %d / %d (%d)", currentPage, totalPages, #list))
    if currentPage <= 1 then prevBtn:Disable() else prevBtn:Enable() end
    if currentPage >= totalPages then nextBtn:Disable() else nextBtn:Enable() end

    if #list == 0 then
        emptyText:Show()
        for i = 1, #cards do cards[i]:Hide() end
        return
    end
    emptyText:Hide()

    if not selectedItem and list[1] then
        SelectPreviewItem(list[1])
    end

    local startIdx = (currentPage - 1) * 8
    for i = 1, #cards do
        local item = list[startIdx + i]
        if item then
            cards[i].icon:SetTexture("Interface\\Icons\\" .. item.icon)
            cards[i].nameTxt:SetText("|cfff59e0b" .. item.name .. "|r")
            cards[i].descTxt:SetText(item.desc)
            ConfigureBuyButtons(cards[i].btnAc, cards[i].btnVp, item)
            cards[i]:SetScript("OnClick", function() SelectPreviewItem(item) end)
            cards[i]:SetScript("OnEnter", function(self)
                if item.entry and item.entry > 0 then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetHyperlink("item:" .. item.entry)
                    GameTooltip:Show()
                end
            end)
            cards[i]:SetScript("OnLeave", function() GameTooltip:Hide() end)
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
        model:SetUnit("player")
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
