
local FactionTaskController = class("FactionTaskController")
local _FactionTaskController_ = _FactionTaskController_ or nil

function FactionTaskController.getInstance()
    if not _FactionTaskController_ then
        _FactionTaskController_ = FactionTaskController.new()
		guiCommonGlobal.controllerAutoPurge(_FactionTaskController_)
    end
    return _FactionTaskController_
end

---------------CMD info--------------
local factionTasketInfo = class("factionTasketInfo", LuaCommandBase)

function factionTasketInfo:ctor(cb)
	self.super.ctor(self, "clashKingdom.task.info")
	self.cb = cb
end

function factionTasketInfo:handleReceive (dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	if self.cb then
		self.cb(tbl)
	end
	return true
end

---------------CMD info end--------------
---------------CMD fetch process reward--------------
local FactionTaskGetReward = class("FactionTaskGetReward", LuaCommandBase)

function FactionTaskGetReward:ctor(targetId, cb)
	self.super.ctor(self, "clashKingdom.task.reward")
    self.cb = cb
	self:putParam("id", CCString:create(targetId))
	-- MyPrint("FactionTaskGetReward new")
end

function FactionTaskGetReward:handleReceive (dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	if self.cb then
		self.cb(tbl)
	end
	return true
end

---------------CMD fetch process reward end--------------
function FactionTaskController:ctor()
    -- self:setTaskType(FactionTaskController.TaskTypeLevel)
end

function FactionTaskController:purge()
    -- self:setTaskType(FactionTaskController.TaskTypeLevel)
    self.tasksConfig = nil
end

function FactionTaskController:setTaskViewSize(viewSize)
    self.taskViewSize = viewSize
end
function FactionTaskController:getTaskData()
    -- local type = self:getTaskType()
    local tasksData = {
        viewSize = self.taskViewSize, -- self.ui.m_nodeTask:getContentSize(),
        commandName = "clashKingdom.task.reward",
        taskIdParamName = "id",
        commandExtParamTbl = {},
        taskXMLName = "clash_kingdom_task",
        -- taskThemeName = "enhance_carnival_theme",
        taskArr={},
        taskTbl = {},
    }
    -- <ItemSpec id="53062521" type="0" targetNum="5000" rewardId="45035618" index="1" task_dialog="671954"/>
    if table.isNilOrEmpty(self.tasksConfig) then
        self.tasksConfig = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_task")
    end
    local configData = self.tasksConfig
    if configData then
        for k, v in pairs(configData) do
            local one = {
                taskId = v.id,
                process = "0",
                targetNum = v.targetNum,
                rewardId = v.reward,
                state = "0"
            }
            if self.missionMap and self.missionMap[tostring(v.id)] then
                local mission = self.missionMap[tostring(v.id)]
                one.process = tostring(mission.num)
                if tonumber(mission.status) == 2 then
                    one.state = "1"
                end
                one.rewardId = mission.rewardId
            end

            table.insert(tasksData.taskArr, one)
            tasksData.taskTbl[v.id] = one
        end
    else
        tasksData.taskArr = self:getTestTaskDataArray()
    end

    return tasksData
end

function FactionTaskController:reqData(callback)
    -- @t|clashKingdom.task.info|获取积分信息
    -- | 名称                    	| 类型  	 | 注释                                          |
    -- | -----------------------	| -----	 | --------------------------------------------- |
    -- | task_list               | Array  | 任务数组 	                                     |
    -- | task_list---id          | String | 任务id                                        |
    -- | task_list---num         | int    | 任务进度当前值                                  |
    -- | task_list---targetNum   | int    | 任务进度最大值                                  |
    -- | task_list---status      | int    | 任务状态  0-任务未完成 1-任务完成未领奖 2-领完奖励 |
    -- | task_list---rewardId    | string | 任务奖励                                       |  
    factionTasketInfo.new(function (tbl)
        self.infoData = tbl
        self.missionMap = {}
        local tasksData = self:getTaskData() 
        for k, v in pairs(tbl.task_list or {}) do
            if tonumber(v.num) > tonumber(v.targetNum) then
                v.num = v.targetNum
            end
            self.missionMap[tostring(v.id)] = v
        end
        callback(tbl)
    end):send()
end

return FactionTaskController