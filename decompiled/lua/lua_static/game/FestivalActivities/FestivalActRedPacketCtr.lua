local FestivalActRedPacketCtr = class("FestivalActRedPacketCtr")


---------发红包-----

local FestivalActRedPacketSendCmd = class("FestivalActRedPacketSendCmd",LuaCommandBase)
function FestivalActRedPacketSendCmd.create(actID,redPacketId,msgInfo)
	local ret = FestivalActRedPacketSendCmd.new()
	ret:initWithName("festivalview.data2")
	ret:putParam("activityId", CCString:create(actID))
  ret:putParam("redId", CCInteger:create(tonumber(redPacketId)))
  ret:putParam("msgInfo", CCString:create(msgInfo))
	ret:send() 
end

function FestivalActRedPacketSendCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActRedPacketCtr.getInstance():parseSendData(tbl)
    
  
   
    return true
end


---------领红包-----

local FestivalActRedPacketGetCmd = class("FestivalActRedPacketGetCmd",LuaCommandBase)
function FestivalActRedPacketGetCmd.create(actID,redPacketId)
 
  local ret = FestivalActRedPacketGetCmd.new()
  ret:initWithName("festivalview.data3")
  ret:putParam("activityId", CCString:create(actID))
  ret:putParam("redId", CCString:create(redPacketId))
  ret:send() 
end

function FestivalActRedPacketGetCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    FestivalActRedPacketCtr.getInstance():parseGetData(tbl)
    return true
end

----国王付费 领红包

local RedPacketGetCmd = class("RedPacketGetCmd",LuaCommandBase)
function RedPacketGetCmd.create(uid,serverId,isViewOnly)
  local ret = RedPacketGetCmd.new()
  ret:initWithName("redPackets.rv")
  ret:putParam("uid", CCString:create(uid))
  ret:putParam("serverId", CCInteger:create(tonumber(serverId)))
  if isViewOnly == 1 then
     ret:putParam("info", CCInteger:create(1))
  end
  ret:send() 
end

function RedPacketGetCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    FestivalActRedPacketCtr.getInstance():parseGetData(tbl)
    
  
return true
end

---------刷新红包

local FestivalActRedPacketRefreshCmd = class("FestivalActRedPacketRefreshCmd",LuaCommandBase)
function FestivalActRedPacketRefreshCmd.create(actID)
	local ret = FestivalActRedPacketRefreshCmd.new()
	ret:initWithName("festivalview.data1")
	ret:putParam("activityId", CCString:create(actID))
	
	ret:send() 
end



function FestivalActRedPacketRefreshCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
      
        return tbl
    end
   	
	FestivalActRedPacketCtr:getInstance():parseData(tbl)
  
   
    return true
end


-------------------------------- cmd end --------------------------------
local   FestivalActRedPacketInstance = nil

local FestivalActRedPacketInstance = FestivalActRedPacketInstance or nil
function FestivalActRedPacketCtr.getInstance()
	if FestivalActRedPacketInstance == nil then
		FestivalActRedPacketInstance = FestivalActRedPacketCtr.new()
	end
	return FestivalActRedPacketInstance
end

function FestivalActRedPacketCtr:ctor()
     self.activityId = "57432"
    self.redPacket = {}
    self.refreshCount = 0
    self.sendCount = 0
    self.refreshGold = 0
  ---领红包记录
    self.getRedPacketRecord ={}
    self.leftGetCount = 0

    self.getPacketLimit = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.activityId, "para1") or "0"
    self.sendPacketLimit = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.activityId, "para2") or "0"

end

function FestivalActRedPacketCtr:reqData(activityId)
  self.activityId = activityId
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring( self.activityId), self:getActEntrance() == '1' and self or nil)
end




function FestivalActRedPacketCtr:parseData(tbl, params)
  self.redPacket = {}

  if tbl.freshCount then
     self.refreshCount = tonumber(tbl.freshCount) or 0
  end
  if tbl.sendCount then
     self.sendCount = tonumber(tbl.sendCount) or 0
  end
  if tbl.gold then
    self.refreshGold = tonumber(tbl.gold)
  end
  if tbl.infos and #tbl.infos >0 then
      for i=1,#tbl.infos do
        local data = tbl.infos[i]
           local packet = {}
           packet.headPic =  CCCommonUtilsForLua:call("getPropByIdGroup", "red_envelope",data.id, "headPic") or ""
           packet.name = CCCommonUtilsForLua:call("getPropByIdGroup", "red_envelope",data.id, "dialog2") or ""
           packet.id = data.id
           packet.itemId = data.itemId
           packet.itemNum = data.count
           packet.typePic = CCCommonUtilsForLua:call("getPropByIdGroup", "red_envelope",data.id, "typePic") or ""
           packet.typeDesc =  CCCommonUtilsForLua:call("getPropByIdGroup", "red_envelope",data.id, "dialog1") or ""
           packet.state = tonumber(data.state)
           table.insert(self.redPacket,packet)
      end
  end

  if tbl.getCount then
    local limit = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.activityId, "para1") or "0"
    self.leftGetCount = math.max(0,tonumber(limit) - tonumber(tbl.getCount))
  end

 --dump(self.redPacket,"FestivalActRedPacketCtr:parseData---self.redPacket--")
	CCSafeNotificationCenter:postNotification("FestivalActRedPacket_refresh")
end


function FestivalActRedPacketCtr:reqSendRedPacket(redPacketId,name)
    local msgInfo = getLang("650507",name)
    FestivalActRedPacketSendCmd.create( self.activityId,redPacketId,msgInfo)
end

function FestivalActRedPacketCtr:parseSendData(tbl)
--dump(tbl,"parseSendData-----") 
    self.sendCount = math.max( self.sendCount -1,0)
    ---更新数据
    
     for i=1,#self.redPacket do
        if tonumber(self.redPacket[i].id) == tonumber(tbl.infoDic.redId) then
              self.redPacket[i].state = 1  
              CCSafeNotificationCenter:postNotification("FestivalActRedPacket_refresh")
              break
        end
     end
end
---刷新红包
function FestivalActRedPacketCtr:reqRefresh() 
    
    FestivalActRedPacketRefreshCmd.create(self.activityId)

end

function FestivalActRedPacketCtr:reqGetRedPacket( id )
  Dprint("FestivalActRedPacketCtr-----", self.activityId,id)
   FestivalActRedPacketGetCmd.create( self.activityId,id)
end

--@desc:data.id 
--"redenvelope" 节日红包 
--"payRed" 付费红包
--"sysred_gold_" gm金币红包
--"sysred_item_" gm道具红包
function FestivalActRedPacketCtr:openGetRedPacket(data)
	local headStr = string.sub(data.id, 1, 10)
	if headStr == "sysredgold" or headStr == "sysreditem" then
		utils.requestServer("sys.red",{{"opt",CCString:create("click")},{"redId",CCString:create(data.id)}},nil,
			function(tbl)
				local type = headStr == "sysreditem" and 4 or 5
				self:parseGMRedData(tbl,type)
            end)
		return
	end

	--非gm红包，走以前的协议
    if string.find(data.id,"redenvelope") ~= nil then
      	--节日红包
       	self:reqGetRedPacket(data.id)
	else
		--付费红包、gm金币红包、gm道具红包
       	RedPacketGetCmd.create(data.id,data.server,data.isViewOnly)
    end
end
function FestivalActRedPacketCtr:parseGetData(tbl)
    if  tbl.infoDic.redId and tbl.state then
       ---这个 只是通知  节日红包的领取状态
       ---通知红包状态  转为聊天的红包状态
       --聊天组的红包状态 0-以领取  1- 未领取 2-红包被抢光 3-红包到期
       ---获得红包data3 的状态   0：失效 1：自己已经领了 2：红包已经领完 3：可以领 4:不是同一联盟 5：已达最大领取次数  
       local stateChange = {["0"] = 3, ["1"] = 0,["2" ]= 2 ,["3"] = 0 }
       local state = 4
       local  playerInfo = GlobalData:call("getPlayerInfo")
       local serverId = playerInfo:getProperty("selfServerId")
       if stateChange[tbl.state] then
            state =  stateChange[tbl.state]
       end
       local uid = table.concat({tbl.infoDic.redId,"_",serverId,"|",state}) 
       ChatController:call("postRedPackageGotUids", uid)
    end
    ---type 1国王红包  2 节日红包   3 付费红包
	local type = 1
	if tbl.infoDic.redId and string.find(tbl.infoDic.redId,"redenvelope")~= nil then
	  type = 2
	elseif tbl.infoDic.uid and string.find(tbl.infoDic.uid,"payRed") ~= nil then
	  type = 3
	end
	--通知红包状态
   if type ~= 2 then
	  --非节日红包
	   local uid = table.concat({tbl.infoDic.uid,"_",tbl.infoDic.serverId,"|",tbl.status})
	   ChatController:call("postRedPackageGotUids", uid)
	end
	local json = require("CommonLib.dkjson")
	local info = json.encode(tbl)
	ChatController:call("notifRedPacketReceiveDetailData", type,info)
end

function FestivalActRedPacketCtr:parseGMRedData(tbl,redType)
  -- dump(tbl,"hxq parseGMRedData tbl is ")
  local  playerInfo = GlobalData:call("getPlayerInfo")
  local serverId = playerInfo:getProperty("selfServerId")
  tbl.infoDic.serverId = serverId
	if tbl.infoDic.redId and tbl.state then
		local  playerInfo = GlobalData:call("getPlayerInfo")
		local serverId = playerInfo:getProperty("selfServerId")
		local uid = table.concat({tbl.infoDic.redId,"_",serverId,"|",tbl.state}) 
		ChatController:call("postRedPackageGotUids", uid)
	end
	--通知红包状态
	if tbl.infoDic.redId and tbl.status then
		local uid = table.concat({tbl.infoDic.redId,"_",serverId,"|",tbl.status})
		ChatController:call("postRedPackageGotUids", uid)
	end
	local json = require("CommonLib.dkjson")
	local info = json.encode(tbl)
	ChatController:call("notifRedPacketReceiveDetailData", redType,info)
end

function FestivalActRedPacketCtr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('five_red_envelope')
end

function FestivalActRedPacketCtr:getActEntrance()
    local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "entrance")
    return entrance
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function FestivalActRedPacketCtr:checkOpen()
    if not isCrossServerNow() and self:isActFunOpen() and self:getActEntrance() == '1'
    and ActivityController.getInstance():isActivityOpenWithTime(self.activityId) then 
        if not self.m_hasInitData then
            self.m_hasInitData = true
            self:reqData(self.activityId)
        end
        return true
    end
    return false
end
  
-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActRedPacketCtr:getTipsCount()
    return self.m_redDotCount or 0
end
  
-- 必须实现的函数，创建对应页面
function FestivalActRedPacketCtr:createView(viewSize)
    local ccb_ui = "game.FestivalActivities.FestivalActRedPacketNewNode_ui"
    local view = Drequire("game.FestivalActivities.FestivalActRedPacketNode"):create(self.activityId, ccb_ui, viewSize)
    return view
end
  
-- 必须实现的函数
function FestivalActRedPacketCtr:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "650450"
    end
    return getLang(nameStr)
end
  
-- 必须实现的函数
function FestivalActRedPacketCtr:getObjIcon()
    local pic = "icon_redPacket_face.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

function FestivalActRedPacketCtr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self.activityId)
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

return FestivalActRedPacketCtr