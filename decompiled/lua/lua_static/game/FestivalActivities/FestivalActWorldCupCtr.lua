--[[ 
	激战CoK世界杯控制类
	@author: Awen
    @date: 2020-03-02
 ]]
local FestivalActWorldCupCtr = class("FestivalActWorldCupCtr")

----------------------------------
--[[ 
	领奖协议
	(int)type 0 领取分数奖励 1 领取轮次奖励
	(int)index 领取的奖励的索引，从0开始
 ]]
local FestivalActGetRewardCmd = class("FestivalActGetRewardCmd",LuaCommandBase)
function FestivalActGetRewardCmd.create(actId, type, index)
	local ret = FestivalActGetRewardCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(actId))
	ret:putParam("type", CCInteger:create(type))
	ret:putParam("index", CCInteger:create(index))
	ret:send() 
end

function FestivalActGetRewardCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    local awards = tbl.reward
   	if awards and #awards > 0 then
   		createTableFlyReward(awards)
   	end  
   	FestivalActWorldCupCtr.getInstance():ackReward(tbl)
    return true
end

-------------------------------- cmd end --------------------------------
local instance = instance or nil
function FestivalActWorldCupCtr.getInstance()
	if not instance then
		instance = FestivalActWorldCupCtr.new()
	end
	return instance
end

function FestivalActWorldCupCtr:getRedDotNum()
	return self:getScoreRedDotNum() + self:getRoundRedDotNum()
end

function FestivalActWorldCupCtr:getScoreRedDotNum()
	local num = 0
	if self.Chests then
		for _,v in ipairs(self.Chests[1] or {}) do
			if v.status == "2" then
				num = num + 1
			end
		end
	end

	return num
end

function FestivalActWorldCupCtr:getRoundRedDotNum()
	local num = 0
	if self.Chests then
		for _,v in ipairs(self.Chests[2] or {}) do
			if v.status == "2" then
				num = num + 1
			end
		end
	end

	return num
end

----------------------------------
-- 请求获取数据 
function FestivalActWorldCupCtr:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActWorldCupCtr:parseData(data, params)
	-- dump(data, "FestivalActWorldCupCtr:parseData-----", 10)
	local activityId = data.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	self.CurProcess = {atoi(data.now_score), atoi(data.now_round)}
	self.Chests = {}
	local rewardIdTmp = {}
	local rewardIdList = {}
	for i = 1, 2 do
		local info = nil
		if i == 1 then
			info = data.scoreInfo
		elseif i == 2 then
			info = data.roundInfo
		end

		local chest = {}
		if info then
			for ii,vv in ipairs(info) do
				table.insert(chest, {
					type = i - 1,
					index = ii - 1,
					reward = vv.reward, 
					target = vv.need, 
					status = vv.status,	--状态 0 不能领 1 领过了 2 可以领
					gained = vv.status == "1"
				})
				if rewardIdTmp[vv.reward] == nil then
					rewardIdTmp[vv.reward] = true
					table.insert(rewardIdList, vv.reward)
				end
			end
		end
		table.insert(self.Chests, chest)
	end

	if #rewardIdList > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardIdList)
	end
	
	CCSafeNotificationCenter:postNotification("FestivalActWorldCupNode:refreshUI")

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end

---------------------------------- 
-- 请求领奖
function FestivalActWorldCupCtr:reqReward(actId, type, index)
	FestivalActGetRewardCmd.create(actId, type, index)
end

function FestivalActWorldCupCtr:ackReward(data)
	local type = atoi(data.infoDic.type) + 1
	local index = atoi(data.infoDic.index) + 1
	if self.Chests[type] and self.Chests[type][index] then
		self.Chests[type][index].gained = true
		self.Chests[type][index].status = "1"
	end

	CCSafeNotificationCenter:postNotification("FestivalActWorldCupNode:refreshRedDot")

	--刷新小红点
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(data.infoDic.activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end

return FestivalActWorldCupCtr