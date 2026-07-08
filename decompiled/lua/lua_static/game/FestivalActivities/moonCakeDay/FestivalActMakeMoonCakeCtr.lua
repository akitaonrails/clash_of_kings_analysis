local FestivalActMakeMoonCakeCtr = class("FestivalActMakeMoonCakeCtr")


---------只做月饼-----

local FestivalActMakeMoonCakeMakeCmd = class("FestivalActMakeMoonCakeMakeCmd",LuaCommandBase)
function FestivalActMakeMoonCakeMakeCmd.create(actID)
	-- dump(actID,"FestivalActMakeMoonCakeMakeCmd")
	local ret = FestivalActMakeMoonCakeMakeCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(actID))
 
	ret:send() 
end

function FestivalActMakeMoonCakeMakeCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
   -- dump(tbl,"FestivalActMakeMoonCakeMakeCmd:handleReceive")
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActMakeMoonCakeCtr.getInstance():parseMakeData(tbl)
    
  
   
    return true
end


---------交易信息-----

local FestivalActMakeMoonCakeTradeHallCmd = class("FestivalActMakeMoonCakeTradeHallCmd",LuaCommandBase)
function FestivalActMakeMoonCakeTradeHallCmd.create()
 
  local ret = FestivalActMakeMoonCakeTradeHallCmd.new()
  ret:initWithName("serverTrade.info")
  ret:putParam("trade_key", CCString:create("mid_autumn_2019"))
  ret:send() 
end

function FestivalActMakeMoonCakeTradeHallCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
 
    if type(tbl) == "boolean" then
       
        return tbl
    end
    FestivalActMakeMoonCakeCtr.getInstance():parseTradeHallData(tbl)
    
  
   
    return true
end


---------交易动作-----

local FestivalActMakeMoonCakeTradeCmd = class("FestivalActMakeMoonCakeTradeCmd",LuaCommandBase)
function FestivalActMakeMoonCakeTradeCmd.create(uid,cmdName)
    cmdName = cmdName == nil and "serverTrade.trade" or cmdName
  local ret = FestivalActMakeMoonCakeTradeCmd.new()
  ret:initWithName(cmdName)
  ret:putParam("uuid",  CCString:create(uid))
  ret:putParam("trade_key", CCString:create("mid_autumn_2019"))
  ret:send() 
end

function FestivalActMakeMoonCakeTradeCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
 
    if type(tbl) == "boolean" then
       
        return tbl
    end
    FestivalActMakeMoonCakeCtr.getInstance():parseTradeData(tbl)
    
  
   
    return true
end





---------发送交易信息

local FestivalActMakeMoonCakeStartTradeCmd = class("FestivalActMakeMoonCakeStartTradeCmd",LuaCommandBase)
function FestivalActMakeMoonCakeStartTradeCmd.create(formId,toId,num)
    Dprint("FestivalActMakeMoonCakeStartTradeCmd----",formId,toId,num)
	local ret = FestivalActMakeMoonCakeStartTradeCmd.new()
	ret:initWithName("serverTrade.start")
	ret:putParam("from_item_id", CCString:create(formId))
  ret:putParam("to_item_id", CCString:create(toId))
  ret:putParam("itemCount", CCInteger:create(num))
	 ret:putParam("trade_key", CCString:create("mid_autumn_2019"))
	ret:send() 
end



function FestivalActMakeMoonCakeStartTradeCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
	
    if type(tbl) == "boolean" then
      
        return tbl
    end
   	-- dump(tbl,"FestivalActMakeMoonCakeStartTradeCmd-----")
	 FestivalActMakeMoonCakeCtr:getInstance():parseStartData(tbl)
  
   
    return true
end





-------------------------------- cmd end --------------------------------
local  FestivalActMakeMoonCakeInstance = nil

local FestivalActMakeMoonCakeInstance = FestivalActMakeMoonCakeInstance or nil
function FestivalActMakeMoonCakeCtr.getInstance()
	if FestivalActMakeMoonCakeInstance == nil then
		FestivalActMakeMoonCakeInstance = FestivalActMakeMoonCakeCtr.new()
	end
	return FestivalActMakeMoonCakeInstance
end

function FestivalActMakeMoonCakeCtr:ctor()
     self.activityId = "57436"
    self.moonCakeData = {}
    self.tradeData = {}
    self.allRewards = {}
    self.tradeMaxNum = 0
    self.tradeMinNum = 0
    self.isTradeAll = false
    self.curDayMaterialID = ""
    self.curDay = 0
    self.tradeCD = 0
    self.isRed = fasle
   local  minTradeNum = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "minTradeNum")
    self.minTradeNum =  minTradeNum == "" and 5 or tonumber(minTradeNum)

   self.items = {"36001011","36001012","36001013","36001014","36001015"}

 
   -- self.items = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "material"),";")
    
   

end

function FestivalActMakeMoonCakeCtr:reqData()
  
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring( self.activityId))
end




function FestivalActMakeMoonCakeCtr:parseData(tbl, params)
	 dump(tbl,"FestivalActMakeMoonCakeCtr:parseData-----")

   self.moonCakeData = {}
   
    self.curDay = tbl.days == nil and 0 or tonumber(tbl.days)
    local endTime = tbl.start == nil and 0 or tonumber(tbl.start)


   if tbl.configs  and #tbl.configs > 0 then
        for i=1,#tbl.configs do

          local day = tbl.configs[i].day == nil and 1 or tonumber(tbl.configs[i].day)
            local data = {}
            data.mooncake = {}
     
            data.mooncake.type = 0
            data.mooncake.itemId = tbl.configs[i].moon_cake_id == nil and "" or tbl.configs[i].moon_cake_id   

            data.rewardId = tbl.configs[i].reward == nil and "" or tbl.configs[i].reward

            data.name = getLang(CCCommonUtilsForLua:call("getPropById", data.mooncake.itemId, "name"))
            data.time = endTime + (day-1) * 24 * 3600*1000
            local item = {}
            item.type = 0
            item.itemId = tbl.configs[i].material_id == nil and "" or tbl.configs[i].material_id
            local item2Info = ToolController:call("getToolInfoForLua",tonumber(item.itemId))            
            item.num = item2Info == nil and 0 or item2Info:call("getCNT")
            data.item = item

            data.needItem = tbl.configs[i].material_num == nil and 0 or tonumber(tbl.configs[i].material_num)


            ---判定状态
            local stateArr = tbl.reward_status == nil and {} or tbl.reward_status

            if self.curDay ~= day then
                   data.state = 0
            else
              self.curDayMaterialID = item.itemId
              
                if tonumber(stateArr[day]) == 1 then
                    data.state = 3           

                else
                    data.state =  (item.num >0 and item.num >=  data.needItem) and 2 or 1
                end
            end
           -- 0 时间没到不能只作   1  可以制作 数量不够   2 可以制作数量够了  3 已经做完了
            table.insert( self.moonCakeData,data)

        end

   end



  
	CCSafeNotificationCenter:postNotification("FestivalActMakeMoonCake_refresh")
end
function FestivalActMakeMoonCakeCtr:updateAfterMakeDayData( day )
    if day < 1  or day > #self.moonCakeData then
      return
    end
    if self.moonCakeData[day] then
        self.moonCakeData[day].state = 3
        self.moonCakeData[day].item.num = self.moonCakeData[day].item.num - self.moonCakeData[day].needItem
    end
end
function FestivalActMakeMoonCakeCtr:getMinTradeNum( formId,toid)
    
     if self.tradeConfig and #self.tradeConfig then

        for i=1,#self.tradeConfig do
             local item = self.tradeConfig[i]
              local itemTbl = {} 
              itemTbl[item.tradeFromId] = true
              itemTbl[item.tradeToId] = true
            
            
               if itemTbl[formId] and itemTbl[toid]  then
                

                  if formId == item.tradeFromId then
                      
                      return tonumber(item.fromNum)
                  else
                    
                      return tonumber(item.toNum)
                  end

               end

        end

     end

     return 1
     
end

function FestivalActMakeMoonCakeCtr:reqTradeHall() 
    
    FestivalActMakeMoonCakeTradeHallCmd.create()

end


function FestivalActMakeMoonCakeCtr:parseTradeHallData(tbl)
    -- dump(tbl,"FestivalActMakeMoonCakeCtr:parseTradeHallData------",10)

    self.tradeConfig = tbl.trade_configs == nil and {} or tbl.trade_configs

    self.tradeMaxNum = tbl.max_item_num == nil and 0 or tonumber(tbl.max_item_num)
    self.tradeCD = tbl.replace_cool_down == nil and 0 or tonumber(tbl.replace_cool_down)/1000
    self.tradeData = {}

    if  tbl.self_trades then
         self.isTrade = #tbl.self_trades > 0 
    end

    if  tbl.self_trades and #tbl.self_trades > 0  then
            for i=1,#tbl.self_trades do
                 table.insert(tbl.trades,tbl.self_trades[i])
            end
    end
    
  
     if tbl.trades and #tbl.trades > 0 then

          

          for i=1, #tbl.trades do
          
          local data = {}
          data.playerPic = tbl.trades[i].user_info.pic
          data.uid = tbl.trades[i].user_info.uid
          data.playerPicver = tbl.trades[i].user_info.picVer
          data.name = "["..tbl.trades[i].user_info.allianceName.."]"..tbl.trades[i].user_info.name
          data.uuid = tbl.trades[i].uuid
          local item1 = {}
          item1.itemId = tbl.trades[i].from_item_id
          item1.num = tonumber(tbl.trades[i].remain_count)
          item1.type = 0
          
          data.item1 = item1

          local item2Info = ToolController:call("getToolInfoForLua",tonumber(tbl.trades[i].to_item_id))
          local cnt = item2Info == nil and 0 or item2Info:call("getCNT")
          local item2 = {}
          item2.itemId = tbl.trades[i].to_item_id
          item2.num = self.isTradeAll and math.min(cnt,item1.num) or tonumber(tbl.trades[i].from_count)
          item2.fromCount = tonumber(tbl.trades[i].from_count)
          item2.type = 0
          data.item2 = item2         
          data.endTime = tonumber(tbl.trades[i].endTime)
          data.leftTime = data.endTime/1000 - getTimeStamp()

         
          data.isCanTrade = data.leftTime > 0 and cnt >= item2.fromCount and item1.num > 0


          table.insert(self.tradeData,data)
         
       
         end
         table.sort( self.tradeData, function ( a,b )
            ---排序 当天
            if  a.item1.itemId == b.item1.itemId then
               return a.endTime < b.endTime 
            end
            if  a.item1.itemId == self.curDayMaterialID  then
                return true
            end 
            if b.item1.itemId == self.curDayMaterialID then
                return false
            end
            return  tonumber(a.item1.itemId ) < tonumber(b.item1.itemId)
            
        end )


         

     end

     

      CCSafeNotificationCenter:postNotification("FestivalActTradeHallView_refresh")
   
end
--刷新包揽模式下道具数量
function FestivalActMakeMoonCakeCtr:refreshTradeAllNum()
    for i = 1, #self.tradeData do
        if self.tradeData[i].isCanTrade and self.isTradeAll then
            local item2Info = ToolController:call("getToolInfoForLua",tonumber(self.tradeData[i].item2.itemId))              
            self.tradeData[i].item2.num = item2Info == nil and 0 or math.min(item2Info:call("getCNT") , self.tradeData[i].item1.num) 
      
        else
            self.tradeData[i].item2.num = self.tradeData[i].item2.fromCount
        end
        
    end  
    CCSafeNotificationCenter:postNotification("FestivalActTradeHallView_refresh")

end


function FestivalActMakeMoonCakeCtr:reqStartTrade(formId,toId,num)
    Dprint("reqStartTrade----",formId,toId,num)
    FestivalActMakeMoonCakeStartTradeCmd.create(formId,toId,num)
end
function FestivalActMakeMoonCakeCtr:parseStartData(tbl)
  -- dump(tbl,"FestivalActMakeMoonCakeCtr:parseStartData----")
     self:reqTradeHall()
     
end


function FestivalActMakeMoonCakeCtr:reqMakeMoonCake( ... )
     FestivalActMakeMoonCakeMakeCmd.create(self.activityId)
end

function FestivalActMakeMoonCakeCtr:parseMakeData(tbl)
  -- dump(tbl,"FestivalActMakeMoonCakeCtr:parseMakeData-----")
    self.allRewards ={}
   if tbl.rewardArray then
       
        for k, v in pairs(tbl.rewardArray) do
             self.allRewards[# self.allRewards + 1] = v
        end
      
    end
  ---制作完成 领奖
   
  --播放动画后领奖
  
  CCSafeNotificationCenter:postNotification("FestivalActMakeMoonCake_makeFinish")
end


function FestivalActMakeMoonCakeCtr:reqTrade(uid,cmdName)
      FestivalActMakeMoonCakeTradeCmd.create(uid,cmdName)
end
function FestivalActMakeMoonCakeCtr:parseTradeData( tbl )
    -- dump(tbl,"parseTradeData-------")
    self:reqTradeHall()
   
  

end
function FestivalActMakeMoonCakeCtr:refreshRedpoint(tbl)
   
    if  tbl.trade == "MID_AUTUMN_2019"  then
        self.isRed = true
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.activityId), "activityId")
        CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict) 
       
    end
   
end

function FestivalActMakeMoonCakeCtr:getRedDotNum( actId )
    
    return self.isRed == true  and 1 or 0
end

return FestivalActMakeMoonCakeCtr