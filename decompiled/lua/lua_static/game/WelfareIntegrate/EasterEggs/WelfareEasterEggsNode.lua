-- Welfare入口复活节彩蛋活动
local BaseNode = Drequire('game.FestivalActivities.FestivalActEasterEggsNode')
local TopCell = Drequire('game.WelfareIntegrate.EasterEggs.WelfareEasterEggsCell1')
local BottomCell = Drequire('game.FestivalActivities.FestivalActEasterEggsCell2')
local default_ccb_ui = 'game.WelfareIntegrate.EasterEggs.WelfareEasterEggsNode_ui'
local WelfareEasterEggsNode = class('WelfareEasterEggsNode', BaseNode)

function WelfareEasterEggsNode:create( actId, viewSize )
	CCLoadSprite:call("loadDynamicResourceByName","EasterEggs_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	local node = WelfareEasterEggsNode.new()
	local _ccb_ui = ccb_ui or default_ccb_ui
	node.TopCell = TopCell
	node.BottomCell = BottomCell
    node.m_viewSize = viewSize
	Drequire(_ccb_ui):create(node, 0, viewSize)
	if node:initNode(actId) then
		return node
	end
end

function WelfareEasterEggsNode:initNode( actId )
    local res = BaseNode.initNode(self, actId)
    self:initEndTime()
    self.ui.m_nodeFrame:setScaleY(self.m_viewSize.height/1000)
    return res
end

function WelfareEasterEggsNode:initEndTime()
    -- 结束时间
    --lefttime
    local startTime = 0
    local endTime = 0
	local act = ActivityController:call("getInstance"):call("getActObj", tostring(self.m_actId))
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

function WelfareEasterEggsNode:updateEndTime(dt)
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

function WelfareEasterEggsNode:onExit()
    BaseNode.onExit(self)
    if self.entryEnd then
        self:getScheduler():unscheduleScriptEntry(self.entryEnd)
        self.entryEnd = nil
    end
end

return WelfareEasterEggsNode