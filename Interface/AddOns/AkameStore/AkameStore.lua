-- ─────────────────────────────────────────────────────────────────────────────
-- AkameStore — Tienda In-Game de Akame WoW (Paleta Carmesí/Obsidiana, WoW 3.3.5a)
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"
local catalog = {}

local frame = CreateFrame("Frame", "AkameStoreFrame", UIParent)
frame:SetSize(540, 500)
frame:SetPoint("CENTER")
frame:SetFrameStrata("DIALOG")
frame:SetBackdrop({
    bgFile   = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = false, edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
frame:SetBackdropColor(0.04, 0.04, 0.06, 0.97)
frame:SetBackdropBorderColor(0.725, 0.11, 0.11, 1)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()

-- Franja superior carmesí
local topBar = frame:CreateTexture(nil, "ARTWORK")
topBar:SetTexture("Interface\\Buttons\\WHITE8x8")
topBar:SetVertexColor(0.863, 0.149, 0.149, 0.95)
topBar:SetHeight(3)
topBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -3)
topBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -3, -3)

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 18, -16)
title:SetText("|cffdc2626AKAME|r |cffffffffTIENDA IN-GAME|r")

local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -4, -4)

local balanceText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
balanceText:SetPoint("TOPLEFT", 18, -42)
balanceText:SetText("Puntos de Lealtad: |cff22c55e0 pts|r")

local refreshBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
refreshBtn:SetSize(96, 22)
refreshBtn:SetPoint("TOPRIGHT", -36, -38)
refreshBtn:SetText("Actualizar")
refreshBtn:SetScript("OnClick", function()
    AkameCore_Send("SYNC")
    AkameCore_Send("STORE_LIST")
end)

local emptyText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
emptyText:SetPoint("CENTER", frame, "CENTER", 0, 10)
emptyText:SetText("|cff9ca3afCargando catálogo de la tienda...|r")

local feedbackText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
feedbackText:SetPoint("BOTTOMLEFT", 18, 14)
feedbackText:SetWidth(504)
feedbackText:SetJustifyH("LEFT")

local rows = {}
for i = 1, 8 do
    local row = CreateFrame("Frame", nil, frame)
    row:SetSize(504, 46)
    row:SetPoint("TOPLEFT", 18, -72 - (i - 1) * 50)
    row:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        tile = false, edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    row:SetBackdropColor(0.09, 0.09, 0.13, 0.95)
    row:SetBackdropBorderColor(0.22, 0.14, 0.16, 0.9)

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(34, 34)
    icon:SetPoint("LEFT", 6, 0)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local nameTxt = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nameTxt:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -1)
    nameTxt:SetWidth(335)
    nameTxt:SetJustifyH("LEFT")

    local descTxt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    descTxt:SetPoint("TOPLEFT", nameTxt, "BOTTOMLEFT", 0, -2)
    descTxt:SetWidth(335)
    descTxt:SetJustifyH("LEFT")
    descTxt:SetTextColor(0.75, 0.78, 0.84)

    local buyBtn = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    buyBtn:SetSize(102, 26)
    buyBtn:SetPoint("RIGHT", -8, 0)

    row.icon, row.nameTxt, row.descTxt, row.buyBtn = icon, nameTxt, descTxt, buyBtn
    row:Hide()
    rows[i] = row
end

local function RenderCatalog()
    local pts = (AkameCore and AkameCore.State and AkameCore.State.points) or 0
    balanceText:SetText(string.format("Puntos de Lealtad disponibles: |cff22c55e%d pts|r", pts))

    if #catalog == 0 then
        emptyText:Show()
    else
        emptyText:Hide()
    end

    for i = 1, #rows do
        local item = catalog[i]
        if item then
            rows[i].icon:SetTexture("Interface\\Icons\\" .. item.icon)
            rows[i].nameTxt:SetText(string.format("|cfff59e0b[%s]|r |cffffffff%s|r", item.cat, item.name))
            rows[i].descTxt:SetText(item.desc)
            rows[i].buyBtn:SetText(string.format("%d pts", item.price))
            rows[i].buyBtn:SetScript("OnClick", function()
                feedbackText:SetText("|cfff59e0bProcesando compra...|r")
                AkameCore_Send("STORE_BUY|" .. item.id)
            end)
            rows[i]:Show()
        else
            rows[i]:Hide()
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
        feedbackText:SetText("|cff22c55e¡Compra exitosa! Recibiste: " .. (name or "") .. "|r")
        if AkameCore and AkameCore.State then
            AkameCore.State.points = tonumber(newPts) or AkameCore.State.points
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
