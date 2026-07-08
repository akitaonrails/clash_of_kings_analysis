local FestivalActivitiesBattlePassControllerNew = class("FestivalActivitiesBattlePassControllerNew")

-----------------------消息协议-----------------------------
--请求主界面协议
local FestivalActivitiesBattlePassCmd = class("FestivalActivitiesBattlePassCmd", LuaCommandBase)
function FestivalActivitiesBattlePassCmd.create(activityId)
    local ret = FestivalActivitiesBattlePassCmd.new()
    ret:initWithName("festivalview.data")
    ret:putParam("activityId", CCString:create(activityId))
    ret:send()
end

function FestivalActivitiesBattlePassCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FestivalActivitiesBattlePassCmd:handle error+++")
        return tbl
    end
    --dump(tbl, "MergeServerPrepareTaskCmd:handleReceive+++ ")
    FestivalActivitiesBattlePassControllerNew.getInstance():parseData(tbl)
    return true
end
---领奖协议
local FestivalActivitiesBattlePassGetRewardCmd = class("FestivalActivitiesBattlePassGetRewardCmd", LuaCommandBase)
function FestivalActivitiesBattlePassGetRewardCmd.create(activityId,rewardType,level,rewardtype)
    local ret = FestivalActivitiesBattlePassGetRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("rewardType",  CCInteger:create(tonumber(rewardType)))
    ret:putParam("level",  CCInteger:create(tonumber(level)))
    ret:putParam("type",  CCInteger:create(rewardtype))
    ret:send()
end

function FestivalActivitiesBattlePassGetRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FestivalActivitiesBattlePassGetRewardCmd:handle error+++")
        return tbl
    end
   -- dump(tbl, "MergeServerPrepareTaskCmd:handleReceive+++ ")
    if tbl.rewardArray then
        local allRewards = {}
        for k, v in pairs(tbl.rewardArray) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)
    end
    FestivalActivitiesBattlePassControllerNew.getInstance():parseGetLevelRewardData(tbl)
    return true
end


local FestivalActivitiesBattlePassGetTaskRewardCmd = class("FestivalActivitiesBattlePassGetTaskRewardCmd", LuaCommandBase)
function FestivalActivitiesBattlePassGetTaskRewardCmd.create(activityId,rewardType,taskId)
    local ret = FestivalActivitiesBattlePassGetTaskRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("rewardType", CCInteger:create(rewardType))
    ret:putParam("taskId", CCString:create(taskId))   
    ret:send()
end

function FestivalActivitiesBattlePassGetTaskRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FestivalActivitiesBattlePassGetTaskRewardCmd:handle error+++")
        return tbl
    end
    
    --dump(tbl, "FestivalActivitiesBattlePassGetTaskRewardCmd:handleReceive+++ ")
    FestivalActivitiesBattlePassControllerNew.getInstance():parseGetTaskRewardData(tbl)
    return true
end

local FestivalActivitiesBattlePassGetBoxRewardCmd = class("FestivalActivitiesBattlePassGetBoxRewardCmd", LuaCommandBase)
function FestivalActivitiesBattlePassGetBoxRewardCmd.create(activityId,num)
    local ret = FestivalActivitiesBattlePassGetBoxRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("num", CCInteger:create(num))
    ret:putParam("rewardType", CCInteger:create(3))
    ret:send()
end

function FestivalActivitiesBattlePassGetBoxRewardCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    if type(tbl) == "boolean" then
        Dprint("FestivalActivitiesBattlePassGetBoxRewardCmd:handle error+++")
        return tbl
    end
    --dump(tbl, "FestivalActivitiesBattlePassGetBoxRewardCmd:handleReceive+++ ")
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePassBoxView.getBoxRwd",params)
    -- FestivalActivitiesBattlePassControllerNew.getInstance():parseGetBoxRewardData(tbl)
    return true
end

---使用  vip道具 协议
local FestivalActivitiesBattlePassUseVipItemCmd = class("FestivalActivitiesBattlePassUseVipItemCmd", LuaCommandBase)
function FestivalActivitiesBattlePassUseVipItemCmd.create(activityId,useNum)
    local ret = FestivalActivitiesBattlePassUseVipItemCmd.new()
    ret:initWithName("festivalview.donate")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("useNum", CCInteger:create(useNum))
    ret:send()
end

function FestivalActivitiesBattlePassUseVipItemCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FestivalActivitiesBattlePassUseVipItemCmd:handle error+++")
        return tbl
    end
    FestivalActivitiesBattlePassControllerNew.getInstance():parseUseVipItemData(tbl)
    return true
end

-----------------------消息协议-end----------------------------

local FestivalActivitiesBattlePassInstance = FestivalActivitiesBattlePassInstance or nil
function FestivalActivitiesBattlePassControllerNew.getInstance()
	if FestivalActivitiesBattlePassInstance == nil then
		FestivalActivitiesBattlePassInstance = FestivalActivitiesBattlePassControllerNew.new()
	end
	return FestivalActivitiesBattlePassInstance
end

function FestivalActivitiesBattlePassControllerNew:ctor()
    self.taskData = {}
    self.levelData = {}
    self.leftTime = 0
    self.maxLevel = 0	
    self.vipPrice = 0
    self.rewardXMLData = {}
    
    local rewardXMLData = CCCommonUtilsForLua:getGroupByKey("battlepass_reward") 
    for k,v in pairs(rewardXMLData) do
        if not self.rewardXMLData[v.reward_type] then
            self.rewardXMLData[v.reward_type] = {}
        end
        self.rewardXMLData[v.reward_type][v.item] = v
    end
    -- dump(self.rewardXMLData, "self.rewardXMLData is: ")
end

function FestivalActivitiesBattlePassControllerNew:getActivityLeftTime()
    local leftTime = 0
    if CCCommonUtilsForLua:isFunOpenByKey("battlepass_new") then
        local act = ActivityController:call("getActObj", tostring(57753))
        if act then
            local startTime = act:getProperty("startTime")
            local endTime = act:getProperty("endTime")
            local now = getWorldTime()
            if startTime <= now and now < endTime then
                leftTime = endTime - now
            end
        end    
    end
    return leftTime
end

function FestivalActivitiesBattlePassControllerNew:reqData(activityId)
    FestivalActivitiesBattlePassCmd.create(activityId)
end

---请求主界面 协议
function FestivalActivitiesBattlePassControllerNew:parseData( tbl)
    -- dump(tbl,"FestivalActivitiesRankRwdsCtlr:parseData-----",10)
    if tbl.nextRefreshTime then
        self.resetTime = tonumber(tbl.nextRefreshTime)
    end

    local activityId = tbl.infoDic.activityId
    self.isVipUnlock = tbl.unlock ~= "0"
    local istrue = tbl.unlock == "0" 
  
    self.exchangeId = tbl.exchangeId or ""
    self.level = tonumber(tbl.level )or 0
    self.exp = tonumber(tbl.exp) or 0
    self.activityId =  activityId

    self.vipPrice = 0
    self.openBoxCfg = {}
    if tbl.openBoxCfg then
        self.openBoxCfg = tbl.openBoxCfg
    end
    self.commonRewardId = ""
    self.grandPrizeId = ""
    self.seniorRewardId = ""
    if self.openBoxCfg.commonRewardId then
        self.commonRewardId = self.openBoxCfg.commonRewardId
    end
    if self.openBoxCfg.grandPrizeId then
        self.grandPrizeId = self.openBoxCfg.grandPrizeId
    end
    if self.openBoxCfg.seniorRewardId then
        self.seniorRewardId = self.openBoxCfg.seniorRewardId
    end
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    local goldItem = GoldExchangeList[self.exchangeId]
    if goldItem ~= nil then
        local goldStr = goldItem.dollar
         self.vipPrice = LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id)      
    end 

    --处理任务数据
    self.taskData = {} 
    for k,v in pairs(tbl.taskArray or {}) do
        local item = {}
        item.type = "1"
        item.process =  v.process
        item.taskId = v.taskId
        item.reward = v.point
        item.target = v.targetNum
        item.title = CCCommonUtilsForLua:call("getPropByIdGroup", "battlepass_task", v.taskId, "task_dialog")
        item.jump_type =  CCCommonUtilsForLua:call("getPropByIdGroup", "battlepass_task", v.taskId, "task_go_type")
        item.jumpTarget =  CCCommonUtilsForLua:call("getPropByIdGroup", "battlepass_task", v.taskId, "task_go")
        item.index =  CCCommonUtilsForLua:call("getPropByIdGroup", "battlepass_task", v.taskId, "index")
        item.isreward = atoi(v.finishCount) >= 1
        if v.refresh == "3" then
                item.type = "1"
        elseif  v.refresh == "1" then
                item.type = "2"
        end          
        if  not self.taskData[item.type] then
            self.taskData[item.type] = {}
        end
        table.insert(self.taskData[item.type],item)            
    end

    self:sortTask()
    --dump(self.taskData,"FestivalActivitiesRankRwdsCtlr:parseData----taskData-",10)

    ---处理等级数据
    --------已领取等级奖励处理---------
    local freeStr = string.split(tbl.freeMark,";")
    local payStr = string.split(tbl.payMark,";")
    self.levelData = {}

     if tbl.levelConfigObject then        
         for k,v in pairs(tbl.levelConfigObject) do
            local item = {}  
            item.point =  tonumber(v.points)
            item.freeState = -1
            item.payState = -1
            item.level = tonumber(k)

            ---更新状态
            if  v.freeReward then
                item.freeReward = {}
                item.freeReward.itemId =  v.freeReward[1].value.id
                item.freeReward.itemNum =  v.freeReward[1].value.num
                if tonumber(v.freeReward[1].type) == RewardTypeConfig.R_EQUIP then
                    item.freeReward.type = 1
                elseif tonumber(v.freeReward[1].type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
                    item.freeReward.type = 2
                else
                    item.freeReward.type = 0
                end                
                item.freeReward.index = self.rewardXMLData["1"][item.freeReward.itemId] and tonumber(self.rewardXMLData["1"][item.freeReward.itemId].index) or 0
                 item.freeReward.hot = self.rewardXMLData["1"][item.freeReward.itemId] and (tonumber(self.rewardXMLData["1"][item.freeReward.itemId].hot) == 1 and true or false) or false
                  item.freeReward.blingScale = 0.6
                  for i=1,#freeStr do
                     if k == freeStr[i] then
                        item.freeState = 2
                        break
                     end
                  end

                  if  item.freeState < 0 then
                    item.freeState =  self.level >= tonumber(k) and 1 or 0
                  end
            end

            if  v.payReward and self.rewardXMLData["2"][v.payReward[1].value.id] then--rewardXMLData可能会nil，判断一下                 
                item.payReward = {}
                item.payReward.itemId =  v.payReward[1].value.id
                item.payReward.itemNum =  v.payReward[1].value.num
                if tonumber(v.payReward[1].type) == RewardTypeConfig.R_EQUIP then
                    item.payReward.type = 1
                elseif tonumber(v.payReward[1].type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
                    item.payReward.type = 2
                else
                    item.payReward.type = 0
                end
                item.payReward.index = tonumber(self.rewardXMLData["2"][item.payReward.itemId].index)
                item.payReward.hot = tonumber(self.rewardXMLData["2"][item.payReward.itemId].hot) == 1 and true or false
                item.payReward.blingScale = 0.6
                for i=1,#payStr do
                    if k == payStr[i] then
                        item.payState = 2
                        break
                    end
                end

                if  item.payState < 0 then
                    item.payState =  (self.isVipUnlock and self.level >= tonumber(k) ) and 1 or 0
                end
            end
            if item.level > 0 then
                table.insert( self.levelData,item)  
            end                 
         end
     end
    if self.levelData and #self.levelData > 0 then
        table.sort( self.levelData,function (a,b)
            return atoi(a.level) < atoi(b.level)
        end)
        --更新每一个等级的需要积分
        for i=1, #self.levelData do
            if  self.levelData[i].level > 0 and i > 1 then
                self.levelData[i].curLevelPoint = self.levelData[i-1].point + self.levelData[i-1].curLevelPoint
            else
                self.levelData[i].curLevelPoint = self.levelData[i].point or 0
            end  
        end

        self.maxLevel = self.levelData[#self.levelData].level
    end     

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(0), "type")
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_refresh",dict) 

     --刷新icon小红点
    local count = self:getAllCanGetRewardCount()
    local dict1 = CCDictionary:create()
    dict1:setObject(CCString:create(count), "finishTaskNum")
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePassIconRedDot_refresh",dict1)
end

--获得可领取奖励领取数
function FestivalActivitiesBattlePassControllerNew:getCanGetRewardCount(type)
    local count = 0
    local typeId = tostring(type)
    -- dump(self.taskData[typeId],"getCanGetRewardCount---")
    if self.taskData[typeId] then
        for i=1, #self.taskData[typeId] do
            local data = self.taskData[typeId][i]
            if tonumber(data.process )>= tonumber(data.target) and not data.isreward then
                count = count +1
            end
        end
    end
    return count   
end

--获得任务全部可领取的数据
function FestivalActivitiesBattlePassControllerNew:getAllCanGetRewardCount()
    local count = 0
    for i=1,2 do
        count =  count + self:getCanGetRewardCount(i)        
    end
    return count
end

function FestivalActivitiesBattlePassControllerNew:sortTask()
    if self.taskData then
        local function sortByOrder( a,b )
            local isRewardA = a.isreward == true and 1 or 0
            local isRewardB = b.isreward == true and 1 or 0
            local indexA = tonumber(a.index) or 0
            local indexB = tonumber(b.index) or 0
            -- Dprint("FestivalActivitiesBattlePassControllerNew----",isRewardA,isRewardB)
            if isRewardA == isRewardB then
                local processA = tonumber(a.process) or 0
                local processB = tonumber(b.process) or 0
                local targetA = tonumber(a.target) or 0
                local targetB = tonumber(b.target) or 0
                local isCompA = processA >= targetA
                local isCompB = processB >= targetB
                if isCompA == isCompB then
                    return indexA < indexB
                else
                    return isCompA
                end
            else
                return isRewardA < isRewardB
            end
            return indexA < indexB
        end 
        if self.taskData["1"] then
            table.sort(self.taskData["1"], sortByOrder)
        end
        if self.taskData["2"] then
            table.sort(self.taskData["2"], sortByOrder)
        end
    end 
end

function  FestivalActivitiesBattlePassControllerNew:getItemColor(itemId,type)
    local tinfo = nil
    local color = 0
    if type == 0 then
        tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
        color = atoi(tinfo:getProperty("color")) 
    elseif type == 1 then
        tinfo = EquipmentController:call("getInstance"):call("getEquipInfoById", tonumber(itemId)) 
        color =  tonumber(tinfo:call("getColor")) 
    end
    return color
end

function FestivalActivitiesBattlePassControllerNew:getRewardsByType(type)
    if not self.rewardData then
        self.rewardData = {}
    end
    if self.rewardData[type] then
        return self.rewardData[type]
    end
    self.rewardData[type] = {}

    local tempFreeReward = {}
    local tempPayReward = {}

    local function handleRewards( tempReward,item )
        if tempReward[item.itemId] then
            tempReward[item.itemId].itemNum =  tempReward[item.itemId].itemNum + item.itemNum
        else
            tempReward[item.itemId] = {}
            for k,v in pairs(item) do
                tempReward[item.itemId][k] = v
            end
            --tempReward[item.itemId] = item
            if tempReward[item.itemId].hot then
                tempReward[item.itemId].isBling =  tempReward[item.itemId].hot == true and true or false
            end
        end
       
    end 
    for i=1,#self.levelData do
       local  item = self.levelData[i]
       if type == 1 and item.freeReward then
            handleRewards(tempFreeReward,item.freeReward)
           --table.insert(self.rewardData[1],item.freeReward)
       elseif type == 2 and item.payReward then
          handleRewards(tempPayReward ,item.payReward)
           --table.insert(self.rewardData[2],item.payReward)
       end      
    end

    --转成列表形式
    for k,v in pairs(tempFreeReward) do
       table.insert(self.rewardData[1],v)
    end

    for k,v in pairs(tempPayReward) do
       table.insert(self.rewardData[2],v)
    end

    table.sort(self.rewardData[type],function (a,b)
         return tonumber(a.index) < tonumber(b.index)
    end)
    return self.rewardData[type] 
end

function FestivalActivitiesBattlePassControllerNew:reqGetLevelRewardData(activityId,rewardType,level,type)
    Dprint("reqGetLevelRewardData",activityId,rewardType,level,type)
    FestivalActivitiesBattlePassGetRewardCmd.create(activityId,rewardType,level,type)
end

function FestivalActivitiesBattlePassControllerNew:parseGetLevelRewardData(tbl)
    --dump(tbl,"FestivalActivitiesBattlePassControllerNew----parseGetLevelRewardData---")
    local level = tonumber(tbl.infoDic.level)
    local rewardtype = tonumber(tbl.infoDic.type)

    for i=1,#self.levelData do
          if self.levelData[i].level == level then
             if rewardtype == 0 then
                  self.levelData[i].freeState = 2
             elseif  rewardtype == 1 then
                 self.levelData[i].payState = 2
             end

             break
          end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(1), "type")
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_refresh",dict) 
end


function FestivalActivitiesBattlePassControllerNew:reqGetTaskRewardData(activityId,rewardType,taskId)
    FestivalActivitiesBattlePassGetTaskRewardCmd.create(activityId,rewardType,taskId)
end

function FestivalActivitiesBattlePassControllerNew:parseGetTaskRewardData(tbl)
    self.level = tonumber(tbl.level)
    self.exp = tonumber(tbl.exp)
    local taskId = tbl.infoDic.taskId
    for k,v in pairs(self.taskData) do
         for i=1,#v do
            if v[i].taskId == taskId then
                v[i].isreward = true
                break
            end
         end
    end  

    self:sortTask()
     --更新 等级奖励状态 
     for i=1,#self.levelData do
         if self.level >=  self.levelData[i].level then
            if  self.levelData[i].freeState == 0 then
                self.levelData[i].freeState =1
            end
            if self.isVipUnlock and  self.levelData[i].payState == 0 then
                self.levelData[i].payState = 1
            end
         end

     end

  --dump( self.taskData,"FestivalActivitiesBattlePassControllerNew----")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(2), "type")    

    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_refresh",dict) 

    --刷新icon小红点
    local count = self:getAllCanGetRewardCount()
     local dict1 = CCDictionary:create()
    dict1:setObject(CCString:create(count), "finishTaskNum")
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePassIconRedDot_refresh",dict1)
end

function FestivalActivitiesBattlePassControllerNew:reqGetBoxRewardData(activityId,num)
    FestivalActivitiesBattlePassGetBoxRewardCmd.create(activityId,num)
end

function FestivalActivitiesBattlePassControllerNew:parseGetBoxRewardData(tbl)
    --dump(tbl,"clytestparseGetBoxRewardData")
    if tbl.commonRewardArray then
        local allRewards = {}
        for k, v in pairs(tbl.commonRewardArray) do
            allRewards[#allRewards + 1] = v
        end
        for k, v in pairs(tbl.extraRewardArray) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)
    end
end

function FestivalActivitiesBattlePassControllerNew:reqUseVipItem(activityId,useNum)
     FestivalActivitiesBattlePassUseVipItemCmd.create(activityId,useNum)
end

function FestivalActivitiesBattlePassControllerNew:parseUseVipItemData(tbl)
    -- dump(tbl,"FestivalActivitiesBattlePassControllerNew---parseUseVipItemData--")
    self.level = atoi(tbl.newLevel)

     --更新 等级奖励状态 
     for i=1,#self.levelData do
         if self.level >=  self.levelData[i].level then
            if  self.levelData[i].freeState == 0 then
                self.levelData[i].freeState =1
            end
            if self.isVipUnlock and  self.levelData[i].payState == 0 then
                self.levelData[i].payState = 1
            end
         end

     end
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_refresh",dict) 
end

return FestivalActivitiesBattlePassControllerNew