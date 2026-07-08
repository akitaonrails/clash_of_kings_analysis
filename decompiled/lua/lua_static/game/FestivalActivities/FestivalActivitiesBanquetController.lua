local FestivalActivitiesBanquetController = class("FestivalActivitiesBanquetController")

-------------------------------- cmd begin --------------------------------

local FestivalActivitiesBanquetGetData = class("FestivalActivitiesBanquetGetData", LuaCommandBase)
function FestivalActivitiesBanquetGetData.create(activityId, callback)
	local ret = FestivalActivitiesBanquetGetData.new()
	ret.callback = callback
	ret:initWithName("allianceBanquet.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesBanquetGetData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		Dprint("FestivalActivitiesBanquetGetData:handleReceive tbl is boolean")
		return tbl
	end
	 dump(tbl, "FestivalActivitiesBanquetGetData", 7)
	if self.callback then
		self.callback(tbl)
	end
end

local FestivalActivitiesBanquetStart = class("FestivalActivitiesBanquetStart", LuaCommandBase)
function FestivalActivitiesBanquetStart.create(choice, callback)
	local ret = FestivalActivitiesBanquetStart.new()
	ret.callback = callback
	ret:initWithName("allianceBanquet.start")
	ret:putParam("choice", CCInteger:create(choice))
	
	return ret
end

function FestivalActivitiesBanquetStart:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	 dump(tbl, "FestivalActivitiesBanquetStart")
	if self.callback then
		self.callback(tbl)
	end
end


local FestivalActivitiesJoinBanquet = class("FestivalActivitiesJoinBanquet", LuaCommandBase)
function FestivalActivitiesJoinBanquet.create(callback)
	local ret = FestivalActivitiesJoinBanquet.new()
	ret.callback = callback
	ret:initWithName("allianceBanquet.join")
	
	return ret
end

function FestivalActivitiesJoinBanquet:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	 dump(tbl, "FestivalActivitiesJoinBanquet")
	if self.callback then
		self.callback(tbl)
	end
end

local FestivalActivitiesBanquetLock = class("FestivalActivitiesBanquetLock", LuaCommandBase)
function FestivalActivitiesBanquetLock.create(callback)
	local ret = FestivalActivitiesBanquetLock.new()
	ret.callback = callback
	ret:initWithName("allianceBanquet.lock")
	
	return ret
end

function FestivalActivitiesBanquetLock:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	dump(tbl, "FestivalActivitiesBanquetLock")
	if self.callback then
		self.callback(tbl)
	end
end

---邀请cd
local FestivalActivitiesBanquetInvite = class("FestivalActivitiesBanquetInvite", LuaCommandBase)
function FestivalActivitiesBanquetInvite.create(callback)
		
	local ret = FestivalActivitiesBanquetInvite.new()
	ret.callback = callback
	ret:initWithName("allianceBanquet.inviteCD")
	
	return ret
end

function FestivalActivitiesBanquetInvite:handleReceive(dict)
	
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	
	if self.callback then
		self.callback(tbl)
	end
end

-------------------------------- cmd end --------------------------------

local DefaultActivityId = "57434"

local FestivalActivitiesBanquetController_inst = nil
function FestivalActivitiesBanquetController:getInstance()
	if not FestivalActivitiesBanquetController_inst then
		FestivalActivitiesBanquetController_inst = FestivalActivitiesBanquetController.new(DefaultActivityId)
	end
	return FestivalActivitiesBanquetController_inst
end

function FestivalActivitiesBanquetController:purge()
	FestivalActivitiesBanquetController_inst = nil
end

function FestivalActivitiesBanquetController:openActivityView()
	-- local FestivalActivitiesCtl = FestivalActivitiesBanquetController:getInstance()
    local festivalId = self:getOpenFestivalId()
    local activityId = self:getActivityId()
    require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(festivalId, activityId)
end

function FestivalActivitiesBanquetController:ctor(activityId)
	self.activityId = activityId	
	self.inviteEndtime = 0
	self.isChangeState = true
	self.lastState = {
		lastBanqueState  = -1,
		lastJoinState = -1

	}
end

function FestivalActivitiesBanquetController:doReqData()
	FestivalActivitiesBanquetGetData.create(
		self:getActivityId(),
		function(data)
			self.banquetData = data
			if data.inviteCdEndTime then
				self.inviteEndtime = tonumber(data.inviteCdEndTime)+ getTimeStamp()
			end
			self:postUpdateRed()
			XEvtTimer:post("FestivalActivitiesBanquetController.cmd.data")
		end
	):send()
end

function FestivalActivitiesBanquetController:doReqStartBanquet()
	if self:getMyChoice() then
		FestivalActivitiesBanquetStart.create(
			self:getMyChoice(),
			function()
				XEvtTimer:post("FestivalActivitiesBanquetController.cmd.start")
				self:setMyChoice(nil)
				self:onStartBanquetChatMessage()
				
			end
		):send()
	end
end

function FestivalActivitiesBanquetController:doReqLockBanquet()
	FestivalActivitiesBanquetLock.create(function(tbl)
		XEvtTimer:post("FestivalActivitiesBanquetController.cmd.lock")
		
	end):send()
end

function FestivalActivitiesBanquetController:doReqJoinBanquet()
	FestivalActivitiesJoinBanquet.create(
		function()
			XEvtTimer:post("FestivalActivitiesBanquetController.cmd.join")
			self:setMyChoice(nil)
			
		end
	):send()
end
function FestivalActivitiesBanquetController:reqInvite()

	FestivalActivitiesBanquetInvite.create(function ( tbl )
		-- body	

		if tbl.inviteCdEndTime then
			self.inviteEndtime = tonumber(tbl.inviteCdEndTime)+ getTimeStamp()			
			self:onStartBanquetChatMessage()
	        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681051"))
	        XEvtTimer:post("FestivalActivitiesBanquetController.cmd.data")
	        
		end
		
	end):send()
end

function FestivalActivitiesBanquetController:getActivityId()
	return self.activityId
end

function FestivalActivitiesBanquetController:getOpenFestivalId()
	return require("game.FestivalActivities.FestivalActivitiesController").getInstance():getOpenFestivalId()
end

function FestivalActivitiesBanquetController:setMyChoice(choice)
	self.choice = choice
end

function FestivalActivitiesBanquetController:getMyChoice()
	return self.choice
end

function FestivalActivitiesBanquetController:getOptionByIndex(index)
	index = tonumber(index)
	if not index then
		return
	end
	if self.banquetData and self.banquetData.options then
		if #self.banquetData.options >= index then
			return self.banquetData.options[index]
		end
	end
end

function FestivalActivitiesBanquetController:getBanquetState()
	return tonumber(self.banquetData and self.banquetData.banquetState) or 0
end

function FestivalActivitiesBanquetController:getJoinState()
	return tonumber(self.banquetData and self.banquetData.joinState) or 0
end

-- function FestivalActivitiesBanquetController:getNextBanquetReadyAt()
-- 	return tonumber(self.banquetData and self.banquetData.nextBanquetReadyAt and self.banquetData.nextBanquetReadyAt or 0) / 1000
-- end

-- function FestivalActivitiesBanquetController:getCurBanquetEndAt()
-- 	return tonumber(self.banquetData and self.banquetData.curBanquetEndAt and self.banquetData.curBanquetEndAt or 0) / 1000
-- end

function FestivalActivitiesBanquetController:getTimeEndOfStateAt()
	return tonumber(self.banquetData and self.banquetData.timeEndOfStateAt or 0) / 1000
end

function FestivalActivitiesBanquetController:getMyAllianceStatus() -- 0, 1, 2
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if playerInfo and playerInfo:call("isInAlliance") then
		-- selfId = playerInfo:call("getAllianceId")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		if allianceInfo then
			local rank = allianceInfo:getProperty("rank")
			if rank >= 3 then
				return 2
			else
				return 1
			end
		else
			return 0
		end
	else
		return 0
    end
end

function FestivalActivitiesBanquetController:getResHasCount()
	return tonumber(self.banquetData and self.banquetData.resHasCount) or 0
end

function FestivalActivitiesBanquetController:getResLimitCount()
	return tonumber(self.banquetData and self.banquetData.resLimitCount) or 0
end

function FestivalActivitiesBanquetController:getMasterUser()
	return self.banquetData and self.banquetData.masterUser
end

function FestivalActivitiesBanquetController:getGuestsUser()
	return self.banquetData and self.banquetData.guestsUser
end

function FestivalActivitiesBanquetController:getPopularNum()
	return tonumber(self.banquetData and self.banquetData.popular and self.banquetData.popular.curProgress) or 0
end

function FestivalActivitiesBanquetController:getProgressGroup()
	return self.banquetData and self.banquetData.popular and self.banquetData.popular.group
end

function FestivalActivitiesBanquetController:getCurBuffIndex()
	return tonumber(self.banquetData and self.banquetData.curBuffName)
end

function FestivalActivitiesBanquetController:getBuffText(index)
	if not self.buffTextArray then
		local config = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActivityId(), "para1")
		if config and #config > 0 then
			local arr = string.split(config, "|")
			self.buffTextArray = {}
			for _, v in ipairs(arr) do
				local arr2 = string.split(v, ";")
				if #arr2 == 2 then
					self.buffTextArray[tonumber(arr2[1])] = arr2[2]
				end
			end
		end
	end

	return self.buffTextArray[index]
end

function FestivalActivitiesBanquetController:getBuffValue(index)
	if not self.buffValueConfig then
		-- alliance_banquet_effect
		local _xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_banquet_effect")
		if _xmlData == nil then
			return 0
		end
		self.buffValueConfig = {}
		for k, v in pairs(_xmlData) do
			local nIndex = tonumber(v.index)
			if not self.buffValueConfig[nIndex] then
				self.buffValueConfig[nIndex] = {}
			end
			self.buffValueConfig[nIndex][tonumber(v.num)] = tonumber(v.value)
		end
	end

	if self.buffValueConfig[index] then
		local num = self:getPopularNum()
		local ret = 0
		for k, v in pairs(self.buffValueConfig[index]) do
			local nValue = tonumber(v)
			if num >= tonumber(k) and ret < nValue then
				ret = nValue
			end
		end
		return ret
	else
		return 0
	end
end

function FestivalActivitiesBanquetController:getBuffIcon(index)
	if not self.buffIconArray then
		local config = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActivityId(), "para3")
		if config and #config > 0 then
			local arr = string.split(config, "|")
			self.buffIconArray = {}
			for _, v in ipairs(arr) do
				local arr2 = string.split(v, ";")
				if #arr2 == 2 then
					self.buffIconArray[tonumber(arr2[1])] = ""..(arr2[2] or "")..".png"
				end
			end
		end
	end

	return self.buffIconArray and self.buffIconArray[index]
end

function FestivalActivitiesBanquetController:onStartBanquetChatMessage()
	local dialogId = "650509"
	local chat = require("game.controller.ChatSharedController")
	chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, dialogId, {}, "Chat_Key_FestivalBanquetAlliance")
end

function FestivalActivitiesBanquetController:isSelfMaster()
	local master = self:getMasterUser()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if not master or not playerInfo then
		return false
	end
	local myUid = playerInfo:getProperty("uid")
	if tostring(myUid) == tostring(master.uid) then
		return true
	end
	return false
end
function FestivalActivitiesBanquetController:getRedDotNum( actId )
	-- body
	local festivalCtr = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
     

	if  festivalCtr:isActivityOpenById(self:getActivityId()) and self.isChangeState and (self:getBanquetState() == 0  or (self:getBanquetState() == 3 and  self:getJoinState() ~= 1 ) )then
		return 1
	end
    return 0
end



function FestivalActivitiesBanquetController:postUpdateRed( ... )
	-- body
    
     local function isChangeState( ... )
     	-- body
     	 if self.lastState.lastBanqueState ~= self:getBanquetState() then
        	self.lastState.lastBanqueState = self:getBanquetState()
        	return true
        else
        	if self.lastState.lastJoinState ~= self:getJoinState() then
        	   self.lastState.lastJoinState = self:getJoinState()
        	   return true
        	end
        end
         return false
     end
     self.isChangeState =  isChangeState()
	 local dict = CCDictionary:create()
     dict:setObject(CCString:create(self:getActivityId()), "activityId")
     CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict) 
end
function FestivalActivitiesBanquetController:setLoginData( data )
	-- body
	self.banquetData = data

end

return FestivalActivitiesBanquetController
