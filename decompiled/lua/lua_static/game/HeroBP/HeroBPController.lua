--英雄Bp 
--魔宠BP
local HeroBPConfig = Drequire("game.HeroBP.HeroBPConfig")
local HeroBPController = class("HeroBPController")
local _HeroBPInstance = nil

function HeroBPController.getInstance()
    if  _HeroBPInstance == nil then
        _HeroBPInstance = HeroBPController.new()
    end
    return _HeroBPInstance
end

function HeroBPController:ctor()
   ---- 0不能领取 1可以领取 2已经领取
   self.taskState = {
       NOT_FINISH = 0 ,
       FINISH_NOT_REWARD = 1,
       FINISH_AND_REWARD = 2,
   }
   self.actData = {}
end

function HeroBPController:getActData(actId)
    if self.actData[actId] then
       return self.actData[actId]
    end
end
--获得相应类型的数据
function HeroBPController:getTypeData(actId,index)
    local actData = self:getActData(actId)
    if not actData then return end
    local data = actData.taskTypeData[index]
    if not data then return end
    return data
end
--主界面信息
function HeroBPController:reqData(actId)
    actId = actId or "57607"
    local config = HeroBPConfig:getConfig(actId)
    utils.requestServer( config.uiProto, 
            {{"activityId",CCString:create(actId)}}, nil, function ( tbl )
               self:parseData(tbl, actId)
               self:postRedCount(actId)
            end, nil)

end
function HeroBPController:parseData(tbl,actId)
    --dump(tbl,"HeroBPController:parseData------",10)
    local actData = {} 
    --分类的任务ID
    actData.taskTypeData = {}
    local list = {}
    --英雄列表
    for i,v in ipairs(tbl.list) do
       local data = {
            heroId = v.generalId or v.magicPetId,---试炼英雄id 
            endTime = tonumber(v.endTime)/1000, --英雄试炼结束时间
            redDot = 0,--可领取奖励
            tasks = {},--相应的任务ID
        }
        
        data.title =  getLang(HeroBPConfig:getTitleName(actId,data.heroId))
      
       for j,info in ipairs( v.task_list) do 
            local task = {
                id = info.id,--任务ID
                type = i,
                rewardId = info.rewardId,---任务rewardID
                status= tonumber(info.status),--领取状态 -- 0不能领取 1可以领取 2已经领取
                giftId = info.exchangeId, --礼包ID
                buyTimes= tonumber(info.exchangeBuy),--购买次数
                buyLimit = tonumber(info.buyLimit),--购买上限
                now = tonumber(info.num or 0),---任务当前进度
                target = tonumber(info.targetNum),---任务目标进度
                dialogId = CCCommonUtilsForLua:call("getPropByIdGroup",  "general_battle_pass", info.id, "dialogId"),--任务描述
                giftRewardId = CCCommonUtilsForLua:call("getPropByIdGroup",  "general_battle_pass", info.id, "giftRewardId"),--礼包奖励rewardId
                actId = actId
            }
            if task.status == self.taskState.FINISH_NOT_REWARD then
                data.redDot =  data.redDot + 1
            end
             table.insert(data.tasks,task)
             local rewards = GlobalData:call("getCachedRewardData", task.rewardId)
             if not rewards then
                table.insert(list,task.rewardId)
             end
             local giftrewards = GlobalData:call("getCachedRewardData", task.giftRewardId)
             if not giftrewards then
                table.insert(list,task.giftRewardId)
             end
                
        end

        self:taskSort(data.tasks)
        table.insert( actData.taskTypeData,data)
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
     end
    self.actData[actId] = actData
    CCSafeNotificationCenter:postNotification("HeroBP_refresh")
end
function HeroBPController:taskSort(tasks)
    if table.isNilOrEmpty(tasks) then return end
    local function getOrder(task)
        local order = 2
         if task.status == self.taskState.FINISH_NOT_REWARD or  (task.status == self.taskState.FINISH_AND_REWARD and (task.buyTimes < task.buyLimit  or task.buyLimit == 0)) then
            order = 0
         elseif task.status == self.taskState.NOT_FINISH then
            order = 1
         end
         return order
    end

    table.sort(tasks,function(a,b)
        local orderA = getOrder(a) 
        local orderB = getOrder(b)
        if orderA == orderB then
            return tonumber(a.id) < tonumber(b.id)
        else
            return orderA < orderB
        end
    end)
end
--领奖
function HeroBPController:reqReward(id,typeIndex,index,actId)
    actId = actId or "57607"
    local config = HeroBPConfig:getConfig(actId)
    utils.requestServer( config.rewardProto, 
            {{"id",CCString:create(id)},{"activityId",CCString:create(actId)}}, nil, function ( tbl )
                local typeTasks =  self.actData[actId].taskTypeData[typeIndex]
               if typeTasks  then
                  local task = typeTasks.tasks[index]
                  if task.id == id then
                     task.status = self.taskState.FINISH_AND_REWARD
                     typeTasks.redDot = math.max(0,typeTasks.redDot - 1)
                  end
                  self:taskSort(typeTasks.tasks)
                  CCSafeNotificationCenter:postNotification("HeroBP_refresh")
                end
                if not table.isNilOrEmpty(tbl.reward) then
                    createTableFlyReward(tbl.reward)
                end
                self:postRedCount(actId)
           end ,nil)
end
--全部的未领取奖励
function HeroBPController:getRedDot( actId )
     actId = actId or "57607"
     local red = 0
     if not self.actData[actId] then
        return 0
     end
      local taskTypeData = self.actData[actId].taskTypeData
      if table.isNilOrEmpty(taskTypeData) then
        return 0
      end
      for i,v in ipairs(taskTypeData) do
          red = red + v.redDot
      end
      return red
end

--活动是否开启
function HeroBPController:isOpen(actId)
    actId = actId or "57607"
    if isCrossServerNow() then return false end
    local config = HeroBPConfig:getConfig(actId)
    if CCCommonUtilsForLua:isFunOpenByKey(config.funOpen) == false then return false end

    local isStart = ActivityController.getInstance():isActivityOpenWithTime(actId)
    return isStart
end

--创建英雄招募界面中的入口icon
function HeroBPController:createIcon(parent,actId)
    if not parent then return end
    actId = actId or "57607"
    if self:isOpen() then
         self:reqData(actId)
         local icon  = Drequire("game.HeroBP.HeroBPIcon"):create(actId)
         icon:setPosition(ccp(-66,-66))
         parent:addChild(icon)
    end
end

function HeroBPController:showPopView(actId)
    actId =  actId or "57607"
    if self:isOpen(actId) then
        local view = Drequire("game.HeroBP.HeroBPView"):create(actId)
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
   
end
--特殊任务目标值展示
function HeroBPController:getSpecialTargetNum(id)
    local type = CCCommonUtilsForLua:call("getPropByIdGroup",  "general_battle_pass", id, "type")
    if type == "163" or type == "164" then
        local para1 = CCCommonUtilsForLua:call("getPropByIdGroup",  "general_battle_pass", id, "para1")
        return para1
    end
end

----------------------- 一键领取奖励 -----------------------------
function HeroBPController:reqAllReward(taskIds, activityId)
    local params = {
        {'taskIds', CCString:create(taskIds)},
        {"activityId",CCString:create(activityId)}
    }
    utils.requestServer("bpCommon.onKeyReceive", params, nil, function ( tbl )
        -- 此处最多会有三个奖励，客户端进行合并
        local total = {}
        local function merge(rewardArray)
            if rewardArray then
                for _, rwd in ipairs(rewardArray) do
                    table.insert(total, rwd)
                end
            end
        end
        merge(tbl.rewardArray1)
        merge(tbl.rewardArray2)
        merge(tbl.rewardArray3)
        if table.getn(total) > 0 then createTableFlyReward(total) end
        CCSafeNotificationCenter:postNotification("HeroBP_OnAllReceive")
    end ,nil)
end
-----------------------------------------------------------------

function HeroBPController:getRedDotCount(actId)
    actId =  actId or "57607"

    if not self:isOpen(actId) then
        return 0
    end

    if table.isNilOrEmpty(self.actData)  then
        self:reqData(actId)
        return 0
    end

    return self:getRedDot(actId)
end

function HeroBPController:postRedCount(actId)
    actId =  actId or "57607"

    local count = self:getRedDotCount(actId)
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):addDot(actId,true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):removeDot(actId)
    end
end

return HeroBPController
