--回归活动
local ReturnActCtl = class("ReturnActCtl")
local _ReturnActInstance = nil
function ReturnActCtl.getInstance()
    if  _ReturnActInstance == nil then
        _ReturnActInstance = ReturnActCtl.new()
    end
    return _ReturnActInstance
end
local LOCAL_POP_GUIDE_TASK = "local_pop_guide_task"

local nightCityTaskType = "365" --前往永夜城类型
function ReturnActCtl:ctor()
    self.actId = "57682"
    self.isReturnPlayer = false--是否是回归玩家
    self.isGuideTaskFinish = false--是否已经完成指引任务
    self.guideTaskReward = ""
    self.taskData = {}--回归任务数据
    self.loginData = {}--累计登录数据
   
end
function ReturnActCtl:getUIData()
  
        local data = 
        {
            {
                isSelect = false, 
                icon = "icon_king_return_login_new.png",
                title = getLang("52247460"),
                view = "game.activity.ReturnAct.ReturnActLoginView",
            },
            {
                isSelect = false,
                icon = "icon_king_return_task_new.png",
                title = getLang("52247463"),
                view = "game.activity.ReturnAct.ReturnActTaskView",
            },
        }

   
   return data
end
--登录协议处理---------------------------------
--是否是回归玩家，是否已经完成指引任务,指引任务原为前往永夜城特殊任务，策划改为需要支持其他任务
function ReturnActCtl:handleLoginData(dict)
    
    if dict:objectForKey("isNewReturnUser") then
        self.isReturnPlayer =  dict:valueForKey("isNewReturnUser"):getCString()  == "1"
    end
    if dict:objectForKey("isGetNewReturnGuide") then
       self.isGuideTaskFinish =  dict:valueForKey("isGetNewReturnGuide"):getCString()  == "1"
    end
    if dict:objectForKey("newReturnGuideReward") then
        self.guideTaskReward =  dict:valueForKey("newReturnGuideReward"):getCString() 
    end
    --策划改为需要支持其他任务添加的字段--
    if dict:objectForKey("newReturnGuideTaskId") then
        --指引任务id
        self.guideTaskId =  dict:valueForKey("newReturnGuideTaskId"):getCString() 
    end
    if dict:objectForKey("newReturnGuideTaskProcess") then
        --指引任务当前进度
        self.guideTaskNow =  dict:valueForKey("newReturnGuideTaskProcess"):getCString() 
    end
    if dict:objectForKey("newReturnGuideTaskTarget") then
        --指引任务目标值
        self.guideTaskTarget =  dict:valueForKey("newReturnGuideTaskProcess"):getCString() 
    end
end
function ReturnActCtl:checkIcon()
    if not self:checkOpen() then
        return
    end
    if not self.isReturnPlayer then
        return
    end

    --新回归服 活动与当前回归活动不可同时弹窗，新回归服优先级更高
    local newbackServerOpen = require("game.activity.backserver.invite.BackServerInviteController").getInstance():checkOpen()
    if newbackServerOpen then
        return
    end

    self:tryCreateIcon()
    if self.isGuideTaskFinish then
        return
    end

    if not CCLoadSprite:call("loadDynamicResourceByName", "ReturnAct_face") then
        return
    end
    local key = LOCAL_POP_GUIDE_TASK..PlayerInfoController:getUid()
    local value = cc.UserDefault:getInstance():getBoolForKey(key, false)  
    if not value then
       self:showGuideTask(true)
       cc.UserDefault:getInstance():setBoolForKey(key, true)  
   
    end
    
end
--领奖rewardType：0 指引奖励 1累计登录奖励 2 活跃宝箱 3 任务奖励 
function ReturnActCtl:reqReward(rewardType,para,index,day)
    local param = 
    {
     ["1"]= {"dayNum",CCInteger:create(para)},
     ["2"] =  {"boxProgress",CCInteger:create(para)},
     ["3"] =  {"taskId",CCString:create(para)}
    }
    utils.requestServer( 'festivalview.reward', 
        {{"activityId",CCString:create(self.actId)},{"rewardType",CCInteger:create(rewardType)},
        param[tostring(rewardType)]}, nil, function ( tbl )
        if not table.isNilOrEmpty(tbl.rewardArray) then
            createTableFlyReward(tbl.rewardArray)
        end 
        self:parseReward(tbl,rewardType,para,index,day)
    end ,nil)
end
function ReturnActCtl:parseReward(tbl,rewardType,para,index,day)
    --1累计登录奖励 2 活跃宝箱 3 任务奖励 
    if rewardType == 1 then
        local day = tonumber(para) + 1
        if self.loginData[day] then
            self.loginData[day].isReward = "1"
            self:getEvent('ReturnActLoginView_refresh'):emit()
        end
    elseif  rewardType == 2 then
        if self.taskData.boxInfo[index] then
            self.taskData.boxInfo[index].gained = true
        end
    elseif rewardType == 3 then
        local taskId = para
        local taskInfo =  self.taskData.taskInfo[day]
      
        local tasks = taskInfo.dayTaskArray
        if  tasks and tasks[index] then
            tasks[index].finishCount = "1"
        end 
        taskInfo.red = self:getDayTaskRedPoint(taskInfo)
        if tbl.newProgress then
            self.taskData.boxProgress =  tbl.newProgress
        end
        self:getEvent('ReturnActTaskView_refresh'):emit()
        local dict = CCDictionary:create()
        dict:setObject(CCInteger:create(taskInfo.red ), "red")
        dict:setObject(CCInteger:create(day), "index")
        CCSafeNotificationCenter:postNotification("ReturnActBtnCell_refreshRed",dict)
    end
end
--指引任务---------
------------------
function ReturnActCtl:reqGoGuideTask()
    if self.isReturnPlayer and not self.isGuideTaskFinish then
        local taskType =  CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info",  self.guideTaskId, "task_type")
        if taskType == nightCityTaskType then
            utils.requestServer( 'nightCity.switch', 
            {}, nil, function ( tbl )
            end ,nil)
        end
    end
end
--指引任务完成
function ReturnActCtl:pushReturnActGuideTaskFinish(tbl)
   self.isGuideTaskFinish = true
   self:showGuideTask()
end

--回归累登---------
------------------
--主界面
function ReturnActCtl:reqLoginData()
    utils.requestServer( 'festivalview.data', 
        {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
        --dump(tbl,"ReturnActCtl:reqData----")
        
        self:parseData(tbl)
       
    end ,nil)
end
function ReturnActCtl:parseData(tbl)
 
    --分组{{1,2,3},{4},{5,6,7},{8}...}
    self.loginData = {}
    self.loginDays = {}
    local list = {}
    local index = 1
    local index1 = 0
    for i,v in ipairs(tbl.info) do
        table.insert(self.loginData,v)
        if not self.loginDays[index] then
            local bgType = index%2 == 1 and 1 or 2
            self.loginDays[index] = {bgType = bgType,days = {}}
        end
        table.insert(self.loginDays[index].days,tonumber(v.dayNum))
        local rewards = GlobalData:call("getCachedRewardData", v.rewardId)
        if not rewards then
           table.insert(list,v.rewardId)
        end
        if i == (2*index + 1)  then
            index1 = 2*index+2
            index = index + 1
        end
        if i == index1  then
            index = index + 1
        end
        
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
    self:getEvent('ReturnActLoginView_refresh'):emit()
end

--回归任务---------
------------------
--主界面
function ReturnActCtl:reqTaskData()
    utils.requestServer( 'festivalview.data1', 
        {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
        --dump(tbl,"ReturnActCtl:reqData----")
        self:parseTaskData(tbl)
    end ,nil)
end
function ReturnActCtl:parseTaskData(tbl)
    self.taskData = tbl
    if tbl.boxInfo then
        self.taskData.awards = {}
        for i,v in ipairs(tbl.boxInfo ) do
            local data = {reward = v.rewardId,index = i ,target = tonumber(v.progress),
            gained = v.isReceive == "1"}
            table.insert( self.taskData.awards,data)
        end
    end

   
    local list = {}
    local function insertRewardList(rewardId)
        local rewards = GlobalData:call("getCachedRewardData", rewardId)
        if not rewards then
           table.insert(list,rewardId)
        end
    end
    if  not self:getIsSelectReward() then
        local bigRewardId = string.split(tbl.bigRewardPool,";")
        for i,rewardId in ipairs(bigRewardId) do
            insertRewardList(rewardId)
        end
    else
        for i,v in ipairs(tbl.taskInfo) do
            local day = tonumber(v.dayNum) + 1
            v.title = getLang("52247462",day)
            v.red = self:getDayTaskRedPoint(v)
            for j,task in ipairs(v.dayTaskArray) do
                task.day = day
                task.goType =  CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", task.taskId, "task_go_type")
                task.go =  CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", task.taskId, "task_go")
                task.dialog =  CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", task.taskId, "name"),--任务描述
                insertRewardList(task.rewardId)
            end
        end
        
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
     end
     self:getEvent('ReturnActTaskView_refresh'):emit()
   
end
--最终奖励选择
function ReturnActCtl:reqSelectReward(id)
    utils.requestServer( 'festivalview.reward1', 
        {{"activityId",CCString:create(self.actId)},{"rewardId",CCString:create(id)}}, nil, function ( tbl )
        --dump(tbl,"ReturnActCtl:reqData----")
        self:reqTaskData()
   
    end ,nil)
end
function ReturnActCtl:getIsSelectReward()
    return self.taskData.bigRewardId ~= "-1"
end
function ReturnActCtl:getTaskData()
    return self.taskData
end
function ReturnActCtl:getLoginData()
    return self.loginData
end
function ReturnActCtl:setGuidePic(posIndex,parent)
    local para =  CCCommonUtilsForLua:call("getPropByIdGroup",  "activity_panel", self.actId, "para"..posIndex)
    if para == "" then
        return
    end
    parent:removeAllChildren()
   -- para = "guide_oldman|0,0|1|0"
    local param = string.split(para,"|")
    local pic = CCLoadSprite:createSprite(param[1]..".png")
    parent:addChild(pic)
    local pos = string.split(param[2],",")
    pic:setPosition(ccp(tonumber(pos[1]),tonumber(pos[2])))
    if param[3] then
        pic:setScale( tonumber(param[3]) )
    end
    if param[4] then
        pic:setFlipX( param[4] == "1")
    end
end
function ReturnActCtl:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end
function ReturnActCtl:setTimeLeft(label)
    local et = ActivityController.getInstance():getActRangeTime(self.actId)
    if et and et  > 0 then
       et = et - GlobalDataCtr.timeZone*60*60
       utils.attachCDForLabel( label, et,nil,nil,nil,"4249502")
    end
end
--入口icon------------------------------------------------


function ReturnActCtl:getIconConfig()
    return { iconName = "game.activity.ReturnAct.ReturnActIcon", iconType = 2, order = 3 ,alone = 1}
 end

function ReturnActCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function ReturnActCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end


function ReturnActCtl:checkOpen()

    if not CCCommonUtilsForLua:isFunOpenByKey("new_return")  then 
       return false 
    end
    if not ActivityController.getInstance():isActivityOpenWithTime(self.actId) then
        return false
    end
    return true
end

function ReturnActCtl:showPopview()
    if not self:checkOpen() then
        return
    end
    if isCrossServerNow() then 
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return  
    end
    if not self.isGuideTaskFinish then
       self:showGuideTask()
    else
        local view = Drequire("game.activity.ReturnAct.ReturnActMainView"):create(self:getUIData())
        PopupViewController:addPopupInView(view)
    end
    
end
function ReturnActCtl:showGuideTask(isLoginPop)
    local view = Drequire("game.activity.ReturnAct.ReturnActGuideTask"):create(isLoginPop)
    PopupViewController:addPopupView(view)
end
--获得任务小红点
function ReturnActCtl:getDayTaskRedPoint(taskInfo)
  
    if taskInfo.isLogin == "0" then
        return 0
    end
    if table.isNilOrEmpty(taskInfo.dayTaskArray) then
        return 0
    end
    local red = 0
    for i,v in ipairs(taskInfo.dayTaskArray) do
        local isFinish =  tonumber(v.process) >= tonumber(v.targetNum)
        local isReward = v.finishCount == "1"
        if isFinish and not isReward then
            red = red + 1
        end
    end
    return red
end
function ReturnActCtl:sortTasks(taskInfo)
    if  taskInfo.isLogin == "0" then
        return
    end
    if table.isNilOrEmpty(taskInfo.dayTaskArray) then
        return 
    end
    local function getOrder(v)
        local order = 0
        local isFinish =  tonumber(v.process) >= tonumber(v.targetNum)
        local isReward = v.finishCount == "1"
        if  isReward then
            order = 2
        elseif not isFinish then
            order = 1
        end
        return order
    end
    table.sort(taskInfo.dayTaskArray,function (a,b)
        local orderA = getOrder(a)
        local orderB = getOrder(b)
        if  orderA == orderB then
            return tonumber(a.taskId) < tonumber(b.taskId)
        else
            return orderA < orderB
        end
    end)
end
function ReturnActCtl:purge()
    _ReturnActInstance = nil
end
return ReturnActCtl
