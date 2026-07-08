local FestivalActBalloonWarNodeCtr = class("FestivalActBalloonWarNodeCtr")

---------放置气球

local FestivalActBalloonWarSetCmd = class("FestivalActBalloonWarSetCmd",LuaCommandBase)
function FestivalActBalloonWarSetCmd.create(actID,index)
	local ret = FestivalActBalloonWarSetCmd.new()
	ret:initWithName("festivalview.data1")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("point", CCInteger:create(index))
	ret:send() 
end

function FestivalActBalloonWarSetCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActBalloonWarNodeCtr.getInstance():parseSetData(tbl)   
    return true
end

---重置气球

local FestivalActBalloonWarResetCmd = class("FestivalActBalloonWarResetCmd",LuaCommandBase)
function FestivalActBalloonWarResetCmd.create(actID)
  local ret = FestivalActBalloonWarResetCmd.new()
  ret:initWithName("festivalview.reset")
  ret:putParam("activityId", CCString:create(actID))
  ret:send() 
end

function FestivalActBalloonWarResetCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActBalloonWarNodeCtr.getInstance():parseData(tbl)
   
    return true
end


---------移动气球

local FestivalActBalloonWarMoveCmd = class("FestivalActBalloonWarMoveCmd",LuaCommandBase)
function FestivalActBalloonWarMoveCmd.create(actID,index)
	local ret = FestivalActBalloonWarMoveCmd.new()
	ret:initWithName("festivalview.data2")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("point", CCInteger:create(index))
	ret:send() 
end

function FestivalActBalloonWarMoveCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
      
        return tbl
    end
     CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
   
    return true
end


---------联盟求助

local FestivalActBalloonWarHelpCmd = class("FestivalActBalloonWarHelpCmd",LuaCommandBase)
function FestivalActBalloonWarHelpCmd.create(actID,type)
	local ret = FestivalActBalloonWarHelpCmd.new()
	ret:initWithName("festivalview.data3")
	ret:putParam("activityId", CCString:create(actID))
  ret:putParam("type", CCInteger:create(type))
	ret:send() 
end
function FestivalActBalloonWarHelpCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActBalloonWarNodeCtr.getInstance():parseHelpData(tbl)
    
  
   
    return true
end
---------领奖

local FestivalActBalloonWarRewardCmd = class("FestivalActBalloonWarRewardCmd",LuaCommandBase)
function FestivalActBalloonWarRewardCmd.create(actID,index)
	local ret = FestivalActBalloonWarRewardCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("index", CCInteger:create(index))
	ret:send() 
end
function FestivalActBalloonWarRewardCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
      
        return tbl
    end
   	local awards = tbl.awards
   	if awards and #awards > 0 then
   		createTableFlyReward(awards)
   	end  
      FestivalActBalloonWarNodeCtr.getInstance():parseBoxData(tbl)
    return true
end
--- 道具领奖 重置领奖
local FestivalActBalloonWarItemRewardCmd = class("FestivalActBalloonWarItemRewardCmd",LuaCommandBase)
function FestivalActBalloonWarItemRewardCmd.create(actID,cmdName)
	local ret = FestivalActBalloonWarItemRewardCmd.new()
	ret:initWithName(cmdName)
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end

function FestivalActBalloonWarItemRewardCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then      
        return tbl
    end
   	local awards = tbl.awards
   	if awards and #awards > 0 then
   		createTableFlyReward(awards)
    end 
    FestivalActBalloonWarNodeCtr.getInstance():parseGetAward(tbl)    
    return true
end



-------------------------------- cmd end --------------------------------
local   FestivalActBalloonWarInstance = nil

local FestivalActBalloonWarInstance = FestivalActBalloonWarInstance or nil
function FestivalActBalloonWarNodeCtr.getInstance()
	if FestivalActBalloonWarInstance == nil then
		FestivalActBalloonWarInstance = FestivalActBalloonWarNodeCtr.new()
	end
	return FestivalActBalloonWarInstance
end

function FestivalActBalloonWarNodeCtr:ctor()
	self.point = -1
	self.cd = 0 --帮助结束时间
	self.awards = {}
    self.daqiUid = {}
    self.moveEndTime = 0
    self.moveCD = 0
    self.kingHelpCD = 0 --帮助结束时间   
    self.activityId = "57427"
end

function FestivalActBalloonWarNodeCtr:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end
function FestivalActBalloonWarNodeCtr:parseData(tbl, params)
  dump(tbl,"FestivalActBalloonWarNodeCtr-------")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
	
   self.point = tonumber(tbl.point) or 0
   self.cd = tonumber(tbl.cd) + getTimeStamp() or 0
   self.pro = tonumber(tbl.perc) or 0
   self.moveCD = tonumber(tbl.moveCd) or 0
   self.kingHelpCD = tonumber(tbl.kingHelpCD) + getTimeStamp() or 0
   if tbl.config then
   	  self.awards = {}
   	  local str = string.split(tbl.config,"|")
   	  for i=1,#str do
   	      local item = string.split(str[i],",")
   	      if #item >3 then
   	      	local data = {}
   	      	data.reward = item[4]
   	      	data.index = tonumber(item[1]) or 0
   	      	data.target = tonumber(item[2])
            table.insert( self.awards,data)
   	      end
   	  end
   	  table.sort( self.awards,function ( a,b )
   	  	 return a.index < b.index
   	  end)

   end
   if tbl.awards then
      
       local str = string.split(tbl.awards,",")
       if #str > 0 then
       	  for i=1,#str do
       	  	  local index = tonumber(str[i])
              if  self.awards[index] then
              	self.awards[index].gained = true
              end
       	  end
       end

   end
   local toolInfo = ToolController:call('getToolInfoForLua', 36000476)
   self.itemNum = toolInfo == nil and 0 or toolInfo:call('getCNT')

   ---添加两个领奖 按钮
   if tbl.itemAward then
      self.itemAwardTime =  tonumber(tbl.itemAward) + getTimeStamp()
   end
   if tbl.resetAward then
      self.resetAward = tonumber(tbl.resetAward) 
   end
   if tbl.resetAwardId then
      self.resetAwardId = tbl.resetAwardId
   end	
   CCSafeNotificationCenter:postNotification("FestivalActBalloonWarNode_refresh")
end

function FestivalActBalloonWarNodeCtr:getBalloonNode()
    local sprNode = nil    
    local actObj = ActivityController:call("getInstance"):call("getActObj", self.activityId)
    if actObj  then
        actObj:loadActivityRes()       
	end
    local picName = "ground_"..self.activityId..".png"
    local frame =  CCLoadSprite:call("getSF", picName)
    if nil ~= frame then
        sprNode = CCLoadSprite:call("createSprite", picName)
        sprNode:setAnchorPoint(cc.p(0.5, 0))                   
    end

    if sprNode == nil then
        loadLuaResource("Imperial/Imperial_22.plist")
        sprNode = CCLoadSprite:createSprite("pic443000_2.png")
        sprNode:setAnchorPoint(cc.p(0.5, 0))
        sprNode:setPosition(cc.p(-20, -40))
    end

    if sprNode == nil then
        sprNode = cc.Node:create()
    end
    sprNode:retain()
    return sprNode
end

function FestivalActBalloonWarNodeCtr:reqPlaceCmd(actID)

	local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross == -1 then
        LuaWorldController:setPlaceData(
            {
                type = 6,
                callBack = function ( index )
                	 FestivalActBalloonWarSetCmd.create(actID,index)
                	  self.m_placeIndex = index
                end,
                gridNum  = 1,
                picNode = self:getBalloonNode()
            }
        )
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end  
end

function FestivalActBalloonWarNodeCtr:parseSetData(tbl)
      local index = tbl.infoDic.point or 0
	  GlobalDataCtr.updateResourceInfo(tbl.resource or {})
     CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(index))
	
end
function FestivalActBalloonWarNodeCtr:reqMoveCmd(actID)
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross == -1 then
        LuaWorldController:setPlaceData(
            {
                type = 6,
                callBack = function ( index )
                	 FestivalActBalloonWarMoveCmd.create(actID,index)
                	   self.m_placeIndex = index
                end,
                gridNum  = 1,
                picNode = self:getBalloonNode()
            }
        )
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
end
function  FestivalActBalloonWarNodeCtr:refreshMoveCD(tbl)
  if tbl.balloonMoveCd then
      self.moveEndTime = tonumber(tbl.balloonMoveCd)

   end
 end 

---领奖
function FestivalActBalloonWarNodeCtr:reqReward(actID,index)
	FestivalActBalloonWarRewardCmd.create(actID,index)
end

function FestivalActBalloonWarNodeCtr:parseBoxData(tbl)
    local index = tbl.infoDic.index
    if  self.awards[index] then
        self.awards[index].gained = true
    end
end

function FestivalActBalloonWarNodeCtr:refreshDaqiUid(tbl)

         if tbl.isOne then
             if tbl.targetUid and tbl.time then
               self.daqiUid[tbl.targetUid] = tonumber(tbl.time)
              end

        else
            for i=1,#tbl do
                 self.daqiUid[tbl[i].uid] = tonumber(tbl[i].time)
            end
        end

        CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
      
end

--判断是否已经为该玩家打气
function FestivalActBalloonWarNodeCtr:getIsTodayDaQiToPlayer(uid)
        local today = GlobalDataCtr.getTomorrowTime() - 24*60*60
        for k,v in pairs( self.daqiUid) do
            
             if  self.daqiUid[k] < today then
                 self.daqiUid[k] = nil
             end
        end
          
        if next(self.daqiUid) == nil then
          
          return false
        end  
       

         if   self.daqiUid[uid] == nil then
            return false
         else
            return true
         end
        --return self.daqiUid[uid] == nil and false  or true
        
end
-----联盟求助
function FestivalActBalloonWarNodeCtr:reqHelp( actID,type)
  -- body
  FestivalActBalloonWarHelpCmd.create(actID,type)
end
function FestivalActBalloonWarNodeCtr:parseHelpData(tbl)
  dump(tbl,"parseHelpData-----")
      local  type = tonumber(tbl.infoDic.type)
        local cd = tbl.cd == nil and 0 or tonumber(tbl.cd)
      if type == 0 then
         self.cd = cd + getTimeStamp()
      elseif type == 1 then
         self.kingHelpCD = cd + getTimeStamp()
      end
     
      -- CCSafeNotificationCenter:postNotification("FestivalActBalloonWarNode_refresh")

       CCSafeNotificationCenter:postNotification("FestivalActHelpView_refresh")

       local point = WorldController:call("getPointByIndex", self.point)

       local param = {        
    
         {
            type = 0,
            text= "(X:"..tostring(point.x)..", Y:"..tostring(point.y)..")",
            textColor = "0:0:255",
          }
        }
        local info = "57427;".. self.point
       
        
        
        local chat = Drequire("game.controller.ChatSharedController")
         local helpType = type == 0 and chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE or chat.ChannelMsgType.CHANNEL_TYPE_COUNTRY
        chat.onSharedChatDialog(helpType, "670473", param, "Chat_Key_FestivalActBalloonWar", info)  

end

---重置气球

function FestivalActBalloonWarNodeCtr:reqResetCmd(actID)
     FestivalActBalloonWarResetCmd.create(actID)
end
---请求奖励
function FestivalActBalloonWarNodeCtr:reqGetAward(cmdName)
    FestivalActBalloonWarItemRewardCmd.create(self.activityId,cmdName)
end
function  FestivalActBalloonWarNodeCtr:parseGetAward(tbl)  
    if tbl.cd  then
        self.itemAwardTime = tonumber(tbl.cd ) + getTimeStamp()
    else
        --领取第一次重置奖励
        self.resetAward = 2
    end  
    if tbl.awards and #tbl.awards > 0  then
       for i = 1, #tbl.awards do
           if tbl.awards[i].value.itemId == "36000476" then
              self.itemNum = tonumber(tbl.awards[i].value.count)
           end
       end
    end   
    CCSafeNotificationCenter:postNotification("FestivalActBalloonWarNode_refresh")    
end
function FestivalActBalloonWarNodeCtr:popMapBalloonWarPopView(cityIndex)
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
        return 
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    if cityInfo == nil then        
        return 
    end 
    local dataMap = cityInfo:call("getLuaMap")
    if dataMap == nil then
       return 
    end

    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo == nil then
        return 
    end
    if playerInfo:getProperty("uid") == dataMap.uid then
        return  FestivalActBallloonWarTile:create(cityIndex) 
    else
       local controller = require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance()
       local isDaqi = controller:getIsTodayDaQiToPlayer(dataMap.uid)
       CCLoadSprite:call("loadDynamicResourceByName", "balloonWar_face")
       CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
       local toolInfo = ToolController:call("getToolInfoForLua",36000476)
       local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
       local data = {}
       data.title = getLang("670475",dataMap.name)
       data.desc1 =  getLang("650373",dataMap.perc)
       data.desc2 = getLang("670478")
       data.title1 = getLang("670479")
       data.desc3 =  getLang("670480",cnt)
       data.btnText =   isDaqi == true and getLang("650378") or getLang("670476")
       data.btnPic = "qiqiu_icon.png"
       --local para3 = "ground_nangua.png|-10,-40|0.9"
       local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", controller.activityId, "para3")
       local picStr = string.split(para3,"|")
       if #picStr > 2 then
            data.pic = picStr[1]
            data.picPos = picStr[2]
            data.picScale = picStr[3]
        end
      
        data.cityIndex = cityIndex
        data.matchType =  42
        data.btnIsEnabled = not isDaqi
        data.itemId = "36000476"
        data.isQiqiu  =  true

        if self.point == -1 then
            self:reqData(self.activityId)
        end

        local view  = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"):create(data) 
        PopupViewController:addPopupView(view)        
   end

end

return FestivalActBalloonWarNodeCtr