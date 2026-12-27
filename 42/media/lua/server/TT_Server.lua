if isClient() then return end

require "TT_Config"
require "TT_Product"
require "TT_Farming"
require "TT_Smoke"
require "TT_FarmingServer"
require "TT_QM"
pcall(function() require "WQ_Config" end)

local MARKET_KEY = "TokenTimeMarket"

local function market()
    local md = ModData.getOrCreate(MARKET_KEY)
    md.listings = md.listings or {}
    md.nextId = md.nextId or 1
    md.hold = md.hold or {}
    md.credit = md.credit or {}
    return md
end

local function transmitMarket()
    if ModData.transmit then
        ModData.transmit(MARKET_KEY)
    end
end

local function tell(player, text, kind)
    if player then
        sendServerCommand(player, TT.MODULE, "Notice", { text = text, kind = kind or "info" })
    end
end

local function usernameOf(player)
    if player.getUsername then
        return player:getUsername()
    end
    return player:getDisplayName()
end

local function dist2(ax, ay, bx, by)
    local dx = ax - bx
    local dy = ay - by
    return dx * dx + dy * dy
end

local function qmStore()
    if not ModData.get then
        return nil
    end
    return ModData.get("WanderingQuartermasters")
end

local function weedVisitNear(player)
    local store = qmStore()
    if not store or not player then
        return nil, nil
    end
    local slots = store.merchants or { store }
    for _, slot in ipairs(slots) do
        if slot and slot.kind == "weed" and slot.phase == "active" then
            local vehicle = slot.vehicleId and getVehicleById(slot.vehicleId) or nil
            if not vehicle and slot.x and slot.y then
                local sq = getSquare(slot.x, slot.y, 0)
                vehicle = sq and sq.getVehicleContainer and sq:getVehicleContainer() or nil
            end
            if vehicle and player.getVehicle and player:getVehicle() == vehicle then
                return slot, vehicle
            end
        end
    end
    return nil, nil
end

local function playerNearMerchant(player)
    local slot = weedVisitNear(player)
    return slot ~= nil
end

local function merchantTitle(player)
    if WQ and WQ.displayName then
        return WQ.displayName("weed", WQ.knowsMerchant and WQ.knowsMerchant(player, "weed"))
    end
    return "Seed Van"
end

local function shopSnapshot(player)
    local settings = TT.getSettings()
    local seeds = {}
    for _, strain in ipairs(TT.Strains) do
        table.insert(seeds, { id = strain.id, name = strain.name, seed = strain.seed, cost = settings.seedPrice, kind = "seed" })
    end
    table.insert(seeds, { id = "papers", name = "Rolling Papers", cost = settings.papersPrice, kind = "papers" })
    local bricks = {}
    TT.eachCarriedItem(player, function(item)
        if TT.productKind(item) == "brick" then
            table.insert(bricks, {
                id = item:getID(),
                label = TT.labelFor(item),
                value = TT.brickOffer(item, "weed"),
            })
        end
    end)
    return {
        title = merchantTitle(player),
        cash = TT.cashOnHand(player),
        seeds = seeds,
        bricks = bricks,
        seedPrice = settings.seedPrice,
    }
end

local function marketSnapshot(player)
    local md = market()
    local listings = {}
    for _, listing in ipairs(md.listings) do
        table.insert(listings, listing)
    end
    local pack = {}
    TT.eachCarriedItem(player, function(item)
        if TT.isProduct(item) and TT.productKind(item) ~= "fresh" then
            table.insert(pack, { id = item:getID(), label = TT.labelFor(item) })
        end
    end)
    local user = usernameOf(player)
    return {
        title = merchantTitle(player),
        cash = TT.cashOnHand(player),
        listings = listings,
        pack = pack,
        credit = tonumber(md.credit[user]) or 0,
        hold = md.hold[user] or {},
        user = user,
    }
end

local function deliverHold(player)
    local md = market()
    local user = usernameOf(player)
    local held = md.hold[user]
    if held then
        for i = 1, #held do
            TT.giveProduct(player, held[i].fullType, held[i])
        end
        md.hold[user] = {}
    end
    local credit = tonumber(md.credit[user]) or 0
    if credit > 0 then
        TT.giveCash(player, credit)
        md.credit[user] = 0
    end
    transmitMarket()
end

local function returnListings()
    local md = market()
    local changed = false
    for i = #md.listings, 1, -1 do
        local listing = md.listings[i]
        local seller = listing and listing.seller
        if seller then
            md.hold[seller] = md.hold[seller] or {}
            table.insert(md.hold[seller], listing)
            table.remove(md.listings, i)
            changed = true
        end
    end
    if changed then
        transmitMarket()
    end
end

local function openWeedShop(player)
    returnListings()
    deliverHold(player)
    sendServerCommand(player, TT.MODULE, "OpenShop", shopSnapshot(player))
end

if WQ then
    WQ.KindTalk = WQ.KindTalk or {}
    WQ.KindTalk.weed = function(player, vehicle, st)
        openWeedShop(player)
    end
end

local Commands = {}

function Commands.RequestStatus(player)
    deliverHold(player)
end

function Commands.Talk(player)
    if not playerNearMerchant(player) then
        tell(player, "Get in the weed merchant van and press F.", "bad")
        return
    end
    openWeedShop(player)
end

function Commands.BuySeed(player, args)
    if not playerNearMerchant(player) then
        tell(player, "The weed merchant is not open.", "bad")
        return
    end
    local strain = TT.strainById(args and args.id)
    if not strain then
        tell(player, "They do not sell that.", "bad")
        return
    end
    local cost = TT.getSettings().seedPrice
    if not TT.takeCash(player, cost) then
        tell(player, "Not enough cash.", "bad")
        return
    end
    local inv = player:getInventory()
    local added = inv:AddItem(strain.seed)
    if added and sendAddItemToContainer then
        sendAddItemToContainer(inv, added)
    end
    tell(player, string.format("Bought %s seeds for $%d.", strain.name, cost), "good")
    sendServerCommand(player, TT.MODULE, "ShopRefresh", shopSnapshot(player))
end

function Commands.BuyPapers(player, args)
    if not playerNearMerchant(player) then
        tell(player, "The weed merchant is not open.", "bad")
        return
    end
    local cost = TT.getSettings().papersPrice
    if not TT.takeCash(player, cost) then
        tell(player, "Not enough cash.", "bad")
        return
    end
    local inv = player:getInventory()
    local added = inv:AddItem(TT.PAPERS)
    if added and sendAddItemToContainer then
        sendAddItemToContainer(inv, added)
    end
    tell(player, string.format("Bought rolling papers for $%d.", cost), "good")
    sendServerCommand(player, TT.MODULE, "ShopRefresh", shopSnapshot(player))
end

function Commands.SellBrick(player, args)
    if not playerNearMerchant(player) then
        tell(player, "The weed merchant is not open.", "bad")
        return
    end
    local item = TT.findItemById(player, args and args.id)
    if not item or TT.productKind(item) ~= "brick" then
        tell(player, "They only buy bricks.", "bad")
        return
    end
    local value = TT.brickOffer(item, "weed")
    TT.removeCarried(player, item)
    TT.giveCash(player, value)
    tell(player, string.format("Sold a brick for $%d.", value), "good")
    sendServerCommand(player, TT.MODULE, "ShopRefresh", shopSnapshot(player))
end

function Commands.OpenMarket(player)
    returnListings()
    deliverHold(player)
    tell(player, "The seed van buys bricks. Listed goods were returned.", "info")
end

function Commands.ListItem(player, args)
    tell(player, "The seed van buys bricks. It does not list goods.", "bad")
end

function Commands.BuyListing(player, args)
    tell(player, "The seed van buys bricks. It does not run a market.", "bad")
end

function Commands.Dry(player, args)
    local item = TT.findItemById(player, args and args.itemId)
    if not item or TT.productKind(item) ~= "fresh" then
        tell(player, "That bud is not ready to dry.", "bad")
        return
    end
    local saved = TT.productData(item)
    if TT.nearDryingRack(player) and TT.qualityRank(saved.quality) < 4 then
        local ranks = { "Poor", "Standard", "Premium", "Heavenly" }
        saved.quality = ranks[TT.qualityRank(saved.quality) + 1]
    end
    TT.removeCarried(player, item)
    TT.giveProduct(player, "TokenTime.DriedBud", saved)
    tell(player, "The bud is dry.", "good")
end

function Commands.Mix(player, args)
    local bud = TT.findItemById(player, args and args.itemId)
    local ingredientItem = TT.findItemById(player, args and args.ingredientId)
    if not bud or (TT.productKind(bud) ~= "dried" and TT.productKind(bud) ~= "mixed") then
        tell(player, "Mix dried or already mixed bud.", "bad")
        return
    end
    if not TT.hasMortar(player) and not TT.nearMixer(player) then
        tell(player, "Need a mortar and pestle, or a mortar grinder nearby.", "bad")
        return
    end
    local ingredient = TT.ingredientByItem(ingredientItem)
    if not ingredient then
        tell(player, "That is not a mix ingredient.", "bad")
        return
    end
    local saved = TT.productData(bud)
    saved.profiles = TT.applyMix(saved.profiles, ingredient)
    saved.mixed = true
    if not TT.consumeIngredient(player, ingredientItem, ingredient) then
        tell(player, "Could not use that ingredient.", "bad")
        return
    end
    TT.removeCarried(player, bud)
    TT.giveProduct(player, "TokenTime.MixedBud", saved)
    tell(player, "Mixed " .. ingredient.name .. " into the bud.", "good")
end

function Commands.Bag(player, args)
    local bud = TT.findItemById(player, args and args.itemId)
    local bag = TT.findItemById(player, args and args.bagId)
    if not bud or (TT.productKind(bud) ~= "dried" and TT.productKind(bud) ~= "mixed") then
        tell(player, "Bag dried or mixed bud.", "bad")
        return
    end
    if not bag or bag:getFullType() ~= "Base.Plasticbag" then
        tell(player, "Need a plastic bag.", "bad")
        return
    end
    local saved = TT.productData(bud)
    TT.removeCarried(player, bud)
    TT.removeCarried(player, bag)
    TT.giveProduct(player, "TokenTime.BaggedBud", saved)
    tell(player, "Bagged the bud.", "good")
end

function Commands.Brick(player, args)
    local settings = TT.getSettings()
    local needed = settings.brickSize
    local portions = {}
    local mixed = false
    local strain = nil
    local qualityRank = 4
    local profiles = {}
    TT.eachCarriedItem(player, function(item)
        local kind = TT.productKind(item)
        if #portions < needed and (kind == "dried" or kind == "mixed" or kind == "bagged") then
            table.insert(portions, item)
        end
    end)
    if #portions < needed then
        tell(player, "Need " .. tostring(needed) .. " dried, mixed, or bagged portions.", "bad")
        return
    end
    local twine = nil
    TT.eachCarriedItem(player, function(item)
        if not twine and item:getFullType() == "Base.Twine" then
            twine = item
        end
    end)
    if not twine then
        tell(player, "Need twine to press a brick.", "bad")
        return
    end
    for i = 1, #portions do
        local data = TT.productData(portions[i])
        strain = strain or data.strain
        if data.strain ~= strain then
            tell(player, "A brick needs one strain.", "bad")
            return
        end
        qualityRank = math.min(qualityRank, TT.qualityRank(data.quality))
        if data.mixed or (data.profiles and #data.profiles > 0) then
            mixed = true
            for p = 1, #data.profiles do
                if not TT.hasProfile(profiles, data.profiles[p]) and #profiles < 4 then
                    table.insert(profiles, data.profiles[p])
                end
            end
        end
    end
    local ranks = { "Poor", "Standard", "Premium", "Heavenly" }
    for i = 1, #portions do
        TT.removeCarried(player, portions[i])
    end
    if twine.Use then
        twine:Use()
        if twine.getUsedDelta and twine:getUsedDelta() <= 0 then
            TT.removeCarried(player, twine)
        end
    else
        TT.removeCarried(player, twine)
    end
    TT.giveProduct(player, "TokenTime.Brick", {
        strain = strain,
        quality = ranks[qualityRank],
        profiles = profiles,
        portions = needed,
        mixed = mixed,
    })
    tell(player, "Pressed a brick.", "good")
end

function Commands.Roll(player, args)
    local bud = TT.findItemById(player, args and args.itemId)
    local papers = TT.findItemById(player, args and args.paperId)
    local kind = bud and TT.productKind(bud) or nil
    if not bud or (kind ~= "dried" and kind ~= "mixed" and kind ~= "bagged") then
        tell(player, "Roll dried, mixed, or bagged bud.", "bad")
        return
    end
    if not papers or papers:getFullType() ~= "Base.CigaretteRollingPapers" then
        tell(player, "Need rolling papers.", "bad")
        return
    end
    local saved = TT.productData(bud)
    if papers.Use then
        papers:Use()
        if papers.getUsedDelta and papers:getUsedDelta() <= 0 then
            TT.removeCarried(player, papers)
        end
    else
        TT.removeCarried(player, papers)
    end
    TT.removeCarried(player, bud)
    TT.giveProduct(player, "TokenTime.Joint", saved)
    local strain = TT.strainById(saved.strain)
    tell(player, "Rolled a " .. ((strain and strain.name) or "joint") .. " joint.", "good")
end

local function isAdminPlayer(player)
    if not player or not player.getAccessLevel then
        return false
    end
    return string.lower(tostring(player:getAccessLevel() or "")) == "admin"
end

local function adminPlant(player, args)
    if not isAdminPlayer(player) then
        tell(player, "Admin only.", "bad")
        return nil
    end
    local x = tonumber(args and args.x)
    local y = tonumber(args and args.y)
    local z = tonumber(args and args.z) or 0
    if not x or not y or not SFarmingSystem or not SFarmingSystem.instance then
        tell(player, "No plant there.", "bad")
        return nil
    end
    local plant = SFarmingSystem.instance:getLuaObjectAt(x, y, z)
    if not TT.isTokenPlant(plant) then
        tell(player, "That is not a Toke'n Time plant.", "bad")
        return nil
    end
    return plant
end

function Commands.AdminTend(player, args)
    if args and args.nearby then
        if not isAdminPlayer(player) then
            tell(player, "Admin only.", "bad")
            return
        end
        local tended = 0
        TT.eachTokenPlantNear(player:getX(), player:getY(), player:getZ(), 12, function(plant)
            if TT.tendPlant(plant) then
                tended = tended + 1
            end
        end)
        tell(player, "Watered and tended " .. tostring(tended) .. " plants.", "good")
        return
    end
    local plant = adminPlant(player, args)
    if not plant then
        return
    end
    if TT.tendPlant(plant) then
        tell(player, "Watered and tended the plant.", "good")
    else
        tell(player, "That plant cannot be tended.", "bad")
    end
end

function Commands.AdminGrow(player, args)
    local toHarvest = not args or args.toHarvest ~= false
    if args and args.nearby then
        if not isAdminPlayer(player) then
            tell(player, "Admin only.", "bad")
            return
        end
        local grown = 0
        TT.eachTokenPlantNear(player:getX(), player:getY(), player:getZ(), 12, function(plant)
            if TT.growPlant(plant, toHarvest) then
                grown = grown + 1
            end
        end)
        tell(player, "Sped up " .. tostring(grown) .. " plants.", "good")
        return
    end
    local plant = adminPlant(player, args)
    if not plant then
        return
    end
    if TT.growPlant(plant, toHarvest) then
        if plant.hasVegetable then
            tell(player, "The plant is ready to harvest.", "good")
        else
            tell(player, "Grew the plant one stage.", "good")
        end
    else
        tell(player, "That plant cannot grow.", "bad")
    end
end

local function onClientCommand(module, command, player, args)
    if module ~= TT.MODULE then
        return
    end
    if Commands[command] then
        Commands[command](player, args or {})
    end
end

Events.OnClientCommand.Add(onClientCommand)
Events.OnInitGlobalModData.Add(function()
    market()
    returnListings()
end)
