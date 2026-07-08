-- --任务系统
-- local TaskGroupController = Drequire("game.TaskSystem.TaskGroupController")
-- local TaskDataFilter = Drequire("game.TaskSystem.TaskDataFilter")
-- local TaskDataSort = Drequire("game.TaskSystem.TaskDataSort")
-- local TaskDataMerge = Drequire("game.TaskSystem.TaskDataMerge")

NewTaskSystem = class("NewTaskSystem")

local _instance = nil
--获取 TaskSystem 单例
function NewTaskSystem.getInstance()
    if not _instance then 
        _instance = NewTaskSystem.new() 
    end
    return _instance
end

function NewTaskSystem:ctor()
    self.taskGroupCtl = TaskGroupController.new()
    self.filter = TaskDataFilter.new()
    self.sort = TaskDataSort.new()
    self.merge = TaskDataMerge.new()
end

-- --TaskData
-- -- local TaskData = {
-- --     _taskGroupName = "dfadsf" --所在的taskGroup名称，业务逻辑无需访问
-- --     id = 1, --taskID
-- --     show = { --显示相关
-- --         name = 11111, --name 多语言id
-- --         des = 122222, --任务描述 多语言id
-- --         icon = "ddddd", --任务图标名称
-- --         des2 = 213113414 --附加任务描述 多语言id
-- --     },
-- --     option = {
-- --         state = 0, --任务状态 0:未开启 1:进行中 2:已完成
-- --         unlockDay = 1, --解锁日期
-- --         type = 1, --1:主线任务 --2:支线任务
-- --     },
-- --     content = { --任务内容
-- --         curNum = 1, --当前完成数
-- --         targetNum = 50 --任务目标数
-- --     },
-- --     reward = { --任务奖励
-- --         state = 0, --奖励状态 0 未解锁 1未领取, 2 已领取
-- --         rewardId = 1 --任务奖励 rewardId
-- --     },
-- --     action = { --任务附加动作
-- --         gotype = 13, --跳转类型
-- --         gotype_para = 1, --跳转参数
-- --         guideId = 12, --新手引导类型动作id
-- --     }
-- -- }

-- --TaskGroup
-- -- local TaskGroup = {
-- --     name = "dfasfasd", --任务组名称，使用配置文件名称命名
-- --     isLuaConfig = true, --是否为lua形式配置文件
-- --     taskDatas = {}, --任务数据  TaskData类型数据
-- --     getTaskDataNetInterface = "" --拉取任务数据的网络接口名
-- --     refreshCallback = nil, --刷新数据回调函数
-- --     getRewardNetInterface = "" --任务领奖网络接口名
-- --     getRewardCallback = nil, --获取任务奖励后的回调函数
-- --     filterFunc = nil, --数据过滤器函数
-- --     sortFunc = nil, --数据排序函数
-- -- }

-- --拉取任务数据
function NewTaskSystem:getTaskData(name, 
                                isLuaConfig, 
                                getTaskDataNetInterface,
                                getTaskDataNetParams,
                                refreshCallback,
                                getRewardNetInterface,
                                getRewardCallback,
                                filterFunc,
                                sortFunc,
                                mergeDataFunc)
    self.taskGroupCtl:getTaskData(name, 
                                isLuaConfig, 
                                getTaskDataNetInterface,
                                getTaskDataNetParams,
                                refreshCallback,
                                getRewardNetInterface,
                                getRewardCallback,
                                filterFunc or self.filter:Default(),
                                sortFunc or self.sort:Default(),
                                mergeDataFunc or self.merge:Default())
end

-- --任务数据排序

-- --动作
function NewTaskSystem:DoAction(taskData)
    self.taskGroupCtl:DoAction(taskData)
end

-- --奖励
function NewTaskSystem:GetReward(taskData)
    self.taskGroupCtl:GetReward(taskData)
end

-- --清除数据
function NewTaskSystem:ClearData(name)
    self.taskGroupCtl:RemoveTaskGroupByName(name)
end