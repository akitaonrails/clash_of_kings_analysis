
-- 王国任务协议 大概需要数据

-- —— 界面数据 ——
-- 当前阶段id						KindomMilepostStepId
-- 阶段倒计时						KindomMilepostStepTimer
-- 阶段完成时间						KindomMilepostStepEndTime
-- 每个阶段的每个子任务进度			KindomMilepostQuestProgress
-- 子任务的排行榜数据					KindomMilepostQuestRank
-- 增益buff是否已回收					KindomMilepostBuffClear
-- 已完成阶段的奖励是否已领取			KindomMilepostRewardStates
-- 是否需要弹出上个阶段的成果展示界面	KindomMilepostShowResult

-- —— 玩家操作 ——
-- 领取阶段奖励						KindomMilepostAcceptReward
-- 标记已查看上个阶段的成果展示			KindomMilepostFlagResult

local KingdomMilepostCmd = class("KingdomMilepostCmd")

function KingdomMilepostCmd:create(ctl)
    local cmd = KingdomMilepostCmd.new()
    cmd.ctl = ctl
    return cmd
end

--[[
    主界面协议
协议名：kingdomtask_new.data

入参 无

返参

名称	类型	约束	注释
stageArray	...		阶段列表数据
id	String		kingdom_milestone_main.xml|id
stage	int		阶段序号
status	int	可选	状态 0.未开启 1.进行中 2.已结束
startTime	long	可选	开始时间
endTime	long	可选	结束时间
degree	int		阶段完成度
star	int		阶段评星
rewardStatus	int		阶段奖励领奖状态 0 未领奖 1 能领奖 2 已领奖
isCurStage	bool		是否是正在进行的阶段
isMaxStage	bool		是否是最后一个阶段
rewardConfig	String		阶段奖励配置 450240012
multiple	String		奖励倍率小数 1.0
taskArray	...		任务列表数据
taskId	String		任务id
process	long	可选	任务进度
leftTimes	long	可选	任务结束时间
state	int	可选	任务状态 0未完成 1已完成未领奖 2已领奖
isReceived	bool		任务领奖状态 true已领奖
taskDegree	int		完成度
taskStar	int		达成的星
stageBuffArr	...		王国buff列表数据
stageId	int		阶段id
stageBuff	String		阶段buff 格式作用号;数值 66;20|22;30
stageBuffEndTime	long		阶段buff结束时间戳
stageBuffActive	bool		阶段buff是否激活
]]
function KingdomMilepostCmd:reqData()
    utils.requestServer("kingdomtask_new.data", nil, nil, function ( tbl )
        if self.ctl then 
            --调用控制器对应接口
            self.ctl:updateDataFromNet(tbl)
        end
	end )
end

--[[
    领积分进度宝箱
协议名：kingdomtask_new.reward

入参

名称	类型	约束	注释
stage	int	必须	阶段序号
taskId	String	可选	任务id，领任务奖励时必须传
返参

名称	类型	约束	注释
id	String		kingdom_milestone_main.xml|id
stage	int		阶段序号
taskId	String	可选	任务id，领任务奖励时必须传
rewardArray	Array		奖励信息
]]

function KingdomMilepostCmd:reqGetReward(stage, taskId, uiCallback)
    local reqData = nil
    if taskId == nil then 
        reqData = {{"stage",CCInteger:create(stage)}}
    else
        reqData = {{"stage",CCInteger:create(stage)},{"taskId",CCString:create(taskId)}}
    end
    utils.requestServer("kingdomtask_new.reward", reqData, uiCallback, function ( tbl )
        if self.ctl then 
            --调用控制器对应接口
            self.ctl:onReqGetReward(tbl, uiCallback)
        end
	end )
end

--获取排行的记录
function KingdomMilepostCmd:reqRankInfo(taskType, callback)
    utils.requestServer("kingdomtask_new.rank_info", {{"taskType",CCInteger:create(tonumber(taskType))}}, nil, function ( tbl )
        if callback ~= nil then 
            callback(tbl)
        end
    end)
end

--联盟排行榜数据
function KingdomMilepostCmd:reqAllianceRankData(callback)
    utils.requestServer("alliance.rank", nil, nil, function ( tbl )
        if callback ~= nil then 
            callback(tbl)
        end
    end)
end

--傲视群雄排行榜数据
function KingdomMilepostCmd:reqPlayerRankData(callback)
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    utils.requestServer("nrank.info", {{"type", CCString:create("new_server_power")}
                                        ,{"page",CCInteger:create(0)}
                                        ,{"group",CCString:create("local")}
                                        ,{"pageSize",CCInteger:create(5)}
                                        ,{"selfId", CCString:create(uid)}}, nil, function ( tbl )
        if callback ~= nil then 
            callback(tbl)
        end
    end)
end
return KingdomMilepostCmd