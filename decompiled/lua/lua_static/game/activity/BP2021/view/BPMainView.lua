-- @Author: yanwei
-- @Date: 2021-12-20 14:04:04
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-20 14:04:04
-- BP主界面
local BPMainContentNode = Drequire('game.activity.BP2021.view.BPMainContentNode')
local BPMainView = class('BPMainView', PopupBaseView)

function BPMainView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "BPList_face")
    Drequire("game.activity.BP2021.view.BPMainView_ui"):create(self, 1)
    self.m_activityId = '57653'
    self.m_groupId = 1 --组的下标
    self:initView()
end

function BPMainView:initView()
    self.control = BPActivityController:getInstance()
    self.bpModel = self.control:getBPModel()
    self.control:setActivityId(self.m_activityId)
    self.configModel = self.control:getConfigModel()
    self.baseConfig = self.configModel:getBaseConfig(self.m_activityId)

    self.m_contentNode = BPMainContentNode:create(self.m_activityId, self.ui.m_nodeContent:getContentSize())
    self.ui.m_nodeContent:addChild(self.m_contentNode)

    self:getData()

    self.ui.m_titleTxt:setString(getLang('385001')) --385001=装备成长试炼
    -- 一键领取暂时屏蔽
    self.ui.m_btnAllRwd:setVisible(false)
end

function BPMainView:getData()
    -- 获取数据
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqTaskData()
end

function BPMainView:updateView()

    self.m_actData = self.bpModel:getActivityData()

    --龙魂赐福显示 消耗数量
    if  self.m_activityId == '57680' then
        --TODO 等待服务器添加对应数据
        self.ui.m_lblCost:setVisible(true)
        if self.m_groupId == 1 then 
        	self.ui.m_lblCost:setString(getLang("399909", CC_CMDITOA(atoi(self.m_actData.dailyNum))))
        elseif self.m_groupId == 2 then
        	self.ui.m_lblCost:setString(getLang("399910", CC_CMDITOA(atoi(self.m_actData.activityNum))))
        elseif self.m_groupId == 3 then
            --成就赐福 tab 不现实消耗数量
            self.ui.m_lblCost:setVisible(false)
        end
    end

    --top
    self:startSchedule()
    self:refreshTab()
    --content
    self.m_contentNode:updateView(self.m_groupId)

    -- 一键领取
    if self.control:getActivityId() == '57680' then 
        local missionIds = #self.m_contentNode.missionIds or 0
        local openState = self.control:isOpen(self.m_activityId) and missionIds > 0 and isFunOpenByKey(self.baseConfig.funOpenAllReward)
        self.ui.m_btnAllRwd:setVisible(openState)
    end
end

function BPMainView:refreshTab()
    -- 刷新tab
end

function BPMainView:startSchedule()
    self:stopSchedule()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))
    self:updateTime(0)
end

function BPMainView:stopSchedule()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function BPMainView:updateTime(dt)
    local endTime = tonumber(self.m_actData.endTime)/1000
    local now = getWorldTime()
    local leftTime = endTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.ui.m_lblTime:setString(getLang('681942', CC_SECTOA(leftTime)))
    else
        self:stopSchedule()
        --105801=活动已结束
        self.ui.m_lblTime:setString(getLang('105801'))
    end
end

function BPMainView:onClickAllReward()
    if not self.m_contentNode then 
        return
    end

	local lenNum = #self.m_contentNode.missionIds
	if lenNum == 0 then return end
	local missionIdsStr = table.concat(self.m_contentNode.missionIds, ";", 1, lenNum) or ""
	if missionIdsStr ~= "" then
        local cmdManager = self.control:getCmdManager()
    	cmdManager:reqTasksAllReward(missionIdsStr, self.m_activityId)
	end
    
    -- local cmdManager = self.control:getCmdManager()
    -- cmdManager:reqTaskAllReceive() -- 废弃
end

function BPMainView:onTaskData(tbl)
    --获取数据
    self:updateView()
end

function BPMainView:onTaskReceive(tbl)
    -- 领取
    self:updateView()
end

function BPMainView:onTaskAllReceive(tbl)
    -- 一键领取
    self:delayRefreshView()
end

function BPMainView:onPaySuccess()
    self:getData()
end

function BPMainView:delayRefreshView()
	local function callback()
        self:getData()
	end
	performWithDelay(self, callback, 1.0)
end

function BPMainView:onEnter()
    -- body
    gNotifierCenter:listen(Events.BPActivityOnData, self.onTaskData, self)
    gNotifierCenter:listen(Events.BPActivityOnReceive, self.onTaskReceive, self)
    gNotifierCenter:listen(Events.BPActivityOnAllReceive, self.onTaskAllReceive, self)
    registerScriptObserver(self, self.onPaySuccess, PAYMENT_COMMAND_RETURN)
end

function BPMainView:onExit()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    self:stopSchedule()
end

return BPMainView