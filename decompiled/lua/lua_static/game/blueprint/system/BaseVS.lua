BLUE_PRINT_FIND_ERROR = "BLUE_PRINT_FIND_ERROR"
local BaseVS = class("BaseVS")

function BaseVS:ctor()
    self.eventBus = utils.getEventClass():create()
    self.nodeMap = {}
    self.ControlConnectionMap = {}
    self.ValueConnectionMap = {}
end

function BaseVS:setOwner(o)
    self.owner = o
    -- dump(self.owner)
end

function BaseVS:flowFind(vsid, key, flow)
    -- dump("查找 数据流")
    -- dump(vsid)
    -- dump(key)
    for _, v in pairs(self.ValueConnectionMap) do
        if v.destinationUnit == vsid and v.destinationKey == key then 
            local value = self:flowFindNodeValue( v.sourceUnit, v.sourceKey , flow)
            -- dump(value)
            if value == nil then return BLUE_PRINT_FIND_ERROR end
            return value
        end
    end
    return BLUE_PRINT_FIND_ERROR
end

function BaseVS:flowFindNodeValue(id, key, flow)
    local node = self.nodeMap[id]
    if node == nil then return BLUE_PRINT_FIND_ERROR end
    flow:updateNode(node)
    return node:getOriginValueWithKey(key)
end

function BaseVS:runStartPoint(sourceUnit, sourceKey, flow)
    -- dump("进入起始点")
    -- -- dump(flow)
    -- dump(sourceUnit)
    -- dump(sourceKey)
    for _, v in pairs(self.ControlConnectionMap) do
        if v.sourceUnit == sourceUnit and v.sourceKey == sourceKey then 
            -- dump(self.owner)
            flow.refPanel = self.owner
            -- flow.aabb = 99
            flow:setFlowFind(self.flowFind, self)
            self:runFlow( v.destinationUnit, v.destinationKey, flow )
        end
    end
end

function BaseVS:runFlow(sourceUnit, sourceKey, flow)
    -- dump("执行runFlow")
    -- -- dump(flow)
    -- dump(sourceUnit)
    -- dump(sourceKey)
    local node = self.nodeMap[sourceUnit]
    if node == nil then return end
    flow:updateNode(node)
    local outputKey = node:runWithKey(sourceKey, flow)
    for _, v in pairs(self.ControlConnectionMap) do
        if v.sourceUnit == node.vsid and v.sourceKey == outputKey then 
            self:runFlow( v.destinationUnit, v.destinationKey, flow )
        end
    end
end

function BaseVS:onInit()
    self.eventBus:emit({callback = self.runStartPoint, target = self, eventType = "onInit"})
end

function BaseVS:onEnter()
    self.eventBus:emit({callback = self.runStartPoint, target = self, eventType = "onEnter"})
end

-- function BaseVS:onUpdate()
--     self.eventBus:emit({callback = self.runStartPoint, eventType = "onUpdate"})
-- end

function BaseVS:onExit()
    self.eventBus:emit({callback = self.runStartPoint, target = self, eventType = "onExit"})
end

function BaseVS:onButtonClick(tag)
    self.eventBus:emit({callback = self.runStartPoint, target = self, eventType = "onButtonClick", eventTag=tag})
end

return BaseVS