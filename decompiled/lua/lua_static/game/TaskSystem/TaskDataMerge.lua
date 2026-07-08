

local TaskDataMerge = class("TaskDataMerge")

 --server
    -- task_arr	arr
	-- id 		string 任务id
	-- process	int    任务进度
	-- state	int    任务状态 0、未完成 1、完成未领奖 2、已领奖
function TaskDataMerge:Default()
    local func = function(taskData, netData)
        if netData.state == 0 then 
            taskData.option.state = 1
            taskData.reward.state = 0
        end
        if netData.state == 1 then 
            taskData.option.state = 2
            taskData.reward.state = 1
        end
        if netData.state == 2 then 
            taskData.option.state = 2
            taskData.reward.state = 2
        end
        taskData.content.curNum = netData.process
    end
    return func
end

return TaskDataMerge