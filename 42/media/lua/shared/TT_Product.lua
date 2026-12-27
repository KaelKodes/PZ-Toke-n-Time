require "TT_Config"

function TT.eachCarriedItem(player, fn)
    if not player or not fn then
        return
    end
    local function walk(container)
        if not container or not container.getItems then
            return
        end
        local items = container:getItems()
        if not items then
            return
        end
        for i = 0, items:size() - 1 do
            local item = items:get(i)
            if item then
                fn(item, container)
                if item.getInventory and item.IsInventoryContainer and item:IsInventoryContainer() then
                    walk(item:getInventory())
                end
            end
        end
    end
    walk(player:getInventory())
end

function TT.findItemById(player, itemId)
    local found, container = nil, nil
    TT.eachCarriedItem(player, function(item, src)
        if not found and item.getID and item:getID() == itemId then
            found = item
            container = src
        end
    end)
    return found, container
end

function TT.cashValue(item)
    if not item then
        return 0
    end
    local fullType = item.getFullType and item:getFullType() or ""
    if fullType == TT.MONEY then
        return 1
    end
    if fullType == TT.MONEY_BUNDLE then
        return TT.MONEY_BUNDLE_VALUE
    end
    return 0
end

function TT.cashOnHand(player)
    local total = 0
    TT.eachCarriedItem(player, function(item)
        total = total + TT.cashValue(item)
    end)
    return total
end

local function addCashItem(player, fullType)
    local inv = player:getInventory()
    local added = inv:AddItem(fullType)
    if added and sendAddItemToContainer then
        sendAddItemToContainer(inv, added)
    end
    return added
end

local function removeItem(item, container)
    local src = container or (item and item.getContainer and item:getContainer()) or nil
    if not src or not item then
        return false
    end
    src:Remove(item)
    if sendRemoveItemFromContainer then
        sendRemoveItemFromContainer(src, item)
    end
    return true
end

function TT.giveCash(player, amount)
    amount = math.floor(tonumber(amount) or 0)
    if not player or amount <= 0 then
        return 0
    end
    local bundles = math.floor(amount / TT.MONEY_BUNDLE_VALUE)
    local loose = amount % TT.MONEY_BUNDLE_VALUE
    for _ = 1, bundles do
        addCashItem(player, TT.MONEY_BUNDLE)
    end
    for _ = 1, loose do
        addCashItem(player, TT.MONEY)
    end
    return amount
end

function TT.takeCash(player, amount)
    amount = math.floor(tonumber(amount) or 0)
    if not player or amount <= 0 then
        return true
    end
    if TT.cashOnHand(player) < amount then
        return false
    end
    local loose, bundles = {}, {}
    TT.eachCarriedItem(player, function(item, container)
        local value = TT.cashValue(item)
        if value == 1 then
            table.insert(loose, { item = item, container = container })
        elseif value == TT.MONEY_BUNDLE_VALUE then
            table.insert(bundles, { item = item, container = container })
        end
    end)
    local remaining = amount
    for i = 1, #loose do
        if remaining <= 0 then break end
        if removeItem(loose[i].item, loose[i].container) then
            remaining = remaining - 1
        end
    end
    for i = 1, #bundles do
        if remaining <= 0 then break end
        if removeItem(bundles[i].item, bundles[i].container) then
            remaining = remaining - TT.MONEY_BUNDLE_VALUE
        end
    end
    if remaining < 0 then
        TT.giveCash(player, -remaining)
        remaining = 0
    end
    return remaining <= 0
end

function TT.removeCarried(player, item)
    local found, container = TT.findItemById(player, item:getID())
    if not found then
        return false
    end
    return removeItem(found, container)
end

function TT.giveProduct(player, fullType, data)
    local inv = player:getInventory()
    local added = inv:AddItem(fullType)
    if not added then
        return nil
    end
    TT.applyProduct(added, data)
    if sendAddItemToContainer then
        sendAddItemToContainer(inv, added)
    end
    return added
end

function TT.hasMortar(player)
    local found = false
    TT.eachCarriedItem(player, function(item)
        local fullType = item.getFullType and item:getFullType() or ""
        if fullType == "Base.MortarPestle" or fullType == "Base.CeramicMortarandPestle" then
            found = true
        end
    end)
    return found
end

function TT.squareHasSprite(square, needle)
    if not square or not needle then
        return false
    end
    local objects = square:getObjects()
    if not objects then
        return false
    end
    for i = 0, objects:size() - 1 do
        local obj = objects:get(i)
        local sprite = obj and obj.getSpriteName and obj:getSpriteName() or ""
        if sprite and string.find(sprite, needle, 1, true) then
            return true
        end
        local name = obj and obj.getName and obj:getName() or ""
        if name and string.find(string.lower(tostring(name)), string.lower(needle), 1, true) then
            return true
        end
    end
    return false
end

function TT.nearMixer(player)
    local square = player and player.getSquare and player:getSquare() or nil
    if not square then
        return false
    end
    for dx = -2, 2 do
        for dy = -2, 2 do
            local sq = getSquare(square:getX() + dx, square:getY() + dy, square:getZ())
            if TT.squareHasSprite(sq, "construction_01_6") then
                return true
            end
        end
    end
    return false
end

function TT.nearDryingRack(player)
    local square = player and player.getSquare and player:getSquare() or nil
    if not square then
        return false
    end
    for dx = -2, 2 do
        for dy = -2, 2 do
            local sq = getSquare(square:getX() + dx, square:getY() + dy, square:getZ())
            if TT.squareHasSprite(sq, "vegetation_drying") or TT.squareHasSprite(sq, "Drying") then
                return true
            end
        end
    end
    return false
end

function TT.consumeIngredient(player, item, ingredient)
    if not player or not item or not ingredient then
        return false
    end
    if ingredient.drain and item.Use then
        item:Use()
        if item.getUsedDelta and item:getUsedDelta() <= 0 then
            TT.removeCarried(player, item)
        elseif item.transmitModData then
            pcall(function() item:transmitModData() end)
        end
        return true
    end
    if ingredient.fluid and item.getFluidContainer then
        local ok, container = pcall(function() return item:getFluidContainer() end)
        if ok and container and container.getAmount and container:getAmount() >= (ingredient.fluidAmount or 0.2) then
            pcall(function()
                container:adjustAmount(container:getAmount() - (ingredient.fluidAmount or 0.2))
            end)
            if item.transmitModData then
                pcall(function() item:transmitModData() end)
            end
            return true
        end
        return false
    end
    return TT.removeCarried(player, item)
end
