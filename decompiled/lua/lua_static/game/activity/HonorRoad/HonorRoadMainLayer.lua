--[[ 
    荣耀之路主界面
 ]]
local HonorRoadMainLayer = class("HonorRoadMainLayer",function ()
    return cc.Layer:create()
end)

function HonorRoadMainLayer:create()
    local view = HonorRoadMainLayer.new()
    Drequire("game.activity.HonorRoad.HonorRoadMainView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function HonorRoadMainLayer:create(viewSize)
    local view = HonorRoadMainLayer.new()
    Drequire("game.activity.HonorRoad.HonorRoadMainView_ui"):create(view, 0)
    view.ui.m_bg:setPositionY(view.ui.m_bg:getPositionY() - 80)
    if view:initView() then
        return view
    end
end

function HonorRoadMainLayer:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    self.v_controller = require("game.activity.HonorRoad.HonorRoadController"):getInstance()
    --活动图
    CCLoadSprite:call("loadDynamicResourceByName", "RunningRing_face")
    local spr = nil
    local icon = CCLoadSprite:call("getSF", "honor_road_ad.png")
    if icon then
        spr = CCLoadSprite:call("createSprite", "honor_road_ad.png")
    else
        spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        spr:setScaleY(0.49)
    end
    self.ui.m_pNodeIcon:addChild(spr)
    return true
end

function HonorRoadMainLayer:onEnter()
    self.ui.m_titleTxt:setString(getLang("571019")) --571019=荣耀之路
    --刷新界面
    registerScriptObserver(self, self.update, "HonorRoadMainView:update")
    --刷新日期
    registerScriptObserver(self, self.updateTask, "HonorRoadTabCell:updateState")
    --刷新任务
    registerScriptObserver(self, self.updateTapTip, "msg.commonTaskView.finish")
    --刷新宝箱进度
    registerScriptObserver(self, self.updateProgressRwd, "HonorRoadMainView:updateProgressRwd")
    self.v_controller:reqData()
end

function HonorRoadMainLayer:onExit()
    unregisterScriptObserver(self,"HonorRoadMainView:update")
    unregisterScriptObserver(self,"HonorRoadTabCell:updateState")
    unregisterScriptObserver(self,"msg.commonTaskView.finish")
    unregisterScriptObserver(self,"HonorRoadMainView:updateProgressRwd")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

-- 更新界面
function HonorRoadMainLayer:update( )
    self:updateProgressRwd()
    -- 一级标签：按状态优先级定位（可领取 > 进行中 > 兜底Day1）
    self.v_dayIndex = self.v_controller:getDefaultDayIndex()
    self.ui:setTableViewDataSource("m_tableViewTab", self.v_controller.v_tabArray)
    local cell = self.ui.m_tableViewTab:cellAtIndex(self.v_dayIndex)
    if cell then
        cell:setState(true)
    end
    -- 剩余时间
    self.v_endTime = (tonumber(self.v_controller.v_endTime) or 0) / 1000
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
    -- 任务列表
    self:updateTask(CCInteger:create(self.v_dayIndex))
end

function HonorRoadMainLayer:updateProgressRwd()
    -- 进度宝箱
    local _precessData = self.v_controller.v_processData   
    --dump(_precessData,"hxq _precessData is ")
	if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 700)
        if _view then
            _view:setScaleX(0.95)
            self.ui.m_nodeReward:removeAllChildren()
            self.ui.m_nodeReward:addChild(_view)
        end
    end
end

-- 更新剩余时间
function HonorRoadMainLayer:updateStamp(  )
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(format_time(_time))	--182078=剩余时间:{0}
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            self.v_controller:tryDestroyIcon()-- 倒计时结束移除主界面入口
        end
    end
end

-- 更新任务列表
function HonorRoadMainLayer:updateTask( data )
    Dprint("HonorRoadMainLayer:updateTask")
    if data then
        self.v_dayIndex = tolua.cast(data,"CCInteger"):getValue()
        self.ui.m_nodeTask:removeAllChildren()

        local _taskDay = {
            viewSize = self.ui.m_nodeTask:getContentSize(),
            commandName = "festivalview.reward",
            taskXMLName = "honor_way_task",
            taskThemeName = "honor_way_theme",
            usePrioritySort = true, --【荣耀之路排序】启用优先级排序：可领取>进行中>已领奖，全部已领奖时按index升序
            commandExtParamTbl = {
                {name="activityId",type = 0,value="57386"},
                {name="rewardType",type = 1,value=1}
            },
            taskArr={},

        }

        for i,v in ipairs(self.v_controller.v_taskTotalData) do
            local _day = tonumber(v.dayNum) or 0
            if _day == self.v_dayIndex then
                table.insert( _taskDay.taskArr, v )
            end
        end
        local _taskListView = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView"):create(self.ui.m_nodeTask:getContentSize(), _taskDay, 1, {type = "HONOR_WAY"})
        self.ui.m_nodeTask:addChild(_taskListView)
    end
end

-- 更是标题提示
function HonorRoadMainLayer:updateTapTip( data )
    if data and data:objectForKey("state") then
        local _taskId = data:valueForKey("taskId"):getCString()
        local _state = data:valueForKey("state"):intValue()
        Dprint("hxqq HonorRoadMainLayer:updateTapTip", _taskId, _state)
        self.v_controller:setTaskState(_taskId, _state)      
        CCSafeNotificationCenter:postNotification("HonorRoadTabCell:updateTipCount",CCInteger:create(self.v_dayIndex))

        -- 更新顶部提示数量
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("integrateHonorRoad"), "1")
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    end
end

-- 点击信息
function HonorRoadMainLayer:onHelpBtnClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local params = {}
    params.title = getLang("102271")
    local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57386", "desc")
    params.info = getLang(desc) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return HonorRoadMainLayer