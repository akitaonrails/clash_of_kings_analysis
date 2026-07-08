--[[
    ExploreRoadCell
    开拓之路 Cell
]]

local ExploreRoadCell = class("ExploreRoadCell", cc.Layer)

function ExploreRoadCell:create(idx)
    local ret = ExploreRoadCell.new()
    Drequire("game.ExploreRoad.ExploreRoadCell_ui"):create(ret)
    return ret
end

function ExploreRoadCell:refreshCell(info, idx)
    self.m_cellInfo = info
    self.ui.m_descLabel:setString(self.m_cellInfo.desc)
    
    self.m_serverOpenTimeForUser = GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    local leftTime = self.m_serverOpenTimeForUser + self.m_cellInfo.time - GlobalData:call("getTimeStamp")
    if leftTime >= 0 then
        self.ui.m_leftTime:setString(format_time(leftTime))
        self:resetScheduler()
    else
        self.ui.m_leftTime:setString(getLang("350071")) -- 350071=已解锁
    end
end

function ExploreRoadCell:resetScheduler()
    self:removeScheduler()
    self:onEnterFrame()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1, false)
end

function ExploreRoadCell:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function ExploreRoadCell:onEnterFrame()
    local leftTime = self.m_serverOpenTimeForUser + self.m_cellInfo.time - GlobalData:call("getTimeStamp")
    if leftTime >= 0 then
        self.ui.m_leftTime:setString(format_time(leftTime))
    else
        self.ui.m_leftTime:setString(getLang("350071")) -- 350071=已解锁
        self:removeScheduler()
    end
end

function ExploreRoadCell:onEnter()

end

function ExploreRoadCell:onExit()
    self:removeScheduler()
end

return ExploreRoadCell
