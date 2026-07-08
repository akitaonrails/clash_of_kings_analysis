-- 礼物大作战
local BaseNode = Drequire('game.FestivalActivities.FiveAnniversary.FestivalActGiftWarNode')
local WelfareGiftWarNode = class('WelfareGiftWarNode', BaseNode)

function WelfareGiftWarNode:create(actId, viewSize )
    local ccb = 'game.WelfareIntegrate.giftWar.WelfareGiftWarNode_ui'
    local node = WelfareGiftWarNode.new(actId, ccb, viewSize)
    node.m_viewSize = viewSize
    if node:initNode() then return node end
end

function WelfareGiftWarNode:initNode()
    local ret = BaseNode.initNode(self)
    self:initEndTime()
    self.ui.m_nodeFrame:setScaleY(self.m_viewSize.height/1100)
    --adapt
    local height = self:getContentSize().height
    local posY = 868
    if height>posY then
        self.ui.m_nodeBottom:setPositionY((height-posY)/2)
    end
    return ret
end

function WelfareGiftWarNode:changeBg()
    -- 不修改
end

function WelfareGiftWarNode:initEndTime()
    -- 结束时间
    --lefttime
    local startTime = 0
    local endTime = 0
	local act = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
	if act then
		startTime = act:getProperty("startTime")
		endTime = act:getProperty("endTime")
	end
    self.m_startTime = startTime
    self.m_endTime = endTime
    local now = getWorldTime()
	if self.m_startTime <= now and now < self.m_endTime then -- 进行中
        self:updateEndTime(0)
        self.entryEnd = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateEndTime(dt)
        end, 1, false))
    elseif self.m_startTime < self.m_endTime and self.m_endTime <= now then -- 已结束
        self.ui.m_lblTime:setString(getLang("4249604"))
    else -- 未开始或者没有数据
        local langId = "4249603"
        self.ui.m_lblTime:setString(getLang(langId))
    end
end

function WelfareGiftWarNode:updateEndTime(dt)
    local now = getWorldTime()
    local leftTime = self.m_endTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.ui.m_lblTime:setString(getLang('681942', CC_SECTOA(leftTime)))
    else
        -- refresh
        if self.entryEnd then
            self:getScheduler():unscheduleScriptEntry(self.entryEnd)
            self.entryEnd = nil
        end
        CCSafeNotificationCenter:postNotification("WelfareIntegrateMainView:initHeadTableView")
    end
end

function WelfareGiftWarNode:onExit()
    BaseNode.onExit(self)
    if self.entryEnd then
        self:getScheduler():unscheduleScriptEntry(self.entryEnd)
        self.entryEnd = nil
    end
end

return WelfareGiftWarNode