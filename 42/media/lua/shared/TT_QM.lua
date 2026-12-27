require "TT_Config"
pcall(function() require "WQ_Config" end)

-- Farm roads beside large fields. The van parks on the road, with the field next to it.
local FARM_SITES = {
    { town = "Riverside", farm = "Ivan Road beside the east field", corner = "Ivan Road beside the east field", x = 7013, y = 5605 },
    { town = "Riverside", farm = "Rock Ridge Road beside the southeast field", corner = "Rock Ridge Road beside the southeast field", x = 7300, y = 5500 },
    { town = "Rosewood", farm = "Flaherty Road beside the north field", corner = "Flaherty Road beside the north field", x = 8112, y = 10498 },
    { town = "West Point", farm = "Skullcrack Road beside the southwest field", corner = "Skullcrack Road beside the southwest field", x = 10500, y = 7777 },
    { town = "Muldraugh", farm = "Buck Road beside the west field", corner = "Buck Road beside the west field", x = 9440, y = 9785 },
    { town = "Muldraugh", farm = "Buck Road beside the northwest field", corner = "Buck Road beside the northwest field", x = 9119, y = 9290 },
    { town = "March Ridge", farm = "Laydown Road beside the west field", corner = "Laydown Road beside the west field", x = 9027, y = 12136 },
    { town = "Fallas Lake", farm = "Old Logging Road beside the south field", corner = "Old Logging Road beside the south field", x = 8038, y = 9508 },
    { town = "Fallas Lake", farm = "Taffin Road beside the southwest field", corner = "Taffin Road beside the southwest field", x = 6381, y = 9925 },
    { town = "Ekron", farm = "Smith Road beside the south field", corner = "Smith Road beside the south field", x = 1014, y = 9792 },
    { town = "Irvington", farm = "Straight Road beside the west field", corner = "Straight Road beside the west field", x = 1568, y = 14474 },
    { town = "Echo Creek", farm = "Freedom Road beside the south field", corner = "Freedom Road beside the south field", x = 3056, y = 9899 },
    { town = "Brandenburg", farm = "Windsor Road beside the south field", corner = "Windsor Road beside the south field", x = 1572, y = 6790 },
}

local function registerWeedMerchant()
    pcall(function() require "WQ_Config" end)
    if not WQ or not WQ.registerKind then
        return
    end
    WQ.FarmSites = FARM_SITES
    WQ.registerKind({
        id = "weed",
        title = "Weed Merchant",
        script = "Base.VanGardenGods",
        vehicleName = "Garden Gods van",
        speakerForename = "Weed",
        hasTurret = false,
        sitePool = "farm",
    })
end

registerWeedMerchant()

if Events then
    if Events.OnGameBoot then
        Events.OnGameBoot.Add(registerWeedMerchant)
    end
    if Events.OnServerStarted then
        Events.OnServerStarted.Add(registerWeedMerchant)
    end
end

function TT.isWeedMerchant(vehicle)
    if not vehicle or not vehicle.getModData then
        return false
    end
    local md = vehicle:getModData()
    return md and md.wqMerchant and md.wqKind == "weed"
end
