---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE任务 命令类
---------------------------------------------------------------------------------------------
local PveTaskCommond = class("PveTaskCommond")
local PveUtils = Drequire('game.PVE2023.PveUtils')
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskCommond:ctor()
    self.pveTaskMgr = PveTaskMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- reqPveTaskData -- 获取任务列表
-- 协议：           pvetask.data        任务列表获取
---------------------------------------------------------------------------------------------
-- 协议入参： 
-- taskType         int 任务类型    1剧情，2赛季，3紧急，4个人成就
---------------------------------------------------------------------------------------------
-- 协议返参： 
-- taskType         int 任务类型    1剧情，2赛季，3紧急，4个人成就
-- tasks            array 任务列表
--                  taskId          string          任务id
--                  state           int             任务状态 1完成，0为未完成，2领取
--                  reward          string          奖励id
--                  exp             int             经验
--                  num             int             数量或次数
--                  maxNum          int             任务数量
--                  taskTitle       string          任务标题
--                  taskDialog      string          任务描述
--                  group 		    string          分组显示
---------------------------------------------------------------------------------------------                                                  
function PveTaskCommond:reqPveTaskData(taskType)
    local cmd = 'pvetask.data'
    local params = {
        {"taskType", CCInteger:create(taskType)},
    }
    utils.requestServer( cmd, params, nil, function ( tbl )
        -- dump(tbl, "pvetask.data back", 10)
        self:parseData(tbl)
        gNotifierCenter:trigger(PveTaskEvents.ON_TASK_DATA_BACK, tbl)
    end )
end
---------------------------------------------------------------------------------------------
--  parseData -- 解析任务数据
---------------------------------------------------------------------------------------------
function PveTaskCommond:parseData(data)
    local taskType = atoi(data.infoDic.taskType)
    self:parseDataNew(data,taskType)
    local rewardList = {}
    if data and data.tasks then
        for _,v in ipairs(data.tasks) do
            if v.reward then
                table.insert(rewardList, v.reward)
            end
        end
    end
    utils.tryReqMuiltReward(rewardList)
end
---------------------------------------------------------------------------------------------
--  parseDataNew -- 解析任务数据
---------------------------------------------------------------------------------------------
function PveTaskCommond:parseDataNew(data,taskType)
    local model = self.pveTaskMgr:getTaskListModel()
    if taskType == 1 then
        model:setPlotData(data.npcSFSArray)
    elseif taskType == 2 then
        model:setSeasonData(data)
    elseif taskType == 3 then
        model:setAchievementData(data.taskArray)
    elseif taskType == 4 then
        model:setPersonalData(data.groupSFSArray)
    end
end
---------------------------------------------------------------------------------------------
-- reqPveTaskReward -- 获取任务列表
-- 协议：pvetask.data        任务列表获取
---------------------------------------------------------------------------------------------
-- 协议入参： 
-- 请求参数
--     taskType    int 任务类型    1剧情，2赛季，3紧急，4个人成就
--     taskId      string 任务id
---------------------------------------------------------------------------------------------
-- 协议返参：
-- 返回参数
--     taskId  string 任务id
--     state   int     任务状态 1完成，0为未完成，2领取
--     num     int     数量或次数
--     taskTitle string    任务标题
--     taskDialog string   任务描述
---------------------------------------------------------------------------------------------                                                  
function PveTaskCommond:reqPveTaskReward(taskType, taskId,npcId,type)
    local cmd = 'pvetask.reward'
    local params = {}
    if taskType == 1 then
        params = {
            {"taskType", CCInteger:create(taskType)},
            {"taskId", CCString:create(taskId)},  
            {"npcId", CCString:create(npcId)},
        }
    elseif taskType == 2 then
        params = {
            {"taskType", CCInteger:create(taskType)},
            {"taskId", CCString:create(taskId)},  
            {"type", CCInteger:create(type)},
        }
    elseif taskType == 4 then
        params = {
            {"taskType", CCInteger:create(taskType)},
            {"taskId", CCString:create(taskId)},  
            {"groupId", CCInteger:create(npcId)},
        }
    else
        params = {
            {"taskType", CCInteger:create(taskType)},
            {"taskId", CCString:create(taskId)},  
        }
    end
  
    utils.requestServer( cmd, params, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArr)
        local model = self.pveTaskMgr:getTaskListModel()
        local taskData = nil
        if taskType == 1 then
            taskData = model:getOnePlotDataWithId(taskId)
        elseif taskType == 2 then
            taskData = model:getSeasonDataWithId(taskId)
            if table.isNilOrEmpty(taskData) then
                taskData = model:getSeasonKingDataWithId(taskId)
            end
        elseif taskType == 3 then
            taskData = model:getOneAchievementDataWithId(taskId)
        elseif taskType == 4 then
            taskData = model:getOnePersonalDataWithId(taskId)
            LuaController:flyHint("", "", getLang("52631521"))
        end
        if not table.isNilOrEmpty(taskData) then
            taskData.state = '2'
            if taskType == 1 
            or taskType == 4 then
                self:reqPveTaskData(taskType) -- 为了刷新下一组任务 
            end
        end
        -- 剧情任务 上面单独请求数据了 不需要先刷新了
        if taskType ~= 1 
        and taskType ~= 4 then
            gNotifierCenter:trigger(PveTaskEvents.ON_TASK_REWARD_BACK)
        end
        CCSafeNotificationCenter:postNotification("ON_TASK_REWARD_BACK")
    end )

end
---------------------------------------------------------------------------------------------
-- mergeAndSortRankData -- 根据group合并任务组数据并排序
---------------------------------------------------------------------------------------------
function PveTaskCommond:mergeAndSortRankData(data)
    -- if 1 then
    --     return data
    -- end
    local mergeData = {}
    local mapData = {}
    local function checkNeedReplace(rankData, tmpData)
        if not rankData then
            return true
        elseif (rankData.state == '2' and atoi(tmpData.maxNum) > atoi(rankData.maxNum)) 
        or (atoi(tmpData.maxNum) < atoi(rankData.maxNum) and tmpData.state ~= '2') then
            return true
        end
        return false
    end
    for _,v in ipairs(data) do
        if not v.group then
            table.insert(mergeData, v)
        elseif checkNeedReplace(mapData[v.group], v) then
            mapData[v.group] = v
        end
    end
    for _,v in pairs(mapData) do
        table.insert(mergeData, v)
    end
    table.sort(mergeData, function(a,b)
        if a.state ~= b.state and (a.state == '2' or b.state == '2') then
            return a.state ~= '2'
        else
            return atoi(a.order) < atoi(b.order)
        end
    end)
    return mergeData
end

---------------------------------------------------------------------------------------------
-- reqPveTaskTypeFinish -- 获取任务红点列表
-- 协议：           pvetask.typeFinish          任务红点列表
---------------------------------------------------------------------------------------------
-- 协议返参： 
-- finishGroup         Array                    完成的组列表
---------------------------------------------------------------------------------------------                                                  
function PveTaskCommond:reqPveTaskTypeFinish()
    local cmd = 'pvetask.typeFinish'
    local params = {}
    utils.requestServer( cmd, params, nil, function ( tbl )
        local model = self.pveTaskMgr:getTaskListModel()
        model:setFinishGroup(tbl.finishGroup)
        gNotifierCenter:trigger(PveTaskEvents.ON_TASK_RED_DOT_REFRESH)
    end )
end
---------------------------------------------------------------------------------------------
-- handlePushPveTaskTypeFinish -- 获取任务红点列表
---------------------------------------------------------------------------------------------                                                  
function PveTaskCommond:handlePushPveTaskTypeFinish(tbl)
    local model = self.pveTaskMgr:getTaskListModel()
    model:setFinishGroup(tbl.finishGroup)
    gNotifierCenter:trigger(PveTaskEvents.ON_TASK_RED_DOT_REFRESH)
end
return PveTaskCommond