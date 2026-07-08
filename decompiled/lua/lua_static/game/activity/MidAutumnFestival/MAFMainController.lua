local MAFMainController = class("MAFMainController")

MAFActivity = MAFActivity or {
	JadeRabbit  = 1, -- 玉兔
	Answer      = 2, -- 答题
	Mooncake    = 3, -- 月饼
	HeavenlyDog = 4  -- 天狗
}

local MAFActivityTbl = {
	[MAFActivity.JadeRabbit]  = {id = "57297", switch = "mid_moon_rabbit"},
	[MAFActivity.Answer]      = {id = "57298", switch = "mid_moon_question"},
	[MAFActivity.Mooncake]    = {id = "57299", switch = "mid_moon_cake"},
	[MAFActivity.HeavenlyDog] = {id = "57300", switch = "mid_moon_dog"}
}

local activityState = {}

function MAFMainController.isActivityFunOpenByIndex(index)
    if activityState[index] ~= nil then
        return activityState[index]
    elseif MAFActivityTbl[index] then
        -- 缓存开关状态
        activityState[index] = MAFActivityTbl[index].switch == "" or CCCommonUtilsForLua:isFunOpenByKey(MAFActivityTbl[index].switch)
    else
        return false
    end
end

function MAFMainController.purge()
    activityState = {}
end

function MAFMainController.isActivityOpenByIndex(index)
	if MAFActivityTbl[index] and MAFMainController.isActivityFunOpenByIndex(index) then
		local act = ActivityController:call("getActObj", MAFActivityTbl[index].id)
		if act then
			local startTime = act:getProperty("startTime")
			local endTime = act:getProperty("endTime")
			local now = getTimeStamp()
			if startTime <= now and now < endTime then
				return true
			else
				-- dump("notok:"..MAFActivityTbl[index].id)
				-- MyPrint("now,endTime, startTime2:",now,endTime, startTime)
			end
		end
	end
	return false
end

function MAFMainController.isActivityOpen()
	for i = 1, #MAFActivityTbl do
		if MAFMainController.isActivityOpenByIndex(i) then
			return true
		end
	end
	return false
end

function MAFMainController.getActivityStartAndEndTime(index)
	local startTime = 0
	local endTime = 0
	if  MAFActivityTbl[index] and MAFMainController.isActivityFunOpenByIndex(index) then
		local act = ActivityController:call("getActObj", MAFActivityTbl[index].id)
		if act then
			startTime = act:getProperty("startTime")
			endTime = act:getProperty("endTime")
		end
	end
	return startTime, endTime
end

function MAFMainController.getActivityLeftTime(index)
	local leftTime = 0
	if  MAFActivityTbl[index] and MAFMainController.isActivityFunOpenByIndex(index) then
		local act = ActivityController:call("getActObj", MAFActivityTbl[index].id)
		if act then
			local startTime = tonumber(act:getProperty("startTime"))
			local now = getTimeStamp()
			if now < startTime then
				leftTime = startTime - now
			end
		end
	end
	return leftTime
end

function MAFMainController.getOpenActivityIndex()
	for i = 1, #MAFActivityTbl do
		if MAFMainController.isActivityOpenByIndex(i) then
			return i
		end
	end
	return 0
end

-- 获取活动入口提示红点的数量及其更新倒计时
function MAFMainController.getActivityAddNumAndleftTime()
	local addNum1, leftTime1 = require("game.activity.MidAutumnFestival.MAFJadeRabbitController").getInstance():getAddNumAndLeftTime()
	local addNum2, leftTime2 = require("game.activity.MidAutumnFestival.MAFHeavenlyDogController").getInstance():getAddNumAndLeftTime()
	-- 有多个活动时，addNum 取其之和，refreshTime 取其最小值(但要排除等于零的情况)
	local addNum = addNum1 + addNum2
	local leftTime = leftTime1
	if (leftTime <= 0) or (0 < leftTime2 and leftTime2 < leftTime) then
		leftTime = leftTime2
	end
	return addNum, leftTime
end

return MAFMainController