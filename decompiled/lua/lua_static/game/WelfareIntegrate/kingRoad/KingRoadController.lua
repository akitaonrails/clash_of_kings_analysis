--[[ 
    王者之路控制类
    2019.2.28   Awen
 ]]

local KingRoadController = class("KingRoadController")
local _KingRoadController = _KingRoadController or nil

-- ------------------------
-- 获取界面数据
local KingRoadDataCmd = class("KingRoadDataCmd",LuaCommandBase)
function KingRoadDataCmd.create()
    local ret = KingRoadDataCmd.new()
    ret:initWithName("openservertask.king_way_ui")
    ret:send()
end

function KingRoadDataCmd:handleReceive(dict)
    Dprint("KingRoadDataCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("KingRoadDataCmd:handle error+++")
        return tbl
    end
    KingRoadController.getInstance():ackData(tbl)
    return true
end

-- ------------------------
-- 领取进度宝箱奖励
local KingRoadProcessRewardCmd = class("KingRoadProcessRewardCmd",LuaCommandBase)
function KingRoadProcessRewardCmd.create(rewardIndex)
    Dprint('KingRoadProcessRewardCmd.create', rewardIndex)
    local ret = KingRoadProcessRewardCmd.new()
    ret:initWithName("openservertask.king_way_process_box_reward")
    ret:putParam("targetIndex", CCInteger:create(rewardIndex))
    ret:send()
end

function KingRoadProcessRewardCmd:handleReceive(dict)
    Dprint("KingRoadProcessRewardCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("KingRoadProcessRewardCmd:handle error+++")
        return tbl
    end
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
function KingRoadController:getInstance()
    if not _KingRoadController then 
        _KingRoadController = KingRoadController.new() 
    end
    return _KingRoadController
end

-- 处理C++调用
function KingRoadController:fireEventRef( key, dict )
	Dprint('KingRoadController:fireEvenntRef key='..key)
	if key == "isOpen" then
		if self:isOpen() then
			dict:setObject(CCString:create('1'), "state")
		else
			dict:setObject(CCString:create('0'), "state")
		end
    elseif key == "openDialog" then
        if self:isOpen() then
            local view = Drequire("game.WelfareIntegrate.kingRoad.KingRoadDialog"):create()
            PopupViewController:addPopupView(view)
        end
	end
end

-- 王者之路是否开启
function KingRoadController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("open_server_task") then 
        local obj = ActivityController:call("getActObj", '57356')
        local nowtime = tonumber(GlobalData:call("getWorldTime"))
		if obj then
			local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
			if nowtime >= sT  and nowtime < eT then
                Dprint("KingRoadController:isOpen", obj.openActivityId)
				return obj.openActivityId == '32270500'
			end
        end
    end
    return false
end

-- 新服活动（王者之路或进阶之路）是否开启
function KingRoadController:isActivityOpen(  )
    if CCCommonUtilsForLua:isFunOpenByKey("open_server_task") then 
        local obj = ActivityController:call("getActObj", '57356')
        local nowtime = tonumber(GlobalData:call("getWorldTime"))
		if obj then
			local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
			if nowtime >= sT  and nowtime < eT then
				return true
			end
        end
    end
    return false
end

-- 请求打开界面数据
function KingRoadController:reqData(  )
    KingRoadDataCmd.create()
end

function KingRoadController:ackData( data )
    if data == nil then
        return
    end

    -- 进度宝箱
    local _processRewardArray = string.split(data.boxIndex2Reward, '|')
    local _processScoreArray = string.split(data.boxIndex2Score, '|')
    local _processGet = string.split(data.gotBoxIndex, ';')
    local _processNum = tonumber(data.processNum) or 0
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
			maxPro = _processMax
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

    -- 大宝箱
    self.v_boxRewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", data.itemId, "reward_info")
	GlobalData:call("checkAndRequestRewardData", self.v_boxRewardId)
    self.v_sumGiftNum = data.sumGiftNum

    -- 结束时间
    self.v_endTime = data.endTime

    -- 任务
    self.v_taskTotalData = data.taskArray
    self:updateTipsCount( )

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

    CCSafeNotificationCenter:postNotification("integrateKingRoadView:update")
end

-- 请求领取进度条宝箱
function KingRoadController:reqProcessReward( rewardIndex )
    KingRoadProcessRewardCmd.create(rewardIndex)
end

--获取每一天的可领奖数量
function KingRoadController:getTipsCountByDay(day)
    if nil == day then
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

-- 刷新Tips数量
function KingRoadController:updateTipsCount(  )
    local totalTipsCount = 0
    if self.v_taskTotalData then
        for i,v in ipairs(self.v_taskTotalData) do
            local state = tonumber(v.state)
            local process = tonumber(v.process) or 0
            local targetNum = tonumber(v.targetNum) or 1
            if state == 0 and process >= targetNum then
                totalTipsCount = totalTipsCount + 1
            end
        end
    end
    self.totalTipsCount = totalTipsCount
end

-- 获得提示数量
function KingRoadController:getTipsCount( )
    return self.totalTipsCount
end

-- 修改任务状态
function KingRoadController:setTaskState(taskId, state)
    if self.v_taskTotalData then
        for i,v in ipairs(self.v_taskTotalData) do
            if taskId == v.taskId then
                v.state = state
                break
            end
        end
    end
end

-- 清理数据
function KingRoadController:purge(  )
    self.v_boxRewardId = nil
    self.v_processData = nil
    self.v_nowDay = 0
    self.v_showDay = 0
    self.v_endTime = 0
    self.v_tabArray = nil
    self.v_taskTotalData = nil
    self.totalTipsCount = 0
end

--完成一个任务接收后端的推送信息
function KingRoadController:setPushTipsNum(data)
    if data.finishTaskNum then
        self.totalTipsCount = tonumber(data.finishTaskNum)      
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

return KingRoadController