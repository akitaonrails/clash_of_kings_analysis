-- 贤者赐福控制类，包括协议和数据处理
local SagaBlessController = class("SagaBlessController")
local _SagaBlessController_ = _SagaBlessController_ or nil

-----------------------1.页面信息-----------------------------
local SagaBlessInfoCommand = class("SagaBlessInfoCommand", LuaCommandBase)
function SagaBlessInfoCommand:create(params)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = SagaBlessInfoCommand.new()
    ret:initWithName("sagaTowerScienceMission.getView")
    return ret
end

function SagaBlessInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if (type(tbl) == "boolean") then
        SagaBlessController.isActOutTime = false
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgSagaBlessInfoCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------2.领取奖励-----------------------------
local SagaBlessGetRewardCommand = class("SagaBlessGetRewardCommand", LuaCommandBase)
function SagaBlessGetRewardCommand:create(taskId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = SagaBlessGetRewardCommand.new()
    ret:initWithName("sagaTowerScienceMission.fetchMissionAward")
    ret:putParam("taskId", CCString:create(taskId))
    return ret
end

function SagaBlessGetRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if (type(tbl) == "boolean") then
        return tbl
    end
    createTableFlyReward(tbl.rewardArray)
    CCSafeNotificationCenter:postNotification("MsgSagaBlessGetRewardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------3.领取付费奖励-----------------------------
local SagaBlessGetPayRewardCommand = class("SagaBlessGetPayRewardCommand", LuaCommandBase)
function SagaBlessGetPayRewardCommand:create(params)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = SagaBlessGetPayRewardCommand.new()
    ret:initWithName("sagaTowerScienceMission.fetchExchangeAward")
    ret:putParam("taskId", CCString:create(params.taskId))
    ret:putParam("day", CCInteger:create(params.day))
    ret:putParam("fetchType", CCInteger:create(params.fetchType))
    return ret
end

function SagaBlessGetPayRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if (type(tbl) == "boolean") then
        return tbl
    end
    createTableFlyReward(tbl.reward)
    CCSafeNotificationCenter:postNotification("MsgSagaBlessGetPayRewardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------4.领取每日赐福历史奖励-----------------------------
local SagaBlessGetDailyHistoryRewardCommand = class("SagaBlessGetDailyHistoryRewardCommand", LuaCommandBase)
function SagaBlessGetDailyHistoryRewardCommand:create(params)
    local ret = SagaBlessGetDailyHistoryRewardCommand.new()
    ret:initWithName("sagaTowerScienceMission.returnAward")
    ret:putParam("day", CCInteger:create(params.day))
    ret:putParam("type", CCInteger:create(params.type))
    return ret
end

function SagaBlessGetDailyHistoryRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    createTableFlyReward(tbl.reward)
    CCSafeNotificationCenter:postNotification("MsgSagaBlessGetRewardCommand")
    return true
end
-----------------------------------------------------------------

-----------------------5.批量领取奖励(任务&付费)-----------------------------
local SagaBlessBatchRewardCommand = class("SagaBlessBatchRewardCommand", LuaCommandBase)
function SagaBlessBatchRewardCommand:create(taskId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = SagaBlessBatchRewardCommand.new()
    ret:initWithName("sagaTowerScienceMission.batchFetchAward")
    ret:putParam("taskId", CCString:create(taskId))
    return ret
end

function SagaBlessBatchRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if type(tbl) == "boolean" then return tbl end
    
    -- dump(tbl, "SagaBlessBatchRewardCommand", 10)
    local total = {}
    local function merge(rewardArray)
        if rewardArray then
            for _, rwd in ipairs(rewardArray) do
                table.insert(total, rwd)
            end
        end
    end
    merge(tbl.rewardArray1)
    merge(tbl.rewardArray2)
    merge(tbl.rewardArray3)

    if table.getn(total) > 0 then createTableFlyReward(total) end

    CCSafeNotificationCenter:postNotification("MsgSagaBlessGetPayRewardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------6.一键领取奖励-----------------------------
local SagaBlessAllRewardCommand = class("SagaBlessAllRewardCommand", LuaCommandBase)
function SagaBlessAllRewardCommand:create(taskIds, activityId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = SagaBlessAllRewardCommand.new()
    ret:initWithName("bpCommon.onKeyReceive")
    ret:putParam("taskIds", CCString:create(taskIds))
    ret:putParam("activityId", CCString:create(activityId))
    return ret
end

function SagaBlessAllRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if type(tbl) == "boolean" then return tbl end
    
    -- dump(tbl, "SagaBlessAllRewardCommand", 10)
    local total = {}
    local function merge(rewardArray)
        if rewardArray then
            for _, rwd in ipairs(rewardArray) do
                table.insert(total, rwd)
            end
        end
    end
    merge(tbl.rewardArray1)
    merge(tbl.rewardArray2)
    merge(tbl.rewardArray3)

    if table.getn(total) > 0 then createTableFlyReward(total) end

    CCSafeNotificationCenter:postNotification("MsgSagaBlessGetRewardCommand", params)
    return true
end
-----------------------------------------------------------------

function SagaBlessController.getInstance()
    if not _SagaBlessController_ then
        _SagaBlessController_ = SagaBlessController.new()
    end
    return _SagaBlessController_
end

function SagaBlessController:ctor()
    self.isHighUnlock = false       --高级奖励解锁
    self.isSuperUnlock = false      --史诗奖励解锁
    self.highExchangeId = false     --高级奖励礼包Id
    self.superExchangeId = false    --史诗奖励礼包Id
    self.m_curTab = 1 -- 当前页签
    self.isActOutTime = false --活动是否过期
    self.returnData = {dailyNum=0, data={}} -- 每日赐福找回奖励数据
    self.m_achievementData = {} -- 成就赐福成就数据
    self.highRewardIsGet = false     --第二档任务是否全部完成领取
    self.superRewardIsGet = false     --第三档任务是否全部完成领取
    self.inSagaTowerMissActi = false --是否在先祖赐福活动中
    self.sagaTowerEndTime = 0 --活动结束时间
end

function SagaBlessController:parseServerData(dict)
	if dict:objectForKey("inSagaTowerMissActi") ~= nil then
		self.inSagaTowerMissActi = dict:valueForKey("inSagaTowerMissActi"):boolValue()
	end
    if dict:objectForKey("sagaTowerEndTime") ~= nil then
		self.sagaTowerEndTime = dict:valueForKey("sagaTowerEndTime"):doubleValue() / 1000
	end
    if self.inSagaTowerMissActi then
        postNotification("MsgUpdateSagaBlessBuildingNode")
    end
    
end


function SagaBlessController:purge()
    
end

function SagaBlessController:requestBlessingData()
    local reqCmd = SagaBlessInfoCommand:create()
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function SagaBlessController:requestGetBlessingReward(taskId)
    local reqCmd = SagaBlessGetRewardCommand:create(taskId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function SagaBlessController:requestGetBlessingPayReward(params)
    local reqCmd = SagaBlessGetPayRewardCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function SagaBlessController:requestGetDailyHistoryReward(params)
    local reqCmd = SagaBlessGetDailyHistoryRewardCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function SagaBlessController:reqBlessingBatchReward(taskId)
    local reqCmd = SagaBlessBatchRewardCommand:create(taskId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function SagaBlessController:reqBlessingAllReward(taskIds, activityId)
    local reqCmd = SagaBlessAllRewardCommand:create(taskIds, activityId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function SagaBlessController:getTaskName(id)
    local taskName = ""
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "saga_tower_science_mission", tostring(id), "name")
    local para = CCCommonUtilsForLua:call("getPropByIdGroup", "saga_tower_science_mission", tostring(id), "para")

    if para and para ~= "" then 
        local paraFinal = {}
        local paraNumArr = string.split(para, "|")
        for k=1,#paraNumArr do
            local tempPara = paraNumArr[k]
            local paraTypeArr = string.split(tempPara, ";")
            if paraTypeArr[1] == "1" then -- 数量
                table.insert(paraFinal, #paraFinal+1, CC_CMDITOA(atoi(paraTypeArr[2])))
            elseif paraTypeArr[1] == "2" then -- 道具id
                table.insert(paraFinal, #paraFinal+1, self:getItemNameById(paraTypeArr[2]))
            else
                table.insert(paraFinal, #paraFinal+1, paraTypeArr[2])
            end
        end
        taskName = getLangWithTable(name, paraFinal)
    else
        taskName = getLang(name)
    end
    return taskName
end

function SagaBlessController:getItemNameById(id)
    return getLang(CCCommonUtilsForLua:call("getPropById", id, "name")) or ""
end

function SagaBlessController:getSubTabNameArr(tab)
    if tab < 1 or tab > 3 then
        return ""
    end
    local nameArr = {
        {"102139", "624811", "624812"},
        {"102139", "624815", "624816"},
        {"102139", "624813", "624814"},
    }
    return nameArr[tab]
end

function SagaBlessController:getPayViewTitle()
    local titleArr = {"624808", "624809", "624810"}
    return titleArr[self.m_curTab]
end

function SagaBlessController:getPayViewDesArr()
    local desArr = {
        {"683388", "683389"},
        {"683390", "683391"},
        {"683392", "683393"},
    }
    return desArr[self.m_curTab]
end

function SagaBlessController:getPayViewNumArr()
    local numArr = {{{0, 0}, {0, 0}}, 
                    {{0, 0}, {0, 0}}, 
                    {{0, 0}, {0, 0}}}
    for i=1, 6 do
        local key = "k" .. i
        local keyValue = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "saga_tower_science_mission", key)
        if keyValue ~= "" then
            local keyArr = string.split(keyValue, ";")
            numArr[math.floor((i-1)/2)+1][(i-1)%2+1][1] = keyArr[1]
            numArr[math.floor((i-1)/2)+1][(i-1)%2+1][2] = keyArr[2]
            numArr[math.floor((i-1)/2)+1][(i-1)%2+1][3] = keyArr[3]
            numArr[math.floor((i-1)/2)+1][(i-1)%2+1][4] = keyArr[4]
        end
    end
    return numArr[self.m_curTab]
end

function SagaBlessController:setReturnData(tbl)
    self.returnData = {dailyNum=0, data={}}
    if tbl.returnData then 
        self.returnData.dailyNum = atoi(tbl.dailyNum)
        for k=1, #tbl.returnData do
            local v = clone(tbl.returnData[k])
            v.rdTbl1 = {}
            v.rdTbl2 = {}
            v.rdTbl3 = {}
            for _, vv in ipairs(v.reward1 or {}) do
                self:mergeReward(v.rdTbl1, vv)
            end
            for _, vv in ipairs(v.reward2 or {}) do
                self:mergeReward(v.rdTbl2, vv)
            end
            for _, vv in ipairs(v.reward3 or {}) do
                self:mergeReward(v.rdTbl3, vv)
            end
            v.titleArr = self:getSubTabNameArr(1)
            v.needGold2 = atoi(tbl.needGold2)
            v.needGold3 = atoi(tbl.needGold3)
            v.isHighUnlock = self.isHighUnlock
            v.isSuperUnlock = self.isSuperUnlock
            v.highExchangeId = self.highExchangeId
            v.superExchangeId = self.superExchangeId
            table.insert(self.returnData.data, #self.returnData.data+1, v)
        end
    end
    CCSafeNotificationCenter:postNotification("MsgSagaBlessUpdateGetHistoryRewardView")
end

function SagaBlessController:mergeReward(soucreReward, rewardArray)
	for k, v in pairs (rewardArray or {}) do
		if soucreReward[v.value.id] then
			soucreReward[v.value.id].value.num = tostring(atoi(soucreReward[v.value.id].value.num) + atoi(v.value.num))
		else
			soucreReward[v.value.id] = clone(v)
		end
	end
end

return SagaBlessController
