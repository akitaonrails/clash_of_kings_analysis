-- 先祖赐福控制类，包括协议和数据处理
local AncestorsBlessingController = class("AncestorsBlessingController")
local _AncestorsBlessingController_ = _AncestorsBlessingController_ or nil

-----------------------1.页面信息-----------------------------
local AncestorsBlessingInfoCommand = class("AncestorsBlessingInfoCommand", LuaCommandBase)
function AncestorsBlessingInfoCommand:create(params)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = AncestorsBlessingInfoCommand.new()
    ret:initWithName("civiScienMission.getView")
    return ret
end

function AncestorsBlessingInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if (type(tbl) == "boolean") then
        AncestorsBlessingController.isActOutTime = false
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAncestorsBlessingInfoCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------2.领取奖励-----------------------------
local AncestorsBlessingGetRewardCommand = class("AncestorsBlessingGetRewardCommand", LuaCommandBase)
function AncestorsBlessingGetRewardCommand:create(taskId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = AncestorsBlessingGetRewardCommand.new()
    ret:initWithName("civiScienMission.fetchMissionAward")
    ret:putParam("taskId", CCString:create(taskId))
    return ret
end

function AncestorsBlessingGetRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if (type(tbl) == "boolean") then
        return tbl
    end
    createTableFlyReward(tbl.rewardArray)
    CCSafeNotificationCenter:postNotification("MsgAncestorsBlessingGetRewardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------3.领取付费奖励-----------------------------
local AncestorsBlessingGetPayRewardCommand = class("AncestorsBlessingGetPayRewardCommand", LuaCommandBase)
function AncestorsBlessingGetPayRewardCommand:create(params)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = AncestorsBlessingGetPayRewardCommand.new()
    ret:initWithName("civiScienMission.fetchExchangeAward")
    ret:putParam("taskId", CCString:create(params.taskId))
    ret:putParam("day", CCInteger:create(params.day))
    ret:putParam("fetchType", CCInteger:create(params.fetchType))
    return ret
end

function AncestorsBlessingGetPayRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if (type(tbl) == "boolean") then
        return tbl
    end
    createTableFlyReward(tbl.reward)
    CCSafeNotificationCenter:postNotification("MsgAncestorsBlessingGetPayRewardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------4.领取每日赐福历史奖励-----------------------------
local AncestorsBlessingGetDailyHistoryRewardCommand = class("AncestorsBlessingGetDailyHistoryRewardCommand", LuaCommandBase)
function AncestorsBlessingGetDailyHistoryRewardCommand:create(params)
    local ret = AncestorsBlessingGetDailyHistoryRewardCommand.new()
    ret:initWithName("civiScienMission.returnAward")
    ret:putParam("day", CCInteger:create(params.day))
    ret:putParam("type", CCInteger:create(params.type))
    return ret
end

function AncestorsBlessingGetDailyHistoryRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    createTableFlyReward(tbl.reward)
    CCSafeNotificationCenter:postNotification("MsgAncestorsBlessingGetRewardCommand")
    return true
end
-----------------------------------------------------------------

-----------------------5.批量领取奖励(任务&付费)-----------------------------
local AncestorsBlessingBatchRewardCommand = class("AncestorsBlessingBatchRewardCommand", LuaCommandBase)
function AncestorsBlessingBatchRewardCommand:create(taskId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = AncestorsBlessingBatchRewardCommand.new()
    ret:initWithName("civiScienMission.batchFetchAward")
    ret:putParam("taskId", CCString:create(taskId))
    return ret
end

function AncestorsBlessingBatchRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if type(tbl) == "boolean" then return tbl end
    
    -- dump(tbl, "AncestorsBlessingBatchRewardCommand", 10)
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

    CCSafeNotificationCenter:postNotification("MsgAncestorsBlessingGetPayRewardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------6.一键领取奖励-----------------------------
local AncestorsBlessingAllRewardCommand = class("AncestorsBlessingAllRewardCommand", LuaCommandBase)
function AncestorsBlessingAllRewardCommand:create(taskIds, activityId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = AncestorsBlessingAllRewardCommand.new()
    ret:initWithName("bpCommon.onKeyReceive")
    ret:putParam("taskIds", CCString:create(taskIds))
    ret:putParam("activityId", CCString:create(activityId))
    return ret
end

function AncestorsBlessingAllRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    GameController:call("getInstance"):call("removeWaitInterface")
    if type(tbl) == "boolean" then return tbl end
    
    -- dump(tbl, "AncestorsBlessingAllRewardCommand", 10)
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

    CCSafeNotificationCenter:postNotification("MsgAncestorsBlessingGetRewardCommand", params)
    return true
end
-----------------------------------------------------------------

function AncestorsBlessingController.getInstance()
    if not _AncestorsBlessingController_ then
        _AncestorsBlessingController_ = AncestorsBlessingController.new()
    end
    return _AncestorsBlessingController_
end

function AncestorsBlessingController:ctor()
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
end

function AncestorsBlessingController:purge()
    
end

function AncestorsBlessingController:requestBlessingData()
    local reqCmd = AncestorsBlessingInfoCommand:create()
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AncestorsBlessingController:requestGetBlessingReward(taskId)
    local reqCmd = AncestorsBlessingGetRewardCommand:create(taskId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AncestorsBlessingController:requestGetBlessingPayReward(params)
    local reqCmd = AncestorsBlessingGetPayRewardCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AncestorsBlessingController:requestGetDailyHistoryReward(params)
    local reqCmd = AncestorsBlessingGetDailyHistoryRewardCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AncestorsBlessingController:reqBlessingBatchReward(taskId)
    local reqCmd = AncestorsBlessingBatchRewardCommand:create(taskId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AncestorsBlessingController:reqBlessingAllReward(taskIds, activityId)
    local reqCmd = AncestorsBlessingAllRewardCommand:create(taskIds, activityId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AncestorsBlessingController:getTaskName(id)
    local taskName = ""
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "civi_scien_mission", tostring(id), "name")
    local para = CCCommonUtilsForLua:call("getPropByIdGroup", "civi_scien_mission", tostring(id), "para")

    if para and para ~= "" then 
        local paraFinal = {}
        local paraNumArr = string.split(para, "|")
        for k=1,#paraNumArr do
            local tempPara = paraNumArr[k]
            local paraTypeArr = string.split(tempPara, ";")
            if paraTypeArr[1] == "1" then -- 文明类型
                table.insert(paraFinal, #paraFinal+1, self:getCivilizationNameByType(paraTypeArr[2]))
            elseif paraTypeArr[1] == "2" then -- 数量
                table.insert(paraFinal, #paraFinal+1, CC_CMDITOA(atoi(paraTypeArr[2])))
            elseif paraTypeArr[1] == "3" then -- 道具id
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

function AncestorsBlessingController:getCivilizationNameByType(type)
    -- RACE_TYPE_LONG_YI = 1   --龙裔文明
    -- RACE_TYPE_WEI_JING = 2  --维京文明 
    -- RACE_TYPE_DA_HE = 3     --大和文明
    -- RACE_TYPE_HUA_XIA = 4   --华夏文明
    -- RACE_TYPE_ARAB = 5      --阿拉伯文明
    local civilizationNameArr = {
        "5530004" , "5530006", "5530005", "5530137", "670427"
    }
    return getLang(civilizationNameArr[tonumber(type)]) or ""
end

function AncestorsBlessingController:getItemNameById(id)
    return getLang(CCCommonUtilsForLua:call("getPropById", id, "name")) or ""
end

function AncestorsBlessingController:getSubTabNameArr(tab)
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

function AncestorsBlessingController:getPayViewTitle()
    local titleArr = {"624808", "624809", "624810"}
    return titleArr[self.m_curTab]
end

function AncestorsBlessingController:getPayViewDesArr()
    local desArr = {
        {"624817", "624818"},
        {"624819", "624820"},
        {"624821", "624822"},
    }
    return desArr[self.m_curTab]
end

function AncestorsBlessingController:getPayViewNumArr()
    local numArr = {{{0, 0}, {0, 0}}, 
                    {{0, 0}, {0, 0}}, 
                    {{0, 0}, {0, 0}}}
    for i=1, 6 do
        local key = "k" .. i
        local keyValue = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "civi_scien_mission", key)
        if keyValue ~= "" then
            local keyArr = string.split(keyValue, ";")
            numArr[math.floor((i-1)/2)+1][(i-1)%2+1][1] = keyArr[1]
            numArr[math.floor((i-1)/2)+1][(i-1)%2+1][2] = keyArr[2]
        end
    end
    return numArr[self.m_curTab]
end

function AncestorsBlessingController:setReturnData(tbl)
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
    CCSafeNotificationCenter:postNotification("MsgAncestorsBlessingUpdateGetHistoryRewardView")
end

function AncestorsBlessingController:mergeReward(soucreReward, rewardArray)
	for k, v in pairs (rewardArray or {}) do
		if soucreReward[v.value.id] then
			soucreReward[v.value.id].value.num = tostring(atoi(soucreReward[v.value.id].value.num) + atoi(v.value.num))
		else
			soucreReward[v.value.id] = clone(v)
		end
	end
end

return AncestorsBlessingController
