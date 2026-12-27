require "ISUI/ISCollapsableWindow"
require "ISUI/ISScrollingListBox"
require "ISUI/ISButton"
require "TT_Config"
require "TT_Product"
require "TT_Actions"

TTMixUI = ISCollapsableWindow:derive("TTMixUI")
TTMixUI.instance = nil

function TTMixUI:new(x, y, width, height, player, bud)
    local o = ISCollapsableWindow:new(x, y, width, height)
    setmetatable(o, self)
    self.__index = self
    o.player = player
    o.bud = bud
    o.title = "Mix Bud"
    o.resizable = false
    return o
end

function TTMixUI:createChildren()
    ISCollapsableWindow.createChildren(self)
    local th = self:titleBarHeight()
    self.list = ISScrollingListBox:new(10, th + 28, self.width - 20, self.height - th - 80)
    self.list:initialise()
    self.list:instantiate()
    self.list.itemheight = 22
    self.list.drawBorder = true
    self:addChild(self.list)

    self.mixBtn = ISButton:new(10, self.height - 42, 140, 26, "Mix", self, TTMixUI.onMix)
    self.mixBtn:initialise()
    self.mixBtn:instantiate()
    self:addChild(self.mixBtn)

    TT.eachCarriedItem(self.player, function(item)
        local ingredient = TT.ingredientByItem(item)
        if ingredient then
            self.list:addItem(ingredient.name .. " -> " .. ingredient.profile, { item = item, ingredient = ingredient })
        end
    end)
end

function TTMixUI:prerender()
    ISCollapsableWindow.prerender(self)
    self:drawText(TT.labelFor(self.bud), 12, self:titleBarHeight() + 6, 0.9, 0.85, 0.45, 1, UIFont.Small)
end

function TTMixUI:onMix()
    local selected = self.list.items[self.list.selected]
    if selected and selected.item and self.bud then
        ISTimedActionQueue.add(TTAction:new(self.player, "Mix", {
            itemId = self.bud:getID(),
            ingredientId = selected.item.item:getID(),
        }, 90))
        self:close()
    end
end

function TTMixUI.open(player, bud)
    if TTMixUI.instance then
        TTMixUI.instance:close()
    end
    local ui = TTMixUI:new(260, 180, 420, 320, player, bud)
    ui:initialise()
    ui:addToUIManager()
    TTMixUI.instance = ui
end
