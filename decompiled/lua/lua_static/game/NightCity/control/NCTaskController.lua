-- @Author: suhongping
-- @Date: 2021-05-20 11:28:50
-- 任务处理类
local  NCTaskController = class(" NCTaskController")

local s_instance = nil

function NCTaskController.getInstance()
    if not s_instance then
        s_instance = NCTaskController.new()
    end

    return s_instance
end

function NCTaskController:ctor()
    self.taskArray = {}
    self.finishTaskNum = 0
end

function NCTaskController:isOpen()
    return isFunOpenByKey("night_city_task")
end

function NCTaskController:reqData()
    if self:isOpen() then
        utils.requestServer("nightCityTask.data",
            nil, nil,
            function(tbl)
                -- dump(tbl, "NCTaskController:reqData")
                self.taskArray = tbl.taskArray
                self:refreshFinishCnt()
                CCSafeNotificationCenter:postNotification("msg.nightCity.task")
            end)    
    end
end

function NCTaskController:getReward(taskId)
    utils.requestServer("nightCityTask.reward",
    {
        {"taskId", CCString:create(taskId)}
    }, nil,
        function(tbl)
            -- dump(tbl, "NCTaskController:getReward")
            self.taskArray = tbl.taskArray
            createTableFlyReward(tbl.rewardArray, false)
            self:refreshFinishCnt()
            CCSafeNotificationCenter:postNotification("msg.nightCity.task")
        end)
end

function NCTaskController:getTaskData()
    return self.taskArray
end

function NCTaskController:refreshFinishCnt()
    local cnt = 0
    for _, task in ipairs(self.taskArray) do
        if task.state == "1" then
            cnt = cnt + 1
        end
    end
    
    self:setFinishCnt(cnt)
end

function NCTaskController:setFinishCnt(cnt)
    self.finishTaskNum = atoi(cnt)

    CCSafeNotificationCenter:postNotification("msg.nightCity.taskBubble")
end

function NCTaskController:showTaskBubble()
    return self.finishTaskNum > 0
end

function NCTaskController:purge()
    s_instance = nil
end

return NCTaskController