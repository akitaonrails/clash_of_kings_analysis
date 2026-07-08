

local Flow = class("Flow")

function Flow:ctor(curNode)
    self.curNode = curNode
end

function Flow:updateNode(node)
    self.curNode = node
end

function Flow:setFlowFind(callback, target)
    self.flowFindCallback = callback
    self.flowFindCallbackTarget = target
end

function Flow:getValue(obj)
    return self:getV( obj)
end

function Flow:getValueWithKey(key)
    dump(self.curNode)
    local value = self.curNode:getOriginValueWithKey(key)
    return self:getValue(value)
end

function Flow:getV(valueObj)
    --valueObj 可能是 input 也可能是 output
    if valueObj.getType ~= nil and valueObj:getType() == "vs_input" then 
        -- return valueObj.getValue(valueObj)
        --input 类型为输入类型，可能其值来源于上一个节点，需要通过flow进行逆向查找
        --它连接的上一个节点，一定是一个 valueOutput 类型的包装
        local prevOutputValue = self.flowFindCallback(self.flowFindCallbackTarget, valueObj.owner.vsid, valueObj.key, self)
        if prevOutputValue == BLUE_PRINT_FIND_ERROR then --如果没有查到有连接点，则直接返回当前input值
            -- dump("Flow:getV 11111")
            return valueObj:getValue(valueObj)
        end
        -- dump("Flow:getV 2222")
        -- --如果有连接点,则回调当前函数
        return self:getV(prevOutputValue )
    end
    if valueObj.getType ~= nil and valueObj:getType() == "vs_output" then 
        --输出类型，需要调用callback 收取结果，此处再次递归调用
        -- dump("Flow:getV 3333")
        local out = valueObj.callback( self )
        -- local out = valueObj:callback( self )
        return self:getV(out)
    end
    -- dump("Flow:getV 4444")
    return valueObj
end

return Flow