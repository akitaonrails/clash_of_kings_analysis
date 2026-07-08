-- 福利礼盒活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local WelfareGiftBoxMgr = class("WelfareGiftBoxMgr",superClass)

local _instance = nil
function WelfareGiftBoxMgr.getInstance()
    if _instance == nil then
        _instance = WelfareGiftBoxMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function WelfareGiftBoxMgr:ctor()
    superClass.ctor(self,"57613","WelfareGiftBox_face","cake_activity")
    self:getConfigData()
end

function WelfareGiftBoxMgr:getConfigData()
    self.giftBoxData = {}
    self.taskPoolData = {}
    
    local xmlData1 = CCCommonUtilsForLua:getGroupByKey('activity_cake_level')
    for k, v in pairs(xmlData1) do
        v.picBig = string.format("wgb_git_box_b_%s.png", v.level)
        v.picSmall = string.format("wgb_git_box_s_%d.png", v.level)
        table.insert(self.giftBoxData, v)
    end
    local xmlData2 = CCCommonUtilsForLua:getGroupByKey('activity_cake_task')
    for k, v in pairs(xmlData2) do
        table.insert(self.taskPoolData, v)
    end
    table.sort(self.giftBoxData, function(a, b) 
        return atoi(a.id) < atoi(b.id)
    end)
end

function WelfareGiftBoxMgr:getInitViewEventEvent()
    local initViewEvent = self.m_initViewEvent
    if not initViewEvent then
        initViewEvent = utils.getEventClass():create()
        self.m_initViewEvent = initViewEvent
    end
    return initViewEvent
end

function WelfareGiftBoxMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function WelfareGiftBoxMgr:reqData()
    utils.requestServer("cake.data",nil,nil,function ( tbl )
        self:parseData(tbl)
        self:getInitViewEventEvent():emit(tbl)
    end)
end

function WelfareGiftBoxMgr:reqTaskReward(taskId)
    utils.requestServer("cake.task.reward",
    {{"taskId", CCString:create(taskId)}},
    nil,function ( tbl )
        if tbl.rewardArr then
            local allRewards = {}
            for k, v in pairs(tbl.rewardArr) do
                allRewards[#allRewards + 1] = v
            end
            createTableFlyReward(allRewards)
        end

        self:reqData()
    end)
end

function WelfareGiftBoxMgr:reqUpgradeCake(times)
    utils.requestServer("cake.up.level",
    {{"times", CCInteger:create(times)}},
    nil,function ( tbl )
        self:reqData()
    end)
end

function WelfareGiftBoxMgr:reqQuickFinishTask()
    utils.requestServer("cake.quick.finsh.task",nil,nil,function ( tbl )
        self:reqData()
    end)
end

function WelfareGiftBoxMgr:reqCakeReward()
    utils.requestServer("cake.reward",nil,nil,function ( tbl )
        if tbl.rewardArr then 
            local flyTab = {}
            local count = tbl.rewardArr.count
            local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(tbl.rewardArr.itemId))
            local cnt = tinfo and tostring(tinfo:call("getCNT")) or 0
            local reward = 
            {
                type = "7"
                ,value = {
                    count = tostring(count),
                    itemId = tbl.rewardArr.itemId,
                    rewardAdd = tostring(count - cnt),
                    uuid = tbl.rewardArr.uuid or ""
                }
            }
            table.insert(flyTab,reward)
            createTableFlyReward(flyTab)
        end
        self:reqData()
    end)
end

function WelfareGiftBoxMgr:parseData(tbl)
    if not table.isNilOrEmpty(tbl.taskArr) then
        self.taskData = {} 
        for k, v in ipairs(tbl.taskArr or {}) do
            for kk, vv in ipairs(self.taskPoolData or {}) do
                if v.taskId == vv.id then
                    vv.cur = v.cur
                    vv.target = v.target
                    vv.rewardId = v.rewardId
                    vv.status = v.status
                    table.insert(self.taskData, vv)
                end
            end
        end
    end
end

function WelfareGiftBoxMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if self:isResReady(  ) then
            view = Drequire("game.activity.WelfareGiftBox.WelfareGiftBoxView"):create()
            PopupViewController:addPopupInView(view)
            LogController:postEventLog("WelfareGiftBox", {tag = "openView",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function WelfareGiftBoxMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function WelfareGiftBoxMgr:getActivityStartAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("startTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function WelfareGiftBoxMgr:getGiftBoxDataByLevelId(id)
    for k, v in ipairs(self.giftBoxData or {}) do
        v.isUp = atoi(id) > atoi(v.id) 
        v.isCur = atoi(id) == atoi(v.id) 
        v.isLast = k == #self.giftBoxData
    end
    return self.giftBoxData
end

function WelfareGiftBoxMgr:getNowBoxGiftData(id)
    local data = {}
    for k, v in ipairs(self.giftBoxData or {}) do
        if v.id == id then
            data = v
        end
    end
    return data
end

function WelfareGiftBoxMgr:getTaskStatusNum()
    local finNum, unGetRwNum = 0, 0
    for k, v in ipairs(self.taskData or {}) do
        if atoi(v.cur) >= atoi(v.target) then
            finNum = finNum + 1
        end

        if atoi(v.cur) >= atoi(v.target) and atoi(v.status) == 0 then
            unGetRwNum = unGetRwNum + 1
        end
    end
    return finNum, unGetRwNum
end

function WelfareGiftBoxMgr:getTaskData()
    table.sort(self.taskData, function(a, b) 
        if atoi(a.status) == atoi(b.status) then
            return atoi(a.id) < atoi(b.id)
        else
            return atoi(a.status) < atoi(b.status)
        end
    end)
    return self.taskData
end

function WelfareGiftBoxMgr:getTaskTotalCoin()
    local totalCoin = 0
    for k, v in ipairs(self.taskData or {}) do
        if atoi(v.cur) < atoi(v.target) then
            totalCoin = totalCoin + atoi(v.gold)
        end
    end
    return totalCoin
end

return WelfareGiftBoxMgr
