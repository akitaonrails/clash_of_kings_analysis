
--[[
    描述:可拉伸tableview 扩展
]]
local stretchTableview = class("stretchTableview")
utils.stretchTableview = stretchTableview

function stretchTableview:ctor( tblview )
    self.m_tblview = tblview
end

function stretchTableview:setHeight( th )
    local prev_h = self.m_tblview:getViewSize().height
    if th == prev_h then
        return
    end

    local prev_y = self.m_tblview:getContentOffset().y
    local tw = self.m_tblview:getViewSize().width
    local ts = self.m_tblview:getContentSize().width
    self.m_tblview:setViewSize(cc.size(tw,th))

    local prev_dy = prev_h - ts --math.min( prev_h - ts,0)
    local now_dy = th - ts -- math.min( th - ts,0)
    local off_y = prev_dy - now_dy
    self.m_tblview:reloadData()
    self.m_tblview:setContentOffset(cc.p(0,prev_y + off_y * -1))
    self.m_tblview:setPositionY(self.m_tblview:getPositionY() + off_y )
end

return stretchTableview