
local TaskDataSort = class("TaskDataSort")

-- 奖励是否已领取 待领取>不可领取
-- 任务是否以完成 未完成>已完成      
-- 任务ID    小>大
function TaskDataSort:Default()
    local func = function(taskDatas)
        local getRewardDatas = {}
        local canGetRewardDatas = {}
        local otherDatas = {}
        if taskDatas == nil then
            taskDatas  = {}
        end
        for _,v in pairs(taskDatas) do 
            if v.reward.state == 2 then 
                table.insert(getRewardDatas, v)
            else
                if v.option.state == 2 then 
                    table.insert(canGetRewardDatas, v)
                else
                    table.insert(otherDatas, data)
                end
            end
        end
        table.sort( canGetRewardDatas, function (a, b)
            return a.id > b.id
        end)
        table.sort( otherDatas, function (a, b)
            return a.id > b.id
        end)
        table.sort( getRewardDatas, function (a, b)
            return a.id > b.id
        end)
        local datas = {}
        table.append(datas, canGetRewardDatas)
        table.append(datas, otherDatas)
        table.append(datas, getRewardDatas)
        return datas
    end
    return func
end

return TaskDataSort