

local BaseEventNode = class("BaseEventNode", Drequire("game.blueprint.system.BaseNode"))

function BaseEventNode:eventTrigger(data)
    if data.eventType == self.eventType then 
        local key = self.outputTrigger.key
        local flow = Drequire("game.blueprint.system.Flow").new(self)
        -- flow.aabb = "ppp"
        -- flow.panel = nil
        data.callback(data.target, self.vsid, key, flow)
    end
end

return BaseEventNode