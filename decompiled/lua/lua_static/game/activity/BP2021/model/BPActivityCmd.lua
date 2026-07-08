-- @Author: yanwei
-- @Date: 2021-12-17 11:31:07
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-17 11:31:07
-- bp 网络消息
local BPActivityCmd = class('BPActivityCmd')

function BPActivityCmd:ctor()
    self.control = BPActivityController:getInstance()
end

function BPActivityCmd:reqTest()
    local params = {
        {"num",CCInteger:create(1)},
        {'actId', CCString:create(1)}
    }
    utils.requestServer('nightPet.test', params, nil, function ( tbl )
        local model = self.control:getBPModel()
        -- gNotifierCenter:trigger(Events.LuckyPlatinumLottery, tbl)
	end )
end

--[[
    获取数据
equip_bp_task.data
参数
无
返回
{
	"groupId": {//购买令牌信息，没买不返回
        "1": [
            {
                "767579": "767579"
            },
            {
                "767580": "767580"
            }
        ],
        "2": [
            {
                "767580": "767580"
            }
        ]
    },
	tasks:[
		TaskObj
	]
	endTime:结束时间戳
	activityId=活动Id
}
]]
function BPActivityCmd:reqTaskData()
    local baseConfig = self.control:getBaseConfig()
    local params = {{"activityId",CCString:create(baseConfig.activityId)}}
    utils.requestServer(baseConfig.net_task_data, params, nil, function ( tbl )
        local model = self.control:getBPModel()
        model:parseTaskData(tbl)
        gNotifierCenter:trigger(Events.BPActivityOnData, tbl)
	end )
end

--[[
    领取奖励
equip_bp_task.receive
参数 
"taskId"任务ID
"receiveIndex"顺序下标
返回
rewardArray奖励信息
task: TaskObj
]]
function BPActivityCmd:reqTaskReceive(taskId, receiveIndex)

    --龙魂赐福、合服、回归 领取走 批量领取接口
    if self.control:getActivityId() == '57680' or self.control:getActivityId() == "57687" or self.control:getActivityId() == "57704" then 
        self:reqTaskBatchReceive(taskId)
        return
    end

    local baseConfig = self.control:getBaseConfig()
    local params = {
        {'taskId', CCString:create(taskId)},
        {'receiveIndex', CCInteger:create(receiveIndex)},
    }
    utils.requestServer(baseConfig.net_task_receive, params, nil, function ( tbl )
        tbl.activityId = baseConfig.activityId
        local model = self.control:getBPModel()
        model:parseTaskReceive(tbl)
        gNotifierCenter:trigger(Events.BPActivityOnReceive, tbl)
	end )
end

--[[
    全部领取
equip_bp_task.allreceive 
参数 “无”
返回
rewardArray奖励信息
tasks: [TaskObj]
]]
function BPActivityCmd:reqTaskAllReceive()
    local baseConfig = self.control:getBaseConfig()
    local params = nil
    utils.requestServer(baseConfig.net_task_allreceive, params, nil, function ( tbl )
        tbl.activityId = baseConfig.activityId
        local model = self.control:getBPModel()
        model:parseTaskAllReceive(tbl)
        gNotifierCenter:trigger(Events.BPActivityOnAllReceive, tbl)
	end )
end

-- TODO 批量领取奖励(任务&付费)
function BPActivityCmd:reqTaskBatchReceive(taskId)
    local baseConfig = self.control:getBaseConfig()
    local params = {
        {'taskId', CCString:create(taskId)},
        {"activityId",CCString:create(baseConfig.activityId)}
    }
    utils.requestServer(baseConfig.net_task_batchFetchAward, params, nil, function ( tbl )
        tbl.activityId = baseConfig.activityId
        local model = self.control:getBPModel()
        model:parseTaskReceive(tbl)
        
        -- 此处最多会有三个奖励，客户端进行合并
        local total = {}
        local function merge(rewardArray)
            if rewardArray then
                for _, rwd in ipairs(rewardArray) do
                    table.insert(total, rwd)
                end
            end
        end
        merge(tbl.rewardArray1)
        merge(tbl.rewardArray2)
        merge(tbl.rewardArray3)
        if table.getn(total) > 0 then createTableFlyReward(total) end
        gNotifierCenter:trigger(Events.BPActivityOnReceive, tbl)
	end )
end

-- 一键领取
function BPActivityCmd:reqTasksAllReward(taskIds, activityId)
    local params = {
        {'taskIds', CCString:create(taskIds)},
        {"activityId",CCString:create(activityId)}
    }
    utils.requestServer("bpCommon.onKeyReceive", params, nil, function ( tbl )
        -- 此处最多会有三个奖励，客户端进行合并
        local total = {}
        local function merge(rewardArray)
            if rewardArray then
                for _, rwd in ipairs(rewardArray) do
                    table.insert(total, rwd)
                end
            end
        end
        merge(tbl.rewardArray1)
        merge(tbl.rewardArray2)
        merge(tbl.rewardArray3)
        if table.getn(total) > 0 then createTableFlyReward(total) end
        gNotifierCenter:trigger(Events.BPActivityOnAllReceive, tbl)
	end )
end

return BPActivityCmd