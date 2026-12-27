require "ISUI/ISCollapsableWindow"
require "ISUI/ISScrollingListBox"
require "ISUI/ISButton"
require "ISUI/ISTextEntryBox"
require "TT_Config"
pcall(function() require "WQ_Config" end)

TTMarketUI = ISCollapsableWindow:derive("TTMarketUI")
TTMarketUI.instance = nil

local function styleList(list)
    if WQ and WQ.styleTradeList then
        WQ.styleTradeList(list)
        return
    end
    list.itemheight = 22
    list.drawBorder = true
end

local function fitLine(text, width)
    if WQ and WQ.fitTradeText then
        return WQ.fitTradeText(text, width)
    end
    return text
end

function TTMarketUI:new(x, y, width, height, player, snapshot)
    local o = ISCollapsableWindow:new(x, y, width, height)
    setmetatable(o, self)
    self.__index = self
    o.player = player
    o.snapshot = snapshot or {}
    o.title = snapshot and snapshot.title or "Black Market"
    o.resizable = false
    return o
end

function TTMarketUI:createChildren()
    ISCollapsableWindow.createChildren(self)
    local th = self:titleBarHeight()
    local pad = 10
    local listH = self.height - th - 150

    self.listingList = ISScrollingListBox:new(pad, th + 46, (self.width / 2) - 16, listH)
    self.listingList:initialise()
    self.listingList:instantiate()
    styleList(self.listingList)
    self:addChild(self.listingList)

    self.packList = ISScrollingListBox:new((self.width / 2) + 6, th + 46, (self.width / 2) - 16, listH)
    self.packList:initialise()
    self.packList:instantiate()
    styleList(self.packList)
    self:addChild(self.packList)

    local row = self.height - 96
    self.priceBox = ISTextEntryBox:new("10", (self.width / 2) + 6, row, 70, 22)
    self.priceBox:initialise()
    self.priceBox:instantiate()
    self:addChild(self.priceBox)

    self.buyBtn = ISButton:new(pad, self.height - 42, 140, 26, "Buy / Take Back", self, TTMarketUI.onBuy)
    self.buyBtn:initialise()
    self.buyBtn:instantiate()
    self:addChild(self.buyBtn)

    self.listBtn = ISButton:new(self.width - 150, self.height - 42, 140, 26, "List Item", self, TTMarketUI.onList)
    self.listBtn:initialise()
    self.listBtn:instantiate()
    self:addChild(self.listBtn)

    self:refresh(self.snapshot)
end

function TTMarketUI:prerender()
    ISCollapsableWindow.prerender(self)
    local th = self:titleBarHeight()
    self:drawText("Cash: $" .. tostring(self.snapshot.cash or 0), 12, th + 6, 0.9, 0.85, 0.45, 1, UIFont.Small)
    self:drawText("Listings", 12, th + 24, 1, 1, 1, 0.9, UIFont.Small)
    self:drawText("Your product", (self.width / 2) + 8, th + 24, 1, 1, 1, 0.9, UIFont.Small)
    self:drawText("Price", (self.width / 2) + 6, self.height - 114, 1, 1, 1, 0.9, UIFont.Small)
end

function TTMarketUI:refresh(snapshot)
    self.snapshot = snapshot or self.snapshot or {}
    if self.snapshot.title then
        self.title = self.snapshot.title
    end
    if not self.listingList or not self.packList then
        return
    end
    local listingSelected = self.listingList.selected
    local packSelected = self.packList.selected
    self.listingList:clear()
    self.packList:clear()
    local listingWidth = math.max(40, (self.listingList.width or 200) - 24)
    local packWidth = math.max(40, (self.packList.width or 200) - 24)
    for _, listing in ipairs(self.snapshot.listings or {}) do
        local mine = listing.seller == self.snapshot.user and " (yours)" or ""
        local line = (listing.label or "Product") .. "  $" .. tostring(listing.price) .. mine
        self.listingList:addItem(fitLine(line, listingWidth), listing)
    end
    for _, item in ipairs(self.snapshot.pack or {}) do
        self.packList:addItem(fitLine(item.label, packWidth), item)
    end
    if self.listingList.selected < 1 then
        self.listingList.selected = listingSelected > 0 and listingSelected or 1
    end
    if self.packList.selected < 1 then
        self.packList.selected = packSelected > 0 and packSelected or 1
    end
end

function TTMarketUI:onBuy()
    local selected = self.listingList.items[self.listingList.selected]
    if selected and selected.item then
        sendClientCommand(self.player, TT.MODULE, "BuyListing", { id = selected.item.id })
    end
end

function TTMarketUI:onList()
    local selected = self.packList.items[self.packList.selected]
    if selected and selected.item then
        sendClientCommand(self.player, TT.MODULE, "ListItem", {
            id = selected.item.id,
            price = tonumber(self.priceBox:getText()) or 0,
        })
    end
end

function TTMarketUI:close()
    self:setVisible(false)
    self:removeFromUIManager()
    TTMarketUI.instance = nil
end

function TTMarketUI.open(player, snapshot)
    if TTMarketUI.instance then
        TTMarketUI.instance.player = player
        TTMarketUI.instance:refresh(snapshot)
        TTMarketUI.instance:setVisible(true)
        TTMarketUI.instance:addToUIManager()
        return
    end
    local w, h = 760, 520
    local x = (getCore():getScreenWidth() - w) / 2
    local y = (getCore():getScreenHeight() - h) / 2
    local ui = TTMarketUI:new(x, y, w, h, player, snapshot)
    ui:initialise()
    ui:addToUIManager()
    TTMarketUI.instance = ui
end
