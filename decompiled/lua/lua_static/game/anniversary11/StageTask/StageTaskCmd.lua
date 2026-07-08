local StageTaskCmd = class("StageTaskCmd")

function StageTaskCmd:create(ctl)
    local cmd = StageTaskCmd.new()
    cmd.ctl = ctl
    return cmd
end

local StageTaskDataCommand = class("StageTaskDataCommand", LuaCommandBase)
function StageTaskDataCommand.create(activityId,callback)
    local ret = StageTaskDataCommand.new()
    ret:initWithName("festival_main.data")
    ret:putParam("activityId", CCString:create(activityId))
    ret.callback = callback
    return ret
end

function StageTaskDataCommand:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callback then
        self.callback(tbl, params)
    end
    CCSafeNotificationCenter:postNotification("MSG_STAGETASK_DATA", params)
    return true
end

-- 领取阶段奖励
local StageTaskRewardCommand = class("StageTaskRewardCommand", LuaCommandBase)
function StageTaskRewardCommand.create(activityId,stage,id,callback)
    local ret = StageTaskRewardCommand.new()
    ret:initWithName("festival_main.reward")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("stage", CCInteger:create(tonumber(stage)))
    ret:putParam("id", CCString:create(id))
    ret.callback = callback
    return ret
end

function StageTaskRewardCommand:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callback then
        self.callback(tbl, params)
    end
    if not table.isNilOrEmpty(tbl.rewardArr) then
        createTableFlyReward(tbl.rewardArr)
    end
    CCSafeNotificationCenter:postNotification("MSG_STAGETASK_REWARD", params)
    return true
end

local StageTaskRankListCommand = class("StageTaskRankListCommand", LuaCommandBase)
function StageTaskRankListCommand.create(activityId,stageIdx,pageNum,callback)
    local ret = StageTaskRankListCommand.new()
    ret:initWithName("festival_main.rank_info")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("stage", CCInteger:create(stageIdx))
    ret:putParam("page", CCInteger:create(pageNum))
    ret.callback = callback
    return ret
end

function StageTaskRankListCommand:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callback then
        self.callback(tbl, params)
    end
    CCSafeNotificationCenter:postNotification("MSG_STAGETASK_RANK",params)
end

-- 领取补给奖励
local StageTaskSupplyRewardCommand = class("StageTaskSupplyRewardCommand", LuaCommandBase)
function StageTaskSupplyRewardCommand.create(activityId,callback)
    local ret = StageTaskSupplyRewardCommand.new()
    ret:initWithName("festival_main.reward2")
    ret:putParam("activityId", CCString:create(activityId))
    ret.callback = callback
    return ret
end

function StageTaskSupplyRewardCommand:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callback then
        self.callback(tbl, params)
    end
    if not table.isNilOrEmpty(tbl.rewardArr) then
        createTableFlyReward(tbl.rewardArr)
    end
    CCSafeNotificationCenter:postNotification("MSG_STAGETASK_SUPPLYREWARD", params)
    return true
end

function StageTaskCmd:reqData(callBack,updMain)
    self.ctl:lazyInitXmlData()
    local function cbFunc(dict)
        self.ctl:parseData(dict,updMain)
        if callBack then callBack(dict) end
    end
    local cmd = StageTaskDataCommand.create(self.ctl.activityId,cbFunc)
	cmd:send()
end

function StageTaskCmd:reqReward(stage,id,callBack)
    local function cbFunc(dict)
        self.ctl:parseData(dict)
        if callBack then callBack(dict) end
    end
    local cmd = StageTaskRewardCommand.create(self.ctl.activityId,stage,id,cbFunc)
	cmd:send()
end

-- 积分排行榜
function StageTaskCmd:reqScoreRank(stageIdx,pageNum,callBack)
    local function cbFunc(dict)
        self.ctl:parseRankData(dict)
        if callBack then callBack(dict) end
    end
    local cmd = StageTaskRankListCommand.create(self.ctl.activityId,stageIdx,pageNum,cbFunc)
	cmd:send()
end

function StageTaskCmd:reqSupplyReward(callBack)
    local function cbFunc(dict)
        self.ctl:parseData(dict)
        if callBack then callBack(dict) end
    end
    local cmd = StageTaskSupplyRewardCommand.create(self.ctl.activityId,cbFunc)
	cmd:send()
end

return StageTaskCmd