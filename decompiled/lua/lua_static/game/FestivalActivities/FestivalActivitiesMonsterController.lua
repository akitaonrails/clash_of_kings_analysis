local FestivalActivitiesMonsterController = class("FestivalActivitiesMonsterController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

-------------------------------- cmd begin --------------------------------

local FestivalActivitiesMonsterReward = class("FestivalActivitiesMonsterReward", LuaCommandBase)
function FestivalActivitiesMonsterReward.create(activityId, rwdIndex)
	local ret = FestivalActivitiesMonsterReward.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("targetId", CCString:create(rwdIndex))
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesMonsterReward:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesMonsterController.getInstance():parseReward(tbl, params)
end

-------------------------------- cmd end --------------------------------

local FestivalActivitiesMonsterInstance = FestivalActivitiesMonsterInstance or nil
function FestivalActivitiesMonsterController.getInstance()
	if FestivalActivitiesMonsterInstance == nil then
		FestivalActivitiesMonsterInstance = FestivalActivitiesMonsterController.new()
	end
	return FestivalActivitiesMonsterInstance
end

function FestivalActivitiesMonsterController:ctor()
	self.m_data = {}
end

function FestivalActivitiesMonsterController:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

---领取宝箱奖励
function FestivalActivitiesMonsterController:reqReward(activityId, rwdIndex)
	local cmd = FestivalActivitiesMonsterReward.create(tostring(activityId), rwdIndex)
	cmd:send()
end

function FestivalActivitiesMonsterController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesMonsterController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data then
		for _, v in pairs(data) do
			if type(v) == "table" and v.state == "2" then
				redDotNum = redDotNum + 1
			end
		end
	end
	return redDotNum
end

function FestivalActivitiesMonsterController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	-- has_got "0" 表示未获得,"1" 表示已领取, "2" 表示可领取
	local maxPro = tonumber(tbl.total_score)
	local curPro = tonumber(tbl.process_num)
	local data = {}
	--当前击杀boss次数
	local killNum = tonumber(tbl.killNum) or 0
	--领奖要求次数
	local targetKillNum = tonumber(tbl.targetKillNum) or 0
	local para4 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  activityId,"para4")
	local cantRwdTips =  getLang( para4 ~= "" and para4 or "681567",targetKillNum)	
	for k, v in pairs(tbl.box_information) do
		data[#data+1] = {reward=v.reward_id, state=v.has_got, target=v.target_score, rewardIndex=v.target_id, curPro=curPro, maxPro=maxPro,canReward=killNum >= targetKillNum and "1" or "0",cantRewardTips=cantRwdTips}
	end

	local function sortfunc(a,b)
		return tonumber(a.target) < tonumber(b.target) 
	end

	if data and #(data) > 0 then
		table.sort(data, sortfunc)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				self:reqReward(activityId, data[i].rewardIndex)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	data.allianceBossRwdId = tbl.allianceBossRwdId
	local rwd = GlobalData:call("getCachedRewardData", data.allianceBossRwdId)
	if not rwd then 
        GlobalData:call("checkAndRequestRewardData", data.allianceBossRwdId)
	end
	data.tblAllianceBossRwds = rwd and arrayToLuaTable(rwd) or nil
	data.killNum = killNum
	data.curPro = curPro
	data.maxPro = maxPro
	self.m_data[activityId] = data

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesMonsterController:parseReward(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	if tbl.reward then
		local allRewards = {}
		for k, v in pairs(tbl.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end

	self:reqData(activityId)
end
function FestivalActivitiesMonsterController:reqUIData(actId)
	local festivalCtr = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	if festivalCtr:isActivityOpenById(actId) then
		self:reqData(actId)
	end
end

return FestivalActivitiesMonsterController