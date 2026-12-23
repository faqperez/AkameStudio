-- ─────────────────────────────────────────────────────────────────────────────
-- AkameMarket.lua — Mercado P2P In-Game estilo Subasta (Moneda: Akame Coins)
--   * Comandos: /p2p | /mercado | /acmarket
--   * 100% in-game: Explorar/Buscar, Publicar ítem de bolsa y Mis Publicaciones.
-- ─────────────────────────────────────────────────────────────────────────────

local PREFIX = "AKAME_API"
local function SendApi(cmd)
    SendChatMessage("#akameapi " .. cmd:gsub("|", "~"), "SAY")
end

local listings = {}
local myListings = {}
local totalCount = 0
local curPage = 1
local acBalance = 0
local activeTab = "browse" -- "browse" | "sell" | "mine"
local selBag, selSlot, selQty, selName, selEntry = nil, nil, 1, nil, nil

local frame = CreateFrame("Frame", "AkameMarketFrame", UIParent)
frame:SetSize(740, 470)
frame:SetPoint("CENTER", 0, 20)
frame:SetFrameStrata("DIALOG")
frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
frame:SetBackdropColor(0.042, 0.046, 0.068, 0.97)
frame:SetBackdropBorderColor(0.24, 0.26, 0.34, 1)
frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()
table.insert(UISpecialFrames, "AkameMarketFrame")

local accent = frame:CreateTexture(nil, "OVERLAY")
accent:SetTexture("Interface\\Buttons\\WHITE8x8")
accent:SetVertexColor(0.95, 0.68, 0.14, 1)
accent:SetPoint("TOPLEFT", 1, -1); accent:SetPoint("TOPRIGHT", -1, -1); accent:SetHeight(2)

local titleFS = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
titleFS:SetPoint("TOPLEFT", 16, -12)
titleFS:SetTextColor(1, 0.85, 0.30)
titleFS:SetText("MERCADO P2P — COMERCIO ENTRE JUGADORES (AC)")

local balFS = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
balFS:SetPoint("TOPLEFT", titleFS, "BOTTOMLEFT", 0, -3)
balFS:SetTextColor(0.75, 0.82, 0.92)
balFS:SetText("Comisión de venta: 5%  •  Duración: 7 días  •  Saldo: 0 AC")

local closeBtn = CreateFrame("Button", nil, frame)
closeBtn:SetSize(22, 22); closeBtn:SetPoint("TOPRIGHT", -10, -10)
closeBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
closeBtn:SetBackdropColor(0.10, 0.11, 0.16, 1); closeBtn:SetBackdropBorderColor(0.28, 0.30, 0.40, 1)
local cx = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); cx:SetPoint("CENTER"); cx:SetText("X")
closeBtn:SetScript("OnClick", function() frame:Hide() end)

local statusFS = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
statusFS:SetPoint("BOTTOMLEFT", 16, 10)
statusFS:SetWidth(680); statusFS:SetJustifyH("LEFT")

local function MakeBtn(parent, x, y, w, h, label, r, g, b, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(w, h); btn:SetPoint("TOPLEFT", x, y)
    btn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    btn:SetBackdropColor(r, g, b, 0.95); btn:SetBackdropBorderColor(0.35, 0.38, 0.48, 0.9)
    local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetPoint("CENTER"); fs:SetTextColor(1, 1, 1); fs:SetText(label)
    btn.fs = fs
    btn:SetScript("OnClick", onClick)
    return btn
end

local tabs = {}
local function SwitchTab(key)
    activeTab = key
    if key == "browse" then SendApi("MKT_LIST||" .. curPage) end
    if key == "mine" then SendApi("MKT_MINE") end
    if _G.AkameMarket_Render then _G.AkameMarket_Render() end
end

tabs.browse = MakeBtn(frame, 16, -54, 150, 24, "Explorar / Buscar", 0.78, 0.16, 0.20, function() SwitchTab("browse") end)
tabs.sell   = MakeBtn(frame, 172, -54, 150, 24, "Publicar Ítem", 0.10, 0.11, 0.16, function() SwitchTab("sell") end)
tabs.mine   = MakeBtn(frame, 328, -54, 160, 24, "Mis Publicaciones", 0.10, 0.11, 0.16, function() SwitchTab("mine") end)

local body = CreateFrame("Frame", nil, frame)
body:SetPoint("TOPLEFT", 16, -86); body:SetPoint("BOTTOMRIGHT", -16, 30)
body:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
body:SetBackdropColor(0.06, 0.065, 0.095, 0.95); body:SetBackdropBorderColor(0.18, 0.20, 0.28, 1)

-- ── VISTA 1: EXPLORAR / BUSCAR ──
local browseView = CreateFrame("Frame", nil, body); browseView:SetAllPoints(body)
local searchBox = CreateFrame("EditBox", "AkameMarketSearchBox", browseView)
searchBox:SetSize(300, 24); searchBox:SetPoint("TOPLEFT", 12, -10)
searchBox:SetAutoFocus(false); searchBox:SetFontObject("GameFontHighlightSmall")
searchBox:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
searchBox:SetBackdropColor(0.03, 0.035, 0.055, 1); searchBox:SetBackdropBorderColor(0.28, 0.30, 0.40, 1)
searchBox:SetTextInsets(8, 8, 0, 0)
searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus(); curPage = 1; SendApi("MKT_LIST|" .. (self:GetText() or "") .. "|1") end)

MakeBtn(browseView, 320, -10, 88, 24, "Buscar", 0.16, 0.38, 0.64, function()
    curPage = 1; SendApi("MKT_LIST|" .. (searchBox:GetText() or "") .. "|1")
end)
MakeBtn(browseView, 414, -10, 96, 24, "Actualizar", 0.12, 0.14, 0.20, function()
    SendApi("MKT_LIST|" .. (searchBox:GetText() or "") .. "|" .. curPage)
end)

local rowPool = {}
for i = 1, 10 do
    local row = CreateFrame("Frame", nil, browseView)
    row:SetSize(684, 28); row:SetPoint("TOPLEFT", 12, -44 - (i - 1) * 30)
    row:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    row:SetBackdropColor(0.08, 0.085, 0.12, 0.9); row:SetBackdropBorderColor(0.16, 0.18, 0.25, 1)
    row:EnableMouse(true)
    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(22, 22); row.icon:SetPoint("LEFT", 4, 0)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); row.name:SetPoint("LEFT", 32, 0); row.name:SetWidth(290); row.name:SetJustifyH("LEFT")
    row.seller = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); row.seller:SetPoint("LEFT", 328, 0); row.seller:SetWidth(120); row.seller:SetJustifyH("LEFT"); row.seller:SetTextColor(0.7, 0.78, 0.9)
    row.price = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); row.price:SetPoint("LEFT", 456, 0); row.price:SetWidth(110); row.price:SetJustifyH("RIGHT"); row.price:SetTextColor(1, 0.85, 0.25)
    row.buyBtn = MakeBtn(row, 588, -3, 86, 22, "Comprar", 0.14, 0.45, 0.25, function()
        if row.listingId then SendApi("MKT_BUY|" .. row.listingId) end
    end)
    row:SetScript("OnEnter", function(self)
        if self.itemEntry then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink("item:" .. self.itemEntry)
            GameTooltip:Show()
        end
    end)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    row:Hide()
    rowPool[i] = row
end

-- ── VISTA 2: PUBLICAR ÍTEM DE BOLSA ──
local sellView = CreateFrame("Frame", nil, body); sellView:SetAllPoints(body); sellView:Hide()
local sellHint = sellView:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
sellHint:SetPoint("TOPLEFT", 14, -12); sellHint:SetWidth(676); sellHint:SetJustifyH("LEFT")
sellHint:SetText("Haz clic en un ítem no ligado de tus bolsas para seleccionarlo y fijar tu precio en Akame Coins (comisión 5% al venderse).")

local bagBtns = {}
for i = 1, 24 do
    local b = CreateFrame("Button", nil, sellView)
    b:SetSize(38, 38)
    local col = (i - 1) % 8
    local rIdx = math.floor((i - 1) / 8)
    b:SetPoint("TOPLEFT", 16 + col * 44, -44 - rIdx * 44)
    b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    b:SetBackdropColor(0.08, 0.09, 0.13, 1); b:SetBackdropBorderColor(0.25, 0.28, 0.36, 1)
    b.tex = b:CreateTexture(nil, "ARTWORK"); b.tex:SetPoint("TOPLEFT", 3, -3); b.tex:SetPoint("BOTTOMRIGHT", -3, 3)
    b.cnt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.cnt:SetPoint("BOTTOMRIGHT", -2, 2)
    b:Hide()
    bagBtns[i] = b
end

local selLabel = sellView:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
selLabel:SetPoint("TOPLEFT", 390, -44); selLabel:SetWidth(298); selLabel:SetHeight(32)
selLabel:SetJustifyH("LEFT"); selLabel:SetJustifyV("TOP"); selLabel:SetWordWrap(true)
selLabel:SetText("Ítem seleccionado: (ninguno)")

local qtyLbl = sellView:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); qtyLbl:SetPoint("TOPLEFT", 390, -86); qtyLbl:SetText("Cantidad:")
local qtyBox = CreateFrame("EditBox", nil, sellView)
qtyBox:SetSize(90, 24); qtyBox:SetPoint("TOPLEFT", 460, -82); qtyBox:SetAutoFocus(false); qtyBox:SetNumeric(true); qtyBox:SetFontObject("GameFontHighlightSmall")
qtyBox:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
qtyBox:SetBackdropColor(0.03, 0.035, 0.055, 1); qtyBox:SetBackdropBorderColor(0.28, 0.30, 0.40, 1); qtyBox:SetTextInsets(6, 6, 0, 0); qtyBox:SetText("1")

local priceLbl = sellView:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); priceLbl:SetPoint("TOPLEFT", 390, -122); priceLbl:SetText("Precio AC:")
local priceBox = CreateFrame("EditBox", nil, sellView)
priceBox:SetSize(120, 24); priceBox:SetPoint("TOPLEFT", 460, -118); priceBox:SetAutoFocus(false); priceBox:SetNumeric(true); priceBox:SetFontObject("GameFontHighlightSmall")
priceBox:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
priceBox:SetBackdropColor(0.03, 0.035, 0.055, 1); priceBox:SetBackdropBorderColor(0.28, 0.30, 0.40, 1); priceBox:SetTextInsets(6, 6, 0, 0); priceBox:SetText("100")

local netFS = sellView:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
netFS:SetPoint("TOPLEFT", 390, -154); netFS:SetTextColor(0.35, 0.90, 0.55)
netFS:SetText("Recibes al venderse: 95 AC (comisión 5%)")
priceBox:SetScript("OnTextChanged", function(self)
    local p = tonumber(self:GetText()) or 0
    local fee = math.max(0, math.floor(p * 0.05))
    netFS:SetText(string.format("Recibes al venderse: %d AC (comisión %d AC)", math.max(0, p - fee), fee))
end)

MakeBtn(sellView, 390, -186, 200, 30, "Publicar en Mercado P2P", 0.78, 0.16, 0.20, function()
    if not selBag or not selSlot then
        statusFS:SetText("|cffef4444Selecciona primero un ítem de la grilla de bolsas.|r")
        return
    end
    local q = math.max(1, tonumber(qtyBox:GetText()) or 1)
    local p = tonumber(priceBox:GetText()) or 0
    SendApi(string.format("MKT_SELL|%d|%d|%d|%d", selBag, selSlot, q, p))
end)

local function RefreshBagGrid()
    for i = 1, #bagBtns do bagBtns[i]:Hide() end
    local idx = 0
    for bag = 0, 4 do
        local slots = GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local link = GetContainerItemLink(bag, slot)
            local tex, cnt = GetContainerItemInfo(bag, slot)
            if link and tex then
                idx = idx + 1
                if idx > #bagBtns then return end
                local b = bagBtns[idx]
                local curBag, curSlot, curLink, curCnt = bag, slot, link, cnt or 1
                local entry = tonumber(curLink:match("item:(%d+)"))
                b.tex:SetTexture(tex)
                b.cnt:SetText((curCnt > 1) and tostring(curCnt) or "")
                b:SetScript("OnClick", function()
                    selBag, selSlot, selQty, selName, selEntry = curBag, curSlot, curCnt, curLink, entry
                    selLabel:SetText("Ítem: " .. curLink)
                    qtyBox:SetText(tostring(curCnt))
                end)
                b:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetFrameStrata("TOOLTIP")
                    if curLink then
                        local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, curLink)
                        if not ok then GameTooltip:SetBagItem(curBag, curSlot) end
                    else
                        GameTooltip:SetBagItem(curBag, curSlot)
                    end
                    GameTooltip:Show()
                end)
                b:SetScript("OnLeave", function() GameTooltip:Hide() end)
                b:Show()
            end
        end
    end
end

-- ── VISTA 3: MIS PUBLICACIONES ──
local mineView = CreateFrame("Frame", nil, body); mineView:SetAllPoints(body); mineView:Hide()
local minePool = {}
for i = 1, 10 do
    local row = CreateFrame("Frame", nil, mineView)
    row:SetSize(684, 28); row:SetPoint("TOPLEFT", 12, -14 - (i - 1) * 31)
    row:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    row:SetBackdropColor(0.08, 0.085, 0.12, 0.9); row:SetBackdropBorderColor(0.16, 0.18, 0.25, 1)
    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(22, 22); row.icon:SetPoint("LEFT", 4, 0)
    row.txt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); row.txt:SetPoint("LEFT", 32, 0); row.txt:SetWidth(520); row.txt:SetJustifyH("LEFT")
    row.cancelBtn = MakeBtn(row, 588, -3, 86, 22, "Cancelar", 0.55, 0.18, 0.18, function()
        if row.listingId then SendApi("MKT_CANCEL|" .. row.listingId) end
    end)
    row:Hide()
    minePool[i] = row
end

function _G.AkameMarket_Render()
    balFS:SetText(string.format("Comisión de venta: 5%%  •  Duración: 7 días  •  Saldo: |cffffd100%d AC|r  •  Publicaciones: %d", acBalance, totalCount))
    for k, btn in pairs(tabs) do
        if k == activeTab then btn:SetBackdropColor(0.78, 0.16, 0.20, 0.95) else btn:SetBackdropColor(0.10, 0.11, 0.16, 0.95) end
    end
    browseView:Hide(); sellView:Hide(); mineView:Hide()
    if activeTab == "browse" then
        browseView:Show()
        for i = 1, #rowPool do
            local r = rowPool[i]
            local d = listings[i]
            if d then
                r.listingId = d.id; r.itemEntry = d.entry
                r.icon:SetTexture(GetItemIcon(d.entry) or "Interface\\Icons\\INV_Misc_QuestionMark")
                r.name:SetText(string.format("%s x%d  |cff94a3b8(%dh)|r", d.name, d.qty, d.hrs))
                r.seller:SetText(d.seller)
                r.price:SetText(d.price .. " AC")
                r:Show()
            else
                r:Hide()
            end
        end
    elseif activeTab == "sell" then
        sellView:Show()
        RefreshBagGrid()
    elseif activeTab == "mine" then
        mineView:Show()
        for i = 1, #minePool do
            local r = minePool[i]
            local d = myListings[i]
            if d then
                r.listingId = d.id
                r.icon:SetTexture(GetItemIcon(d.entry) or "Interface\\Icons\\INV_Misc_QuestionMark")
                local col = (d.status == "active") and "|cff22c55eActiva|r" or ((d.status == "sold") and "|cffffd100Vendida a " .. d.buyer .. "|r" or "|cff94a3b8" .. d.status .. "|r")
                r.txt:SetText(string.format("%s x%d  —  %d AC  (%s)", d.name, d.qty, d.price, col))
                if d.status == "active" then r.cancelBtn:Show() else r.cancelBtn:Hide() end
                r:Show()
            else
                r:Hide()
            end
        end
    end
end

function _G.AkameMarket_Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        statusFS:SetText("")
        frame:Show()
        SendApi("MKT_LIST|" .. (searchBox:GetText() or "") .. "|1")
        _G.AkameMarket_Render()
    end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("CHAT_MSG_ADDON")
ev:SetScript("OnEvent", function(_, _, prefix, msg)
    if prefix ~= PREFIX or not msg then return end
    if msg:sub(1, 10) == "MKT_CLEAR|" then
        local p = { strsplit("|", msg) }
        totalCount = tonumber(p[2]) or 0; curPage = tonumber(p[3]) or 1; acBalance = tonumber(p[4]) or 0
        listings = {}
    elseif msg:sub(1, 8) == "MKT_ROW|" then
        local p = { strsplit("|", msg) }
        table.insert(listings, { id = tonumber(p[2]), entry = tonumber(p[3]), name = p[4], qty = tonumber(p[5]), price = tonumber(p[6]), seller = p[7], hrs = tonumber(p[8]) or 0 })
    elseif msg == "MKT_DONE" then
        if frame:IsShown() then _G.AkameMarket_Render() end
    elseif msg:sub(1, 15) == "MKT_MINE_CLEAR|" then
        acBalance = tonumber(msg:sub(16)) or acBalance
        myListings = {}
    elseif msg:sub(1, 13) == "MKT_MINE_ROW|" then
        local p = { strsplit("|", msg) }
        table.insert(myListings, { id = tonumber(p[2]), entry = tonumber(p[3]), name = p[4], qty = tonumber(p[5]), price = tonumber(p[6]), fee = tonumber(p[7]), status = p[8], buyer = p[9] or "" })
    elseif msg == "MKT_MINE_DONE" then
        if frame:IsShown() then _G.AkameMarket_Render() end
    elseif msg:sub(1, 7) == "MKT_OK|" then
        statusFS:SetText("|cff22c55e" .. msg:sub(8) .. "|r")
        if activeTab == "sell" then RefreshBagGrid() end
    elseif msg:sub(1, 8) == "MKT_ERR|" then
        statusFS:SetText("|cffef4444" .. msg:sub(9) .. "|r")
    end
end)

SLASH_AKAMEMARKET1 = "/p2p"
SLASH_AKAMEMARKET2 = "/mercado"
SLASH_AKAMEMARKET3 = "/acmarket"
SlashCmdList["AKAMEMARKET"] = _G.AkameMarket_Toggle
