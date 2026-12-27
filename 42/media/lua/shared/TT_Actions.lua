require "TimedActions/ISBaseTimedAction"
require "TT_Config"
require "TT_Product"

TTAction = ISBaseTimedAction:derive("TTAction")

function TTAction:isValid()
    return self.character ~= nil
end

function TTAction:update()
    self.character:setMetabolicTarget(Metabolics.LightDomestic)
end

function TTAction:start()
    self:setActionAnim("Loot")
end

function TTAction:stop()
    ISBaseTimedAction.stop(self)
end

function TTAction:perform()
    ISBaseTimedAction.perform(self)
end

function TTAction:complete()
    sendClientCommand(self.character, TT.MODULE, self.command, self.args or {})
    return true
end

function TTAction:getDuration()
    if self.character:isTimedActionInstant() then
        return 1
    end
    return self.maxTime
end

function TTAction:new(character, command, args, time)
    local o = ISBaseTimedAction.new(self, character)
    o.command = command
    o.args = args or {}
    o.maxTime = time or 80
    o.stopOnWalk = true
    o.stopOnRun = true
    return o
end
