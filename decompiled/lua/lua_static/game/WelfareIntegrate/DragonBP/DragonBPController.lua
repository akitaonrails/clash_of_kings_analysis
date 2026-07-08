---巨龙bpcontroller
local DragonBPController = class("DragonBPController",require("game.activity.battlepass6.BattlePassController"))

local _instance = _instance or nil
function DragonBPController.getInstance()
	if _instance == nil then
		_instance = DragonBPController.new()
	end
	return _instance
end
function DragonBPController:ctor()
	
	self.activityId = "57581"
	self.taskData = {}
    self.levelData = {}
    self.leftTime = 0
    self.maxLevel = 0	
    self.vipPrice = 0
    self.rewardXMLData = {}
	self.battlepass_task_xml = "dragon_battlepass_task"
    local rewardXMLData = CCCommonUtilsForLua:getGroupByKey("battlepass_reward")
    for k,v in pairs(rewardXMLData or {}) do
        if not self.rewardXMLData[v.reward_type] then
            self.rewardXMLData[v.reward_type] = {}
        end
        self.rewardXMLData[v.reward_type][v.item] = v
    end
    -- dump(self.rewardXMLData, "self.rewardXMLData is: ")

    self.taskXmlData = {}  --组id为key
    local _xmlData = CCCommonUtilsForLua:getGroupByKey(self.battlepass_task_xml)
    for k,v in pairs(_xmlData or {}) do
        if v.group then
            self.taskXmlData[v.group] = self.taskXmlData[v.group] or {}
            table.insert(self.taskXmlData[v.group], {id = v.id, index = v.index})
        end
    end
    for k,v in pairs(self.taskXmlData or {}) do
        table.sort(v, function(a, b)
            return atoi(a.index) < atoi(b.index)
        end)
    end
end

function DragonBPController:reqData()
	utils.requestServer( 'festivalview.data', 
    {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl )
		self:ackData(tbl)
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("integrateDragonBP"), "1")
		CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    end )
end

function DragonBPController:reqGetLevelReward(rewardType,level,type)
	utils.requestServer( 'festivalview.reward', 
	{{"activityId", CCString:create(self.activityId)},{"rewardType", CCInteger:create(tonumber(rewardType))},{"level",CCInteger:create(tonumber(level))},
	{"type",  CCInteger:create(type)}}, nil, function ( tbl )
		if tbl.rewardArray then
			local allRewards = {}
			for k, v in pairs(tbl.rewardArray) do
				allRewards[#allRewards + 1] = v
			end
			createTableFlyReward(allRewards)
		end
		self:ackGetLevelReward(tbl)
    end )
end

function DragonBPController:reqGetLevelMultReward(rewardType,level,canGetList)
	local levelRewardTypeMapStr = ""
    for k, rewardType in ipairs(canGetList) do
        local temp = string.format("%d;%d", level, rewardType)
        levelRewardTypeMapStr = levelRewardTypeMapStr .. temp
        if k ~= #canGetList then
            levelRewardTypeMapStr = levelRewardTypeMapStr .. "|"
        end
    end
	utils.requestServer( 'festivalview.reward', 
	{{"activityId", CCString:create(self.activityId)},{"rewardType",  CCInteger:create(tonumber(rewardType))},
	{"levelRewardTypeMapStr",  CCString:create(levelRewardTypeMapStr)}}, nil, function ( tbl )
		if tbl.rewardArrayArray then
			local allRewards = {}
			for index, rewardArray in pairs(tbl.rewardArrayArray) do
				for k, v in pairs(rewardArray) do
					allRewards[#allRewards + 1] = v
				end
			end
			createTableFlyReward(allRewards)
		end
		self:ackGetLevelMultReward(tbl)
    end )
end

function DragonBPController:reqGetTaskReward(rewardType, taskId)
	utils.requestServer( 'festivalview.reward', 
    {{"activityId", CCString:create(self.activityId)},{"rewardType", CCInteger:create(rewardType)},{"taskId", CCString:create(taskId)}}, nil, function ( tbl )
        if tbl.taskRewardArray then
			local allRewards = {}
			for k, v in pairs(tbl.taskRewardArray) do
				allRewards[#allRewards + 1] = v
			end
			createTableFlyReward(allRewards)
		end
		--dump(tbl, "BattlePassGetTaskRewardCmd:handleReceive+++ ")
		self:ackGetTaskReward(tbl)
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("integrateDragonBP"), "1")
		CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    end )
end
function DragonBPController:checkIsOpen()
	
	if isCrossServerNow() then return false end
	if not CCCommonUtilsForLua:isFunOpenByKey("dragon_battle_bp") then 
		return false 
	end
    local obj = ActivityController:call("getActObj", self.activityId)
	if not obj then return false end
	local nowtime = tonumber(GlobalData:call("getWorldTime"))  
	local sT = tonumber(obj:getProperty("startTime"))
	local eT = tonumber(obj:getProperty("endTime"))
	if nowtime >= sT and nowtime < eT then
		return true                              
	end
	return false   
end

--完成一个任务接收后端的推送信息
function DragonBPController:refreshPushTipsNum(dict)
	
	local data = dictToLuaTable(dict)
	--dump(data,"DragonBPController:refreshPushTipsNum----")
    if data and data.finishTaskNum then
        self.finishTaskNum = atoi(data.finishTaskNum)      
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end
function DragonBPController:getTipsCount()
	local count = 0
	if self.finishTaskNum then
		count =   self.finishTaskNum
		self.finishTaskNum = nil
	else
		count =  self:getAllCanGetRewardCount()
	end
	return count
end

return DragonBPController