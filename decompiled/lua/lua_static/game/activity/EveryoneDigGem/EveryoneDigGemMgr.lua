-- @Author:fenghaibin 
-- @Date: 2020-07-09
-- @Description: 全民挖宝信息管理类

local superClass = require("game.controller.KpiActMgr")
local EveryoneDigGemMgr = class("EveryoneDigGemMgr",superClass)

local _instance = nil
function EveryoneDigGemMgr.getInstance()
    if _instance == nil then
        _instance = EveryoneDigGemMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function EveryoneDigGemMgr:reset(  )
    superClass.reset(self)
    self.m_lastTaskUpdateTbl = nil
end

function EveryoneDigGemMgr:ctor()
    superClass.ctor(self,"57556",nil,"equipment_gem_activity")
    local commonTaskCtl = require("game.common.task.TaskCommonController").getInstance()
    commonTaskCtl:getTaskChangeEvent():add(self.resetRedCount,self)
    self.m_redDotCount = 0
end

function EveryoneDigGemMgr:setTaskViewSize(viewSize)
    self.taskViewSize = viewSize
end

function EveryoneDigGemMgr:getTaskData()
    if not self.infoData then
        return
    end
    local tasksData = {
        viewSize = self.taskViewSize, -- self.ui.m_nodeTask:getContentSize(),
        commandName = "equipment_gem_activity.reward",
        commandExtParamTbl = {},
        taskXMLName = "equipment_gem_activity_task",
        taskThemeName = "equipment_gem_activity_theme",
        taskArr=self.infoData.taskArr,
    }
    local configData = CCCommonUtilsForLua:getGroupByKey("equipment_gem_activity_task")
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
                one.targetNum = v.target_num
                one.rewardId = v.reward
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
    return tasksData
end

function EveryoneDigGemMgr:reqData(callback)
    utils.requestServer("equipment_gem_activity.data",nil,nil,function ( tbl )
        self.infoData = tbl
        self.nowProgress = tbl.process
        self.missionMap = {}
        for k, v in pairs(tbl.missions or {}) do
            self.missionMap[tostring(v.missionId)] = v
        end
        self:getRefreshViewEvent():emit()
        self:resetRedCount()
    end)
end

function EveryoneDigGemMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function EveryoneDigGemMgr:getActivityId()
    return "57556"
end

function EveryoneDigGemMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActivityId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function EveryoneDigGemMgr:getMyScore()
    return self.nowProgress
end

function EveryoneDigGemMgr:getProgressData()
    if not self.infoData then
        return
    end
    local res = utils.parseBoxProgressData(self.infoData,self.infoData.process,function ( boxInfo )
        utils.requestServer("equipment_gem_activity.reward_process",
        {{"index",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            createTableFlyReward(tbl.rewardArray)
            self.infoData.processBoxStr = tbl.processBoxStr
            self:resetRedCount()
            self:getBoxChangeEvent():emit()
        end)
    end)
    return res
end

function EveryoneDigGemMgr:getBoxChangeEvent()
    local boxEvent = self.m_boxEvent
    if not boxEvent then
        boxEvent = utils.getEventClass():create()
        self.m_boxEvent = boxEvent
    end
    return boxEvent
end

function EveryoneDigGemMgr:isOpen()
    return superClass.isOpen(self) and not isCrossServerNow()
end

function EveryoneDigGemMgr:showView(  )
    if self:isOpen() then
        local view = Drequire("game.activity.EveryoneDigGem.EveryoneDigGemView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function EveryoneDigGemMgr:canGetTaskReward( tbl )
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

function EveryoneDigGemMgr:getRedDotCount( force_check )
    if not self.infoData or force_check then
        self:reqData()
    end
    return self.m_redDotCount
end

function EveryoneDigGemMgr:resetRedCount(tbl)
    if not table.isNilOrEmpty(tbl) and tbl.key~="equipment_gem_activity" then
        return
    end

    local count = 0
    if not table.isNilOrEmpty(tbl) then
        count = atoi(tbl.rewardNum)
    else
        count = self.infoData and self:canGetTaskReward(self.infoData) or 0
    end
    self.m_redDotCount = count
    local ctlType = self:getActControlType()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId,true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):removeDot(self.m_actId)
    end
end

return EveryoneDigGemMgr