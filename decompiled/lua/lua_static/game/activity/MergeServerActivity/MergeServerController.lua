--[[ 
    合服活动任务控制类
 ]]
local MergeServerController = class("MergeServerController")

--------------------------------------------------------------
-- 合服预备任务
local MergeServerPrepareTaskCmd = class("MergeServerPrepareTaskCmd", LuaCommandBase)
function MergeServerPrepareTaskCmd.create()
    local ret = MergeServerPrepareTaskCmd.new()
    ret:initWithName("mergeserver.info")
    ret:send()
end

function MergeServerPrepareTaskCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("MergeServerPrepareTaskCmd:handle error+++")
        return tbl
    end
    -- dump(tbl, "MergeServerPrepareTaskCmd:handleReceive+++ ")
    MergeServerController.getInstance():ackData(tbl)
    return true
end

--------------------------------------------------------------
-- 领取进度宝箱奖励
local MergeServerProcessRewardCmd = class("MergeServerProcessRewardCmd", LuaCommandBase)
function MergeServerProcessRewardCmd.create(rewardIndex)   
    local ret = MergeServerProcessRewardCmd.new()
    ret:initWithName("mergeserver.boxreward")
    ret:putParam("targetIndex", CCInteger:create(rewardIndex))
    ret:send()
end

function MergeServerProcessRewardCmd:handleReceive(dict)
    Dprint("MergeServerProcessRewardCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("MergeServerProcessRewardCmd:handle error+++")
        return tbl
    end
    dump(tbl, "MergeServerProcessRewardCmd:handleReceive+++ ")
	if tbl.rewardArray then
		local allRewards = {}
		for k, v in pairs(tbl.rewardArray) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
    return true
end

--------------------------------------------------------------
-- 领取任务奖励
local MergeServerTaskRewardCmd = class("MergeServerTaskRewardCmd", LuaCommandBase)
function MergeServerTaskRewardCmd.create(taskId)
    local ret = MergeServerTaskRewardCmd.new()
    ret:initWithName("mergeserver.finishtask")
    ret:putParam("taskId", CCString:create(taskId))
    ret:send()
end

function MergeServerTaskRewardCmd:handleReceive(dict)
    Dprint("MergeServerTaskRewardCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    dump(tbl, "MergeServerTaskRewardCmd:handleReceive+++ ")

	if tbl.rewardArray then
		local allRewards = {}
		for k, v in pairs(tbl.rewardArray) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
    end
    
    ---更新任务数据	
    MergeServerController.getInstance():ackTaskReward(tbl)
    return true
end

--------------------------------------------------------------
--------------------------MergeServerController----------------------------------
--------------------------------------------------------------
local _instance = nil
function MergeServerController.getInstance()
    if nil == _instance then
        _instance = MergeServerController.new()
    end
    return _instance
end

function MergeServerController.purge()
    _instance = nil
end

function MergeServerController:ctor()
    self.taskAllData = nil
    self.daysTask = nil
    self.v_processData = nil
    self.maxDay = 0
    self.currDay = 0
    self.endTime = 0
end

-- 判断活动是否开启
function MergeServerController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey('good_merge_activity') then
        local obj = ActivityController:call("getActObj", '57374')
        if obj then
            local nowtime = tonumber(GlobalData:call("getWorldTime"))
            local sT = tonumber(obj:getProperty("startTime")) or 0
            local eT = tonumber(obj:getProperty("endTime")) or 0    
            if nowtime >= sT  and nowtime < eT then 
                return true
            end
        end   
    end   
    return false   
end

--请求合服活动-任务数据
function MergeServerController:reqData()
    MergeServerPrepareTaskCmd.create()
end

function MergeServerController:ackData(tbl)
	self.taskAllData = tbl.taskArray or {}
	--装成通用的数据
	self.currDay = atoi(tbl.currDay)
    self.maxDay = atoi(tbl.maxDay)
	self.endTime = (tonumber(tbl.endTime) or 0) / 1000
    
    self.daysTask = {} 
    local showDay = math.min(self.currDay, self.maxDay)
	self.tabArray = {}
    for i = 1, atoi(self.maxDay) do
        table.insert( self.tabArray, {
            lock = i > showDay,
            tip = self:getTipsCountByDay(i),
            controller = self:getInstance(),
            isSelected = i == showDay
        } )
    end
   
    -- 处理宝箱数据
    local _processRewardArray = string.split(tbl.index2RewardStr, '|')
    local _processScoreArray = string.split(tbl.index2ScoreStr, '|')
    local _processGet = string.split(tbl.gotBoxIndex, ';')
    local _processNum = tonumber(tbl.boxProcess) or 0
    local _processMaxScore = string.split(_processScoreArray[#_processScoreArray], ';')
    local _processMax = tonumber(_processMaxScore[2]) or 0
    _processNum = math.min( _processNum, _processMax )
    self.v_processData = {}
    for i,v in ipairs(_processRewardArray) do
        local _reward = string.split(v, ';')
        local _score = string.split(_processScoreArray[i], ';')
        local _curScore = tonumber(_score[2]) or 0
        local _state = '0'  -- 0-未领取 1-已领取 2-已完成，未领取
        if _processNum >= _curScore then
            _state = '2'
            for i,v in ipairs(_processGet) do
                if v == _reward[1] then
                    _state = '1'
                    break
                end
            end
        end
        table.insert(self.v_processData, {
			reward = _reward[2], 
			state = _state, 
			target = _curScore, 
			rewardIndex = _reward[1], 
			curPro = _processNum, 
			maxPro = _processMax
		})
    end

	if self.v_processData and #(self.v_processData) > 0 then
		table.sort(self.v_processData, function (a,b)
			return atoi(a.target) < atoi(b.target) 
		end)
		local len = #(self.v_processData)
		for i = 1, len do
			self.v_processData[i].getRewardFunc = function()
				self:reqProcessReward(self.v_processData[i].rewardIndex)
			end
			if i == 1 then
				self.v_processData[1].bottom = "0"
			else
				self.v_processData[i].bottom = self.v_processData[i - 1].target
			end
        end
    end

    CCSafeNotificationCenter:postNotification("MergeServerPrepareTaskView:refreshUI") 
    CCSafeNotificationCenter:postNotification("integrate_cell_refresh_tip_count_in_main_view") 
end

--获得每天的任务数据
function MergeServerController:getTaskDataByDay( dayNum )
    ---全部任务数据      
    local day = tonumber(dayNum)
    if not day or day <= 0 then
    	return {}
    end
   
    if not self.daysTask then
    	self.daysTask = {}    
    end
   
    if self.daysTask[day] then
    	return self.daysTask[day]
    end   

    self.daysTask[day]= {}  
  	for i,v in ipairs(self.taskAllData) do
  		local taskId = v.id
        if day == atoi(v.dayNum) then
            local taskInfo = {}
            taskInfo.dayNum = day
            taskInfo.rewardId = v.rewardId
            taskInfo.targetNum = atoi(v.targetNum)
            taskInfo.process = math.min(atoi(v.processNum), taskInfo.targetNum)
            taskInfo.taskId = v.taskId 
            taskInfo.state = '0'  -- 0-未领取 1-已领取 2-已完成，未领取
            if taskInfo.process >= taskInfo.targetNum then
                if v.state == '1' then
                    taskInfo.state = '1'
                else
                    taskInfo.state = '2'
                end
            end
            taskInfo.getRewardFunc = function ()
                self:reqTaskReward(v.taskId)
            end 
            self.daysTask[day][#self.daysTask[day]+1] = taskInfo            
        end
    end

    table.sort(
            self.daysTask[day],
            function(a, b)
                return tonumber(a.state) < tonumber(b.state)
            end
        )    

    return self.daysTask[day]
end  

function MergeServerController:refreshBoxData(data,boxDataList)
    for i=1,#boxDataList do
        if boxDataList[i].id == data.id and tonumber(data.state)> 0 then
            boxDataList[i].state =  tonumber(data.state) == 1 and "2" or "1"
            break
        end
    end
end

function MergeServerController:getBoxData()
	if self.v_processData then
		return self.v_processData
	end
    return nil
end

-- 请求领取进度条宝箱
function MergeServerController:reqProcessReward(rewardIndex)
    MergeServerProcessRewardCmd.create(rewardIndex)
end

-- 请求领取任务奖励
function MergeServerController:reqTaskReward(taskId)
    MergeServerTaskRewardCmd.create(taskId)
end

-- 
function MergeServerController:ackTaskReward( tbl )
    -- 更新进度宝箱进度
    if tbl.boxProcess then
        local _process = atoi(tbl.boxProcess)
        for i,v in ipairs(self.v_processData or {}) do
            v.curPro = math.min(_process, v.maxPro)
            if v.state == '0' and v.curPro >= v.maxPro then
                v.state = '2'
            end
        end
    end

    Dprint('MergeServerController:ackTaskReward', maxDay, self.currDay)
    -- 更新任务状态
	for i=1, atoi(self.maxDay) do
		for k,v in pairs(self:getTaskDataByDay(i)) do
			if v.taskId == tbl.infoDic.taskId then
				v.state = '1'
				break
			end
        end
    end
    -- 
    for i,v in ipairs(self.tabArray or {}) do
        v.tip = self:getTipsCountByDay(i)
    end
    
    -- 更新顶部提示数量
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("MergeServerActivity"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:postNotification("MergeServerPrepareTaskView:refreshUI", CCInteger:create(self.v_curTabDay))
end

--获取每一天的可领奖数量
function MergeServerController:getTipsCountByDay(day)
    if nil == day then
        return 0
    end
    local taskList = self:getTaskDataByDay(day)
    local count = 0
    if taskList == nil or #taskList==0  then
        return 0
    end
    for k,v in pairs(taskList) do
        if atoi(v.state) == 2 then
            count = count+1
        end    
    end
    return count 
end

-- 获得可领取奖励的任务数量
function MergeServerController:getTipsCount( )
    local count = 0
    if self.v_totalTipsCount then
        count = self.v_totalTipsCount
        self.v_totalTipsCount = nil
    else
        for i = 1, atoi(self.maxDay) do
            count = self:getTipsCountByDay(i) + count		
        end
    end
	return count
end

-- 获取活动结束时间
function MergeServerController:getEndTime()
    return self.endTime
end

--刷新tab选中状态数据
function MergeServerController:refreshTabData(day)
	for i=1,#self.tabArray do
		self.tabArray[i].isSelected = i == atoi(day)		
	end	
end

--完成一个任务接收后端的推送信息
function MergeServerController:setPushTipsNum(data)
    if data.finishTaskNum then
        self.v_totalTipsCount = atoi(data.finishTaskNum)      
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

return MergeServerController