---世界杯bpcontroller
local S4BPController = class("S4BPController",require("game.activity.battlepass6.BattlePassController"))

local _instance = _instance or nil
function S4BPController.getInstance()
	if _instance == nil then
		_instance = S4BPController.new()
	end
	return _instance
end
function S4BPController:ctor()
	self.taskData = {}
    self.levelData = {}
    self.leftTime = 0
    self.maxLevel = 0	
    self.vipPrice = 0
    self.rewardXMLData = {}
	self.battlepass_task_xml = "wag_battlepass_task"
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

function S4BPController:reqData()
	utils.requestServer( 'worldcup.BPInfo', 
    nil, nil, function ( tbl )
		self:ackData(tbl)
    end )
end

function S4BPController:reqGetLevelReward(rewardType,level,type)
	utils.requestServer( 'worldcup.BPReward', 
	{
	 {"level",CCInteger:create(tonumber(level))},
	 {"type",  CCInteger:create(type)}
	}, nil, function ( tbl )
		if tbl.reward then
			local allRewards = {}
			for k, v in pairs(tbl.reward) do
				allRewards[#allRewards + 1] = v
			end
			createTableFlyReward(allRewards)
		end
		self:ackGetLevelReward(tbl)
    end )
end

function S4BPController:reqGetTaskReward(rewardType, taskId)
	utils.requestServer( 'worldcup.BPReceiveScore', 
    {{"taskId", CCString:create(taskId)}}, nil, function ( tbl )
        if tbl.reward then
			local allRewards = {}
			for k, v in pairs(tbl.reward) do
				allRewards[#allRewards + 1] = v
			end
			createTableFlyReward(allRewards)
		end
		self:ackGetTaskReward(tbl)
    end )
end

function S4BPController:checkIsOpen()
	local isOpen = false
	if not isCrossServerNow() 
	and CCCommonUtilsForLua:isFunOpenByKey("worldcup_battlepass_S4") then 
		isOpen = true
	end
	return isOpen   
end

--完成一个任务接收后端的推送信息
function S4BPController:refreshPushTipsNum(dict)
	local data = dictToLuaTable(dict)
	--dump(data,"S4BPController:refreshPushTipsNum----")
    if data and data.finishTaskNum then
        self.finishTaskNum = atoi(data.finishTaskNum)      
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

function S4BPController:getTipsCount()
	local count = 0
	if self.finishTaskNum then
		count =   self.finishTaskNum
		self.finishTaskNum = nil
	else
		count =  self:getAllCanGetRewardCount()
	end
	return count
end

function S4BPController:gotoBPView()
	local view = Drequire("game.dragonWorldCup.S4.BattlePass.S4BPView").create()
    PopupViewController:addPopupInView(view)
end

function S4BPController:getStAnEt()
	local k3 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldcup_S4", "k3")
	if k3 ~= "" then
		local tbl = string.split(k3, "|")
		return tonumber(tbl[1]) or 0 , tonumber(tbl[2]) or 0 
	else
		return 0, 0
	end
end

return S4BPController