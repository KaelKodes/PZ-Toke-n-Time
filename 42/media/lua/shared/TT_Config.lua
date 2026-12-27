TT = TT or {}

TT.MODULE = "TokenTime"
TT.MONEY = "Base.Money"
TT.MONEY_BUNDLE = "Base.MoneyBundle"
TT.MONEY_BUNDLE_VALUE = 100
TT.PAPERS = "Base.CigaretteRollingPapers"
TT.MERCHANT_SCRIPT = "Base.VanGardenGods"

TT.Strains = {
    {
        id = "SourDiesel",
        crop = "TT_SourDiesel",
        name = "Sour Diesel",
        seed = "TokenTime.SourDieselSeed",
        silhouette = "tall",
    },
    {
        id = "NorthernLights",
        crop = "TT_NorthernLights",
        name = "Northern Lights",
        seed = "TokenTime.NorthernLightsSeed",
        silhouette = "bushy",
    },
    {
        id = "Skunk",
        crop = "TT_Skunk",
        name = "Skunk",
        seed = "TokenTime.SkunkSeed",
        silhouette = "dark",
    },
    {
        id = "GranddaddyPurple",
        crop = "TT_GranddaddyPurple",
        name = "Granddaddy Purple",
        seed = "TokenTime.GranddaddyPurpleSeed",
        silhouette = "purple",
    },
}

TT.ProductTypes = {
    ["TokenTime.FreshBud"] = "fresh",
    ["TokenTime.DriedBud"] = "dried",
    ["TokenTime.MixedBud"] = "mixed",
    ["TokenTime.BaggedBud"] = "bagged",
    ["TokenTime.Brick"] = "brick",
    ["TokenTime.Joint"] = "joint",
}

-- Starter joint effects. Tweak these numbers later.
-- calm and fatigue are points on a 0-100 scale. pain, boredom, and unhappiness already use 0-100.
-- calm lowers stress. pain lowers pain. fatigue above 0 makes you sleepier.
TT.JointEffects = {
    SourDiesel = { calm = 8, pain = 10, fatigue = -6, boredom = -4 },
    NorthernLights = { calm = 16, pain = 12, fatigue = 10 },
    Skunk = { calm = 10, pain = 16, unhappiness = -4 },
    GranddaddyPurple = { calm = 12, pain = 24, fatigue = 6 },
}

TT.ProfileEffects = {
    Quiet = { calm = 4, pain = 4 },
    Alert = { fatigue = -4 },
    Heavy = { fatigue = 4 },
    Focused = { fatigue = -2, boredom = -2 },
}

TT.Ingredients = {
    { id = "cucumber", item = "Base.Cucumber", name = "Cucumber", profile = "Alert", rewrites = { Toxic = "Alert", Foggy = "Quiet" } },
    { id = "banana", item = "Base.Banana", name = "Banana", profile = "Heavy", rewrites = { Alert = "Focused", Quiet = "Heavy" } },
    { id = "painkillers", item = "Base.Pills", name = "Painkillers", profile = "Quiet", drain = true, rewrites = { Alert = "Quiet", Spicy = "Bright" } },
    { id = "donut", item = "Base.DoughnutPlain", name = "Donut", profile = "Hungry", rewrites = { Heavy = "Hungry", Focused = "Bright" } },
    { id = "beta", item = "Base.PillsBeta", name = "Beta Blockers", profile = "Bright", drain = true, rewrites = { Wired = "Quiet", Sedating = "Bright" } },
    { id = "toothpaste", item = "Base.Toothpaste", name = "Toothpaste", profile = "Sharp", rewrites = { Hungry = "Sharp", Heavy = "Quiet" } },
    { id = "sleep", item = "Base.PillsSleepingTablets", name = "Sleeping Pills", profile = "Sedating", drain = true, rewrites = { Wired = "Hungry", Alert = "Sedating" } },
    { id = "petrol", item = "Base.PetrolCan", name = "Gasoline", profile = "Toxic", fluid = "Petrol", fluidAmount = 0.2, rewrites = { Alert = "Bright", Heavy = "Toxic", Quiet = "Sharp" } },
    { id = "cola", item = "Base.Pop2", name = "Cola", profile = "Wired", rewrites = { Sedating = "Hungry", Focused = "Wired" } },
    { id = "oil", item = "Base.OilVegetable", name = "Vegetable Oil", profile = "Slick", rewrites = { Alert = "Hungry", Foggy = "Toxic" } },
    { id = "beans", item = "Base.TinnedBeans", name = "Canned Beans", profile = "Foggy", rewrites = { Sharp = "Foggy", Focused = "Alert" } },
    { id = "jalapeno", item = "Base.PepperJalapeno", name = "Jalapeno", profile = "Spicy", rewrites = { Hungry = "Toxic", Quiet = "Bright" } },
    { id = "battery", item = "Base.Battery", name = "Battery", profile = "Charged", rewrites = { Foggy = "Charged", Heavy = "Wired" } },
    { id = "disinfectant", item = "Base.Disinfectant", name = "Disinfectant", profile = "Clean", fluid = nil, rewrites = { Toxic = "Quiet", Slick = "Clean" } },
    { id = "caffeine", item = "Base.PillsVitamins", name = "Caffeine Pills", profile = "Focused", drain = true, rewrites = { Foggy = "Alert", Sedating = "Heavy" } },
    { id = "lard", item = "Base.Lard", name = "Lard", profile = "Long", rewrites = { Heavy = "Clean", Focused = "Charged" } },
}

TT.Sites = {
    { town = "Riverside", farm = "Ivan Road beside the east field", x = 7013, y = 5605 },
    { town = "Rosewood", farm = "Flaherty Road beside the north field", x = 8112, y = 10498 },
    { town = "West Point", farm = "Skullcrack Road beside the southwest field", x = 10500, y = 7777 },
    { town = "Muldraugh", farm = "Buck Road beside the west field", x = 9440, y = 9785 },
    { town = "March Ridge", farm = "Laydown Road beside the west field", x = 9027, y = 12136 },
    { town = "Fallas Lake", farm = "Old Logging Road beside the south field", x = 8038, y = 9508 },
    { town = "Ekron", farm = "Smith Road beside the south field", x = 1014, y = 9792 },
    { town = "Irvington", farm = "Straight Road beside the west field", x = 1568, y = 14474 },
    { town = "Echo Creek", farm = "Freedom Road beside the south field", x = 3056, y = 9899 },
    { town = "Brandenburg", farm = "Windsor Road beside the south field", x = 1572, y = 6790 },
}

local function sandboxInt(name, fallback)
    local root = SandboxVars and SandboxVars.TokenTime
    if root and root[name] ~= nil then
        return tonumber(root[name]) or fallback
    end
    return fallback
end

function TT.getSettings()
    local intervalMin = sandboxInt("IntervalMinMinutes", 40)
    local intervalMax = sandboxInt("IntervalMaxMinutes", 55)
    if intervalMax < intervalMin then
        intervalMax = intervalMin
    end
    return {
        firstDelayMinutes = sandboxInt("FirstDelayMinutes", 3),
        warningMinutes = sandboxInt("WarningMinutes", 5),
        stayMinutes = sandboxInt("StayMinutes", 20),
        intervalMinMinutes = intervalMin,
        intervalMaxMinutes = intervalMax,
        talkRange = sandboxInt("TalkRange", 5),
        growHours = sandboxInt("GrowHours", 24),
        brickSize = sandboxInt("BrickSize", 10),
        seedPrice = sandboxInt("SeedPrice", 12),
        papersPrice = sandboxInt("PapersPrice", 5),
        brickPrice = sandboxInt("BrickPrice", 40),
    }
end

function TT.nowMs()
    if getTimestampMs then
        return getTimestampMs()
    end
    return (os.time() or 0) * 1000
end

function TT.minutesToMs(minutes)
    return math.floor((tonumber(minutes) or 0) * 60 * 1000)
end

function TT.strainByCrop(crop)
    for _, strain in ipairs(TT.Strains) do
        if strain.crop == crop then
            return strain
        end
    end
    return nil
end

function TT.strainById(id)
    for _, strain in ipairs(TT.Strains) do
        if strain.id == id then
            return strain
        end
    end
    return nil
end

function TT.strainBySeed(fullType)
    for _, strain in ipairs(TT.Strains) do
        if strain.seed == fullType then
            return strain
        end
    end
    return nil
end

function TT.isProduct(item)
    if not item or not item.getFullType then
        return false
    end
    return TT.ProductTypes[item:getFullType()] ~= nil
end

function TT.productKind(item)
    if not item or not item.getFullType then
        return nil
    end
    return TT.ProductTypes[item:getFullType()]
end

function TT.ingredientByItem(item)
    if not item then
        return nil
    end
    local fullType = item.getFullType and item:getFullType() or ""
    for _, ingredient in ipairs(TT.Ingredients) do
        if ingredient.item == fullType then
            return ingredient
        end
    end
    if item.getFluidContainer then
        local ok, container = pcall(function() return item:getFluidContainer() end)
        if ok and container and container.contains then
            local grease = false
            pcall(function()
                if Fluid and Fluid.AnimalGrease then
                    grease = container:contains(Fluid.AnimalGrease)
                elseif container.contains("AnimalGrease") then
                    grease = true
                end
            end)
            if grease then
                return TT.Ingredients[#TT.Ingredients]
            end
        end
    end
    return nil
end

function TT.copyProfiles(src)
    local out = {}
    if type(src) ~= "table" then
        return out
    end
    for i = 1, #src do
        out[i] = src[i]
    end
    return out
end

function TT.hasProfile(profiles, name)
    for i = 1, #(profiles or {}) do
        if profiles[i] == name then
            return true
        end
    end
    return false
end

function TT.applyMix(profiles, ingredient)
    local nextProfiles = TT.copyProfiles(profiles)
    if ingredient.rewrites then
        for i = 1, #nextProfiles do
            local rewritten = ingredient.rewrites[nextProfiles[i]]
            if rewritten then
                nextProfiles[i] = rewritten
            end
        end
    end
    if not TT.hasProfile(nextProfiles, ingredient.profile) and #nextProfiles < 4 then
        table.insert(nextProfiles, ingredient.profile)
    end
    return nextProfiles
end

function TT.qualityFromHealth(health)
    health = tonumber(health) or 50
    if health >= 80 then
        return "Heavenly"
    end
    if health >= 65 then
        return "Premium"
    end
    if health >= 45 then
        return "Standard"
    end
    return "Poor"
end

function TT.qualityRank(quality)
    if quality == "Heavenly" then return 4 end
    if quality == "Premium" then return 3 end
    if quality == "Standard" then return 2 end
    return 1
end

function TT.productData(item)
    local md = item and item.getModData and item:getModData() or {}
    return {
        strain = md.ttStrain or "SourDiesel",
        quality = md.ttQuality or "Standard",
        profiles = TT.copyProfiles(md.ttProfiles),
        portions = tonumber(md.ttPortions) or 1,
        mixed = md.ttMixed and true or false,
    }
end

function TT.labelFor(item)
    if not TT.isProduct(item) then
        return item and item.getDisplayName and item:getDisplayName() or "Item"
    end
    local data = TT.productData(item)
    local strain = TT.strainById(data.strain)
    local strainName = strain and strain.name or data.strain
    local kind = TT.productKind(item)
    local prefix = "Fresh"
    if kind == "dried" then prefix = "Dried"
    elseif kind == "mixed" then prefix = "Mixed"
    elseif kind == "bagged" then prefix = "Bag of"
    elseif kind == "brick" then prefix = "Brick of"
    elseif kind == "joint" then prefix = "Joint of"
    end
    local label = prefix .. " " .. strainName
    if data.quality then
        label = label .. " (" .. data.quality .. ")"
    end
    if data.profiles and #data.profiles > 0 then
        label = label .. " [" .. table.concat(data.profiles, ", ") .. "]"
    end
    if kind == "brick" then
        label = label .. " x" .. tostring(data.portions)
    end
    return label
end

function TT.applyProduct(item, data)
    if not item or not data then
        return
    end
    local md = item:getModData()
    md.ttStrain = data.strain
    md.ttQuality = data.quality
    md.ttProfiles = TT.copyProfiles(data.profiles)
    md.ttPortions = data.portions or 1
    md.ttMixed = data.mixed and true or false
    if item.setName then
        item:setName(TT.labelFor(item))
    end
    if item.transmitModData then
        pcall(function() item:transmitModData() end)
    end
end

function TT.siteLabel(site)
    if not site then
        return "the last stop"
    end
    if site.farm and site.town then
        return string.format("%s, %s", site.farm, site.town)
    end
    if site.corner and site.town then
        return string.format("the corner of %s in %s", site.corner, site.town)
    end
    return site.town or "the last stop"
end

function TT.pickSite(excludeTown)
    local pool = {}
    for _, site in ipairs(TT.Sites) do
        if site.town ~= excludeTown then
            table.insert(pool, site)
        end
    end
    if #pool == 0 then
        pool = TT.Sites
    end
    return pool[ZombRand(#pool) + 1]
end

function TT.isMerchantVehicle(vehicle)
    if not vehicle or not vehicle.getModData then
        return false
    end
    local md = vehicle:getModData()
    return md and md.ttMerchant and true or false
end

function TT.brickValue(item)
    local settings = TT.getSettings()
    local data = TT.productData(item)
    local value = settings.brickPrice
    value = value + ((TT.qualityRank(data.quality) - 1) * 8)
    if data.mixed or (data.profiles and #data.profiles > 0) then
        value = value + 12 + (#data.profiles * 4)
    end
    return math.max(8, math.floor(value))
end

-- The seed van pays a premium. The other merchants undercut that price.
function TT.brickOffer(item, kind)
    local base = TT.brickValue(item)
    if kind == "weed" then
        return math.max(1, math.floor(base * 1.10))
    end
    return math.max(1, math.floor(base * 0.75))
end
