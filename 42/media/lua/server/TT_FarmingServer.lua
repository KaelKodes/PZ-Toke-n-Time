if isClient() then return end

require "TT_Config"
require "TT_Product"
require "TT_Farming"
require "Farming/SFarmingSystem"

local function stampHarvest(player, strain, health)
    if not player or not strain then
        return
    end
    local quality = TT.qualityFromHealth(health)
    TT.eachCarriedItem(player, function(item)
        if item:getFullType() == "TokenTime.FreshBud" then
            local md = item:getModData()
            if not md.ttStrain then
                TT.applyProduct(item, {
                    strain = strain.id,
                    quality = quality,
                    profiles = {},
                    portions = 1,
                    mixed = false,
                })
            end
        elseif TT.strainBySeed(item:getFullType()) then
            -- harvested seeds already have the right type
        end
    end)
end

local oldHarvest = SFarmingSystem.harvest
function SFarmingSystem:harvest(luaObject, player)
    local strain = luaObject and TT.strainByCrop(luaObject.typeOfSeed) or nil
    local health = luaObject and luaObject.health or 50
    oldHarvest(self, luaObject, player)
    if strain then
        stampHarvest(player, strain, health)
    end
end

local function addLoot(listName, itemType, weight)
    local bucket = ProceduralDistributions and ProceduralDistributions.list and ProceduralDistributions.list[listName]
    if not bucket or not bucket.items then
        return
    end
    table.insert(bucket.items, itemType)
    table.insert(bucket.items, weight)
end

local function addSeedsToLoot()
    for _, strain in ipairs(TT.Strains) do
        addLoot("GardenStoreMisc", strain.seed, 0.4)
        addLoot("GigamartFarming", strain.seed, 0.2)
        addLoot("CrateFarming", strain.seed, 0.3)
    end
end

Events.OnPreDistributionMerge.Add(addSeedsToLoot)

local function refreshPlant(plant)
    if not plant then
        return
    end
    plant:setObjectName(farming_vegetableconf.getObjectName(plant))
    local sprite = farming_vegetableconf.getSpriteName(plant)
    if sprite then
        plant:setSpriteName(sprite)
    end
    plant:checkStat()
    plant:saveData()
end

local function isWeedObject(plant, object)
    if not object or object == plant:getIsoObject() then
        return false
    end
    if object.getType and IsoObjectType and object:getType() == IsoObjectType.tree then
        return false
    end
    if object.hasProperty and (object:hasProperty(IsoFlagType.canBeRemoved) or object:hasProperty(IsoFlagType.canBeCut)) then
        return true
    end
    local sprite = object.getSpriteName and object:getSpriteName() or ""
    return sprite ~= "" and luautils and luautils.stringStarts and luautils.stringStarts(sprite, "blends_grassoverlays")
end

local function clearWeeds(plant)
    local square = plant.getSquare and plant:getSquare() or nil
    if not square then
        plant.hasWeeds = false
        return
    end
    local objects = square:getObjects()
    if objects then
        for i = objects:size() - 1, 0, -1 do
            local object = objects:get(i)
            if isWeedObject(plant, object) then
                square:transmitRemoveItemFromSquare(object)
            end
        end
    end
    plant.hasWeeds = SFarmingSystem.instance and SFarmingSystem.instance:hasWeeds(square) or false
end

function TT.isTokenPlant(plant)
    return plant and TT.strainByCrop(plant.typeOfSeed) ~= nil
end

function TT.tendPlant(plant)
    if not TT.isTokenPlant(plant) or not plant.isAlive or not plant:isAlive() or plant.state == "plow" then
        return false
    end
    plant.waterLvl = 100
    plant.lastWaterHour = SFarmingSystem.instance and SFarmingSystem.instance.hoursElapsed or plant.lastWaterHour
    plant.mildewLvl = 0
    plant.aphidLvl = 0
    plant.fliesLvl = 0
    plant.slugsLvl = 0
    plant.health = 100
    local square = plant.getSquare and plant:getSquare() or nil
    if square and square.setHasFlies then
        square:setHasFlies(false)
    end
    clearWeeds(plant)
    refreshPlant(plant)
    return true
end

function TT.growPlant(plant, toHarvest)
    if not TT.tendPlant(plant) or plant.state ~= "seeded" then
        return false
    end
    if plant.hasVegetable then
        return true
    end
    local steps = 0
    while plant:isAlive() and plant.state == "seeded" and not plant.hasVegetable and steps < 12 do
        SFarmingSystem.instance:growPlant(plant, nil, true)
        refreshPlant(plant)
        steps = steps + 1
        if not toHarvest then
            break
        end
    end
    TT.tendPlant(plant)
    return plant.hasVegetable or steps > 0
end

function TT.eachTokenPlantNear(x, y, z, radius, fn)
    local system = SFarmingSystem.instance
    if not system or not fn then
        return 0
    end
    local count = 0
    local radius2 = (radius or 0) * (radius or 0)
    for i = 1, system:getLuaObjectCount() do
        local plant = system:getLuaObjectByIndex(i)
        if TT.isTokenPlant(plant) and plant.z == z then
            local dx = (plant.x or 0) - x
            local dy = (plant.y or 0) - y
            if (dx * dx + dy * dy) <= radius2 then
                fn(plant)
                count = count + 1
            end
        end
    end
    return count
end
