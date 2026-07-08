--[[ 
    通用任务控制基类
    @author: Awen
    @date: 2020-05-12

    *必须调用的方法：
        设置任务配置：TaskBaseController:setConfig(config)

    可扩展的方法：
        获得数据后回调：TaskBaseController:callbackGetData()
        获得奖励后回调：TaskBaseController:callbackReward()
        刷新奖励数量：TaskBaseController:refreshRwardNum(num)

 ]]
local TaskBaseController = class("TaskBaseController")
local TaskBaseGetInfoCmd = class("TaskBaseGetInfoCmd",LuaCommandBase)
local TaskBaseGetRewardCmd = class("TaskBaseGetRewardCmd",LuaCommandBase)

local instance = instance or nil

function TaskBaseController.getInstance()
    if not instance then 
        instance = TaskBaseController.new() 
    end
    return instance
end


----------------【 public 】----------------
--[[ [**必须实现**] 设置任务配置
    {
        key: "xxx",         --[*]功能key
        path: "x.x.x",      --[*]控制类路径
        dataCmd: "xxx",     --[*]获取数据的消息名
        rewardCmd: "xxx",   --[*]领取奖励的消息名
    }
 ]]
function TaskBaseController:setConfig(config)
    if table.isNilOrEmpty(config) then
        print("TaskBaseController:setTaskId [taskId is nil or empty]")
        return
    end

    if self.Config then
        return
    end
    self.Config = config
    require("game.common.task.TaskCommonController").getInstance():add(config.key, config.path)
end

-- 设置基础数据，适用于从其他系统获得的任务数据，在此进行组装数据
function TaskBaseController:setData(data)
    self:ackData(data)
end

-- 获取基础数据
function TaskBaseController:getData()
    return self.TaskArray or {}
end

-------------------------------------
-- 请求基础数据
function TaskBaseController:reqData()
    Dprint('TaskBaseController:reqData', self.Config.dataCmd)
    if self.Config and self.Config.dataCmd then
        local callback = function(data)
            self:ackData(data)
        end
        TaskBaseGetInfoCmd.req(self.Config.dataCmd, callback)
    end
end

-- 请求任务奖励
function TaskBaseController:reqReward(taskId)
    Dprint('TaskBaseController:reqReward', self.Config.rewardCmd, taskId)
    local callback = function(data)
        self:ackReward(data)
    end
    TaskBaseGetRewardCmd.req(self.Config.rewardCmd, taskId, callback)
end

-- 释放数据
function TaskBaseController:purge()
    self.Config = nil
    self.TaskArray = nil
end

----------------【 protected 】----------------
-- 获得数据后回调
function TaskBaseController:callbackGetData(data)
    -- 如果有特殊需求，可重写此方法实现
    -- ...    
end

-- 获得奖励后回调
function TaskBaseController:callbackReward(data)
    -- 如果有特殊需求，可重写此方法实现
    -- ...
end

-- 刷新奖励数量
function TaskBaseController:refreshRwardNum(num)
    -- 如果有特殊需求，可重写此方法实现
    -- ...
end

----------------【 private 】----------------
--[[ 
处理基础数据
    返回数据格式：
    taskArr(array)：任务数组
        taskId(String)：任务id
        cur(number)：任务当前进度
        target(number)：任务目标进度
        rewardId(String)：任务奖励id
        status(number)：任务当前状态：0-未领取  1-已领取
        extra(Object)：扩展字段
 ]]
function TaskBaseController:ackData(data)
    -- dump(data, 'TaskBaseController:ackData', 10)
    if data then
        self.TaskArray = data.taskArr
        self:callbackGetData(data)
    end
end

--[[ 
处理任务奖励
    返回数据格式：
        status(number)：任务当前状态
		rewardArr(array)：奖励数组
 ]]
function TaskBaseController:ackReward(data)
    -- dump(data, 'TaskBaseController:ackReward', 10)
    for _,v in ipairs(self.TaskArray or {}) do
        if v.taskId == data.infoDic.taskId then
            -- 更新本地任务状态
            v.status = data.status

            -- 弹奖励
            if data.rewardArray then
                local allRewards = {}
                for k, v in pairs(data.rewardArray) do
                    allRewards[#allRewards + 1] = v
                end
                createTableFlyReward(allRewards)
            end

            self:callbackReward(data)
            break
        end
    end
end

----------------【 消息 】----------------
-- 获取任务信息
function TaskBaseGetInfoCmd.req(cmdName, callback)
    local ret = TaskBaseGetInfoCmd.new()
    ret:initWithName(cmdName)
    ret.callback = callback
    ret:send()
end

function TaskBaseGetInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self.callback then
        self.callback(tbl)
    end
    return true
end

-- 领取任务奖励
function TaskBaseGetRewardCmd.req(cmdName, taskId, callback)
    local ret = TaskBaseGetRewardCmd.new()
    ret:initWithName(cmdName)
    ret:putParam("taskId", CCString:create(taskId))
    ret.callback = callback
    ret:send()
end

function TaskBaseGetRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self.callback then
        self.callback(tbl)
    end
    return true
end

return TaskBaseController