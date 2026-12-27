if isServer() then return end

require "TT_Config"
require "TT_Product"
require "TT_Farming"
require "TT_Actions"
require "TT_Smoke"
require "TT_ShopUI"
require "TT_MarketUI"
require "TT_MixUI"
require "TT_QM"
pcall(function() require "Farming/CFarmingSystem" end)

local function localPlayer()
    return getSpecificPlayer(0)
end

local function notice(text, kind)
    if not text then return end
    local player = localPlayer()
    if player and player.Say then
        player:Say(text)
    end
    print("[Toke'n Time] " .. tostring(text))
end

local function findBag(player)
    local found = nil
    TT.eachCarriedItem(player, function(item)
        if not found and item:getFullType() == "Base.Plasticbag" then
            found = item
        end
    end)
    return found
end

local function findPapers(player)
    local found = nil
    TT.eachCarriedItem(player, function(item)
        if not found and item:getFullType() == TT.PAPERS then
            found = item
        end
    end)
    return found
end

local function onFillInventoryContextMenu(playerIndex, context, items)
    local player = getSpecificPlayer(playerIndex)
    if not player then return end
    local actual = items
    if items and items[1] and items[1].items then
        actual = items[1].items
    end
    local item = actual and actual[1] or nil
    if not item or not TT.isProduct(item) then
        return
    end
    local kind = TT.productKind(item)
    if kind == "fresh" then
        context:addOption("Dry Bud", items, function()
            ISTimedActionQueue.add(TTAction:new(player, "Dry", { itemId = item:getID() }, 100))
        end)
    end
    if kind == "dried" or kind == "mixed" then
        context:addOption("Mix Bud", items, function()
            TTMixUI.open(player, item)
        end)
        context:addOption("Bag Bud", items, function()
            local bag = findBag(player)
            if not bag then
                notice("Need a plastic bag.", "bad")
                return
            end
            ISTimedActionQueue.add(TTAction:new(player, "Bag", { itemId = item:getID(), bagId = bag:getID() }, 60))
        end)
    end
    if kind == "dried" or kind == "mixed" or kind == "bagged" then
        context:addOption("Roll Joint", items, function()
            local papers = findPapers(player)
            if not papers then
                notice("Need rolling papers.", "bad")
                return
            end
            ISTimedActionQueue.add(TTAction:new(player, "Roll", { itemId = item:getID(), paperId = papers:getID() }, 80))
        end)
        context:addOption("Press Brick", items, function()
            ISTimedActionQueue.add(TTAction:new(player, "Brick", {}, 120))
        end)
    end
end

local function onServerCommand(module, command, args)
    if module ~= TT.MODULE then
        return
    end
    local player = localPlayer()
    if command == "Notice" or command == "NoticeAll" then
        notice(args and args.text, args and args.kind)
    elseif command == "OpenShop" and player then
        TTShopUI.open(player, args)
    elseif command == "ShopRefresh" and TTShopUI.instance then
        TTShopUI.instance:refresh(args)
    elseif command == "OpenMarket" and player then
        TTMarketUI.open(player, args)
    elseif command == "MarketRefresh" and TTMarketUI.instance then
        TTMarketUI.instance:refresh(args)
    end
end

local function onCreatePlayer()
    local player = localPlayer()
    if player then
        sendClientCommand(player, TT.MODULE, "RequestStatus", {})
    end
end

local function playerIsAdmin()
    if isAdmin and isAdmin() then
        return true
    end
    if getAccessLevel and string.lower(tostring(getAccessLevel() or "")) == "admin" then
        return true
    end
    return false
end

local function plantFromWorld(worldobjects)
    if not worldobjects or not CFarmingSystem or not CFarmingSystem.instance then
        return nil
    end
    for _, obj in ipairs(worldobjects) do
        local square = obj and obj.getSquare and obj:getSquare() or nil
        local plant = square and CFarmingSystem.instance:getLuaObjectOnSquare(square) or nil
        if plant and TT.strainByCrop(plant.typeOfSeed) then
            return plant
        end
    end
    return nil
end

local function onFillWorldObjectContextMenu(playerIndex, context, worldobjects, test)
    if not playerIsAdmin() then
        return
    end
    local plant = plantFromWorld(worldobjects)
    if not plant then
        return
    end
    if test then
        return ISWorldObjectContextMenu.setTest()
    end
    local player = getSpecificPlayer(playerIndex)
    local root = context:addOption("Toke'n Time", worldobjects, nil)
    local sub = ISContextMenu:getNew(context)
    context:addSubMenu(root, sub)
    local coords = { x = plant.x, y = plant.y, z = plant.z }
    sub:addOption("Grow to harvest", player, function()
        sendClientCommand(player, TT.MODULE, "AdminGrow", { x = coords.x, y = coords.y, z = coords.z, toHarvest = true })
    end)
    sub:addOption("Grow next stage", player, function()
        sendClientCommand(player, TT.MODULE, "AdminGrow", { x = coords.x, y = coords.y, z = coords.z, toHarvest = false })
    end)
    sub:addOption("Water and tend", player, function()
        sendClientCommand(player, TT.MODULE, "AdminTend", { x = coords.x, y = coords.y, z = coords.z })
    end)
    sub:addOption("Grow nearby plants", player, function()
        sendClientCommand(player, TT.MODULE, "AdminGrow", { nearby = true, toHarvest = true })
    end)
    sub:addOption("Tend nearby plants", player, function()
        sendClientCommand(player, TT.MODULE, "AdminTend", { nearby = true })
    end)
end

Events.OnFillInventoryObjectContextMenu.Add(onFillInventoryContextMenu)
Events.OnFillWorldObjectContextMenu.Add(onFillWorldObjectContextMenu)
Events.OnServerCommand.Add(onServerCommand)
Events.OnCreatePlayer.Add(onCreatePlayer)
