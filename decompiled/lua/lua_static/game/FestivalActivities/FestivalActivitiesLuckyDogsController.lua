local FestivalActivitiesLuckyDogsController = class("FestivalActivitiesLuckyDogsController")

-------------------------------- cmd begin --------------------------------

local FestivalActivitiesLuckyDogsData = class("FestivalActivitiesLuckyDogsData", LuaCommandBase)
function FestivalActivitiesLuckyDogsData.create(activityId)
	local ret = FestivalActivitiesLuckyDogsData.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesLuckyDogsData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesLuckyDogsController.getInstance():parseData(tbl, params)
end

--请求其目标期数的抽奖活动
local FestivalActivitiesLuckyDogsHistory = class("FestivalActivitiesLuckyDogsHistory", LuaCommandBase)
function FestivalActivitiesLuckyDogsHistory.create(activityId,targetLotteryNum)
	local ret = FestivalActivitiesLuckyDogsHistory.new()
	ret:initWithName("festivalview.extradata")
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("targetLotteryNum",CCInteger:create(targetLotteryNum))
	dump(targetLotteryNum,"festivalview.extradata targetLotteryNum is")
	return ret
end

function FestivalActivitiesLuckyDogsHistory:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesLuckyDogsController.getInstance():parseHistoryData(tbl, params)
end
-------------------------------- cmd end --------------------------------
local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesLuckyDogsController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesLuckyDogsController.new()
	end
	return FestivalActivitiesShareInstance
end
function FestivalActivitiesLuckyDogsController:ctor()
	self.m_data = {}
	self.historyData={}
end

function FestivalActivitiesLuckyDogsController:reqData(activityId)
	local cmd = FestivalActivitiesLuckyDogsData.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesLuckyDogsController:reqHistoryData( activityId ,targetLotteryNum)
	local cmd = FestivalActivitiesLuckyDogsHistory.create(activityId,targetLotteryNum)
	cmd:send()
end

--获取当前期中奖名单
function FestivalActivitiesLuckyDogsController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

--获取已请求到的历史中奖名单
function FestivalActivitiesLuckyDogsController:getHistoryData(activityId)
	local tblData = self.m_data[tostring(activityId)].luckyDogs
	if tblData then
		return tblData
	else
		return nil
	end
end

--解析打开界面的信息
function FestivalActivitiesLuckyDogsController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = {}
	--rewardId 圣诞锦鲤奖励
	if tbl.rewardId and tbl.rewardId ~= "" then
		tblData["rewardId"] = tostring(tbl.rewardId)
		local cacheData = GlobalData:call("getCachedRewardData", tblData["rewardId"])
		if not cacheData then GlobalData:call("requestRewardData", tblData["rewardId"]) end
	else
		tblData["rewardId"] = ""
	end
	--isLuckyDog 玩家自己的抽奖资格
	if tbl.isLuckyDog then
		tblData["isLuckyDog"] = tbl.isLuckyDog == "1" and true or false
	else
		tblData["isLuckyDog"] = false
	end

	--lessTime 当未抽奖时给客户端显示lessTime，下次抽奖的时间
	if tbl.lessTime then
		tblData["lessTime"] = tonumber(tbl.lessTime)
	else
		tblData["lessTime"] = 0
	end

	--已经抽奖后包含 luckyDogs = {{uid、pic、picFraId、picVer、name、kingdom、lotteryNum},{}...}
	if tbl.luckyDogs then
		tblData["luckyDogs"] = tbl.luckyDogs
	else
		tblData["luckyDogs"] = {}
	end

	--国战幸运添加  字段
	if tbl.targetScore  then
		tblData["targetScore"] = tbl.targetScore
	end
	if tbl.myScore  then
		tblData["myScore"] = tbl.myScore
	end

	self.m_data[activityId] = tblData

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
end

--解析历史中奖名单
function FestivalActivitiesLuckyDogsController:parseHistoryData(tbl, params)
	local activityId = tbl.infoDic.activityId
	local num = tbl.infoDic.targetLotteryNum
	if not activityId or activityId == "" then
		return
	end
	if not num or num == "" then
		return
	end
	-- dump(tbl,"hxq history data tbl is")
	local tblData = self.m_data[activityId].luckyDogs or {}
	if tbl.luckyDogs then
		for k,v in pairs(tbl.luckyDogs) do
			table.insert(tblData,v)
		end		
	end

	self.m_data[activityId].luckyDogs = tblData
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")

	CCSafeNotificationCenter:postNotification("MSG_LUCKY_DOGS_OLD_DATA", dict)
end

return FestivalActivitiesLuckyDogsController
