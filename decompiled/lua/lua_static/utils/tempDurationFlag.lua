-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-03-04 16:56:13

--[[
    描述:安全的持续一段时间flag
    设置后一段时间会自动 恢复
]]

local tempDurationFlag = class("tempDurationFlag")
utils.tempDurationFlag = tempDurationFlag

function tempDurationFlag:ctor( node,key,tempValue,dt )
    assert(node,'no node')
    assert(key,'no key')
    dt = dt or 5
    tempValue = not not tempValue

    self.m_node = node
    self.m_key = key
    self.m_tempValue = tempValue
    self.m_actTag = 131
    self.m_dt = dt
end

function tempDurationFlag:tryCleanAct(  )
    local actTag = self.m_actTag
    local node = self.m_node
    if node:getActionByTag(actTag) then
        node:stopActionByTag(actTag)
    end
end

function tempDurationFlag:set( value )
    value = not not value
    self:tryCleanAct()

    local dt = self.m_dt
    local node = self.m_node
    local key = self.m_key

    node[key] = value

    local tempValue = self.m_tempValue
    if value == self.m_tempValue then
        local revertValue = not tempValue
            node:runAction(cc.Sequence:create(cc.DelayTime:create(dt),cc.CallFunc:create(function (  )
            node[key] = revertValue
        end)))
    end
end

return tempDurationFlag