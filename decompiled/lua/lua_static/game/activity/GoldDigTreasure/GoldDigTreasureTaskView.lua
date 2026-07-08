-- @Author:fenghaibin 
-- @Date: 2019-11-29
-- @Description: 黄金探宝-石灵试炼tab

local GoldDigTreasureTaskView = class("GoldDigTreasureTaskView", function()
     return cc.Layer:create()
end)

function GoldDigTreasureTaskView:create(data, viewsize)
    local view = GoldDigTreasureTaskView.new()
    Drequire("game.activity.GoldDigTreasure.GoldDigTreasureTaskView_ui"):create(view, 0, viewsize)
    view.ctl = require("game.activity.GoldDigTreasure.GoldDigTreasureController").getInstance()
    if view:initView(data) then 
    	return view 
    end
end

function GoldDigTreasureTaskView:initView(data)
    self.m_data = data
    if CCCommonUtilsForLua:isFunOpenByKey("dig_treasure_not_show_btn") then
        local contentSize = self.ui.m_root:getContentSize()
        self.ui.m_tableView:setViewSize(cc.size(contentSize.width, contentSize.height + 200))
        local pos_y = self.ui.m_tableView:getPositionY()
        self.ui.m_tableView:setPositionY(pos_y - 200)
        self.ui.m_bottomNode:setVisible(false)
    end
    return true
end

function GoldDigTreasureTaskView:refreshView()
    if not self.ctl:isTaskTimeEnd() then 
        self.ui.m_RefreshButton:setEnabled(true)
    else
        self.ui.m_RefreshButton:setEnabled(false)
    end
    local ctlData = self.ctl:getCurrentData()
    if ctlData and ctlData.taskDataArray then
        self.m_data = ctlData.taskDataArray
        self:setTableViewData() 
        self.ctl.m_isRefreshTask = false
        local costGold = self.ctl:getRefreshTaskCostGold()
        self.ui.m_refreshGold:setString(costGold)
    end
end

function GoldDigTreasureTaskView:setTableViewData()
    for _,v in ipairs(self.m_data) do
        local indexFromXML = CCCommonUtilsForLua:call("getPropByIdGroup", "dig_treasure_task", v.taskId, "index")
        if not string.isNilOrEmpty(indexFromXML) then
            v.index = tonumber(indexFromXML)
        end
    end
    table.sort(self.m_data, function(a,b)
        if a.index and b.index then
            return tonumber(a.index) < tonumber(b.index)
        end
    end)

    local taskData = {}
    for _,v in ipairs(self.m_data) do
        if v.canUse == "1" then
            v.rwdData = self.ctl:getRewards(v.taskReward)
            table.insert(taskData, v)
        end
    end
	if not table.isNilOrEmpty( taskData ) then
		local innerContainer = self.ui.m_tableView:getChildren()[1]
		local prevePosY = innerContainer:getPositionY()
        self.ui:setTableViewDataSource("m_tableView", taskData)
		if not self.m_hadInit then
			self.m_hadInit = true
		else
			innerContainer:setPositionY( prevePosY )
			self.ui.m_tableView:scrollViewDidScroll(self.ui.m_tableView)
		end
	end
end

function GoldDigTreasureTaskView:onEnter()
    registerScriptObserver(self, self.refreshView, "GoldDigTreasureTask_refresh")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function GoldDigTreasureTaskView:onExit()
    unregisterScriptObserver(self, "GoldDigTreasureTask_refresh")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function GoldDigTreasureTaskView:onCleanup( )
    self.ctl.m_isRefreshTask = false
end

function GoldDigTreasureTaskView:update()
    if not self.m_resetBtnShow and self.ctl:isTaskTimeEnd() then
        self.m_resetBtnShow = true
        self:refreshView()
    end
end

function GoldDigTreasureTaskView:onRefreshTask( )
    local costGold = self.ctl:getRefreshTaskCostGold()
    
    if self.ctl:isTaskHasProcess() then
        local function callback( )
            if costGold == "0" then
                self:refreshTask()
            else
                self:ackCostGold(costGold)
            end
        end 
        YesNoDialog2(getLang("107527"), getLang("9461271"), callback)
        return
    end

    if costGold ~= "0"  then
        self:ackCostGold(costGold)
        return
    end

    self:refreshTask()
end

function GoldDigTreasureTaskView:ackCostGold(costGold)
    local saveTime = cc.UserDefault:getInstance():getStringForKey("GOLDDIGTREASURE_REFRESH_TASK_SHOW", "")
    if saveTime ~= "" then
        saveTime = tonumber(saveTime)
        local curTime = getTimeStamp()
        if curTime < saveTime then
            self:refreshTask()
            return
        end
    end

    local function callback()
        self:refreshTask()
    end
    local params = {strTip = getLang("9461272",costGold), 
                    strCheckIsNotShowToday = "GOLDDIGTREASURE_REFRESH_TASK_SHOW",
                    onOkChkCallback = callback}
    local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm"):create(params)
    PopupViewController:addPopupView(view)
end

function GoldDigTreasureTaskView:refreshTask( )
    -- cclog("GoldDigTreasureTaskView:refreshTask ++++")
    self.ctl.m_isRefreshTask = true
    self.ui.m_RefreshButton:setEnabled(false)
    self.ctl:reqRefreshTask( )
end

function GoldDigTreasureTaskView:onShowTaskBtn()
    local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureTaskListView"):create(self.m_data)
    PopupViewController:addPopupView(view)
end

return GoldDigTreasureTaskView