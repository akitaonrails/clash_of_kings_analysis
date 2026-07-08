-- @Author: yanwei
-- @Date: 2022-06-16 11:28:21
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-16 11:28:21
-- 领主任务控制类
local LordTaskController = class('LordTaskController')
local LORDTASK_KEY_CHECK = 'lordtask_key_check'
local Guide_LordTask = 'guide_lordtask'

local instance = nil

function LordTaskController:getInstance()
    if not instance then
        instance = LordTaskController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
    end
    return instance
end

function LordTaskController:purge()
    instance = nil
end

function LordTaskController:ctor()
    self.m_checkState = '0' --'0'显示 '1'隐藏
    self:initCheckState()
    self.m_lord_task_cfg = nil
    self.m_taskData = {}
    self.m_loadData = false
    self.m_guideFinish = false
    self.m_clickTasks = {} --点击引导的task
end

-------------------协议-------------
--[[
    task_arr	arr
	taskId 		string 任务id
	process	int    任务进度
	state	int    任务状态 0、未完成 1、完成未领奖 2、已领奖

lordTask.data      领主任务面板
	task_arr		     arr   	 任务通用	
	curProgress 	     int   	 当前总进度
	awardIndex 	    string   已领奖索引(0开始分号间隔)
    rewards：所有奖励id 200361;200361;200363;200363;200364  (String)
    stages：所有阶段 10;20;50;100;200  (String)
]]
function LordTaskController:reqData()
    if not isFunOpenByKey('lord_task_open') or isCrossServerNow() then
        return
    end

    local params = nil --{{"num",CCInteger:create(1)}, {'actId', CCString:create(1)}}
    utils.requestServer('lordTask.data', params, nil, function ( tbl )
        self:parseData(tbl)
        gNotifierCenter:trigger(Events.LordTaskOnData, tbl)
	end )
end

function LordTaskController:testreqData()
    local params = nil
    local entry = nil
    entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function()
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entry)
        local tbl = {
            awardIndex = '0',
            rewards = '43001009;43001010;43001011;43001012;43001013',
            stages = '10;20;50;100;200',
            curProgress = '50',
            task_arr = {
                {
                    taskId = '53075100',
                    process = '1',
                    state = '0',
                },
                {
                    taskId = '53075200',
                    process = '1',
                    state = '0',
                },
                {
                    taskId = '53075300',
                    process = '1',
                    state = '0',
                }
            }
        }
        self:parseData(tbl)
        gNotifierCenter:trigger(Events.LordTaskOnData, tbl)
	end, 0, false)
end

function LordTaskController:parseData(tbl)
    -- 解析任务数据
    self.m_loadData = true
    self.m_taskData = tbl
    local task_arr = tbl.task_arr or {}
    local newList = {}
    for i,v in ipairs(task_arr) do
        newList[v.taskId] = v
        self:setBaseConfig(v)
    end
    tbl.task_arr = newList
    self:updateRedPoint()
end

function LordTaskController:getTaskData()
    return self.m_taskData
end

function LordTaskController:getTaskArr()
    return self.m_taskData.task_arr or {}
end

function LordTaskController:getTaskDataById(taskId)
    -- 取服务端的单个任务数据
    local task_arr = self:getTaskArr()
    return task_arr[taskId]
end

--[[
    lordTask.reward.task 		任务领奖
入参  taskId     string     任务id
	reward 		object   	通用奖励返回
        curProgress 	int   	 当前总进度
	addTaskArr 	arr   		新解锁任务(内部结构与task_arr相同，没有新解锁任务size=0)
]]
function LordTaskController:reqRewardTask(taskId)
    local params = {{'taskId', CCString:create(taskId)}}
    utils.requestServer('lordTask.reward.task', params, nil, function ( tbl )
        tbl.taskId = taskId
        self:parseRewardTask(tbl)
        gNotifierCenter:trigger(Events.LordTaskOnRewardTask, tbl)
	end )
end

function LordTaskController:parseRewardTask(tbl)
    -- body
    if not self:isLoadData() then
        return
    end
    local taskId = tbl.taskId
    local task_arr = self:getTaskArr()
    local taskObj = self:getTaskDataById(taskId)
    if taskObj then
        taskObj.state = '2'
    end
    self.m_taskData.curProgress = tbl.curProgress
    local addTaskArr = tbl.addTaskArr
    for i,v in ipairs(addTaskArr) do
        self:setBaseConfig(v)
        task_arr[v.taskId] = v
    end
    -- reward
    self:dealReward(tbl.reward)
    self:updateRedPoint()
end

function LordTaskController:dealReward(rewards)
    if not table.isNilOrEmpty(rewards) then
        createTableFlyReward(rewards)
    end
end

--[[
    lordTask.reward.process	    阶段奖励领奖
入参
	index		int  		阶段奖励索引 从0开始
反参
	reward 		object   	通用奖励返回
	awardIndex 	    string   已领奖索引(分号间隔)
]]
function LordTaskController:reqRewardProcess(index)
    local params = {{'index', CCInteger:create(index)}}
    utils.requestServer('lordTask.reward.process', params, nil, function ( tbl )
        self:parseRewardProcess(tbl)
        gNotifierCenter:trigger(Events.LordTaskOnRewardProcess, tbl)
	end )
end

function LordTaskController:parseRewardProcess(tbl)
    -- body
    if not self:isLoadData() then
        return
    end
    self.m_taskData.awardIndex = tbl.awardIndex
    self:dealReward(tbl.reward)

    self:updateRedPoint()
end

--[[
     push.user.common.task.change推送
    changeTaskArr
      通用任务结构
]]
function LordTaskController:pushChangeTask(tbl)
    local change_arr = tbl.changeTaskArr or {}
    local task_arr = self:getTaskArr()
    local change = false
    for i,v in ipairs(change_arr) do
        self:setBaseConfig(v)
        if v.baseConfig then
            task_arr[v.taskId] = v
            change = true
        end
    end
    if change then
        gNotifierCenter:trigger(Events.LordTaskOnChangeTask, tbl)
        self:updateRedPoint()
    end
end

function LordTaskController:setBaseConfig(taskObj)
    -- 添加配置
    if table.isNilOrEmpty(taskObj) then
        assert(false, "taskObj is nil")
        return
    end
    local taskId = taskObj.taskId
    local baseConfig = self:getLordTaskCfgById(taskId)
    taskObj.baseConfig = baseConfig
end

function LordTaskController:isLoadData()
    -- 是否得到数据
    return self.m_loadData
end

function LordTaskController:getLordTaskConfig()
    -- 任务表
    if not self.m_lord_task_cfg then
        local cfg = luaXmlController:getGroupByKey('luaxml_lord_task')
        self.m_lord_task_cfg = cfg
    end
    return self.m_lord_task_cfg
end

function LordTaskController:getLordTaskCfgById(taskId)
    self:getLordTaskConfig()
    return self.m_lord_task_cfg[taskId]
end

function LordTaskController:initCheckState()
    -- 大厅是否显示
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = LORDTASK_KEY_CHECK..'_'..myUid
    local tpe = cc.UserDefault:getInstance():getStringForKey(key, "0")
    self.m_checkState = tpe
    return tpe
end

-- 大厅是否显示
function LordTaskController:getCheckState()
    return self.m_checkState
end

-- 大厅是否显示
function LordTaskController:setCheckState(tpe)
    tpe = tpe or '0'
    tpe = tostring((tpe))
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = LORDTASK_KEY_CHECK..'_'..myUid
    cc.UserDefault:getInstance():setStringForKey(key, tpe)
    self.m_checkState = tpe
end

-- 主界面是否显示
function LordTaskController:checkMainOpen()
    local open = self:checkOpen()
    open = open and self.m_checkState=='0'
    open = open and SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN
    open = open and self:isLoadData()
    local mainLevel = FunBuildController:call("getMainCityLv")
    if mainLevel<=1 then
        open = open and (self.m_guideFinish or FunBuildController:call("IsHaveRecordeByKey", Guide_LordTask))
    end
    return open
end

-- 任务列表
--[[
    state 0、未完成 1、完成未领奖 2、已领奖
    （1）奖励是否已领取 待领取>不可领取
    （2）任务类型   主线任务>支线任务
    （3）任务ID    小>大
]]
function LordTaskController:getShowTaskList()
    local taskList = {}
    if not self:isLoadData() then
        return taskList
    end
    local task_arr = self:getTaskArr()
    for k,v in pairs(task_arr) do
        if v.state ~= '2' then
            table.insert(taskList, v)
        end
    end
    table.sort(taskList, function (a,b)
        local aState = a.state
        local bState = b.state
        if aState ~= bState then
            return aState == '1'
        end
        local aCfg = a.baseConfig
        local bCfg = b.baseConfig
        -- 避免aCfg或者bCfg为空
        if aCfg and bCfg then
            local aTaskType = aCfg.type
            local bTaskType = bCfg.type
            if aTaskType ~= bTaskType then
                return aTaskType<bTaskType
            end
        end
        return a.taskId<b.taskId
    end)
    return taskList
end

function LordTaskController:getTaskPlot()
    -- 获取当前故事情节
    if not self:isLoadData() then
        return ''
    end
    local plot = ''
    local task_arr = self:getTaskArr()
    for k,v in pairs(task_arr) do
        if v.state ~= '2' then
            local baseConfig = v.baseConfig
            local tpe = baseConfig.type -- 1主 2支 
            if tpe == '1' and not string.isNilOrEmpty(baseConfig.story_des) then
                plot = baseConfig.story_des
            end
        end
    end
    if string.isNilOrEmpty(plot) then
        -- 取默认的 <ItemSpec id="lord_task" k1="53161007"/><!--k1=完成所有主线任务，文字面板显示内容plotid-->
        plot = CCCommonUtilsForLua:getPropByIdGroup("data_config", "lord_task", "k1")
    end
    return plot
end

function LordTaskController:haveTip()
    --是否有提示
    if not self:isLoadData() then
        return false
    end
    local task_arr = self:getTaskArr()
    for k,v in pairs(task_arr) do
        if v.state ~= '2' then
            local baseConfig = v.baseConfig
            if baseConfig.untip == '1' and not self.m_clickTasks[v.taskId] then
                return true
            end
        end
    end
end
function LordTaskController:addClickTip(taskId)
    -- 点击任务
    local baseConfig = self:getLordTaskCfgById(taskId)
    if baseConfig.untip == '1' and not self.m_clickTasks[taskId] then
        self.m_clickTasks[taskId] = true
        gNotifierCenter:trigger(Events.LordTaskClickTask)
    end
end
--[[
    awardIndex 	    string   已领奖索引(0开始分号间隔)
    rewards：所有奖励id 200361;200361;200363;200363;200364  (String)
    stages：所有阶段 10;20;50;100;200  (String)
]]
function LordTaskController:getProcessData()
    -- 进度数据
    local awardIndex = self.m_taskData.awardIndex
    local rewards = self.m_taskData.rewards
    local stages = self.m_taskData.stages
    local nowProgress = tonumber(self.m_taskData.curProgress or 0)

    awardIndex = string.split(awardIndex, ';')
    rewards = string.split(rewards, ';')
    stages = string.split(stages, ';')
    local awardMap = {}
    for i,v in ipairs(awardIndex) do
        if not string.isNilOrEmpty(v) then
            awardMap[tonumber(v)] = true
        end
    end
    local _precessData = {}
    for i,v in ipairs(stages) do
        local _state = '2'
        if awardMap[i-1] then
            _state = '1'
        end
        if nowProgress<tonumber(v) then
            _state = '0'
        end
        local _top = tonumber(v)
        local _bottom = 0
        if i>1 then
            _bottom = stages[i-1]
            _bottom = tonumber(_bottom)
        end
        GlobalData:call("checkAndRequestRewardData", rewards[i])
        _precessData[i] = {
            reward = rewards[i], 
            state = _state, --0,不可领，灰色；1,已领取；2,可领取，金色
            target = _top, --top
            bottom = _bottom, --bottom
            curPro = nowProgress, --当前值
            index = i-1, --当前下标，从0开始
        }
    end
    return _precessData
end

function LordTaskController:checkProgressRewardGetAll()
    if not self:isLoadData() then
        return false
    end
    local awardIndex = self.m_taskData.awardIndex
    local stages = self.m_taskData.stages
    awardIndex = string.split(awardIndex, ';')
    stages = string.split(stages, ';')
    return #awardIndex == #stages
end

function LordTaskController:updateRedPoint()
    -- 刷新红点
    -- 日常小红点
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("lordTask"), "1")
	CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
	CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end


function LordTaskController:makeSoldiers(buildId,soldiersId)
    -- body

    local maxBuildId = FunBuildController:call("getMaxLvBuildByType", buildId)
        
        if not self.delaySchedule then
            -- body
            local function func(dt)
                -- body
                if self.delaySchedule then
                    -- body
                    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.delaySchedule)
                    self.delaySchedule = nil 
                end

                local view = nil
                if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
                    view = Drequire("game.productionSoldier.ProductionSoldierView_v2025"):create(tonumber(maxBuildId))
                    PopupViewController:call("addPopupInView", view)
                else 
                    view = Drequire("game.productionSoldier.ProductionSoldierView"):create(tonumber(maxBuildId))
                    PopupViewController:call("addPopupInView", view)
                end 
                -- local view = Drequire("game.productionSoldier.ProductionSoldierView"):create(tonumber(maxBuildId))
                -- PopupViewController:call("addPopupInView", view)
                 
                Dprint("soldiersId = ",soldiersId)
                local m_armyId = tostring(soldiersId)
                view:setSoldierIdAndNum(soldiersId,-1)
             
            end
            self.delaySchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(func ,1.5, false)
        end
        local scene = ImperialScene:call("getInstance")
        scene:call("onMoveToBuild",tonumber(buildId),false);

end
function LordTaskController:jumpTask(taskId)
    -- 跳转
    local taskConfig = self:getLordTaskCfgById(taskId)
    if table.isNilOrEmpty(taskConfig) then
        return
    end
    local gotype = taskConfig.gotype
    local gotype_para = taskConfig.gotype_para

    -- dump(gotype_para,"gotype_para")
    -- Dprint("gotype = ",gotype)

    if gotype == '1' then
        --引导跳转
        PopupViewController:call("removeAllPopupView")
    elseif gotype == '2' then
        PopupViewController:call("removeAllPopupView")
        gotype_para = string.split(gotype_para, ';')
        local goType = gotype_para[1]
        local goItemId = gotype_para[2]
        local open = gotype_para[3]
         
        if goType == '14' then --建筑跳转
            -- body
            if open and open == "1" then --打开并跳转
     
                local scene = ImperialScene:call("getInstance")
                scene:call("onMoveToPosAndOpenCreate", tonumber(goItemId), true);
              else 
                  CCCommonUtilsForLua.jumpToTarget( goType, goItemId)
              end  
        elseif  goType == '16' then 
            
            if  not open then
                -- body
                CCCommonUtilsForLua.jumpToTarget( goType, goItemId)
                return 
            end
    
            self:makeSoldiers(tonumber(goItemId),open)

        else
            
            CCCommonUtilsForLua.jumpToTarget( goType, goItemId)
        end

        
    end
end

function LordTaskController:setGuideFinish()
    self.m_guideFinish = true
    FunBuildController:call("SendRecordeToServer", Guide_LordTask) 
end

function LordTaskController:getMainTipsCount()
    -- 主界面按钮数量
    local count = 0
    if not self:isLoadData() then
        return count
    end
    local task_arr = self:getTaskArr()
    for k,v in pairs(task_arr) do
        if v.state == '1' then
            count = count+1
        end
    end
    return count
end

----------------日常奖励入口需要实现方法-------------------------
function LordTaskController:getViewKey()
    -- 活动的key
    return "lordTask"
end

function LordTaskController:checkOpen()
	local open = isFunOpenByKey('lord_task_open')
    open = open and (not isCrossServerNow())
    local listData = self:getShowTaskList()
    open = open and (not table.isNilOrEmpty(listData) or not self:checkProgressRewardGetAll())
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function LordTaskController:getTipsCount()
    local count = 0
    if not self:isLoadData() then
        return count
    end
    count = self:getMainTipsCount()
    -- 判断宝箱
    local awardIndex = self.m_taskData.awardIndex
    local stages = self.m_taskData.stages
    if string.isNilOrEmpty(stages) then
        return count
    end
    awardIndex = string.split(awardIndex, ';')
    stages = string.split(stages, ';')
    local awardMap = {}
    for i,v in ipairs(awardIndex) do
        if not string.isNilOrEmpty(v) then
            awardMap[tonumber(v)] = true
        end
    end
    local nowProgress = tonumber(self.m_taskData.curProgress or 0)
    for i,v in ipairs(stages) do
        local stage = tonumber(v)
        if stage>nowProgress then
            break
        end
        if not awardMap[i-1] then
            count = count+1
        end
    end
    return count
end

-- 必须实现的函数，创建对应页面
function LordTaskController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.lordTask.LordTaskNode"):create(viewSize)
    return view
end

-- 必须实现的函数
function LordTaskController:getObjName()
    return getLang('182250')--182250=领主任务
end

-- 必须实现的函数
function LordTaskController:getObjIcon()
    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/lordTask_face.plist')
    local pic = "lordTask_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end

return LordTaskController