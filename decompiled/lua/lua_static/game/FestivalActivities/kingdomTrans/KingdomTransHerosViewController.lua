local KingdomTransHerosViewController = class("KingdomTransHerosViewController")

-----------------------消息协议-----------------------------
--请求主界面协议
local KingdomTransHerosViewCmd = class("KingdomTransHerosViewCmd", LuaCommandBase)
function KingdomTransHerosViewCmd.create(activityId,heroID)
    local ret = KingdomTransHerosViewCmd.new()
    ret:initWithName("festivalview.data1")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("processId", CCString:create(heroID))
    ret:send()
end

function KingdomTransHerosViewCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
     dump(tbl, "KingdomTransHerosViewController:handleReceive+++ ")
    if type(tbl) == "boolean" then
        Dprint("KingdomTransHerosViewCmd:handle error+++")
        return tbl
    end
   
    KingdomTransHerosViewController.getInstance():parseData(tbl)
    return true
end

--请求战争准备 国王数据
local KingdomTransWarPrepareKingCmd = class("KingdomTransWarPrepareKingCmd", LuaCommandBase)
function KingdomTransWarPrepareKingCmd.create()
    local ret = KingdomTransWarPrepareKingCmd.new()
    ret:initWithName("skill.state.get")
   -- ret:putParam("activityId", CCString:create(activityId))
    ret:send()
end

function KingdomTransWarPrepareKingCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
     dump(tbl, "KingdomTransWarPrepareKingCmd:handleReceive+++ ",10)
    if type(tbl) == "boolean" then
        Dprint("KingdomTransWarPrepareKingCmd:handle error+++")
        return tbl
    end
   
    KingdomTransHerosViewController.getInstance():parseWarPrepareKingData(tbl)
    return true
end


local KingdomTransWarPrepareTaskCmd = class("KingdomTransWarPrepareTaskCmd", LuaCommandBase)
function KingdomTransWarPrepareTaskCmd.create(activityId)
    local ret = KingdomTransWarPrepareTaskCmd.new()
    ret:initWithName("festivalview.data2")
    ret:putParam("activityId", CCString:create(activityId))
    ret:send()
end

function KingdomTransWarPrepareTaskCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
     
    if type(tbl) == "boolean" then
        Dprint("KingdomTransWarPrepareTaskCmd:handle error+++")
        return tbl
    end
   
    KingdomTransHerosViewController.getInstance():parseWarPrepareTaskData(tbl)
    return true
end

---战争准备领奖

local KingdomTransWarPrepareTaskRewardCmd = class("KingdomTransWarPrepareTaskRewardCmd", LuaCommandBase)
function KingdomTransWarPrepareTaskRewardCmd.create(activityId,taskId,type)
    local ret = KingdomTransWarPrepareTaskRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("id", CCString:create(taskId))
    ret:putParam("rewardType", CCInteger:create(type))
    ret:send()
end

function KingdomTransWarPrepareTaskRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
     dump(tbl, "KingdomTransWarPrepareTaskRewardCmd:handleReceive+++ ",10)
    if type(tbl) == "boolean" then
        Dprint("KingdomTransWarPrepareTaskRewardCmd:handle error+++")
        return tbl
    end

     if tbl.rewardArray then

        local allRewards = {}
        for k, v in pairs(tbl.rewardArray) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)    

    end
   
    KingdomTransHerosViewController.getInstance():parseWarPrepareTaskRewardData(tbl)
    return true

end


-------捐献--------------------------------------



local KingdomTransDonateItemCmd = class("KingdomTransDonateItemCmd", LuaCommandBase)
function KingdomTransDonateItemCmd.create(activityId,processId,itemId,useNum)
    local ret = KingdomTransDonateItemCmd.new()
    ret:initWithName("festivalview.donate")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("processId", CCString:create(processId))
    ret:putParam("itemId", CCString:create(itemId))
    ret:putParam("useNum", CCInteger:create(useNum))
   
    ret:send()
  
end

function KingdomTransDonateItemCmd:handleReceive(dict)

  
    local tbl = self:parseMsg(dict)
      
    if type(tbl) == "boolean" then
        Dprint("KingdomTransDonateItemCmd:handle error+++")
        return tbl
    end

    
    KingdomTransHerosViewController.getInstance():parseData(tbl)
    return true
end



--领奖  宝箱

local KingdomTransDonateGetRewardCmd = class("KingdomTransDonateGetRewardCmd", LuaCommandBase)
function KingdomTransDonateGetRewardCmd.create(activityId,rewardType, index, callback)
    local ret = KingdomTransDonateGetRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(activityId))  
    ret:putParam("rewardType", CCInteger:create(rewardType))  
    if index then
        ret:putParam("boxIndex", CCInteger:create(index))  
    end
    ret.callback = callback
   
    ret:send()
  
end

function KingdomTransDonateGetRewardCmd:handleReceive(dict)

  
    local tbl = self:parseMsg(dict)
    dump(tbl,"KingdomTransDonateGetRewardCmd------")
      
    if type(tbl) == "boolean" then
        Dprint("KingdomTransDonateItemCmd:handle error+++")
        return tbl
    end
    if self.callback then
        self.callback(tbl)
    else
        if tbl.rewardArray then

            local allRewards = {}
            for k, v in pairs(tbl.rewardArray) do
                allRewards[#allRewards + 1] = v
            end
            createTableFlyReward(allRewards)    
    
        end
        KingdomTransHerosViewController.getInstance():parseData(tbl)
    end

    return true
end






-----------------------消息协议-end----------------------------



local KingdomTransHerosViewInstance = KingdomTransHerosViewInstance or nil
function KingdomTransHerosViewController.getInstance()
	if KingdomTransHerosViewInstance == nil then
		KingdomTransHerosViewInstance = KingdomTransHerosViewController.new()
	end
	return KingdomTransHerosViewInstance
end

function KingdomTransHerosViewController:ctor()
        --王国英雄数据
        local heroData = CCCommonUtilsForLua:getGroupByKey("server_process_level") 

      
        self.heroData = {}
        self.heroIds = {}
        for k,v in pairs(heroData) do
            local heroID = v.hero_id
            table.insert( self.heroIds,heroID)
            v.bg_pic = CCCommonUtilsForLua:call("getPropByIdGroup", "general_base",heroID, "bg_pic")
            v.type =   CCCommonUtilsForLua:call("getPropByIdGroup", "general_base",heroID, "type")
            self.heroData[heroID] = v
        end
       
        --战争准备数据
        self.warPrepareKingData = {}
        self.warPrepareTaskData = {}
           self.donateData ={}
        
        self.effectPool = {}
        local effectPool =  CCCommonUtilsForLua:getGroupByKey("heroTheme_effect_pool") 
        for k,v in pairs(effectPool) do
            local effectId = v.effect_id
            if effectId ~= "" and not self.effectPool[effectId] then
                self.effectPool[effectId] = v
            end

        end
        self.actID = require("game.FestivalActivities.FestivalActKingdomTransController").getInstance().actID or ""
      

end


function KingdomTransHerosViewController:getIndexByHeroid(heroid)
  local index = 0

    for i=1,# self.heroIds do
         local heroID =  self.heroIds[i]
         if heroID == heroid then
            index = i
            break
         end
   
    end
    return index
end





function KingdomTransHerosViewController:reqData(heroID)
  
 
   if self.heroData[heroID].isReqHeroDataFlag  then
      return
   end
   
    KingdomTransHerosViewCmd.create(self.actID,heroID)
   
end
---请求主界面 协议
function KingdomTransHerosViewController:parseData( tbl)
     dump(tbl,"KingdomTransHerosViewController:parseData-----")

   if tbl.todayDonatePoints then
        self.todayDonatePoints = tonumber(tbl.todayDonatePoints)
     end

     if tbl.targetDonatePoints then
        self.targetDonatePoints = tonumber(tbl.targetDonatePoints)
     end
     
      if tbl.donateReward then
        self.donateReward = tbl.donateReward
      end


    if  tbl.infoDic.processId then

           local heroid = tbl.infoDic.processId   
            self.heroData[heroid].isReqHeroDataFlag = true

                   
       
             if tbl.kingdomLevel then
                self.heroData[heroid].kingdomLevel = tonumber(tbl.kingdomLevel) 
             end

             if  tbl.kingdomExp then
                self.heroData[heroid].kingdomExp = tonumber(tbl.kingdomExp)
             end

            

             if tbl.kingdomMaxExp then
                self.heroData[heroid].kingdomMaxExp = tonumber(tbl.kingdomMaxExp)
             end
             if tbl.donateStr then
                 self.heroData[heroid].donateItemsStr = tbl.donateStr
             end 
             ---作用号 数据处理
             if tbl.effect then
                local str = string.split(tbl.effect,"|")
                local effectText = {}
                for i=1,#str do
                     local groupStr = string.split(str[i],";")
                     if effectText[groupStr[1]] then
                         effectText[groupStr[1]] = effectText[groupStr[1]] + groupStr[2]
                     else
                      effectText[groupStr[1]] = groupStr[2]
                     end
                end

                 self.heroData[heroid].effectText = {}

               

                for k,v in pairs(effectText) do
                        
                    local  dialog =  self.effectPool[k].dialog
                    local isPercent =  self.effectPool[k].is_percent 
                     
                    local text = isPercent == "1" and "%" or ""
                    table.insert(self.heroData[heroid].effectText,getLang(dialog,v..text))          

                end
             end

             ---好感度
             if tbl.friendShip then
                local str = string.split(tbl.friendShip,";")
                 self.heroData[heroid].friendShip = ""
                for i=1,#str do
                     self.heroData[heroid].friendShip = self.heroData[heroid].friendShip .. getLang(str[i])
                end        
              
             end 
            


    end
    if not self.progressData then
        self.progressData = {}
    end
    if tbl.index2ScoreStr then
        self.progressData = {
            index2ScoreStr = tbl.index2ScoreStr,
            index2RewardStr = tbl.index2RewardStr,
            process = tbl.process,
            processBoxStr = tbl.processBoxStr,
        }
    elseif tbl.todayDonatePoints then
        self.progressData.process = tbl.todayDonatePoints
    end
  
       CCSafeNotificationCenter:postNotification("KingdomTransHerosView_refresh") 
       CCSafeNotificationCenter:postNotification("KingdomTransDonateView_refresh")

end


--------------战争准备数据处理----------
function KingdomTransHerosViewController:reqWarPrepareKingData(  )

  -- body
   KingdomTransWarPrepareKingCmd.create()
end
function KingdomTransHerosViewController:parseWarPrepareKingData( tbl )
  -- body

     self.warPrepareKingData.kingName = tbl.kingName or ""
     self.warPrepareKingData.name = tbl.name or ""
     self.warPrepareKingData.banner = tbl.banner or ""
     self.warPrepareKingData.kmsg = tbl.kmsg or ""
      self.warPrepareKingData.pic = tbl.pic  or ""
      dump(tbl,"parseWarPrepareKingData-----")

    CCSafeNotificationCenter:postNotification("KingdomTransWarPrepareView_refresh_kingdata") 

end

function KingdomTransHerosViewController:reqWarPrepareTaskData( )
  KingdomTransWarPrepareTaskCmd.create(self.actID)
end

function KingdomTransHerosViewController:parseWarPrepareTaskData( tbl )

  dump(tbl,"parseWarPrepareTaskData------",10)

   self.warPrepareTaskData.stage = tonumber(tbl.stage)
   self.warPrepareTaskData.activityStartTime = tonumber(tbl.activityStartTime)
   self.warPrepareTaskData.taskProcess = tbl.taskProcess
   self.warPrepareTaskData.serverTaskArray = {}

   if tbl.serverTaskArray then
      for i=1, #tbl.serverTaskArray do
          local time = tonumber(tbl.serverTaskArray[i].dayNum)*3600*24 + self.warPrepareTaskData.activityStartTime/1000- getWorldTime()
          --Dprint("time-------",getWorldTime(),time)
            local data = {}
             data.leftTime =  time
             data.progress = tonumber( tbl.serverTaskArray[i].process)
             data.target = tonumber(tbl.serverTaskArray[i].limit)
             data.isUnlock = time < 0 and true or false           
             data.taskId = tbl.serverTaskArray[i].id
                   ---当前时间
           
             data.content = ""
             local taskStr = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "server_task", data.taskId , "title"),";") 
             for i=1,#taskStr do
                data.content =  data.content .. getLang(taskStr[i])
             end            


            local reward = tbl.serverTaskArray[i].reward[1]
            local descStr = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "server_task",  data.taskId , "item_info"),";")
            data.itemdesc = ""
            for i=1,#descStr do
                  data.itemdesc =  data.itemdesc .. getLang(descStr[i])
            end
           
             data.itemNum = reward.value.num * tbl.serverTaskArray[i].num
             data.itemId = reward.value.id           
             data.itemType = reward.type == "7" and 0 or 1

              
             table.insert( self.warPrepareTaskData.serverTaskArray,data)

               

       end

   end

  
    dump(self.warPrepareTaskData.serverTaskArray,"serverTaskArray------",10)

    CCSafeNotificationCenter:postNotification("KingdomTransWarPrepareView_refresh") 

  
end


------------捐献数据处理-----------
function KingdomTransHerosViewController:getDonateData( heroId)
   
    --cell
 
      self.donateData[heroId] = {}
   

    local donateStr = string.split(self.heroData[heroId].donateItemsStr,"|")
      dump(donateStr,"getDonateData-----donateStr-")
    for i=1,#donateStr do
        local str = string.split(donateStr[i],";")       
        if #str > 1 then
           local tinfo = ToolController:call("getToolInfoForLua", tonumber(str[1]))
             local itemNum = 0
             if tinfo then
                itemNum = tinfo:call("getCNT")
             end

             local item = {}
             item.itemNum = itemNum
             item.itemId =  str[1]
             item.donatePoint = str[2]
            item.heroId = heroId
             table.insert( self.donateData[heroId],item)
           
           
           
        end
    end
  
    table.sort(  self.donateData[heroId], function(a, b) return a.itemId < b.itemId end)
    dump(self.donateData[heroId],"getDonateData------")

    return  self.donateData[heroId]
end

function KingdomTransHerosViewController:reqDonateItem(processId,itemId,useNum)
  -- body
   KingdomTransDonateItemCmd.create(self.actID,processId,itemId,useNum)

end

function KingdomTransHerosViewController:reqDonateGetReward (type)
  if self.todayDonatePoints < self.targetDonatePoints  then
    return
  end
   KingdomTransDonateGetRewardCmd.create(self.actID,type)
end

function KingdomTransHerosViewController:reqWarPrepareTaskReward( taskId,type)
    KingdomTransWarPrepareTaskRewardCmd.create(self.actID,taskId,type)
end

function KingdomTransHerosViewController:parseWarPrepareTaskRewardData(tbl)

       local taskId = tbl.infoDic.id
    dump(tbl,"parseWarPrepareTaskRewardData-----")
       
       for i=1, #self.warPrepareTaskData.serverTaskArray do
           if self.warPrepareTaskData.serverTaskArray[i].taskId == taskId then
                
                self.warPrepareTaskData.serverTaskArray[i].itemNum = 0
              break
           end
       end


         CCSafeNotificationCenter:postNotification("KingdomTransWarPrepareView_refresh") 
end

function KingdomTransHerosViewController:isNewProgress()
    return (not not self.progressData and self.progressData.index2ScoreStr)
end

function KingdomTransHerosViewController:getProgressData()
    return self.progressData
end

function KingdomTransHerosViewController:requestRewardOfProgressBar(index)
    KingdomTransDonateGetRewardCmd.create(self.actID, 3, tonumber(index), function(data)
        local index = tonumber(index)
        if self.progressData.processBoxStr and #self.progressData.processBoxStr > 0 then
            self.progressData.processBoxStr = self.progressData.processBoxStr..";"..index
        else
            self.progressData.processBoxStr = ""..index
        end
        
        local awards = data.rewardArray
        createTableFlyReward(awards)
    end)
end

return KingdomTransHerosViewController
