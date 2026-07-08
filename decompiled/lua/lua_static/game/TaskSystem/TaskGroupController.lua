

local TaskGroupController = class("TaskGroupController")

function TaskGroupController:ctor()
    self.pool = {};
end

function TaskGroupController:getTaskData(name, 
                isLuaConfig, 
                getTaskDataNetInterface,
                getTaskDataNetParams,
                refreshCallback,
                getRewardNetInterface,
                getRewardCallback,
                filterFunc,
                sortFunc,
                mergeDataFunc)
    local TaskGroup = {
            name = name, --任务组名称，使用配置文件名称命名
            isLuaConfig = isLuaConfig, --是否为lua形式配置文件
            taskDatas = nil, --任务数据  TaskData类型数据
            getTaskDataNetInterface = getTaskDataNetInterface, --拉取任务数据的网络接口名
            refreshCallback = refreshCallback, --刷新数据回调函数
            getRewardNetInterface = getRewardNetInterface, --任务领奖网络接口名
            getRewardCallback = getRewardCallback, --获取任务奖励后的回调函数
            filterFunc = filterFunc, --数据过滤器函数
            sortFunc = sortFunc, --数据排序函数
            mergeDataFunc = mergeDataFunc, --网络数据于对应配置的默认taskData整合的的方法
        }
    self.pool[ name ] = TaskGroup
    self:reqAndCreateTaskGroup(name, getTaskDataNetParams)
end

function TaskGroupController:HasTaskGroupByName(name)
    return self.pool[name] ~= nil
end

function TaskCommonController:RemoveTaskGroupByName(name)
    local obj = self.pool[name] 
    if obj ~= nil then 
        table.removebyvalue(self.pool, obj)
    end
end

function TaskGroupController:GetReward(taskData)
    if self:HasTaskGroupByName(taskData._taskGroupName) == false then return end
    local TaskGroup = self.pool[taskData._taskGroupName] 
    utils.requestServer(TaskGroup.getRewardNetInterface, taskData.action.rewardId, taskData._taskGroupName, function ( tbl )
        local netTaskDatas = tbl.task_arr
        local netTaskData = self:searchById(taskData.id, netTaskDatas)
        local td = TaskGroup.mergeDataFunc(taskData, netTaskData)
        local index = self:taskDataIndexOf(td.id, TaskGroup.taskDatas)
        if index ~= -1 then 
            TaskGroup.taskDatas[index] = td
        end
        TaskGroup.taskDatas = TaskGroup.sortFunc(TaskGroup.taskDatas)
        TaskGroup.refreshCallback(taskGroup.taskDatas)
        TaskGroup.getRewardCallback(td.reward.rewardId)
    end)
end

function TaskGroupController:DoAction(taskData)
    if string.isNilOrEmpty(taskData.action.guideId) == false then
        return
    end
    if string.isNilOrEmpty(taskData.action.gotype) == false then
        CCCommonUtilsForLua.jumpToTarget(taskData.action.gotype, taskData.action.gotype_para)
        return
    end
end

function TaskGroupController:reqAndCreateTaskGroup(name, getTaskDataNetParams)
    if self:HasTaskGroupByName(name) == false then return end
    local TaskGroup = self.pool[name] 

    --server
    -- task_arr	arr
	-- id 		string 任务id
	-- process	int    任务进度
	-- state	int    任务状态 0、未完成 1、完成未领奖 2、已领奖
    utils.requestServer(TaskGroup.getTaskDataNetInterface, getTaskDataNetParams, name, function ( tbl )
        --请求回调，刷新数据
        local taskGroup = self.pool[tbl.__localArg__]
        --先更新配置文件数据
        if taskGroup.taskDatas==nil or #taskGroup.taskDatas == 0 then
            taskGroup.taskDatas = self:getConfig(name, isLuaConfig)
        end
        local netTaskDatas = tbl.task_arr
        local afterFilterTaskDatas = {}
        for _, v in pairs(taskGroup.taskDatas) do
            if taskGroup.filterFunc(v, netTaskDatas) then
                local td = taskGroup.mergeDataFunc(v, self:searchById(v.id))
                if td ~= nil then 
                    table.insert(afterFilterTaskDatas, v)
                end
            end
        end
        taskGroup.taskDatas = taskGroup.sortFunc(afterFilterTaskDatas)
        taskGroup.refreshCallback(taskGroup.taskDatas)
	end )
end

function TaskGroupController:taskDataIndexOf(id, arr)
    for i, v in pairs(arr) do
        if id == arr.id then 
            return i
        end
    end
    return -1
end

function TaskGroupController:searchById(id, arr)
    for _, v in pairs(arr) do
        if id == v.id then 
            return v
        end
    end
    return nil
end

function TaskGroupController:getConfig(name, isLuaConfig)
    local taskDatas = {}
    local configDatas = nil
    if isLuaConfig then
        configDatas = luaXmlController:getGroupByKey("luaxml_"..name) or {}
    else
        configDatas = CCCommonUtilsForLua:getGroupByKey(name) or {}
    end

    for _,v in pairs(configDatas) do
        local taskData = {
            _taskGroupName = name, --所在的taskGroup名称，业务逻辑无需访问
            id = v.id, --taskID
            show = { --显示相关
                name = v.name, --name 多语言id
                des = v.des, --任务描述 多语言id
                icon = v.icon, --任务图标名称
                des2 = v.des --附加任务描述 多语言id
            },
            option = {
                state = 0, --任务状态 0:未开启 1:进行中 2:已完成
                unlockDay = v.unlocktime, --解锁日期
                type = v.main, --1:主线任务 --2:支线任务
            },
            content = { --任务内容
                curNum = 0, --当前完成数
                targetNum = v.task_num --任务目标数
            },
            reward = { --任务奖励
                state = 0, --奖励状态 0 未解锁 1未领取, 2 已领取
                rewardId = v.rewardid --任务奖励 rewardId
            },
            action = { --任务附加动作
                gotype = v.gotype, --跳转类型
                gotype_para = v.gotype_para, --跳转参数
                guideId = v.guideid, --新手引导类型动作id
            }
        }
        table.insert(taskDatas, taskData)
    end
end

return TaskGroupController