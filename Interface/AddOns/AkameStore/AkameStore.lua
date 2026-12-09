-- ─────────────────────────────────────────────────────────────────────────────
-- AkameStore — Tienda In-Game conectada al servidor (WoW 3.3.5a)
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"
local catalog = {}

local frame = CreateFrame("Frame", "AkameStoreFrame", UIParent)
frame:SetSize(480, 440)
frame:SetPoint("CENTER")
frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 24,
    insets = { left = 6, right = 6, top = 6, bottom = 6 }
})
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOP", 0, -16)
title:SetText("|cffffd100Tienda In-Game|r — Akame WoW")

local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -6, -6)

local balanceText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
balanceText:SetPoint("TOPLEFT", 20, -44)
balanceText:SetText("Puntos de Lealtad: |cff00ff000 pts|r")

local feedbackText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
feedbackText:SetPoint("BOTTOMLEFT", 20, 18)
feedbackText:SetWidth(440)
feedbackText:SetJustifyH("LEFT")

local rows = {}
for i = 1, 7 do
    local row = CreateFrame("Frame", nil, frame)
    row:SetSize(440, 44)
    row:SetPoint("TOPLEFT", 20, -74 - (i - 1) * 48)

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(32, 32)
    icon:SetPoint("LEFT", 4, 0)

    local nameTxt = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nameTxt:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, 2)
    nameTxt:SetWidth(270)
    nameTxt:SetJustifyH("LEFT")

    local descTxt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    descTxt:SetPoint("TOPLEFT", nameTxt, "BOTTOMLEFT", 0, -2)
    descTxt:SetWidth(270)
    descTxt:SetJustifyH("LEFT")

    local buyBtn = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    buyBtn:SetSize(110, 24)
    buyBtn:SetPoint("RIGHT", -4, 0)

    row.icon, row.nameTxt, row.descTxt, row.buyBtn = icon, nameTxt, descTxt, buyBtn
    row:Hide()
    rows[i] = row
end

local function RenderCatalog()
    local pts = (AkameCore and AkameCore.State and AkameCore.State.points) or 0
    balanceText:SetText(string.format("Puntos de Lealtad disponibles: |cff00ff00%d pts|r", pts))

    for i = 1, #rows do
        local item = catalog[i]
        if item then
            rows[i].icon:SetTexture("Interface\\Icons\\" .. item.icon)
            rows[i].nameTxt:SetText(string.format("|cffffd100[%s]|r %s", item.cat, item.name))
            rows[i].descTxt:SetText(item.desc)
            rows[i].buyBtn:SetText(string.format("%d pts", item.price))
            rows[i].buyBtn:SetScript("OnClick", function()
                feedbackText:SetText("|cffffd100Procesando compra...|r")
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
        feedbackText:SetText("|cff00ff00¡Compra exitosa! Recibiste: " .. (name or "") .. "|r")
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
