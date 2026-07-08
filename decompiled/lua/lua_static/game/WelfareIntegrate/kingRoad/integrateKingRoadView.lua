--[[ 
    王者之路界面
    2019.2.26   Awen
 ]]
local integrateKingRoadView = class("integrateKingRoadView", 
	function()
        return cc.Layer:create()
	end)
integrateKingRoadView.__index =  integrateKingRoadView

function integrateKingRoadView:create(viewSize)
 local view = integrateKingRoadView.new()
    Drequire("game.WelfareIntegrate.kingRoad.integrateKingRoadView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize, controller) then
        return view
    end
    return false
end

function integrateKingRoadView:initView(viewSize)
    Dprint("integrateKingRoadView:initView+++")
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    self.v_controller = require("game.WelfareIntegrate.kingRoad.KingRoadController").getInstance()

    -- 取消新服奖励付费宝箱
    if CCCommonUtilsForLua:isFunOpenByKey("open_server_task_box") then
        self.ui.m_pLabelTTF20:setVisible(false)
        self.ui.m_pNodeBuyParent:setVisible(false)
        self.ui.m_btnBox:setVisible(false)
    end

    return true
end

function integrateKingRoadView:onEnter()
    registerScriptObserver(self, self.update, "integrateKingRoadView:update")
    registerScriptObserver(self, self.updateTask, "integrateKingRoadTabCell:updateState")
    registerScriptObserver(self, self.updateTapTip, "msg.commonTaskView.finish")
    self.v_controller:reqData()
end

function integrateKingRoadView:onExit()
    unregisterScriptObserver(self, "integrateKingRoadView:update")
    unregisterScriptObserver(self, "integrateKingRoadTabCell:updateState")
    unregisterScriptObserver(self, "msg.commonTaskView.finish")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

-- 更新界面
function integrateKingRoadView:update( )
    -- 进度宝箱
    local _precessData = self.v_controller.v_processData
	if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 600)
        if _view then
            self.ui.m_nodeReward:removeAllChildren()
            -- 取消新服奖励付费宝箱
            if CCCommonUtilsForLua:isFunOpenByKey("open_server_task_box") then
                local _x = self.ui.m_picParentNode:getPositionX() + self.ui.m_picParentNode:getContentSize().width / 2
                self.ui.m_nodeReward:setPositionX(_x - 10)
            else
                _view:setScale(0.8)
            end
            self.ui.m_nodeReward:addChild(_view)
        end
    end

    -- 取消新服奖励付费宝箱
    if not CCCommonUtilsForLua:isFunOpenByKey("open_server_task_box") then
        -- 可领取数量
        self.ui.m_getNum:setString(tonumber(self.v_controller.v_sumGiftNum) or 0)
    
        -- 剩余时间
        self.v_endTime = (tonumber(self.v_controller.v_endTime) or 0) / 1000
        if self.v_endTime > GlobalData:call("getTimeStamp") then
            self:updateStamp( )
            if self.v_scheduleId then
                self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            end
            self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
        end
    end
    
    -- 一级标签
    self.v_dayIndex = self.v_controller.v_showDay
    self.ui:setTableViewDataSource("m_tableViewTab", self.v_controller.v_tabArray)
    local cell = self.ui.m_tableViewTab:cellAtIndex(self.v_dayIndex)
    if cell then
        cell:setState(true)
    end
    
    -- 任务列表
    self:updateTask(CCInteger:create(self.v_dayIndex))
end

-- 更新剩余时间
function integrateKingRoadView:updateStamp(  )
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("182078", format_time(_time)))	--182078=剩余时间:{0}
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

-- 更新任务列表
function integrateKingRoadView:updateTask( data )
    Dprint("integrateKingRoadView:updateTask")
    if data then
        self.v_dayIndex = tolua.cast(data,"CCInteger"):getValue()
        self.ui.m_nodeTask:removeAllChildren()

        local _taskDay = {
            viewSize = self.ui.m_nodeTask:getContentSize(),
            commandName = "openservertask.king_way_finish_task",
            taskXMLName = "open_server_task",
            taskThemeName = "open_server_theme",
            taskArr={},
        }

        for i,v in ipairs(self.v_controller.v_taskTotalData) do
            local _day = tonumber(v.dayNum) or 0
            if _day == self.v_dayIndex then
                table.insert( _taskDay.taskArr, v )
            end
        end
        dump(_taskDay, "integrateKingRoadView:updateTask aaa  "..self.v_dayIndex)
        local _taskListView = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView"):create(self.ui.m_nodeTask:getContentSize(), _taskDay, 1)
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

-- 更是标题提示
function integrateKingRoadView:updateTapTip( data )
    if data and data:objectForKey("state") then
        local _taskId = data:valueForKey("taskId"):getCString()
        local _state = data:valueForKey("state"):intValue()
        Dprint("integrateKingRoadView:updateTapTip", _taskId, _state)
        self.v_controller:setTaskState(_taskId, _state)
        self.v_controller:updateTipsCount( )
        
        -- 更新顶部提示数量
        local dict = CCDictionary:create()
		dict:setObject(CCString:create("integrateKingRoad"), "1")
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
        
        CCSafeNotificationCenter:postNotification("integrateKingRoadTabCell:updateTipCount",CCInteger:create(self.v_dayIndex))
    end
end

function integrateKingRoadView:getGuideNode(key)
    if key == "LUA_UI_integrateKingRoadRewardGet" and self.v_taskListView then
        return self.v_taskListView:getGuideTargetNode()
    end
end

-- 点击信息
function integrateKingRoadView:onClickBtnInfo( )
    Dprint("integrateKingRoadView:onClickBtnInfo") 
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("176073") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 点击宝箱
function integrateKingRoadView:onClickBtnBox( )
    local _rewardId = self.v_controller.v_boxRewardId
    Dprint("integrateKingRoadView:onClickBtnBox", _rewardId)
    if _rewardId then
        local rwdData = GlobalData:call("getCachedRewardData", _rewardId)
        if rwdData then
            rwdData = arrayToLuaTable(rwdData)
        
            Drequire("game.CommonPopup.RewardShowAndGetView")
            local view = RewardShowAndGetView.create(rwdData, getLang("102139"))
            if not view then 
                return 
            end
            PopupViewController:call("addPopupView", view)
        else
	        GlobalData:call("checkAndRequestRewardData", _rewardId)
        end
    end
end

return integrateKingRoadView