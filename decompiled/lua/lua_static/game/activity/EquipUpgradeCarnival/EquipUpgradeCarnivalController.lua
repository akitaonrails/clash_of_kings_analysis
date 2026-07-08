
local EquipUpgradeCarnivalController = class("EquipUpgradeCarnivalController")

---------------CMD info--------------
local EquipUpgradeCarnivalGetInfoCmd = class("EquipUpgradeCarnivalGetInfoCmd", LuaCommandBase)

function EquipUpgradeCarnivalGetInfoCmd:ctor(cb)
	self.super.ctor(self, "equipStrenActivity.getScoreInfo")
	self.cb = cb
	MyPrint("EquipUpgradeCarnivalGetInfoCmd new")
end

function EquipUpgradeCarnivalGetInfoCmd:handleReceive (dict)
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
local EquipUpgradeCarnivalFetchRewardCmd = class("EquipUpgradeCarnivalFetchRewardCmd", LuaCommandBase)

function EquipUpgradeCarnivalFetchRewardCmd:ctor(targetId, cb)
	self.super.ctor(self, "equipStrenActivity.fetchAward")
    self.cb = cb
	self:putParam("targetId", CCString:create(targetId))
	MyPrint("EquipUpgradeCarnivalFetchRewardCmd new")
end

function EquipUpgradeCarnivalFetchRewardCmd:handleReceive (dict)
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
function EquipUpgradeCarnivalController:ctor()
    -- self:setTaskType(EquipUpgradeCarnivalController.TaskTypeLevel)
end

function EquipUpgradeCarnivalController:setTaskViewSize(viewSize)
    self.taskViewSize = viewSize
end
function EquipUpgradeCarnivalController:getTaskData()
    -- local type = self:getTaskType()
    local tasksData = {
        viewSize = self.taskViewSize, -- self.ui.m_nodeTask:getContentSize(),
        commandName = "equipStrenActivity.fetchMissionAward",
        -- taskIdParamName = "missionId",
        commandExtParamTbl = {},
        taskXMLName = "enhance_carnival_task",
        taskThemeName = "enhance_carnival_theme",
        taskArr={},
    }
    local tasksConfig = CCCommonUtilsForLua:getGroupByKey("enhance_carnival_task")
    local configData = tasksConfig
    if configData then
        for k, v in pairs(configData) do
            local one = {
                taskId = v.id,
                process = "0",
                targetNum = v.target_num,
                rewardId = v.reward,
                state = "0"
            }
            if self.missionMap and self.missionMap[tostring(v.id)] then
                local mission = self.missionMap[tostring(v.id)]
                one.process = tostring(mission.value)
                if tonumber(mission.status) == 2 then
                    one.state = "1"
                end
            end

            table.insert(tasksData.taskArr, one)
        end
    else
        tasksData.taskArr = self:getTestTaskDataArray()
    end

    return tasksData
end

function EquipUpgradeCarnivalController:reqData(callback)
    -- @t|equipStrenActivity.getScoreInfo|获取积分信息
    --  * @r|box_information|array|奖励信息
    --  *   @r|has_got|int|奖励领取情况，0-表示未获得 1-表示可领取 2-表示已领取
    --  *   @r|reward_id|string|奖励宝箱的id，就是achievement.xml的reward
    --  *   @r|target_id|string|奖励配置的id，就是achievement.xml的id
    --  *   @r|target_score|int|需要的积分
    --  * @r|total_score|int 该成就奖励类型的最大积分  进度条上的最大分数
    --  * @r|process_num|long 当前获得的积分，进度条上的进度
    --  * @r|missions|array|任务列表
    --  *   @r|missionId|String|任务id
    --  *   @r|status|byre|任务状态，0-初始状态，1-达到条件能领奖，2-已领取奖励
    --  *   @r|value|int|任务达成条件的次数
    --  *
    --  * @t|consumeSoldier.fetchAward|领取积分成就奖励
    --  * @p|targetId|string|奖励配置的id
    --  * @r|reward|array|领取的奖励道具
    EquipUpgradeCarnivalGetInfoCmd.new(function (tbl)
        self.infoData = tbl
        self.nowProgress = tbl.process_num
        self.maxProcess = tbl.total_score
        self.boxInfo = tbl.box_information

        -- dump(tbl, "EquipUpgradeCarnivalGetInfoCmd:result")

        self.missionMap = {}
        for k, v in pairs(tbl.missions or {}) do
            self.missionMap[tostring(v.missionId)] = v
        end
        callback(tbl)
    end):send()
end

function EquipUpgradeCarnivalController:getActivityId()
    return "57403"
end

function EquipUpgradeCarnivalController:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActivityId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function EquipUpgradeCarnivalController:getMyScore()
    return self.nowProgress
end

function EquipUpgradeCarnivalController:getProgressData()
    if not self.infoData then
        return
    end
    local nowProgress, maxProcess = self.nowProgress, self.maxProcess

    local data = {}
    for k, v in ipairs(self.boxInfo) do
        local one = {
            fetchId = v.target_id,
            reward = v.reward_id, 
            -- state= and "1" or "2", 
            target = v.target_score, 
            curPro = nowProgress, 
            maxPro = maxProcess,
            cornerStyle = true,
            cornerItem = v.special
        }
        if tonumber(v.has_got) == 0 then
            one.state = "0"
        elseif tonumber(v.has_got) == 1 then
            one.state = "2"
        elseif tonumber(v.has_got) == 2 then
            one.state = "1"
        end
        
        table.insert(data, one)
    end
    
    local function sortfunc(a,b)
        return tonumber(a.target) < tonumber(b.target) 
    end
    if data and #(data) > 0 then
        table.sort(data, sortfunc)
        local len = #(data)
        for i = 1, len do --插入bottom数据
            data[i].getRewardFunc = function()
                EquipUpgradeCarnivalFetchRewardCmd.new(data[i].fetchId, function (result)
                    createTableFlyReward(result.reward)
                end):send()
            end
            if i == 1 then
                data[1].bottom = "0"
            else
                data[i].bottom = data[i - 1].target
            end
        end
    end
    return data
end

function EquipUpgradeCarnivalController:getTestTaskDataArray()
    return {
        {
            taskId = "32270100",
            process = "2",
            targetNum = "5",
            rewardId = "250963",
            state = "0"
        },{
            taskId = "32270100",
            process = "2",
            targetNum = "5",
            rewardId = "250964",
            state = "0"
        },{
            taskId = "32270100",
            process = "2",
            targetNum = "5",
            rewardId = "250965",
            state = "0"
        },{
            taskId = "32270100",
            process = "2",
            targetNum = "5",
            rewardId = "250966",
            state = "0"
        },{
            taskId = "32270107",
            process = "2",
            targetNum = "5",
            rewardId = "250967",
            state = "0"
        },{
            taskId = "32270107",
            process = "2",
            targetNum = "5",
            rewardId = "250968",
            state = "0"
        }
    }
end

return EquipUpgradeCarnivalController