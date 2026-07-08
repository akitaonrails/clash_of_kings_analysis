
local TaskDataFilter = class("TaskDataFilter")

function TaskDataFilter:Default()
    local func = function(taskData, netDatas)
        return true
    end
    return func
end

--仅保留服务器数据存在的id
function TaskDataFilter:OnlyContainsNetId()
    local func = function(taskData, netDatas)
        for _, v in pairs(netDatas) do
            if netDatas.id == taskData.id then
                return true
            end
        end
        return false
    end
    return func
end

return TaskDataFilter