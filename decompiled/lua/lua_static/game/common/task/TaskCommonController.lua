--[[ 
    通用任务控制类
    @author: Awen
    @date: 2020-05-12
 ]]
local TaskCommonController = class("TaskCommonController")
local instance = instance or nil

function TaskCommonController.getInstance()
    if not instance then 
        instance = TaskCommonController.new() 
    end
    return instance
end

-- 添加控制类
function TaskCommonController:add(key, path)
    if string.isNilOrEmpty(key) == false and string.isNilOrEmpty(path) == false then
        self.table = self.table or {}
        self.table[key] = path
    end
end

-- 刷新任务完成数量
function TaskCommonController:refreshRwardNum(data)
    local key,num = data.key, data.rewardNum
    if string.isNilOrEmpty(key) == false and table.isNilOrEmpty(self.table) == false then
        if self.table[key] then
            require(self.table[key]).getInstance():refreshRwardNum(key, num)
        end
    end

    self:getTaskChangeEvent():emit(data)
end

-- 释放任务资源
function TaskCommonController:purge()
    for k,v in pairs(self.table or {}) do
        require(v).getInstance():purge()
    end
    self.table = nil
end

-- 任务更新事件
function TaskCommonController:getTaskChangeEvent()
    local taskChEv = self.m_taskChEv
    if not taskChEv then
        taskChEv = utils.getEventClass():create()
        self.m_taskChEv = taskChEv
    end
    return taskChEv
end

return TaskCommonController