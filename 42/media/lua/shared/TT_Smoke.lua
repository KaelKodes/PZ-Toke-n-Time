require "TT_Config"

local function addEffect(total, extra, scale)
    if not extra then
        return
    end
    for key, value in pairs(extra) do
        total[key] = (total[key] or 0) + ((tonumber(value) or 0) * scale)
    end
end

function TT.jointEffects(item)
    local data = TT.productData(item)
    local scale = 0.7 + ((TT.qualityRank(data.quality) - 1) * 0.2)
    local total = {}
    addEffect(total, TT.JointEffects[data.strain] or TT.JointEffects.Skunk, scale)
    for i = 1, #(data.profiles or {}) do
        addEffect(total, TT.ProfileEffects[data.profiles[i]], 1)
    end
    return total
end

local function changeStat(character, stat, amount)
    if not character or not stat or not amount or amount == 0 then
        return
    end
    local stats = character.getStats and character:getStats() or nil
    if not stats then
        return
    end
    if amount > 0 and stats.add then
        stats:add(stat, amount)
    elseif amount < 0 and stats.remove then
        stats:remove(stat, -amount)
    end
end

local function easePain(character, amount)
    if not character or not amount or amount <= 0 then
        return
    end
    if CharacterStat and CharacterStat.PAIN then
        changeStat(character, CharacterStat.PAIN, -amount)
    end
    local body = character.getBodyDamage and character:getBodyDamage() or nil
    local parts = body and body.getBodyParts and body:getBodyParts() or nil
    if not parts then
        return
    end
    for i = 0, parts:size() - 1 do
        local part = parts:get(i)
        if part and part.getAdditionalPain and part.setAdditionalPain then
            local pain = part:getAdditionalPain() or 0
            if pain > 0 then
                part:setAdditionalPain(math.max(0, pain - amount))
            end
        end
    end
end

function TT.applyJointEffects(character, item, percent)
    if not character or not item then
        return
    end
    percent = tonumber(percent) or 1
    if percent <= 0 then
        return
    end
    if percent > 1 then
        percent = 1
    end
    local effects = TT.jointEffects(item)
    if CharacterStat then
        -- Stress and fatigue are 0-1. The effect table uses 0-100 points so the strains stay easy to tweak.
        changeStat(character, CharacterStat.STRESS, -(((effects.calm or 0) * percent) / 100))
        changeStat(character, CharacterStat.FATIGUE, ((effects.fatigue or 0) * percent) / 100)
        changeStat(character, CharacterStat.BOREDOM, (effects.boredom or 0) * percent)
        changeStat(character, CharacterStat.UNHAPPINESS, (effects.unhappiness or 0) * percent)
    end
    easePain(character, (effects.pain or 0) * percent)
end

function TT.onEatJoint(food, player, percent)
    if not food or not player then
        return
    end
    if isClient and isClient() then
        return
    end
    TT.applyJointEffects(player, food, percent)
end
