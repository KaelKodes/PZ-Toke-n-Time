require "ISUI/ISCollapsableWindow"
require "ISUI/ISScrollingListBox"
require "ISUI/ISButton"
require "TT_Config"
pcall(function() require "WQ_Config" end)

TTShopUI = ISCollapsableWindow:derive("TTShopUI")
TTShopUI.instance = nil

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

function TTShopUI:new(x, y, width, height, player, snapshot)
    local o = ISCollapsableWindow:new(x, y, width, height)
    setmetatable(o, self)
    self.__index = self
    o.player = player
    o.snapshot = snapshot or {}
    o.title = snapshot and snapshot.title or "Seed Van"
    o.resizable = false
    return o
end

function TTShopUI:createChildren()
    ISCollapsableWindow.createChildren(self)
    local th = self:titleBarHeight()
    local pad = 10
    local listH = self.height - th - 106

    self.seedList = ISScrollingListBox:new(pad, th + 48, (self.width / 2) - 16, listH)
    self.seedList:initialise()
    self.seedList:instantiate()
    styleList(self.seedList)
    self.seedList.selected = 0
    self:addChild(self.seedList)

    self.brickList = ISScrollingListBox:new((self.width / 2) + 6, th + 48, (self.width / 2) - 16, listH)
    self.brickList:initialise()
    self.brickList:instantiate()
    styleList(self.brickList)
    self.brickList.selected = 0
    self:addChild(self.brickList)

    self.buyBtn = ISButton:new(pad, self.height - 42, 140, 26, "Buy", self, TTShopUI.onBuy)
    self.buyBtn:initialise()
    self.buyBtn:instantiate()
    self:addChild(self.buyBtn)

    self.sellBtn = ISButton:new(self.width - 150, self.height - 42, 140, 26, "Sell Brick", self, TTShopUI.onSell)
    self.sellBtn:initialise()
    self.sellBtn:instantiate()
    self:addChild(self.sellBtn)

    self:refresh(self.snapshot)
end

function TTShopUI:prerender()
    ISCollapsableWindow.prerender(self)
    local th = self:titleBarHeight()
    self:drawText("Cash: $" .. tostring(self.snapshot.cash or 0), 12, th + 6, 0.9, 0.85, 0.45, 1, UIFont.Small)
    self:drawText("For sale", 12, th + 28, 1, 1, 1, 0.9, UIFont.Small)
    self:drawText("Your bricks", (self.width / 2) + 8, th + 28, 1, 1, 1, 0.9, UIFont.Small)
end

function TTShopUI:refresh(snapshot)
    self.snapshot = snapshot or self.snapshot or {}
    if self.snapshot.title then
        self.title = self.snapshot.title
    end
    if not self.seedList or not self.brickList then
        return
    end
    local seedSelected = self.seedList.selected
    local brickSelected = self.brickList.selected
    self.seedList:clear()
    self.brickList:clear()
    local seedWidth = math.max(40, (self.seedList.width or 200) - 24)
    local brickWidth = math.max(40, (self.brickList.width or 200) - 24)
    for _, seed in ipairs(self.snapshot.seeds or {}) do
        local line = seed.name .. "  $" .. tostring(seed.cost)
        self.seedList:addItem(fitLine(line, seedWidth), seed)
    end
    for _, brick in ipairs(self.snapshot.bricks or {}) do
        local line = brick.label .. "  $" .. tostring(brick.value)
        self.brickList:addItem(fitLine(line, brickWidth), brick)
    end
    if self.seedList.selected < 1 then
        self.seedList.selected = seedSelected > 0 and seedSelected or 1
    end
    if self.brickList.selected < 1 then
        self.brickList.selected = brickSelected > 0 and brickSelected or 1
    end
    if self.seedList.selected > #self.seedList.items then
        self.seedList.selected = #self.seedList.items
    end
    if self.brickList.selected > #self.brickList.items then
        self.brickList.selected = #self.brickList.items
    end
end

function TTShopUI:onBuy()
    local selected = self.seedList.items[self.seedList.selected]
    if selected and selected.item then
        if selected.item.kind == "papers" then
            sendClientCommand(self.player, TT.MODULE, "BuyPapers", {})
        else
            sendClientCommand(self.player, TT.MODULE, "BuySeed", { id = selected.item.id })
        end
    end
end

function TTShopUI:onSell()
    local selected = self.brickList.items[self.brickList.selected]
    if selected and selected.item then
        sendClientCommand(self.player, TT.MODULE, "SellBrick", { id = selected.item.id })
    end
end

function TTShopUI:close()
    self:setVisible(false)
    self:removeFromUIManager()
    TTShopUI.instance = nil
end

function TTShopUI.open(player, snapshot)
    if TTShopUI.instance then
        TTShopUI.instance.player = player
        TTShopUI.instance:refresh(snapshot)
        TTShopUI.instance:setVisible(true)
        TTShopUI.instance:addToUIManager()
        return
    end
    local w, h = 720, 480
    local x = (getCore():getScreenWidth() - w) / 2
    local y = (getCore():getScreenHeight() - h) / 2
    local ui = TTShopUI:new(x, y, w, h, player, snapshot)
    ui:initialise()
    ui:addToUIManager()
    TTShopUI.instance = ui
end
