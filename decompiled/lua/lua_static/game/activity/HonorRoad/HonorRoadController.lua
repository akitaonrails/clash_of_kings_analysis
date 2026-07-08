local HonorRoadController = class("HonorRoadController")
local _HonorRoadController = nil

---------------Command------------------
-- 获取界面数据
local HonorRoadDataCmd = class("HonorRoadDataCmd",LuaCommandBase)
function HonorRoadDataCmd.create(activityId) --57386
    local ret = HonorRoadDataCmd.new()    
    ret:initWithName("festivalview.data")
    ret:putParam("activityId",CCString:create(activityId))
    ret:send()
end

function HonorRoadDataCmd:handleReceive(dict)
    Dprint("HonorRoadDataCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("HonorRoadDataCmd:handle error+++")
        return tbl
    end
    --dump(tbl, "HonorRoadDataCmd:handleReceive+++ ")
    HonorRoadController.getInstance():ackData(tbl)
    return true
end

-- 领取进度宝箱奖励 rewardType=2
local HonorRoadProcessRewardCmd = class("HonorRoadProcessRewardCmd",LuaCommandBase)
function HonorRoadProcessRewardCmd.create(activityId,rewardType,rewardIndex)
    Dprint('HonorRoadProcessRewardCmd.create', rewardIndex)
    local ret = HonorRoadProcessRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId",CCString:create(activityId))
    ret:putParam("rewardType",CCInteger:create(rewardType))  
    ret:putParam("targetIndex", CCInteger:create(rewardIndex))
    ret:send()
end

function HonorRoadProcessRewardCmd:handleReceive(dict)
    Dprint("HonorRoadProcessRewardCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("HonorRoadProcessRewardCmd:handle error+++")
        return tbl
    end
    --dump(tbl, "HonorRoadProcessRewardCmd:handleReceive+++ ")
	if tbl.rewardArray then
		local allRewards = {}
		for k, v in pairs(tbl.rewardArray) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
    return true
end
---------------Command------------------

function HonorRoadController:getInstance()
    if _HonorRoadController == nil then
        _HonorRoadController = HonorRoadController.new()
    end
    return _HonorRoadController
end

function HonorRoadController:ctor()
    self.actId = "57386" --活动ID
    self.proRwdType = 2 --进度条领奖类型
    self.m_startTime = 0
    self.m_endTime = 0
    self.isCreateIcon = false -- 特殊处理避免重复创建
end

----主UI ICON----
function HonorRoadController:checkIcon()
    if self:isOpen() and not self.isCreateIcon then
       self:tryCreateIcon()
    end
end

function HonorRoadController:getIconConfig()
   return { iconName = "game.activity.HonorRoad.HonorRoadMainIcon", iconType = 6, order = 2 }
end
function HonorRoadController:tryCreateIcon()
    self.isCreateIcon = true
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function HonorRoadController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function HonorRoadController:showPopView()
    if not self:isOpen() then
        LuaController:flyHint("", "", getLang("52512583")) 
        return
    end
    local view = Drequire("game.activity.HonorRoad.HonorRoadMainView"):create()
    PopupViewController:addPopupInView(view)
end
----主UI ICON----
function HonorRoadController:getActOpenData(data)
    self.m_startTime = data.startTime
    self.m_endTime = data.endTime
end

function HonorRoadController:isOpen()
    if isCrossServerNow() then return false end
    -- 判断城堡等级
    local castle_level = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "castle_level")
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < atoi(castle_level) then
        return false
    end
    if CCCommonUtilsForLua:isFunOpenByKey("honor_way") then 
        local nowtime = tonumber(GlobalData:call("getWorldTime"))
        local sT = tonumber(self.m_startTime) / 1000
        local eT = tonumber(self.m_endTime) / 1000
        if nowtime >= sT  and nowtime < eT then                
            return true                
        end
    end
    return false
end

-- 请求打开界面数据
function HonorRoadController:reqData(  )
    HonorRoadDataCmd.create(self.actId)
end

function HonorRoadController:ackData( data )
    if data == nil then
        return
    end
    -- 进度宝箱
    local _processRewardArray = string.split(data.boxIndex2Reward, '|')
    local _processScoreArray = string.split(data.boxIndex2Score, '|')
    local _processGet = string.split(data.gotBoxIndex, ';')
    local _processNum = tonumber(data.processNum) or 0
    self.currentProNum = _processNum --当前进度条进度    
    local _processMaxScore = string.split(_processScoreArray[#_processScoreArray], ';')
    local _processMax = tonumber(_processMaxScore[2]) or 0
    _processNum = math.min( _processNum, _processMax )
    self.v_processData = {}
    for i,v in ipairs(_processRewardArray) do
        local _reward = string.split(v, ';')
        local _score = string.split(_processScoreArray[i], ';')
        local _curScore = tonumber(_score[2]) or 0
        local _state = '0'  -- 0：未达成    1：已领取   2：已达成，未领取
        if _processNum >= _curScore then
            _state = '2'
            for i,v in ipairs(_processGet) do
                if v == _reward[1] then
                    _state = '1'
                    break
                end
            end
        end
        self.v_processData[#self.v_processData+1] = {
			reward = _reward[2], 
			state = _state, 
			target = _curScore, 
			rewardIndex = _reward[1], 
			curPro = _processNum, 
			maxPro = _processMax,
            biParams = {action = "UserBehavior", type = "HONOR_WAY"},
		}
    end

	if self.v_processData and #(self.v_processData) > 0 then
		table.sort(self.v_processData, function (a,b)
			return tonumber(a.target) < tonumber(b.target) 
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

    self.v_sumGiftNum = data.sumGiftNum

    -- 结束时间
    self.v_endTime = data.endTime
    -- 任务
    self.v_taskTotalData = data.taskArray
    -- 标签
    self.v_nowDay = tonumber(data.nowDay) or 0      -- 当前可解锁的天数
    self.v_showDay = tonumber(data.showDay) or 0    -- 当前默认打开第几天
    local _totalDay = tonumber(data.maxDayNum) or 0
    self.v_tabArray = {}
    for i = 0, _totalDay do
        table.insert( self.v_tabArray, {
            lock = i > self.v_nowDay,
            tip = self:getTipsCountByDay(i)
        } )
    end
    if self.v_nowDay > _totalDay then
        self.v_nowDay = _totalDay
    end
    if self.v_showDay > _totalDay then
        self.v_showDay = _totalDay
    end
    CCSafeNotificationCenter:postNotification("HonorRoadMainView:update")
end

-- 请求领取进度条宝箱
function HonorRoadController:reqProcessReward( rewardIndex )
    HonorRoadProcessRewardCmd.create(self.actId,self.proRwdType,rewardIndex)
end

--获取每一天的可领奖数量
function HonorRoadController:getTipsCountByDay(day)
    if nil == day then
        dump("error HonorRoadController:getTipsCountByDay check param~~")
        return 0
    end
    local _count = 0
    if self.v_taskTotalData then
        local _day = tostring(day)
        for i,v in ipairs(self.v_taskTotalData) do
            if _day == v.dayNum then
                local state = tonumber(v.state)
                local process = tonumber(v.process) or 0
                local targetNum = tonumber(v.targetNum) or 1
                if state == 0 and process >= targetNum then
                    _count = _count + 1
                end
            end
        end
    end
    return _count
end

--【Awen】获取总的可领奖数量（含任务 + 进度宝箱）
function HonorRoadController:getTipsCount()
    local _count = 0
    if self.v_taskTotalData then
        for i,v in ipairs(self.v_taskTotalData) do
            local state = tonumber(v.state)
            local process = tonumber(v.process) or 0
            local targetNum = tonumber(v.targetNum) or 1
            if state == 0 and process >= targetNum then
                _count = _count + 1
            end
        end
    end
    -- 进度宝箱：state="2" 表示已达成未领取
    if self.v_processData then
        for i,v in ipairs(self.v_processData) do
            if v.state == "2" then
                _count = _count + 1
            end
        end
    end
    return _count
end

-- 返回应默认定位的大页签天数下标（0-based）
-- 优先：含"可领取"任务的第一个未锁定天；其次：含"进行中"任务的第一个；兜底：0
function HonorRoadController:getDefaultDayIndex()
    if not self.v_taskTotalData or not self.v_tabArray then
        return 0
    end
    local firstInProgressDay = nil
    local maxDay = #self.v_tabArray - 1  -- v_tabArray[1] 对应 day=0
    for day = 0, maxDay do
        local tabInfo = self.v_tabArray[day + 1]
        if tabInfo and not tabInfo.lock then
            local _day = tostring(day)
            local hasInProgress = false
            for _, task in ipairs(self.v_taskTotalData) do
                if _day == task.dayNum then
                    local state = tonumber(task.state)
                    local process = tonumber(task.process) or 0
                    local targetNum = tonumber(task.targetNum) or 1
                    if state == 0 and process >= targetNum then
                        return day  -- 找到"可领取"，立即返回
                    end
                    if state == 0 and process < targetNum then
                        hasInProgress = true
                    end
                end
            end
            if hasInProgress and firstInProgressDay == nil then
                firstInProgressDay = day
            end
        end
    end
    return firstInProgressDay or 0
end

-- 修改任务状态
function HonorRoadController:setTaskState(taskId, state) 
    local isFinish = false   
    if self.v_taskTotalData then
        for i,v in ipairs(self.v_taskTotalData) do
            if taskId == v.taskId then
                if state == 1 and v.state ~= 1 then
                    isFinish = true
                end
                v.state = state
                break
            end
        end
    end
    if isFinish then
        for k, v in pairs(self.v_processData or {}) do
            v.curPro = v.curPro + 1
            if v.curPro > v.maxPro then
                v.curPro = v.maxPro
            end
            if v.state == "0" and v.curPro >= v.target then
                v.state = "2"
            end
        end
        CCSafeNotificationCenter:postNotification("HonorRoadMainView:updateProgressRwd")
        CCSafeNotificationCenter:postNotification("HonorRoadMainIconRedDot_refresh")-- 主界面红点刷新     
    end
end

-- 清理数据
function HonorRoadController:purge(  )
    self.v_processData = nil
    self.v_nowDay = 0
    self.v_showDay = 0
    self.v_endTime = 0
    self.v_tabArray = nil
    self.v_taskTotalData = nil
end
return HonorRoadController