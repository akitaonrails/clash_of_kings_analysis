ActivityBlessingType =
{
    BLESS_TYPE_1 = "57723",  --先祖试炼
    BLESS_TYPE_2 = "57724"   --贤者试炼
}

ActivityBlessingRewardStatus =
{
    REWARD_STATUS_YES = 0, --可以领取
    REWARD_STATUS_NO = 1, --不可领取
    REWARD_STATUS_FINISHED = 2 --已领取
}

ActivityBlessingPointsIconStatus =
{
    CLOSE = 0, --关闭
    OPEN = 1,  --打开
    LIGHT = 2  --发光
}

local ActivityBlessingCtl = class("ActivityBlessingCtl")

local _ActivityBlessingCtlInstance = nil

function ActivityBlessingCtl.getInstance()
    if not _ActivityBlessingCtlInstance then
        _ActivityBlessingCtlInstance = ActivityBlessingCtl.new()
    end
    return _ActivityBlessingCtlInstance
end


function ActivityBlessingCtl:ctor()
    self.isActOutTime1 = false --先祖活动是否过期
    self.isActOutTime2 = false --贤者活动是否过期
    self.inAncestorActi = false --先祖活动是否开启状态
    self.inSageActi = false --贤者活动是否开启状态
    self.inSageEndTime = 0 --贤者活动倒计时
    self.inAncestorEndTime = 0 --先祖活动倒计时
end

----------------------------------------请求主界面数据-------------------------------------------
local ActivityBlessingGetDataCommand = class("ActivityBlessingGetDataCommand", LuaCommandBase)
function ActivityBlessingGetDataCommand:create(activityId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityBlessingGetDataCommand.new()
    if activityId == ActivityBlessingType.BLESS_TYPE_1 then
        ret:initWithName("ancestor_bp.getData")
    else
        ret:initWithName("sage_bp.getData")
    end
    
    return ret
end

function ActivityBlessingGetDataCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    --dump(tbl, "ActivityBlessingGetDataCommand", 10)
    CCSafeNotificationCenter:postNotification("MsgActivityBlessingGetData", params)
    return true
end

function ActivityBlessingCtl:sendCmdGetData(activityId)
    local reqCmd = ActivityBlessingGetDataCommand:create(activityId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end
------------------------------------------------------------------------------------------------

----------------------------------------一键领取等级界面奖励-------------------------------------------
local ActivityBlessingGetLevelRewardCommand = class("ActivityBlessingGetLevelRewardCommand", LuaCommandBase)
function ActivityBlessingGetLevelRewardCommand:create(activityId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityBlessingGetLevelRewardCommand.new()
    if activityId == ActivityBlessingType.BLESS_TYPE_1 then
        ret:initWithName("ancestor_bp.getBpReward")
    else
        ret:initWithName("sage_bp.getBpReward")
    end
    ret:putParam("level", CCInteger:create(-1))
    return ret
end

function ActivityBlessingGetLevelRewardCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    --dump(tbl, "ActivityBlessingGetLevelRewardCommand", 10)
    CCSafeNotificationCenter:postNotification("MsgActivityBlessingGetLevelRewardSucc", params)
    return true
end

function ActivityBlessingCtl:sendCmdGetLevelReward(activityId)
    local reqCmd = ActivityBlessingGetLevelRewardCommand:create(activityId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end
---------------------------------------------------------------------------------------------------

----------------------------------------一键领取tab2/tab3任务界面奖励-------------------------------------------
local ActivityBlessingGetTasksRewardCommand = class("ActivityBlessingGetTasksRewardCommand", LuaCommandBase)
function ActivityBlessingGetTasksRewardCommand:create(activityId, taskId, type)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityBlessingGetTasksRewardCommand.new()
    if activityId == ActivityBlessingType.BLESS_TYPE_1 then
        ret:initWithName("ancestor_bp.getTaskReward")
    else
        ret:initWithName("sage_bp.getTaskReward")
    end
    ret:putParam("taskId", CCString:create(taskId)) --任务ID，-1一键领取
    ret:putParam("type", CCInteger:create(type)) --每日type=1, 每期type=2, 一键领取，领取某一个的时候这个参数无所谓
    return ret
end

function ActivityBlessingGetTasksRewardCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    --dump(tbl, "ActivityBlessingGetTasksRewardCommand", 10)
    CCSafeNotificationCenter:postNotification("MsgActivityBlessingGetTasksRewardSucc", params)
    return true
end

function ActivityBlessingCtl:sendCmdGetTasksReward(activityId, taskId, type)
    local reqCmd = ActivityBlessingGetTasksRewardCommand:create(activityId, taskId, type)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end
---------------------------------------------------------------------------------------------------

----------------------------------------购买等级-------------------------------------------
local ActivityBlessingBuyLevelCommand = class("ActivityBlessingBuyLevelCommand", LuaCommandBase)
function ActivityBlessingBuyLevelCommand:create(activityId, level)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityBlessingBuyLevelCommand.new()
    if activityId == ActivityBlessingType.BLESS_TYPE_1 then
        ret:initWithName("ancestor_bp.buyExp")
    else
        ret:initWithName("sage_bp.buyExp")
    end
    ret:putParam("level", CCInteger:create(level)) --购买几级
    return ret
end

function ActivityBlessingBuyLevelCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    --dump(tbl, "ActivityBlessingBuyLevelCommand", 10)
    CCSafeNotificationCenter:postNotification("MsgActivityBlessingBuyLevelSucc", params)
    return true
end

function ActivityBlessingCtl:sendCmdBuyLevel(activityId, level)
    local reqCmd = ActivityBlessingBuyLevelCommand:create(activityId, level)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end
---------------------------------------------------------------------------------------------------

--获取资源名的索引
function ActivityBlessingCtl:getAniIdxByActId(actId)
	local idx = 1
	if actId == ActivityBlessingType.BLESS_TYPE_1 then
		idx = 2
	end
	return idx
end

function ActivityBlessingCtl:parseActivityData(dict)
    self.inAncestorActi = false
    self.inSageActi = false
    self.inSageEndTime = 0
    self.inAncestorEndTime = 0
    if dict ~= nil and not tolua.isnull(dict) then
        self.inAncestorActi = dict:valueForKey('inAncestorActi'):boolValue() or false
        self.inSageActi = dict:valueForKey('inSageActi'):boolValue() or false
        self.inSageEndTime = dict:valueForKey('inSageEndTime'):doubleValue()
        self.inAncestorEndTime = dict:valueForKey('inAncestorEndTime'):doubleValue()
    end
end

return ActivityBlessingCtl
