-- @Author:fenghaibin 
-- @Date: 2020-10-29
-- @Description: 阵法活动

local superClass = require("game.controller.KpiActMgr")
local FormationTrainCarnivalMgr = class("FormationTrainCarnivalMgr",superClass)

local _instance = nil
function FormationTrainCarnivalMgr.getInstance()
    if _instance == nil then
        _instance = FormationTrainCarnivalMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function FormationTrainCarnivalMgr:reset(  )
    superClass.reset(self)
    self.m_lastTaskUpdateTbl = nil
end

function FormationTrainCarnivalMgr:ctor()
    superClass.ctor(self,"57571",nil,"formation_activity")

    require("game.common.task.TaskCommonController").getInstance():getTaskChangeEvent():add(self.onTaskUpdate,self)
end

function FormationTrainCarnivalMgr:setTaskViewSize(viewSize)
    self.taskViewSize = viewSize
end
function FormationTrainCarnivalMgr:getTaskData()
    if not self.infoData then
        return
    end
    local tasksData = {
        viewSize = self.taskViewSize, -- self.ui.m_nodeTask:getContentSize(),
        commandName = "formation_activity.reward",
        commandExtParamTbl = {},
        taskXMLName = "formation_carnival_task",
        taskThemeName = "formation_carnival_theme",
        taskArr=self.infoData.taskArr,
    }

    local tasksConfig = CCCommonUtilsForLua:getGroupByKey("formation_carnival_task")
    local configData = tasksConfig
    if configData then
        for k, v in pairs(configData) do
            local one = table.find(tasksData.taskArr,function(cur)
                return cur.taskId == k
            end)

            if one then
                for k1,v1 in pairs(v) do
                    one[k1] = v1
                end

                one.process = one.cur
                one.targetNum = one.target
                -- one.rewardId = v.reward
                one.state = one.status
                if self.missionMap and self.missionMap[tostring(v.id)] then
                    local mission = self.missionMap[tostring(v.id)]
                    one.process = tostring(mission.value)
                    if tonumber(mission.status) == 2 then
                        one.state = "1"
                    end
                end
            end
        end
    end
    tasksData.type = self.infoData.type
    return tasksData
end

function FormationTrainCarnivalMgr:reqData()
    utils.requestServer("formation_activity.data",nil,nil,function ( tbl )
        self.infoData = tbl
        self.nowProgress = tbl.process
        self.missionMap = {}
        for k, v in pairs(tbl.missions or {}) do
            self.missionMap[tostring(v.missionId)] = v
        end
        self:getRefreshViewEvent():emit(tbl)
    end)
end

function FormationTrainCarnivalMgr:getActivityId()
    return self:getActId()
end

function FormationTrainCarnivalMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActivityId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function FormationTrainCarnivalMgr:getMyScore()
    return self.nowProgress
end

function FormationTrainCarnivalMgr:getProgressData()
    if not self.infoData then
        return
    end

    local res = utils.parseBoxProgressData(self.infoData,self.infoData.process,function ( boxInfo )
        utils.requestServer("formation_activity.reward_process",{{"index",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            createTableFlyReward(tbl.rewardArray)
            self.infoData.processBoxStr = tbl.processBoxStr
            self:getBoxChangeEvent():emit()
            self:tryHideRedDot()
        end)
    end)
    return res
end

function FormationTrainCarnivalMgr:getBoxChangeEvent()
    local boxEvent = self.m_boxEvent
    if not boxEvent then
        boxEvent = utils.getEventClass():create()
        self.m_boxEvent = boxEvent
    end
    return boxEvent
end

function FormationTrainCarnivalMgr:getRefreshViewEvent()
    local refreshViewEvent = self.m_refreshViewEvent
    if not refreshViewEvent then
        refreshViewEvent = utils.getEventClass():create()
        self.m_refreshViewEvent = refreshViewEvent
    end
    return refreshViewEvent
end

function FormationTrainCarnivalMgr:showView(  )
    local view = Drequire("game.activity.FormationTrainCarnival.FormationTrainCarnivalView"):create()
	PopupViewController:addPopupInView(view)
end

function FormationTrainCarnivalMgr:canGetTaskReward( tbl )
    local taskArr = tbl.taskArr

    local tsk_cnt = 0
    for _,v in ipairs(taskArr) do
        if v.status == "0" and (tonumber(v.target) <=  tonumber(v.cur)) then
            tsk_cnt = tsk_cnt + 1
        end
    end

    local _precessData = self:getProgressData()
    if not table.isNilOrEmpty(_precessData) then
        for _,v in ipairs(_precessData) do
            if v.state == "2" then
                tsk_cnt = tsk_cnt + 1
            end
        end
    end

    if tsk_cnt == 0 then
        return false
    end
    
    return tsk_cnt
end

function FormationTrainCarnivalMgr:getRedDotCount( force_check )
    if not self.infoData or force_check then
        utils.requestServer("formation_activity.data",nil,nil,function ( tbl )
        	self.infoData = tbl
            self.nowProgress = tbl.process

            if self:canGetTaskReward(tbl) then
            	self:showRedDot(true)
            end
        end)
        return 0
    else
        local tn = self:canGetTaskReward(self.infoData)
        return tn and tn or 0
    end
end

function FormationTrainCarnivalMgr:showRedDot( isShow )
	if self.m_redDotShow == isShow then
		return
	end

	self.m_redDotShow = isShow
	if isShow then
		self:addDotAfterCheck()
	else
		self:removeDot(true)
	end
end

function FormationTrainCarnivalMgr:tryHideRedDot(  )
    if not self:canGetTaskReward(self.infoData) then
        self:showRedDot(false)
    end
end

function FormationTrainCarnivalMgr:onTaskUpdate( tbl )
    if not table.isNilOrEmpty(tbl) and tbl.key~="formation_activity" then
        return
    end
    if tbl and tbl.key and tbl.rewardNum and tonumber(tbl.rewardNum) and tonumber(tbl.rewardNum) > 0 then
        if not self.m_lastTaskUpdateTbl or self.m_lastTaskUpdateTbl.key ~= tbl.key or self.m_lastTaskUpdateTbl.rewardNum ~= tbl.rewardNum then
            self.m_lastTaskUpdateTbl = tbl
            self.infoData = nil
            require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self:getActControlType()):checkActHasRedDots({self:getActId()})
        end
    end
end

return FormationTrainCarnivalMgr