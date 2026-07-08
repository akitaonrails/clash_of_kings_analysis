-- @Author: yanwei
-- @Date: 2021-12-09 16:47:25
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-09 16:47:25
-- 日常活动的入口
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local BaseNode = Drequire("game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallNodeNew")
local WelfareActHappyHitBallNodeNew = class('WelfareActHappyHitBallNodeNew', BaseNode)

function WelfareActHappyHitBallNodeNew:ctor(actId, viewSize)
    -- body
    CCLoadSprite:call("loadDynamicResourceByName", "HappyHitBall_new_face")
	local ccb_ui = 'game.FestivalActivities.HappyHitBallNew.WelfareActHappyHitBallNodeNew_ui'
	Drequire(ccb_ui):create(self, 1, viewSize)
	self.actId = actId
	self:initBase()
end

function WelfareActHappyHitBallNodeNew:initBase()
    BaseNode.initBase(self)

    --lefttime
    local startTime = 0
    local endTime = 0
	local act = ActivityController:call("getActObj", tostring(self.actId))
	if act then
		startTime = act:getProperty("startTime")
		endTime = act:getProperty("endTime")
	end
    self.m_startTime = startTime
    self.m_endTime = endTime
    local now = getWorldTime()
	if self.m_startTime <= now and now < self.m_endTime then -- 进行中
        self:updateTime(0)
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateTime(dt)
        end, 1, false))
    elseif self.m_startTime < self.m_endTime and self.m_endTime <= now then -- 已结束
        self.ui.m_lblTime:setString(getLang("4249604"))
    else -- 未开始或者没有数据
        local langId = "4249603"
        self.ui.m_lblTime:setString(getLang(langId))
    end
    return true
end

function WelfareActHappyHitBallNodeNew:updateTime(dt)
    local now = getWorldTime()
    local leftTime = self.m_endTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.ui.m_lblTime:setString(getLang('681942', CC_SECTOA(leftTime)))
    else
        -- refresh
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
        CCSafeNotificationCenter:postNotification("WelfareIntegrateMainView:initHeadTableView")
    end
end

function WelfareActHappyHitBallNodeNew:onEnter()
    BaseNode.onEnter(self)
end

function WelfareActHappyHitBallNodeNew:onExit()
    BaseNode.onExit(self)
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

return WelfareActHappyHitBallNodeNew