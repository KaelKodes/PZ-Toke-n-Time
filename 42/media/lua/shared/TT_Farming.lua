require "TT_Config"

local HEMP_SPRITES = {
    "vegetation_farming_01b_16",
    "vegetation_farming_01b_17",
    "vegetation_farming_01b_18",
    "vegetation_farming_01b_19",
    "vegetation_farming_01b_20",
    "vegetation_farming_01b_21",
    "vegetation_farming_01b_22",
    "vegetation_farming_01b_23",
}

local HEMP_UNHEALTHY = {
    "vegetation_farming_unhealthy_01b_16",
    "vegetation_farming_unhealthy_01b_17",
    "vegetation_farming_unhealthy_01b_18",
    "vegetation_farming_unhealthy_01b_19",
    "vegetation_farming_unhealthy_01b_20",
    "vegetation_farming_unhealthy_01b_21",
    "vegetation_farming_unhealthy_01b_22",
    "vegetation_farming_unhealthy_01b_23",
}

local HEMP_DYING = {
    "vegetation_farming_dying_01b_16",
    "vegetation_farming_dying_01b_17",
    "vegetation_farming_dying_01b_18",
    "vegetation_farming_dying_01b_19",
    "vegetation_farming_dying_01b_20",
    "vegetation_farming_dying_01b_21",
    "vegetation_farming_dying_01b_22",
    "vegetation_farming_dying_01b_23",
}

local HEMP_DEAD = {
    "vegetation_farming_dead_01b_16",
    "vegetation_farming_dead_01b_17",
    "vegetation_farming_dead_01b_18",
    "vegetation_farming_dead_01b_19",
    "vegetation_farming_dead_01b_20",
    "vegetation_farming_dead_01b_21",
    "vegetation_farming_dead_01b_22",
    "vegetation_farming_dead_01b_23",
}

local HEMP_TRAMPLED = {
    "vegetation_farming_trampled_01b_16",
    "vegetation_farming_trampled_01b_17",
    "vegetation_farming_trampled_01b_18",
    "vegetation_farming_trampled_01b_19",
    "vegetation_farming_trampled_01b_20",
    "vegetation_farming_trampled_01b_21",
    "vegetation_farming_trampled_01b_22",
    "vegetation_farming_trampled_01b_23",
}

local nameWrapped = false

local function copyList(src)
    local out = {}
    for i = 1, #src do
        out[i] = src[i]
    end
    return out
end

local function farmingReady()
    return farming_vegetableconf
        and farming_vegetableconf.props
        and farming_vegetableconf.sprite
        and farming_vegetableconf.unhealthySprite
        and farming_vegetableconf.dyingSprite
        and farming_vegetableconf.deadSprite
        and farming_vegetableconf.trampledSprite
        and farming_vegetableconf.getObjectName
        and farming_vegetableconf.getObjectPhase
end

local function ensureFarmingLoaded()
    if farmingReady() then
        return true
    end
    pcall(function() require "Farming/farming_vegetableconf" end)
    pcall(function() require "Farming/farming_vegetableconf_vegetables" end)
    pcall(function() require "Farming/farming_vegetableconf_vegetables_sprites" end)
    pcall(function() require "Farming/farming_vegetableconf_herbs" end)
    pcall(function() require "Farming/farming_vegetableconf_herbs_sprites" end)
    return farmingReady()
end

local function registerStrain(strain)
    local growHours = TT.getSettings().growHours
    farming_vegetableconf.props[strain.crop] = {
        icon = "Item_IndustrialHemp",
        texture = "vegetation_farming_01b_22",
        waterLvl = 70,
        waterNeeded = 70,
        timeToGrow = growHours,
        minVeg = 3,
        maxVeg = 5,
        minVegAutorized = 6,
        maxVegAutorized = 8,
        vegetableName = "TokenTime.FreshBud",
        seedName = strain.seed,
        seedTypes = { strain.seed },
        harvestLevel = 6,
        mature = 5,
        fullGrown = 7,
        isHouseplant = true,
        sowMonth = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 },
        bestMonth = { 5, 6, 7, 8 },
        badMonth = {},
        riskMonth = {},
        harvestPosition = "High",
        seedPerVeg = 0.4,
    }
    farming_vegetableconf.sprite[strain.crop] = copyList(HEMP_SPRITES)
    farming_vegetableconf.unhealthySprite[strain.crop] = copyList(HEMP_UNHEALTHY)
    farming_vegetableconf.dyingSprite[strain.crop] = copyList(HEMP_DYING)
    farming_vegetableconf.deadSprite[strain.crop] = copyList(HEMP_DEAD)
    farming_vegetableconf.trampledSprite[strain.crop] = copyList(HEMP_TRAMPLED)
end

local function wrapObjectName()
    if nameWrapped or not farmingReady() then
        return
    end
    local oldObjectName = farming_vegetableconf.getObjectName
    farming_vegetableconf.getObjectName = function(plant)
        local strain = plant and TT.strainByCrop(plant.typeOfSeed)
        if not strain then
            return oldObjectName(plant)
        end
        if plant.state == "plow" then
            return getText("Farming_Plowed_Land")
        end
        if plant.state == "destroyed" then
            return "Destroyed " .. strain.name
        end
        if plant.state == "dead" then
            return "Dead " .. strain.name
        end
        if plant.state == "rotten" then
            return "Rotten " .. strain.name
        end
        if plant.state == "harvested" then
            return "Harvested " .. strain.name
        end
        local phase = farming_vegetableconf.getObjectPhase(plant)
        if plant.hasVegetable then
            return "Ready to harvest " .. strain.name
        end
        return tostring(phase) .. " " .. strain.name
    end
    nameWrapped = true
end

local function registerAll()
    if not ensureFarmingLoaded() then
        return
    end
    for _, strain in ipairs(TT.Strains) do
        registerStrain(strain)
    end
    wrapObjectName()
end

if Events then
    if Events.OnGameBoot then
        Events.OnGameBoot.Add(registerAll)
    end
    if Events.OnInitGlobalModData then
        Events.OnInitGlobalModData.Add(registerAll)
    end
    if Events.OnGameStart then
        Events.OnGameStart.Add(registerAll)
    end
    if Events.OnServerStarted then
        Events.OnServerStarted.Add(registerAll)
    end
end
