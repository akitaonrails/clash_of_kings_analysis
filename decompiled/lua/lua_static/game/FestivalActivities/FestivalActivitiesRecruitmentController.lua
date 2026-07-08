local FestivalActivitiesRecruitmentController = class("FestivalActivitiesRecruitmentController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

-------------------------------- cmd begin --------------------------------

local FestivalActivitiesRecruitmentReward = class("FestivalActivitiesRecruitmentReward", LuaCommandBase)
function FestivalActivitiesRecruitmentReward.create(activityId, targetId)
	local ret = FestivalActivitiesRecruitmentReward.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("targetId", CCString:create(targetId))
	return ret
end

function FestivalActivitiesRecruitmentReward:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesRecruitmentController.getInstance():parseReward(tbl, params)
end

local FestivalActivitiesRecruitmentBind = class("FestivalActivitiesRecruitmentBind", LuaCommandBase)
function FestivalActivitiesRecruitmentBind.create(activityId, code)
	local ret = FestivalActivitiesRecruitmentBind.new()
	ret:initWithName("festivalview.bindfriend")
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("code", CCString:create(code))
	return ret
end

function FestivalActivitiesRecruitmentBind:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesRecruitmentController.getInstance():parseBind(tbl, params)
end

local FestivalActivitiesAllyRecallReward = class("FestivalActivitiesAllyRecallReward", LuaCommandBase)
function FestivalActivitiesAllyRecallReward.create(activityId, processId, boxIndex, subActivityId)
	local ret = FestivalActivitiesAllyRecallReward.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("processId", CCString:create(processId))
	ret:putParam("boxIndex", CCInteger:create(atoi(boxIndex)))
	ret:putParam("rewardType", CCInteger:create(3))
	ret.subActivityId = subActivityId
	return ret
end

function FestivalActivitiesAllyRecallReward:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	FestivalActivitiesRecruitmentController.getInstance():parseAllyReward(tbl, params, self.subActivityId)
end

local FestivalActivitiesAllySendGift = class("FestivalActivitiesAllySendGift", LuaCommandBase)
function FestivalActivitiesAllySendGift.create(activityId, targetUids)
	local ret = FestivalActivitiesAllySendGift.new()
	ret:initWithName("festivalview.sendgift")
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("targetUids", CCString:create(targetUids))
	return ret
end

function FestivalActivitiesAllySendGift:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

	FestivalActivitiesRecruitmentController.getInstance():refreshReturnAllyData(tbl)
	-- CCSafeNotificationCenter:postNotification("")
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("101004"))
end

local FestivalActivitiesFriendData = class("FestivalActivitiesFriendData", LuaCommandBase)
function FestivalActivitiesFriendData.create(activityId)
	local ret = FestivalActivitiesFriendData.new()
	ret:initWithName("festivalview.otherdata")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesFriendData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	CCSafeNotificationCenter:postNotification("FestivalActivitiesAllyFriendNode:updateNode", params)
end

local FestivalActivitiesInviteData = class("FestivalActivitiesInviteData", LuaCommandBase)
function FestivalActivitiesInviteData.create(activityId)
	local ret = FestivalActivitiesInviteData.new()
	ret:initWithName("festivalview.data3")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesInviteData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	CCSafeNotificationCenter:postNotification("FestivalActivitiesAllyInviteNode:updateNode", params)
end
-------------------------------- cmd end --------------------------------

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesRecruitmentController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesRecruitmentController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesRecruitmentController:ctor()
	self.m_data = {}
end

function FestivalActivitiesRecruitmentController:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActivitiesRecruitmentController:reqReward(activityId, targetId)
	local cmd = FestivalActivitiesRecruitmentReward.create(tostring(activityId), tostring(targetId))
	cmd:send()
end

function FestivalActivitiesRecruitmentController:reqBind(activityId, code)
	local cmd = FestivalActivitiesRecruitmentBind.create(tostring(activityId), tostring(code))
	cmd:send()
end

function FestivalActivitiesRecruitmentController:reqAllyReward(activityId, processId, boxIndex, subActivityId)
	local cmd = FestivalActivitiesAllyRecallReward.create(tostring(activityId), tostring(processId), boxIndex, subActivityId)
	cmd:send()
end

function FestivalActivitiesRecruitmentController:sendAllyGift(activityId, targetUids)
	local cmd = FestivalActivitiesAllySendGift.create(activityId, targetUids)
	cmd:send()
end

function FestivalActivitiesRecruitmentController:reqFriendData(activityId)
	local cmd = FestivalActivitiesFriendData.create(activityId)
	cmd:send()
end

function FestivalActivitiesRecruitmentController:reqInviteData(activityId)
	local cmd = FestivalActivitiesInviteData.create(activityId)
	cmd:send()
end

function FestivalActivitiesRecruitmentController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesRecruitmentController:getRedDotNum(activityId, activityType)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data then
		if atoi(activityType) == FESTIVAL_COMRADE_RECALL_TYPE then
			if data.luckyReturnType ~= 1 then
				for _, v in pairs(data.callbackTaskArray) do
					if tonumber(v.taskAlreadyReward) ~= 1 and tonumber(v.taskProcessNum) >= tonumber(v.taskTargetNum) then
						redDotNum = redDotNum + 1
					end
				end
			end
		end

		if atoi(activityType) == FESTIVAL_ALLIANCE_RECALL_TYPE then
			for _, gift in ipairs(data.allyGifts or {}) do
				for _, boxData in ipairs(gift.processData) do
					if boxData.state == "2" then
						redDotNum = redDotNum + 1
					end
				end
			end
		end
	end
	return redDotNum
end

function FestivalActivitiesRecruitmentController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = {}
	-- 玩家状态
	if params:objectForKey("luckyReturnType") then
		tblData["luckyReturnType"] = tonumber(params:valueForKey("luckyReturnType"):getCString()) or 1
	else
		tblData["luckyReturnType"] = 1
	end
	-- 共用数据
	if params:objectForKey("hasBind") then
		tblData["hasBind"] = params:valueForKey("hasBind"):getCString() == "1" and true or false
	else
		tblData["hasBind"] = false
	end
	if params:objectForKey("friendServerId") then
		tblData["friendServerId"] = tostring(params:valueForKey("friendServerId"):getCString())
	else
		tblData["friendServerId"] = ""
	end
	if params:objectForKey("friendName") then
		tblData["friendName"] = tostring(params:valueForKey("friendName"):getCString())
	else
		tblData["friendName"] = ""
	end
	if params:objectForKey("friendUid") then
		tblData["friendUid"] = tostring(params:valueForKey("friendUid"):getCString())
	else
		tblData["friendUid"] = ""
	end
	-- 非回归玩家数据
	if params:objectForKey("code") then
		tblData["code"] = tostring(params:valueForKey("code"):getCString())
	else
		tblData["code"] = ""
	end
	if params:objectForKey("callbackTaskArray") then
		tblData["callbackTaskArray"] = arrayToLuaTable(params:objectForKey("callbackTaskArray"))
		-- 排序
		for i = 1, #(tblData["callbackTaskArray"] or {}) do
			tblData["callbackTaskArray"][i].index = i -- 原始顺序
			if tonumber(tblData["callbackTaskArray"][i].taskAlreadyReward) == 1 then
				tblData["callbackTaskArray"][i].state = 3 -- 已领奖
			elseif tonumber(tblData["callbackTaskArray"][i].taskProcessNum) >= tonumber(tblData["callbackTaskArray"][i].taskTargetNum) then
				tblData["callbackTaskArray"][i].state = 1 -- 可领奖
			else
				tblData["callbackTaskArray"][i].state = 2 -- 不可领奖
			end
		end
		table.sort(tblData["callbackTaskArray"], function(a, b)
			if a.state == b.state then
				return a.index < b.index
			else
				return a.state < b.state
			end
		end)
	else
		tblData["callbackTaskArray"] = {}
	end
	
 	if params:objectForKey("callbackPlayerArray") then --已绑定的战友列表
 		tblData["callbackPlayerArray"] = arrayToLuaTable(params:objectForKey("callbackPlayerArray"))
 	else
 		tblData["callbackPlayerArray"] = {}
 	end

 	if params:objectForKey("returnAwardId") then --绑定奖励
 		tblData["returnAwardId"] = tostring(params:valueForKey("returnAwardId"):getCString())
 	else
 		tblData["returnAwardId"] = ""
 	end


 	if params:objectForKey("awardArray") then --绑定奖励
 		tblData["awardArray"] = arrayToLuaTable(params:objectForKey("awardArray"))
 	else
 		tblData["awardArray"] = {}
	 end
	
	--新版绑定奖励
	tblData["rewardArray"] = tbl.rewardArray or {}
	local function sortByNum(m1, m2)
		return atoi(m1.bindNum) < atoi(m2.bindNum)
	end
	table.sort(tblData.rewardArray, sortByNum)
	
	tblData["allyGifts"] = {}
	---联盟buff展示 发红包
	tblData["redEnvelope"] = {}
	if tbl.redEnvelope then
		tblData["redEnvelope"].redEnvelopes = tbl.redEnvelope.redEnvelopes
		tblData["redEnvelope"].isCanSend =  tbl.canSend == "1"
		
	end
	if tbl.effect and tbl.return_num then
		tblData["allianceBuff"] = {tbl.return_num,unpack(tbl.effect)}
	end
  
	if tbl.allyGifts then
		for index, gift in ipairs(tbl.allyGifts) do
			local _processId = gift.processId
			local _processRewardArray = string.split(gift.boxIndex2Reward, '|')
			local _processScoreArray = string.split(gift.boxIndex2Score, '|')
			local _processGet = string.split(gift.gotBoxIndex, ';')
			local _processNum = atoi(gift.processNum)
			local _processMaxScore = string.split(_processScoreArray[#_processScoreArray], ';')
			local _processMax = atoi(_processMaxScore[2])
			_processNum = math.min( _processNum, _processMax)

			local data = {}
			for i, v in ipairs(_processRewardArray) do
				local _reward = string.split(v, ';')
				local _score = string.split(_processScoreArray[i], ';')
				local _curScore = atoi(_score[2])
				local _state = "0"  -- 0：未达成    1：已领取   2：已达成，未领取
				if _processNum >= _curScore then
					_state = "2"
				end

				for i,v in ipairs(_processGet) do
					if v == _reward[1] then
						_state = "1"
						break
					end
				end

				local _rewardIndex = _reward[1]
				table.insert(data, {
					reward = _reward[2], 
					state = _state, 
					target = _curScore, 
					rewardIndex = _rewardIndex, 
					curPro = _processNum, 
					maxPro = _processMax,
				})

				if data and #data > 0 then
					table.sort(data, function (a,b)
						return tonumber(a.target) < tonumber(b.target) 
					end)
					local len = #data
					for i = 1, len do
						if i == 1 then
							data[1].bottom = "0"
						else
							data[i].bottom = data[i - 1].target
						end
					end
				end
			end
			table.insert(tblData["allyGifts"], {["processId"] = _processId, ["processNum"] = _processNum, ["processMax"] = _processMax, ["processData"] = data})
		end
	end

	tblData["returnAlly"] = {}
	if tbl.returnAlly then
		tblData["returnAlly"] = tbl.returnAlly
	end

	self.m_data[activityId] = tblData
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesRecruitmentController:parseReward(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local rwdArr = params:objectForKey("rewardArray")
	if rwdArr and rwdArr:count() > 0 then
		PortActController:call("flyReward", rwdArr, true)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
		CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
	end

	self:reqData(activityId)
end

function FestivalActivitiesRecruitmentController:parseAllyReward(tbl, params, subActivityId)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local rwdArr = params:objectForKey("rewardArray")
	if rwdArr and rwdArr:count() > 0 then
		PortActController:call("flyReward", rwdArr, true)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(subActivityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesRecruitmentController:parseBind(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = self.m_data[activityId]
	if tblData then
		tblData["hasBind"] = true
		if params:objectForKey("friendServerId") then
			tblData["friendServerId"] = tostring(params:valueForKey("friendServerId"):getCString())
		else
			tblData["friendServerId"] = ""
		end
		if params:objectForKey("friendName") then
			tblData["friendName"] = tostring(params:valueForKey("friendName"):getCString())
		else
			tblData["friendName"] = ""
		end
		if params:objectForKey("friendUid") then
			tblData["friendUid"] = tostring(params:valueForKey("friendUid"):getCString())
		else
			tblData["friendUid"] = ""
		end
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
end

function FestivalActivitiesRecruitmentController:isNewRecruit( activityId )
	-- if activityId and activityId == "57342" and CCCommonUtilsForLua:isFunOpenByKey("goddess_friend") then
	-- 	return true 
	-- else
	-- 	return false
	-- end
	return true
	-- return CCCommonUtilsForLua:isFunOpenByKey("goddess_friend") --招募新逻辑，女神节时添加
end

function FestivalActivitiesRecruitmentController:canSendAll( activityId )
	local canSend = false
	local tblData = self.m_data[activityId]
	if tblData then
		for _, memeber in ipairs(tblData.returnAlly) do
			if memeber.canSend == "1" then
				canSend = true
				break
			end
		end
	end

	return canSend
end

function FestivalActivitiesRecruitmentController:sendAllGifts( activityId )
	local uids = {}
	local tblData = self.m_data[activityId]
	if tblData then
		for _, memeber in ipairs(tblData.returnAlly) do
			if memeber.canSend == "1" then
				table.insert(uids, memeber.uid)
			end
		end

		local targetUids = table.concat(uids, ";")
		self:sendAllyGift(activityId, targetUids)
	end

end

function FestivalActivitiesRecruitmentController:refreshReturnAllyData(tbl)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = self.m_data[activityId]
	if tblData then
		local targetUids = splitString(tbl.infoDic.targetUids, ";")
		local targetMap = {}
		for _, uid in ipairs(targetUids) do
			targetMap[uid] = true
		end

		for index, memeber in ipairs(tblData.returnAlly) do
			if targetMap[memeber.uid] then
				tblData.returnAlly[index].canSend = "0"
			end
		end
		
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_SEND_GIFT")
	end
end


---召回优化
---发红包
function FestivalActivitiesRecruitmentController:reqSendRP(activityId,index)

	 utils.requestServer( 'festivalview.unlockReward', 
	 {{"activityId",CCString:create(activityId)},{"index",CCInteger:create(index)}}, nil, function ( tbl )
		
	     local tblData = self.m_data[activityId]
		 tblData["redEnvelope"].isCanSend = false
		
	 end )
 end
-----------------------------------------------------
---战友招募,盟友召集 移植到兄弟会
-----------------------------------------------------
--获得活动Id等数据
--战友招募,盟友召集兄弟会入口 判断是否开启是根据 父活动战友招募 开关，活动时间，entrance= "1" 判断
function FestivalActivitiesRecruitmentController:isOpen()
    if not  self.actIds then
		local recruitmentId = CCCommonUtilsForLua:getPropByIdGroup("data_config", "recruitment_act_id", "k1")
		if recruitmentId == "" then
			return false
		end
		self.actIds = {recruitmentId,"57560"}
	end
	local function_on = "thanksgiving_2019_lucky_return"
	local entrance = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", self.actIds[1], "entrance")
	local isOpen = entrance == "1" and CCCommonUtilsForLua:isFunOpenByKey(function_on) and  
	ActivityController.getInstance():isActivityOpenWithTime(self.actIds[1])
	local actId = isOpen and self.actIds[1]
	return isOpen,actId
end
function FestivalActivitiesRecruitmentController:getRecruitConfig()
	local actConfig = {}
    local nodePath = {
		"game.FestivalActivities.FestivalActivitiesRecruitmentNode",
		"game.FestivalActivities.FestivalActivitiesAllianceRecallNode"
		}
	local function insertData(i)
		local actId =  self.actIds[i]
		local name = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", actId, "name")
		local endTime = ActivityController.getInstance():getActRangeTime(actId) - GlobalDataCtr.getTimeZone()*60*60
		local config = {actId = actId,name = name,endTime = endTime, path = nodePath[i],getRed=function ()
			return self:getRecruitRedNum(actId)
		end }
		table.insert(actConfig,config)
	end
	insertData(1)
	if GlobalData:call("getPlayerInfo"):call("isInAlliance")  then
		insertData(2)
	end
	return actConfig
    
end

function FestivalActivitiesRecruitmentController:showPopView()
	if not self:isOpen() then return false end
	local view = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentMain"):create()
	PopupViewController:addPopupView(view)
	return true
end
--获得战友招募盟友召回小红点
function FestivalActivitiesRecruitmentController:getRecruitRedNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data then
		if activityId == self.actIds[1] and data.luckyReturnType ~= 1 then
			for _, v in pairs(data.callbackTaskArray) do
				if tonumber(v.taskAlreadyReward) ~= 1 and tonumber(v.taskProcessNum) >= tonumber(v.taskTargetNum) then
					redDotNum = redDotNum + 1
				end
			end
		end

		if activityId == "57560" then
			for _, gift in ipairs(data.allyGifts or {}) do
				for _, boxData in ipairs(gift.processData) do
					if boxData.state == "2" then
						redDotNum = redDotNum + 1
					end
				end
			end
		end
	end
	return redDotNum
end
return FestivalActivitiesRecruitmentController
