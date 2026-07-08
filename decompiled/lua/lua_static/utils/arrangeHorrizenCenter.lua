-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-01-10 11:58:54

--[[
    描述:通过滑动适配文字
    @param1:str ,初始string
    @param2:str ,初始size
    @param3:str ,字体定义
]]

local arrangeHorrizenCenter = class("arrangeHorrizenCenter")
utils.arrangeHorrizenCenter = arrangeHorrizenCenter

local Direction = utils.toNumberEnum({
    {"Left",1},
    {"Center"},
    {"Right"},
})

function arrangeHorrizenCenter.create(node,interval_x,totalWidth,direction,acFunc)
    interval_x = interval_x or 6
    totalWidth = totalWidth or 640
    direction = direction or Direction.Center
    local ret = arrangeHorrizenCenter.new()
    ret:initWithParam(node,interval_x,totalWidth,direction,acFunc)
    return ret
end

function arrangeHorrizenCenter:initWithParam(node,interval_x,totalWidth,direction,acFunc)
    self.m_node = node
    self.m_interval = interval_x
    self.m_totalWidth = totalWidth
    self.m_direction = direction
    self.m_acFunc = acFunc
    self:_adapt()
end

function arrangeHorrizenCenter.getDirectionConfig(  )
    return Direction
end

function arrangeHorrizenCenter:setInterval( interval_x )
    self.m_interval = interval_x
    self:_adapt()
end

function arrangeHorrizenCenter:refreshLayout(  )
    self:_adapt()
end

function arrangeHorrizenCenter:_adapt(  )
    local ac = self.m_acFunc and self.m_acFunc() or self.m_node:getChildren()
    local ac_num = #ac

    local pos_record = {}
    local totalWidth = 0
    for i,v in ipairs(ac) do
        local ow = self:calculateOccupyWidth(v)
        table.insert(pos_record,{totalWidth,ow})
        totalWidth = totalWidth + ow

        if i < ac_num then
            totalWidth = totalWidth + self.m_interval
        end
    end

    self.m_occupyWidth = totalWidth

    local win_width = self.m_totalWidth

    local start_x = nil
    if self.m_direction == Direction.Center then
        start_x = (win_width - totalWidth) / 2
    elseif self.m_direction == Direction.Left then
        start_x = 0
    else
        start_x = win_width - totalWidth
    end

    for i,v in ipairs(ac) do
        self:putNodeInSlot(v,start_x,pos_record[i])
    end
end

function arrangeHorrizenCenter:putNodeInSlot( node,start_x,pos_record )
    local tx = start_x + pos_record[1]

    local an_x = node:getAnchorPoint().x
    local dx = pos_record[2] * an_x

    node:setPositionX(tx + dx)
end

function arrangeHorrizenCenter:calculateOccupyWidth( node )
    if node.getContentSize and node:isVisible(  ) then
        local t_size = node:getContentSize()
        local tx = node:getScaleX()
        return t_size.width * tx
    end

    return 0
end

function arrangeHorrizenCenter:getTotalWidth(  )
    return self.m_occupyWidth
end

return arrangeHorrizenCenter