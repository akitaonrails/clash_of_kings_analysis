local FavorabilityController = class("FavorabilityController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 3. 界面在收到 MSG_FESTIVAL_ACTIVITIES_REFRESH_DATA 通知时播放动画并更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

-------------------------------- cmd begin --------------------------------

local FavorabilityData = class("FavorabilityData", LuaCommandBase)
function FavorabilityData.create(activityId)
	local ret = FavorabilityData.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FavorabilityData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
    end
    dump(tbl, "FavorabilityData")
	FavorabilityController.getInstance():parseData(tbl, params)
end

local FavorabilityDonate = class("FavorabilityDonate", LuaCommandBase)
function FavorabilityDonate.create(activityId, itemId, useNum)
	local ret = FavorabilityDonate.new()
	ret:initWithName("festivalview.donate")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("type", CCInteger:create(1))
    ret:putParam("itemId", CCString:create(tostring(itemId)))
    ret:putParam("useNum", CCInteger:create(atoi(useNum)))
	return ret
end

function FavorabilityDonate:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
    end
    dump(tbl, "FavorabilityDonate")
	FavorabilityController.getInstance():parseData(tbl, params)
end

local FavorabilityGiftData = class("FavorabilityGiftData", LuaCommandBase)
function FavorabilityGiftData.create(activityId)
	local ret = FavorabilityGiftData.new()
	ret:initWithName("festivalview.data1")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FavorabilityGiftData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
    end
    dump(tbl, "FavorabilityGiftData")
	FavorabilityController.getInstance():parseData(tbl, params)
end

local FavorabilitySendGift= class("FavorabilitySendGift", LuaCommandBase)
function FavorabilitySendGift.create(activityId, optionId)
	local ret = FavorabilitySendGift.new()
	ret:initWithName("festivalview.donate")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("type", CCInteger:create(2))
    ret:putParam("optionId", CCString:create(optionId))
	return ret
end

function FavorabilitySendGift:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
    end
    dump(tbl, "FavorabilitySendGift")
	FavorabilityController.getInstance():parseData(tbl, params)
end

--任务信息
local FavorabilityTaskInfo = class("FavorabilityTaskInfo", LuaCommandBase)
function FavorabilityTaskInfo.create(activityId)
	local ret = FavorabilityTaskInfo.new()
	ret:initWithName("festivalview.task_info")
    ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FavorabilityTaskInfo:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
    end
    dump(tbl, "FavorabilityTaskInfo")
	FavorabilityController.getInstance():updateTaskData(tbl, params)
end

--开始任务
local FavorabilityTaskStart = class("FavorabilityTaskStart", LuaCommandBase)
function FavorabilityTaskStart.create(activityId, costType, costCount)
	local ret = FavorabilityTaskStart.new()
	ret:initWithName("festivalview.task_start")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("costType", CCInteger:create(atoi(costType)))
    ret:putParam("costCount", CCInteger:create(atoi(costCount)))
	return ret
end

function FavorabilityTaskStart:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    dump(tbl, "FavorabilityTaskStart")
	FavorabilityController.getInstance():updateTaskData(tbl, params)
end
-------------------------------- cmd end --------------------------------

local FavorabilityControllerInstance = FavorabilityControllerInstance or nil
function FavorabilityController.getInstance()
	if FavorabilityControllerInstance == nil then
		FavorabilityControllerInstance = FavorabilityController.new()
	end
	return FavorabilityControllerInstance
end

function FavorabilityController:ctor()
    self.m_data = {}
    self.m_config = {}
    self:initConfig()
end

function FavorabilityController:initConfig()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("traveler_buff")
    if xmlData then
        for _, v in pairs(xmlData) do 
            self.m_config[v.traveler_level] = v 
        end
    end
end

function FavorabilityController:reqData(activityId)
	local cmd = FavorabilityData.create(tostring(activityId))
	cmd:send()
end

function FavorabilityController:reqGiftData(activityId)
    local cmd = FavorabilityGiftData.create(tostring(activityId))
    cmd:send()
end

function FavorabilityController:donate(activityId, itemId, useNum)
    local cmd = FavorabilityDonate.create(tostring(activityId), itemId, useNum)
    cmd:send()
end

function FavorabilityController:sendGift(activityId, optionId)
    local cmd = FavorabilitySendGift.create(tostring(activityId), optionId)
    cmd:send()
end

function FavorabilityController:reqTaskData(activityId)
    local cmd = FavorabilityTaskInfo.create(tostring(activityId))
    cmd:send()
end

function FavorabilityController:startTask(activityId)
    if self.m_data[activityId] and self.m_data[activityId].taskData then
        local taskData = self.m_data[activityId].taskData
        local cmd = FavorabilityTaskStart.create(tostring(activityId), taskData.costType, taskData.costCount)
        cmd:send()
    end
end

function FavorabilityController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FavorabilityController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	self:updateData(activityId, tbl)

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FavorabilityController:updateData(activityId, data)
    self.m_data[activityId] = self.m_data[activityId] or {}
    
    --活动开始结束时间 用来判断作用号是否生效(注意这是本地时间错 用getWorldTime来比较)
    local startTime, endTime = require("game.FestivalActivities.FestivalActivitiesController").getInstance():getActivityStartAndEndTime(activityId)
    self.m_data[activityId].startTime = startTime
    self.m_data[activityId].endTime = endTime

    --好感度等级
    if data.level then
        self.m_data[activityId].level = atoi(data.level)
    end
    --当前经验
    if data.exp then
        self.m_data[activityId].exp = atoi(data.exp)
    end
    --最大经验
    if data.maxExp then
        self.m_data[activityId].maxExp = atoi(data.maxExp)
    end
    --好感度积分
    if data.score then
        self.m_data[activityId].score = atoi(data.score)
    end
    --今日获得积分
    if data.todayGetScore then
        self.m_data[activityId].todayGetScore = atoi(data.todayGetScore)
    end
    --今日积分上限
    if data.todayGetScoreLimit then
        self.m_data[activityId].todayGetScoreLimit = atoi(data.todayGetScoreLimit)
    end
    --作用号池
    if data.effectStr then
        local buff = {}
        local solts = splitString(data.effectStr, "|")
        for _, solt in ipairs(solts) do
            local solts2 = splitString(solt, ";")
            if #solts2 == 2 then
                local effectId = solts2[1]
                local effectNum = atoi(solts2[2])
                if buff[effectId] then
                    buff[effectId] = buff[effectId] + effectNum
                else
                    buff[effectId] = effectNum
                end
            end
        end
        self.m_data[activityId].buff = buff
    end
    --送礼时间戳
    if data.refreshTime then
        self.m_data[activityId].refreshTime = atoi(data.refreshTime) / 1000
    end
    --送礼的礼物
    if data.optionArray then
        self.m_data[activityId].optionArray = data.optionArray
    end
    --是否送过
    if data.haveUse then
        self.m_data[activityId].haveUse = (data.haveUse == "1")
    end
    --收到的礼物
    if data.rewardArray then
        self.m_data[activityId].rewardArray = data.rewardArray

        local rwdArr = luaToArray(data.rewardArray)
        RewardController:call("retReward", rwdArr)
        CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_GIFTDATA")
    end
    --好高度等级描述值
    if data.allConfigObj then
        self.m_data[activityId].allConfigObj = data.allConfigObj
    end
    --捐献道具列表
    if data.VIPItemStr then
        local donateList = {}
        local solts = splitString(data.VIPItemStr, "|")
        for _, solt in ipairs(solts) do
            local data = splitString(solt, ";")
            if #data == 2 then
                table.insert(donateList,{  ["itemId"] = atoi(data[1]), 
                                            ["score"] = atoi(data[2]),
                                            ["canDonate"] = atoi(self.m_data[activityId].todayGetScoreLimit) - atoi(self.m_data[activityId].todayGetScore)
                                        })
            end
        end
        self.m_data[activityId].donateList = donateList
    end
end

function FavorabilityController:updateTaskData(data, param)
    local activityId = data.infoDic.activityId
	if not activityId or activityId == "" then
		return
    end

    self.m_data[activityId] = self.m_data[activityId] or {}

    local taskData = self.m_data[activityId].taskData or {}

    if data.count then 
        taskData.count = atoi(data.count)
    end

    if data.maxCount then
        taskData.maxCount = atoi(data.maxCount)
    end

    if data.point then
        taskData.point = atoi(data.point)
    end

    if data.state then
        taskData.state = atoi(data.state)
    end

    if data.costType then
        taskData.costType = atoi(data.costType)
    end

    if data.costCount then
        taskData.costCount = atoi(data.costCount)
    end

    -- if data.expireTime then
    taskData.expireTime = atoi(data.expireTime) / 1000
    -- end

    self.m_data[activityId].taskData = taskData

    local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_TASKDATA", dict)
end

function FavorabilityController:getEffectValueByNum(num)
    local value = 0
    local now = getWorldTime()
    for _, data in pairs(self.m_data) do
        if data.startTime <= now and now < data.endTime and data.buff then
            value = value + atoi(data.buff[tostring(num)])
        end
    end
    return value
end

function FavorabilityController:getRedDotNum(activityId)
	local redDotNum = 0
	
	return redDotNum 
end 

function FavorabilityController:getFavorabilityName(level)
    return getLang(self.m_config[tostring(level)].name1) .. " " .. getLang(self.m_config[tostring(level)].name2)
end

function FavorabilityController:getFavorabilityConfig()
    return self.m_config or {}
end

function FavorabilityController:getFavorabilityConfigByLevel(level)
    return self.m_config and self.m_config[tostring(level)] or {}
end

return FavorabilityController
