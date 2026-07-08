local FestivalActivitiesDiceController = class("FestivalActivitiesDiceController")

-------------------------------- getinfo cmd begin --------------------------------
local FestivalActivitiesDiceInfoDataCmd = class("FestivalActivitiesDiceInfoDataCmd", LuaCommandBase)
function FestivalActivitiesDiceInfoDataCmd.create(activityId)
	local ret = FestivalActivitiesDiceInfoDataCmd.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesDiceInfoDataCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDiceController.getInstance():parseData(tbl, params)
end
-------------------------------- getinfo cmd end --------------------------------

-------------------------------- getDiceNum begin --------------------------------
local FestivalActivitiesDiceNum = class("FestivalActivitiesDiceNum", LuaCommandBase)
function FestivalActivitiesDiceNum.create(activityId, isDouble)
	local ret = FestivalActivitiesDiceNum.new()
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("isDouble", CCInteger:create(isDouble and 1 or 0))
	ret:initWithName("festivalview.dice")
	return ret
end

function FestivalActivitiesDiceNum:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDiceController.getInstance():parseData(tbl, params)
end
------------------------------- getDiceNum end --------------------------------

-------------------------------- sendhelp begin --------------------------------
local FestivalActivitiesDiceSendHelp = class("FestivalActivitiesDiceSendHelp", LuaCommandBase)
function FestivalActivitiesDiceSendHelp.create(activityId, name)
	local ret = FestivalActivitiesDiceSendHelp.new()
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("name", CCString:create(name))
	ret:initWithName("festivalview.sendhelp")
	return ret
end

function FestivalActivitiesDiceSendHelp:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	CCCommonUtilsForLua:call("flyHint", "", "", _lang("101004"))
	FestivalActivitiesDiceController.getInstance():parseData(tbl, params)
end
------------------------------- sendhelp end --------------------------------

-------------------------------- sendUsers begin --------------------------------
local FestivalActivitiesDiceSendUsers = class("FestivalActivitiesDiceSendUsers", LuaCommandBase)
function FestivalActivitiesDiceSendUsers.create(activityId)
	local ret = FestivalActivitiesDiceSendUsers.new()
	ret:putParam("activityId", CCString:create(activityId))
	ret:initWithName("festivalview.data1")
	return ret
end

function FestivalActivitiesDiceSendUsers:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDiceController.getInstance():parseUsers(tbl, params)
end
------------------------------- sendhelp end --------------------------------

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesDiceController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesDiceController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesDiceController:ctor()
	self.m_data = {}
end

function FestivalActivitiesDiceController:reqData(activityId)
	local cmd = FestivalActivitiesDiceInfoDataCmd.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesDiceController:reqDice(activityId, isDouble)
	self.isDouble = isDouble
	local cmd = FestivalActivitiesDiceNum.create(tostring(activityId), isDouble)
	cmd:send()
end

function FestivalActivitiesDiceController:sendHelp(activityId, name)
	local cmd = FestivalActivitiesDiceSendHelp.create(tostring(activityId), name)
	cmd:send()
end

function FestivalActivitiesDiceController:sendUsers(activityId)
	local cmd = FestivalActivitiesDiceSendUsers.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesDiceController:getData(activityId)
	dump(activityId, "FestivalActivitiesDiceController:getData")
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesDiceController:getUsers()
	if self.m_sendUsers then
		return self.m_sendUsers
	else
		return nil
	end
end

-- scoreDice | int  扔出的点数
-- totalTimes | int 总投掷次数
-- curRound | int  当前轮次
-- curBox | int 当前格子
-- curTimes | int 今日可用次数
-- nextDoubleTime| long 上次翻倍时间
-- avaSend | int 可赠送次数
-- missionArray {
	-- 	   missionId|string 
	-- 	   process|int  进度
	--     hasDone|int  完成过几次
	-- 		}
-- backItem|string  itemId1;num1|itemId2;num2
function FestivalActivitiesDiceController:parseData(info, params)
	dump(info, "FestivalActivitiesDiceController:parseData")
	local activityId = info.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	if not self.m_data[activityId] then
		self.m_data[activityId] = {}
	end

	-- data
	local refreshDice = false
	local tblData = {}
	tblData.totalTimes = tonumber(info.totalTimes) or 0
	tblData.curRound = tonumber(info.curRound) or 1
	tblData.curBox = tonumber(info.curBox) or 1
	tblData.curTimes = tonumber(info.curTimes) or 0
	tblData.nextDoubleTime = tonumber(info.nextDoubleTime) or 0
	tblData.avaSend = tonumber(info.avaSend) or 0
	tblData.missionArray = info.missionArray or {}
	tblData.tickArray = {}
	if info.myLocs then
		local list = string.split(info.myLocs, ";")
		for k, v in pairs(list) do
			tblData.tickArray[atoi(v)] = "tick"
		end
	end
	if info.scoreDice then
		tblData.scoreDice = tonumber(info.scoreDice)
		local xmlData = CCCommonUtilsForLua:getGroupByKey("lets_dice_reward_list")
		local chessboard = {}
		for k,v in pairs(xmlData) do
			table.insert(chessboard, v)
		end
		if (tblData.scoreDice + (self.m_data[activityId].curBox or 1)) > ((#chessboard or 27) - 2)  then
			tblData.scoreDice = (#chessboard or 27) - 2 - self.m_data[activityId].curBox + 1
			if tblData.scoreDice <= 0 then
				tblData.scoreDice = 1
			end
		end
		refreshDice = true
	end

	-- locArray 格子奖励
	-- roundArray 轮数奖励
	if info.locArray then
		local allRewards = {}
		for k, v in pairs(info.locArray) do
			allRewards[#allRewards + 1] = v
		end
		tblData.rewardArr = allRewards
	end
	if info.roundArray then
		local allRewards = {}
		for k, v in pairs(info.roundArray) do
			allRewards[#allRewards + 1] = v
		end
		tblData.rewardArr = allRewards
	end

	self.m_data[activityId] = tblData

	--刷新界面
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	if refreshDice then
		CCSafeNotificationCenter:postNotification("MSG_RRFERSH_DICE")
	end
end

function FestivalActivitiesDiceController:parseUsers(info, params)
	dump(info, "FestivalActivitiesDiceController:parseUsers")
	if info.sendUser then
		self.m_sendUsers = info.sendUser
		CCSafeNotificationCenter:postNotification("MSG_DICE_SEND_USER")
	end
end

return FestivalActivitiesDiceController
