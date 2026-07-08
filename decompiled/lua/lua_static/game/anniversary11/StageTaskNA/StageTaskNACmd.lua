local StageTaskNACmd = class("StageTaskNACmd")

function StageTaskNACmd:create(ctl)
    local cmd = StageTaskNACmd.new()
    cmd.ctl = ctl
    return cmd
end

local StageTaskNADataCommand = class("StageTaskNADataCommand", LuaCommandBase)
function StageTaskNADataCommand.create(activityId,callback)
    local ret = StageTaskNADataCommand.new()
    ret:initWithName("festival_main.data")
    ret:putParam("activityId", CCString:create(activityId))
    ret.callback = callback
    return ret
end

function StageTaskNADataCommand:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    -- dump(tbl,"StageTaskNADataCommand | handleReceive tbl-")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callback then
        self.callback(tbl, params)
    end
    CCSafeNotificationCenter:postNotification("MSG_STAGETASKNA_DATA", params)
    return true
end

-- 领取阶段奖励
local StageTaskNARewardCommand = class("StageTaskNARewardCommand", LuaCommandBase)
function StageTaskNARewardCommand.create(activityId,stage,id,callback)
    local ret = StageTaskNARewardCommand.new()
    ret:initWithName("festival_main.reward")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("stage", CCInteger:create(tonumber(stage)))
    ret:putParam("id", CCString:create(id))
    ret.callback = callback
    return ret
end

function StageTaskNARewardCommand:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    -- dump(tbl,"StageTaskNARewardCommand | handleReceive tbl-")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callback then
        self.callback(tbl, params)
    end
    if not table.isNilOrEmpty(tbl.rewardArr) then
        createTableFlyReward(tbl.rewardArr)
    end
    CCSafeNotificationCenter:postNotification("MSG_STAGETASKNA_REWARD", params)
    return true
end

local StageTaskNARankListCommand = class("StageTaskNARankListCommand", LuaCommandBase)
function StageTaskNARankListCommand.create(activityId,stageIdx,pageNum,callback)
    local ret = StageTaskNARankListCommand.new()
    ret:initWithName("festival_main.rank_info")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("stage", CCInteger:create(stageIdx))
    ret:putParam("page", CCInteger:create(pageNum))
    ret.callback = callback
    return ret
end

function StageTaskNARankListCommand:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    -- dump(tbl,"StageTaskNARankListCommand | handleReceive tbl-")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callback then
        self.callback(tbl, params)
    end
    CCSafeNotificationCenter:postNotification("MSG_STAGETASKNA_RANK",params)
end

-- 领取补给奖励
local StageTaskNASupplyRewardCommand = class("StageTaskNASupplyRewardCommand", LuaCommandBase)
function StageTaskNASupplyRewardCommand.create(activityId,callback)
    local ret = StageTaskNASupplyRewardCommand.new()
    ret:initWithName("festival_main.reward2")
    ret:putParam("activityId", CCString:create(activityId))
    ret.callback = callback
    return ret
end

function StageTaskNASupplyRewardCommand:handleReceive( dict )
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
    CCSafeNotificationCenter:postNotification("MSG_STAGETASKNA_SUPPLYREWARD", params)
    return true
end

function StageTaskNACmd:reqData(callBack,updMain)
    self.ctl:lazyInitXmlData()
    local function cbFunc(dict)
        self.ctl:parseData(dict,updMain)
        if callBack then callBack(dict) end
    end
    local cmd = StageTaskNADataCommand.create(self.ctl.activityId,cbFunc)
	cmd:send()
end

function StageTaskNACmd:reqReward(stage,id,callBack)
    local function cbFunc(dict)
        self.ctl:parseData(dict)
        if callBack then callBack(dict) end
    end
    local cmd = StageTaskNARewardCommand.create(self.ctl.activityId,stage,id,cbFunc)
	cmd:send()
end

-- 积分排行榜
function StageTaskNACmd:reqScoreRank(stageIdx,pageNum,callBack)
    local function cbFunc(dict)
        self.ctl:parseRankData(dict)
        if callBack then callBack(dict) end
    end
    local cmd = StageTaskNARankListCommand.create(self.ctl.activityId,stageIdx,pageNum,cbFunc)
	cmd:send()
end

function StageTaskNACmd:reqSupplyReward(callBack)
    local function cbFunc(dict)
        self.ctl:parseData(dict)
        if callBack then callBack(dict) end
    end
    local cmd = StageTaskNASupplyRewardCommand.create(self.ctl.activityId,cbFunc)
	cmd:send()
end

return StageTaskNACmd