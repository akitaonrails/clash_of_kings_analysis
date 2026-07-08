-------------
--召宝活动控制类
-------------
local FestivalActivitiesCallTreasureCtr = class("FestivalActivitiesCallTreasureCtr")
local FestivalActCallTreasureResetCmd = class("FestivalActCallTreasureResetCmd",LuaCommandBase)
function FestivalActCallTreasureResetCmd.create(actID)	
	local ret = FestivalActCallTreasureResetCmd.new()
	ret:initWithName("festivalview.reset")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActCallTreasureResetCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)	
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActivitiesCallTreasureCtr.getInstance():parseData(tbl)
    return true
end


local FestivalActCallTreasureCallCmd = class("FestivalActCallTreasureCallCmd",LuaCommandBase)
function FestivalActCallTreasureCallCmd.create(actID)	
	local ret = FestivalActCallTreasureCallCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActCallTreasureCallCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)	
    if type(tbl) == "boolean" then
      
        return tbl
    end
   
    FestivalActivitiesCallTreasureCtr.getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("FestivalActivitiesCallTreasure_playAnimation")
    return true
end

-------------------------------- cmd end --------------------------------
local   FestivalActCallTreasureInstance = nil

local FestivalActCallTreasureInstance = FestivalActCallTreasureInstance or nil
function FestivalActivitiesCallTreasureCtr.getInstance()
	if FestivalActCallTreasureInstance == nil then
		FestivalActCallTreasureInstance = FestivalActivitiesCallTreasureCtr.new()
	end
	return FestivalActCallTreasureInstance
end

function FestivalActivitiesCallTreasureCtr:ctor()
		
	self.data = {}
    self.actId = "57523"
end
function FestivalActivitiesCallTreasureCtr:getData(actId)
	actId = tostring(actId)
    if self.data[actId] then
    	return self.data[actId]
    end

end
function FestivalActivitiesCallTreasureCtr:reqData(activityId)
    utils.requestServer( "festivalview.data", 
    {{"activityId", CCString:create(activityId)}}, nil, function ( tbl )
      self:parseData(tbl)
    end )
end

function FestivalActivitiesCallTreasureCtr:reqCall(activityId)
	FestivalActCallTreasureCallCmd.create(activityId)
end

function FestivalActivitiesCallTreasureCtr:reqReset( actId )
	-- body
    FestivalActCallTreasureResetCmd.create(actId)
end


function FestivalActivitiesCallTreasureCtr:parseData(tbl)
	--dump(tbl,"FestivalActivitiesCallTreasureCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId ~=  self.actId then
		return
	end	  
	if not self.data[activityId] then
		self.data[activityId] = {}
	end
  

    local data = self.data[activityId]
    if tbl.randomReward then
        local items = string.split(tbl.randomReward,"|")
        data.items = {}
        for i,v in ipairs(items) do
        	local item= string.split(v,";")
            table.insert(data.items,{quiz = 1,itemId = item[1], num = tonumber(item[2])})
        end

    end
    if tbl.itemId then
    	data.itemId = tbl.itemId
    end

    if tbl.rewardId then
    	data.rewardId = tbl.rewardId
    end

    if tbl.resetGold then
       data.resetGold = tonumber(tbl.resetGold)
    end
    if tbl.lotteryCap then
       data.callLimit = tonumber(tbl.lotteryCap)
    end

    if tbl.lotteryNum then
       data.callTimes = tonumber(tbl.lotteryNum)
    end
    if tbl.freeNum then
    	data.freeNum = tonumber(tbl.freeNum)
    end

    if tbl.critNum then
    	data.critNum = tonumber(tbl.critNum )
    end

    if tbl.totalLottery then
    	data.totalLottery = tbl.totalLottery
    end

    if tbl.receiveRecard then
    	local str = string.split(tbl.receiveRecard,";")
    	data.getRewardItem = {type = 0,itemId = str[1], num = tonumber(str[2])}

    end
   
    local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesCallTreasureCtr:getRedDotNum( actId )
	-- body
	local data = self:getData(actId)
	if data then

		if data.callTimes < data.callLimit and getToolCount(data.itemId) > 0  then
	        return math.min(data.callLimit - data.callTimes,getToolCount(data.itemId))
		end
	end
    return 0
end
-------------------------------
-- 必须实现的函数，依赖返回的值来判定是否开启
function FestivalActivitiesCallTreasureCtr:checkOpen()
    local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "entrance")
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey('summon_box') and entrance == '1'
    and ActivityController.getInstance():isActivityOpenWithTime( self.actId) then 
        return true
    end
    return false
end
  
-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActivitiesCallTreasureCtr:getTipsCount()
    return  self:getRedDotNum(self.actId)
end
  
-- 必须实现的函数，创建对应页面
function FestivalActivitiesCallTreasureCtr:createView(viewSize)
    local ccb_ui = "game.FestivalActivities.FestivalActivitiesCallTreasureNewNode_ui"
    local view = Drequire("game.FestivalActivities.FestivalActivitiesCallTreasureNode"):create(self.actId, ccb_ui, viewSize)
    return view
end
  
-- 必须实现的函数
function FestivalActivitiesCallTreasureCtr:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "681756"
    end
    return getLang(nameStr)
end
  
-- 必须实现的函数
function FestivalActivitiesCallTreasureCtr:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName","callTreasure_face")
    local tPic = utils.getSafeSprite("callTreasure_icon.png","Ativity_iconLogo_12.png")
    return tPic
end

return FestivalActivitiesCallTreasureCtr