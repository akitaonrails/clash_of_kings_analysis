-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-01-16 13:33:07

--[[
    描述:价格划线
]]

local redLine = class("redLine")
utils.redLine = redLine

function redLine:ctor( t_line, adapt_uis, interval )
    self.m_line = t_line
    self.m_adapt_uis = adapt_uis
    self.m_interval = interval or 6
    self:adapt()
end

function redLine:adapt( interval )
    local t_line = self.m_line
    local adapt_uis = self.m_adapt_uis
    interval = interval or self.m_interval

    if t_line and not table.isNilOrEmpty( adapt_uis ) then
        local ocu_length = 0
        local t_len = #adapt_uis
        for i,v in ipairs(adapt_uis) do
            ocu_length = ocu_length + v:getContentSize(  ).width * v:getScaleX(  )
            if i < t_len then
                ocu_length = ocu_length + interval
            end
        end

        t_line:setContentSize( cc.size(ocu_length,t_line:getContentSize(  ).height) )
        local firstNode = adapt_uis[1]
        local start_px = firstNode:getPositionX(  ) - firstNode:getAnchorPoint(  ).x * firstNode:getContentSize(  ).width * firstNode:getScaleX(  )
        t_line:setPositionX( start_px )
    end
end

return redLine