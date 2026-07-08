-- 7日任务系统

SevenDayTaskController = class('SevenDayTaskController')

_sevenDayTaskController = nil
function SevenDayTaskController.getInstance()
    if  nil == _sevenDayTaskController then 
        _sevenDayTaskController = SevenDayTaskController.new() 
    end
    return _sevenDayTaskController
end

function SevenDayTaskController:ctor()
    self.model = Drequire("game.SevenDayTask.SevenDayTaskModel"):create()
    self.cmd = Drequire("game.SevenDayTask.SevenDayTaskCmd"):create(self)
    self:getEvent():add(self.onEvent,self)
end

--初始化拉取数据
-- 返回
-- {
-- 	regTime long 玩家的注册时间

-- 	task_arr	jsonArray
-- 		id 		string 任务id
-- 		process	int    任务进度
-- 		state	int    任务状态 0、未完成 1、完成未领奖 2、已领奖
-- }
function SevenDayTaskController:initNetData(data)
    -- local regtime = data.regTime/1000
    -- local now = LuaController:call("getWorldTime")
    -- local days = utils.timeToDays(now - regtime)
    -- if days >= 7 then 
    --     days = 7
    -- end
    local days = tonumber(data.day)
    --开启新手7日任务系统
    --将服务器任务数据进行设置
    self.model:setTaskDatasFormNet(days, data)
    self:tryCreateIcon()
end

function SevenDayTaskController:updateNetData(data)
    -- local regtime = data.regTime/1000
    -- local now = LuaController:call("getWorldTime")
    -- local days = utils.timeToDays(now - regtime)
    local days = tonumber(data.day)
    self.model:setTaskDatasFormNet(days, data)
    if self.view ~= nil then 
        self.view:updateAll(self.model:getUIDataAll(),true)
    end
end

function SevenDayTaskController:reqNewData()
    self.cmd:reqData(false)
end

-- 功能是否打开
function SevenDayTaskController:isOpen()
    -- return true
    --为什么天数要以8天为期限呢？因为服务器按照自然日计算的，客户端注册时间按照实际注册时间计算的
    local open = CCCommonUtilsForLua:isFunOpenByKey("new_seven_days_task_open") 
    -- local regtime = PlayerInfoController:getRegTime()/1000
    -- local now = LuaController:call("getWorldTime")
    -- local day = utils.timeToDays(now - regtime)
    -- local canday = day <= 8
    -- return open and canday
    return open
end

function SevenDayTaskController:checkIcon()
    if self:isOpen() then
        self.cmd:reqData(true)
    end
end

function SevenDayTaskController:onEvent( tbl )
    if table.isNilOrEmpty( tbl ) then
        return
    end
    if string.isNilOrEmpty(tbl.eventType) then
        return
    end
    if table.isNilOrEmpty( tbl.data ) then
        return
    end

    if tbl.eventType == "taskGetReward" then --任务完成，获取奖励
        self.cmd:reqGetTaskReward(tbl.data.taskId)
    end

    if tbl.eventType == "goto" then --任务未完成，点击了详情 ，进行跳转
        self:onGoto(tbl.data)
    end

    if tbl.eventType == "switchDate" then --切换了日期
        self:onSwitchDate(tbl.data.index)
    end

    if tbl.eventType == "closeView" then --界面关闭了，取消定时器操作
        self.view = nil
        -- DataController.TimeEventController:removeTimeListener("updateSevenDayTaskControllerDateStatus")
    end

    if tbl.eventType == "getHeroReward" then -- 领取英雄奖励
        self.cmd:reqGetHeroReward()
    end
end

--领取任务奖励之后，调用此接口
-- 返回:
-- {
-- 	1.taskData JsonObject 单个的任务信息状态
-- 	{
-- 		id 		string 任务id
-- 		process	int    任务进度
-- 		state	int    任务状态 0、未完成 1、完成未领奖 2、已领奖
-- 	}
-- 	2.rewards JsonArray	奖励返回信息
-- }
function SevenDayTaskController:onTaskGetReward(data)
    --领取奖励 请求网络 -> 网络回调ctl -> 弹出领取界面 -> 数据传入model进行处理 -> 刷新ui task 数据 -> 有可能对应天数的任务都完成领取了，刷新天数

    local task = self.model:setTaskDataFormNet(data)

    if self.view ~= nil then 
        self.view:updateAll(self.model:getUIDataAll(task.unlocktime),false)
    end

    --刷新ui task 数据
    -- local index = task.unlocktime --此处应该根据taskId获取到是哪天的数据
    -- self:onSwitchDate(index)

    --有可能对应天数的任务都完成领取了，刷新天数
    -- local dateData = self.model:getUIDateDataWithAll()
    -- if self.view ~= nil then 
    --     self.view:updateDates(dateData)
    -- end

    --有可能所有的任务都完成了，可以领取英雄奖励
    -- local heroData = self.model:getUIHeroRewardData()
    -- if self.view ~= nil then 
    --     self.view:updateHeroData(heroData)
    -- end

    --界面数据刷洗完成，最后来个奖励提示弹窗动画吧
    if data.rewards ~= nil and #data.rewards > 0 then
        createTableFlyReward(data.rewards)
    end
end

-- 返回
-- {
-- 	1.finishState int 最后奖励领取标识 0、未完成 1、完成未领奖 2、已领奖
-- 	2.rewards JsonArray	奖励返回信息
-- }
function SevenDayTaskController:onGetHeroReward(data)

    self.model:updateHeroDataFormNet(data)

    --更新英雄奖励的状态
    local heroData = self.model:getUIHeroRewardData()
    if self.view ~= nil then 
        self.view:updateHeroData(heroData)
    end

    if data.rewards ~= nil and #data.rewards > 0 then
        createTableFlyReward(data.rewards)
    end
end

function SevenDayTaskController:onGoto(data)
    PopupViewController:call("removeAllPopupView")
    local taskId = data.taskId
    --进行引导跳转
    local taskData = self.model:getGoTypeInfo(taskId)
    if taskData.gotype == '1' then
        --引导跳转
        PopupViewController:call("removeAllPopupView")
    elseif taskData.gotype == '2' then
        local gotype_para = string.split(taskData.gotype_para, ';')
        local goType = gotype_para[1]
        local goItemId = gotype_para[2]
        CCCommonUtilsForLua.jumpToTarget( goType, goItemId)
    end

end

function SevenDayTaskController:onSwitchDate(index)
    if self.view ~= nil then 
        -- 得到日期，1-7
        if index==nil or index<1 or index > 7 then 
            Dprint( "SevenDayTaskController:onSwitchDate 天数非法：%d", index )
            return
        end
        local taskWithDate = self.model:getUITaskDataWithDate(index) --获取对应日期列表
        self.view:updateTaskData(taskWithDate)
        local dateData = self.model:getUIDateDataWithAll(index)
        self.view:updateDates(dateData)
    end
end

-- 当界面打开的时候，开启一个计时器，主要用于倒计时，查看是否有新的数的标签需要更新，如果7天的标签都打开了，那么则不开启计时器，计时器倒计时仅标记一次
--当界面关闭的时候，发送一个通知，关闭计时器
function SevenDayTaskController:showView()
    self.view = Drequire("game.SevenDayTask.view.SevenDayTaskMainView"):create()
    PopupViewController:addPopupView(self.view)
    -- self:registerDateStateTimer()
end

-- function SevenDayTaskController:registerDateStateTimer()
--     --先判断是否有必要开启计时器
--     if self.model:isLastDay() then 
--         return
--     end

--     local leftTimes = 0 --倒计时 时间，需要对下一天激活的间隔时长进行计算
--     local function callBack()
--         local dateData = self.model:getUIDateDataWithAll()
-- 		self:getInstance():getEvent():emit({data={date = dateData}, eventType = "updateDateData"})
--         --此处会有个bug，当用户倒计时到了之后，会进行下一轮倒计时，但事件可能对不上，应该以24小时重新计算。这块暂没有处理
-- 	end
-- 	DataController.TimeEventController:addTimeListener({
-- 		key = "updateSevenDayTaskControllerDateStatus",
-- 		offTime = leftTimes,
-- 		_callBack = callBack
-- 	})
-- end

function SevenDayTaskController:getIconConfig()
	return { iconName = "game.SevenDayTask.view.SevenDayTaskIcon", iconType = 6, order = 0, alone = 1}
end

function SevenDayTaskController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function SevenDayTaskController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

function SevenDayTaskController:getEvent()
    local ev = self.m_Event
    if not ev then
        ev = utils.getEventClass():create()
        self.m_Event = ev
    end
    return ev
end

function SevenDayTaskController:getRegTime()
    return self.model.regTime
end

function SevenDayTaskController:getLeftTimes()
    return self.model.leftTimes
end

function SevenDayTaskController:hasReward()
    return self.model:hasReward(self.model)
end

function SevenDayTaskController:pushChangeTask(taskObj)
    self.model:updateTaskStatus(taskObj)
end