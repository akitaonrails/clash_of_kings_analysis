

NewbieTaskController = class("NewbieTaskController")

_newbieTaskController = _newbieTaskController or nil

function NewbieTaskController.isSpecialKey (str)
	return '$newbie_register_starttime' == str
end

local ACTIVE_DAY = 7
local MAX_DISPLAY_DAY = 8
NEWBIETASK_STARTTIME_KEY = 'NewbieTask.starttime'

function NewbieTaskController:ctor ()
	MyPrint('NewbieTaskController:ctor')
	self.numDay = 5
	self.startTime = 0
	self.endTime = 0
	self.hasReceivedData = false
	self.taskDataArr = {}

	-- local group = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "newplayer")
	-- local newplayerCfgs = dictToLuaTable(group)
	-- dump(newplayerCfgs, "item_newplayer")
	-- for k, taskCfg in pairs(newplayerCfgs) do
	-- 	local day = taskCfg.day
	-- 	if not self.taskDataArr[day] then
	-- 		self.taskDataArr[day] = {tasks={}}
	-- 	end
	-- 	local task = {}
	-- 	task.task_id = tonumber(task.task_id)
	-- 	task.claimed = false
	-- 	task.target_num = tonumber(task.target_num)
	-- 	task.finish_num = 0
	-- 	self.taskDataArr[day].tasks[tostring(task.task_id)] = task
	-- end

	self.finishedTaskNum = 0
end

function NewbieTaskController.getInstance ()
	if not _newbieTaskController then
		_newbieTaskController = NewbieTaskController.new()
	end
	return _newbieTaskController
end

function NewbieTaskController:isOpen (day)
	local startDayTime = self.startTime - self.startTime % 86400
	local now = getWorldTime()
	return (now - startDayTime + 86400) / 86400 >= day
end

function NewbieTaskController:isEffective ()
	if not self.initialized then
		MyPrint('NewbieTaskController:isEffective not self.initialized')
		return false
	end
	local startDayTime = self.startTime - self.startTime % 86400
	local now = getWorldTime()
	local eff = now > startDayTime and now - startDayTime  <= MAX_DISPLAY_DAY * 86400
	MyPrint('NewbieTaskController:isEffective', eff, self.startTime, startDayTime, now)
	return eff
end

function NewbieTaskController.checkEffectiveFromDb ()
	local dbStartTime = NewbieTaskController.getStartTimeFromDb()
	if not dbStartTime then
		return false
	end
	local _controller = require("game.WelfareIntegrate.kingRoad.KingRoadController").getInstance()
    if _controller:isActivityOpen() then
        return false
    end
	local startDayTime = dbStartTime - dbStartTime % 86400
	local now = getWorldTime()
	local eff = now > startDayTime and now - startDayTime  <= MAX_DISPLAY_DAY * 86400
	MyPrint('NewbieTaskController:checkEffectiveFromDb', eff, dbStartTime, startDayTime, now)
	return eff
end

function NewbieTaskController:getTotalTaskNum ()
    local group = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "newplayer")
    local cfgs = dictToLuaTable(group)
    local n = 0
    for k,v in pairs(cfgs) do
    	-- dump(v, 'item_newplayer')
    	n = n+1
    end
    -- MyPrint('getTotalTaskNum', type(cfgs))
    return n
end

function NewbieTaskController.getStartTimeFromDb ()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local myUid = playerInfo:getProperty("uid")
	local t = cc.UserDefault:getInstance():getIntegerForKey(NEWBIETASK_STARTTIME_KEY .. '_' .. myUid, 0)
	return 0 == t and nil or t
end

function NewbieTaskController:requestData ()
    myRequire("game.newbieTask.NewbieTaskCmd")("cmdNewbieTask"):send()
    
		-- self:refreshFromData(dict) -- test
end

function NewbieTaskController:handlePushMessage (params)
	local params = dictToLuaTable(params)
	if not params then
		MyPrint("XYLUA ERROR:NewbieTaskController:handlePushMessage parse data error")
		return
	end
	dump(params, 'NewbieTaskController:handlePushMessage')
	local cmd = params.command
	if 'info' == cmd then
		self:refreshFromData(params)
	elseif 'update' == cmd then
		self:onUpdateTask(params)
	elseif 'claim' == cmd then
		self:onRetClaimReward(params)
	end
end

--收到网络数据刷新ui
--[[
cmdData {
	taskDataArr:[  // 所有天的数据
		{
			tasks:[  // 一天的任务
				{
					task_id,
					claimed, // int 0 未领 1 已领
					target_num, // int 目标数量
					finish_num, // int 已完成数量
				}
				, ...
			]
		}
		, ...
	]
}
]]
function NewbieTaskController:refreshFromData(params)
	dump('NewbieTaskController:refreshFromData')
	local rawData = params.vars
	if not rawData then 
		dump("error, rawData is nil+++")
		return
	end
	-- task ids
	local taskIds = {}
	for k, v in pairs(rawData) do
		if not NewbieTaskController.isSpecialKey(k) then
			local strs = string.split(k, '_')
			if 3 == #strs then
				local taskId = strs[2]
				local found = false
				for k, v in pairs(taskIds) do
					if v == taskId then
						found = true
						break
					end
				end
				if not found then
					table.insert(taskIds, taskId)
				end
			end
		end
	end
	dump(taskIds, 'taskIds')
	self.startTime = tonumber(rawData['$newbie_register_starttime']) / 1000
	self.endTime = (self.startTime - self.startTime % 86400) + ACTIVE_DAY * 86400 
	self.taskDataArr = {} -- 以天为单位组织
    local group = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "newplayer")
    local newplayerCfgs = dictToLuaTable(group)
	-- dump(newplayerCfgs, "item_newplayer")
	for k, taskId in pairs(taskIds) do
		self:updateTaskFromRaw(rawData, taskId, newplayerCfgs)
	end

	if self:getStartTimeFromDb() then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local myUid = playerInfo:getProperty("uid")
		cc.UserDefault:getInstance():setIntegerForKey(NEWBIETASK_STARTTIME_KEY .. '_' .. myUid, self.startTime)
	end

	-- test
	-- self.taskDataArr = {
	-- 	{
	-- 		tasks = {
	-- 			{
	-- 				task_id = 180000,
	-- 				claimed = false,
	-- 				target_num = 10,
	-- 				finish_num = 2},
	-- 			{
	-- 				task_id = 180001,
	-- 				claimed = false,
	-- 				target_num = 10,
	-- 				finish_num = 10}
	-- 		}
	-- 	},
	-- 	{
	-- 		tasks = {
	-- 			{
	-- 				task_id = 180006,
	-- 				claimed = true,
	-- 				target_num = 10,
	-- 				finish_num = 10},
	-- 			{
	-- 				task_id = 180007,
	-- 				claimed = false,
	-- 				target_num = 6,
	-- 				finish_num = 10}
	-- 		}
	-- 	},
	-- 	{
	-- 		tasks = {
	-- 			{
	-- 				task_id = 180013,
	-- 				claimed = false,
	-- 				target_num = 1,
	-- 				finish_num = 10}
	-- 		}
	-- 	}
	-- }

	if not self.taskDataArr then
		MyPrint("XYLUA ERROR:NewbieTaskView:refreshFromData parse taskDataArr error")
		return
	end

    local group = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "newplayer")
    local cfgs = dictToLuaTable(group)
	-- sort
	for day, dayData in pairs(self.taskDataArr) do
		table.sort(dayData.tasks, function(a, b)
			local taskCfg1 = cfgs[tostring(a.task_id)]
			local taskCfg2 = cfgs[tostring(b.task_id)]
			return tonumber(taskCfg1.order) > tonumber(taskCfg2.order)
		end)
	end

	self:recalculateFinishedNum()
	-- dump(self.taskDataArr, "NewbieTaskView taskDataArr")

	local rewardIdsToQuery = {}
	for k1, v1 in pairs(self.taskDataArr) do
		for k2, v2 in pairs(v1.tasks) do
			local taskCfg = cfgs[tostring(v2.task_id)]
			if taskCfg then
				table.insert(rewardIdsToQuery, taskCfg.reward)
			end
		end
	end
	self:sendGetRewardDetail(rewardIdsToQuery)

	self.initialized = true

	CCSafeNotificationCenter:call("postNotification", "NewbieTaskView:refresh")
end

function NewbieTaskController:recalculateFinishedNum()
	self.finishedTaskNum = 0
	for day, dayData in pairs(self.taskDataArr) do
		for day, task in pairs(dayData.tasks) do
			if task.finish_num >= task.target_num then
				self.finishedTaskNum = self.finishedTaskNum + 1
			end
		end
	end
end

-- function NewbieTaskController:onPushTask(params)
-- 	local rawData = dictToLuaTable(params)
-- 	dump(rawData, 'NewbieTaskController:onPushTask')
-- 	if not rawData then
-- 		MyPrint("XYLUA ERROR:NewbieTaskView:onPushTask parse data error")
-- 		return
-- 	end
--     local group = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "newplayer")
--     local newplayerCfgs = dictToLuaTable(group)
-- 	dump(newplayerCfgs, "item_newplayer")
-- 	for k, v in pairs(rawData) do
-- 		self:updateTaskFromRaw(v, newplayerCfgs)
-- 	end
-- 	dump(self.taskDataArr, "NewbieTaskView taskDataArr")
-- end

function NewbieTaskController:updateTaskFromRaw (raw, taskId, newplayerCfgs)
	MyPrint('NewbieTaskController:updateTaskFromRaw', taskId)
	local task = {}
	task.task_id = taskId
	task.claimed = tonumber(raw['$newbie_' .. taskId .. '_reward']) > 0
	task.target_num = tonumber(raw['$newbie_' .. taskId .. '_max'])
	task.finish_num = tonumber(raw['$newbie_' .. taskId .. '_process'])
	if not newplayerCfgs then
	    local group = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "newplayer")
    	newplayerCfgs = dictToLuaTable(group)
    end
	local taskCfg = newplayerCfgs[tostring(taskId)]
	if taskCfg then
		local day = tonumber(taskCfg.day)
		if not self.taskDataArr[day] then
			self.taskDataArr[day] = {tasks={}}
		end
		local found = false
		for k, v in pairs(self.taskDataArr[day].tasks) do
			if v.task_id == task.task_id then
				self.taskDataArr[day].tasks[k] = task
				found = true
				break
			end
		end
		if not found then
			table.insert(self.taskDataArr[day].tasks, task)
		end
	end
end

function NewbieTaskController:getRewardCount()
	local count = 0
	for day, v1 in pairs(self.taskDataArr) do
		if not self:isOpen(day) then -- day is not open
			break
		end
		for k2, task in pairs(v1.tasks) do
			if task.finish_num >= task.target_num and not task.claimed then
				count = count + 1
			end
		end
	end
	return count
end

function NewbieTaskController:canClaimReward ()
	for day, v1 in pairs(self.taskDataArr) do
		if not self:isOpen(day) then -- day is not open
			break
		end
		for k2, task in pairs(v1.tasks) do
			if task.finish_num >= task.target_num and not task.claimed then
				return true
			end
		end
	end
	return false
end

function NewbieTaskController:claimReward (taskId)
    myRequire("game.newbieTask.NewbieTaskCmd")('cmdNewbieTaskClaim', taskId):send()

	-- GameController:call("getInstance"):call("showWaitInterface")
end

function NewbieTaskController:getDataByTaskId (taskId)
	taskId = tostring(taskId)
	for day, dayData in pairs(self.taskDataArr) do
		for k, task in pairs(dayData.tasks) do
			if task.task_id == taskId then
				return task
			end
		end
	end
end

function NewbieTaskController:onUpdateTask (params)
	local rawData = params.vars
	dump(rawData, 'NewbieTaskController:onUpdateTask')
	local taskId
	for k, v in pairs(rawData) do
		if not NewbieTaskController.isSpecialKey(k) then
			local strs = string.split(k, '_')
			if 3 == #strs then
				taskId = strs[2]
				return
			end
		end
	end
	if not taskId then return end

	self:updateTaskFromRaw(rawData, taskId)

	-- then, send event to UI
    CCSafeNotificationCenter:call("postNotification", "NewbieTask.update", CCInteger:create(taskId))
end

function NewbieTaskController:onRetClaimReward (params)
	local rawData = params.vars
	dump(rawData, 'NewbieTaskController:onRetClaimReward')
	
	local taskId
	for k, v in pairs(rawData) do
		if not NewbieTaskController.isSpecialKey(k) then
			local strs = string.split(k, '_')
			if 3 == #strs then
				taskId = strs[2]
				break
			end
		end
	end
	if not taskId then return end

	-- 1st, update data
	local alreadyClaimed = false
	local found = false
	for day, dayData in pairs(self.taskDataArr) do
		for k, v in pairs(dayData.tasks) do
			if v.task_id == taskId then
				if v.claimed then
					alreadyClaimed = false
				else
					v.claimed = true
				end
				found = true
				break
			end
		end
		if found then break end
	end
	-- if alreadyClaimed then return end

    local group = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "newplayer")
    local cfgs = dictToLuaTable(group)
	local taskCfg = cfgs[tostring(taskId)]
	local rewardId = taskCfg.reward
	local rwd = GlobalData:call("getCachedRewardData", rewardId)
	local rwdData = arrayToLuaTable(rwd)
	-- GameController:call("getInstance"):call("removeWaitInterface")

	local arr = {}
	for k, v in pairs(rwdData) do
		local value = v.value
		dump(value, 'value')
		obj = {}
	    obj.itemId = value.id
	    obj.rewardAdd = value.num
	    arr[k] =  obj
	end
	arr[3] = nil

    -- GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(arr), true)
    -- GCMRewardController:call("getInstance"):call("retReward2", arr, false)
    -- GCMRewardController:call("getInstance"):call("retReward", luaTableToDict(arr))
	-- GCMRewardController:call("flyToolReward", luaTableToArray(arr))

	-- then, send event to UI
    CCSafeNotificationCenter:call("postNotification", "NewbieTask.claimed", CCInteger:create(taskId))
end

function NewbieTaskController:sendGetRewardDetail(rewardlist)
	dump(rewardlist, "NewbieTaskController:sendGetRewardDetail")
	local rewardIds = {}
	for k,v in pairs(rewardlist) do
		local reward_id = tostring(v)
		local rwd = GlobalData:call("getCachedRewardData", reward_id)
		self.rwdData = arrayToLuaTable(rwd)
		if #self.rwdData == 0 then 
			table.insert(rewardIds, reward_id)
			-- GlobalData:call("checkAndRequestRewardData", reward_id)
		end
	end
	GlobalData:call("shared"):call("requestMultiRewardData", rewardIds)
end

