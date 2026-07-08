-- @Author:fenghaibin 
-- @Date: 2021-09-09
-- @Description: 狂欢皮肤解锁 信息管理类

local CarnivalSkinMgr = class("CarnivalSkinMgr")

local _instance = nil
function CarnivalSkinMgr.getInstance()
    if not _instance then 
        _instance = CarnivalSkinMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function CarnivalSkinMgr:purge()
    self.m_curData = nil
    self.m_curLibaoData = nil
end

function CarnivalSkinMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function CarnivalSkinMgr:checkOpen()
    if not isCrossServerNow() and self:isActFunOpen() 
    and ActivityController.getInstance():isActivityOpenWithTime(self:getActId()) then 
        self:isResReady() 
        if not self.m_hasInitData then
            self.m_hasInitData = true
            self:reqData()
        end
        return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function CarnivalSkinMgr:getTipsCount()
    return self.m_redDotCount or 0
end

-- 必须实现的函数，创建对应页面
function CarnivalSkinMgr:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.CarnivalSkin.CarnivalSkinView"):create(viewSize)
    return view
end

-- 必须实现的函数
function CarnivalSkinMgr:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "52246941"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function CarnivalSkinMgr:getObjIcon()
    local pic = "icon_CarnivalSkin.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

function CarnivalSkinMgr:getActId(  )
    return "57638"
end

function CarnivalSkinMgr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('free_skin_unlock')
    -- return true
end

function CarnivalSkinMgr:getViewKey()
    return 'integrateCarnivalSkin'
end

-- 请求打开界面数据
function CarnivalSkinMgr:reqData()
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        self:resetRedDotCount()
        self:pushUpdateTipCountMsg()
        if self.rewardList then
            self:getEvent('refreshView'):emit(self.m_curData)
            self:getEvent('refreshTaskView'):emit()
        else
            self:reqRewards()
        end
	end )
end

-- 领取任务奖励
function CarnivalSkinMgr:reqRwdTask( taskId )
    utils.requestServer("freeskin.reward_task",
    {{"taskId", CCString:create(taskId)}},nil,function ( tbl )
        local taskArray = self.m_curData.taskArray
        local info = table.find(taskArray, function(cur)
            return taskId == cur.taskId
        end)
        if not table.isNilOrEmpty(info) then
            info.finishCount = tostring(atoi(info.finishCount) + 1)
            if tbl.rewardType == '0' then
                createTableFlyReward(tbl.rewardArray)
            else
                local notUsedPower = self.m_curData.notUsedPower
                notUsedPower = tostring(atoi(notUsedPower) + atoi(tbl.rewardArray[1]))
                self.m_curData.notUsedPower = notUsedPower
            end
            self:resetRedDotCount()
            self:pushUpdateTipCountMsg()
            self:getEvent('refreshTaskView'):emit()
        end
	end )
end

-- 选择领取皮肤(选择进行领奖任务的皮肤奖励)
function CarnivalSkinMgr:reqSelectSkin( rwdId )
    utils.requestServer("freeskin.select_skin",
    {{"skinRewardId", CCString:create(rwdId)}},nil,function ( tbl )
        self.m_curData.selectSkin = tbl.skinRewardId
        self.m_curData.cancelSkinTime = tbl.cancelSkinTime
        self:parseData()
        self:pushUpdateTipCountMsg()
        self:getEvent('refreshView'):emit(self.m_curData)
        self:getEvent('refreshTaskView'):emit()
	end )
end

-- 取消选择领取皮肤
function CarnivalSkinMgr:reqCancelSkin( )
    utils.requestServer("freeskin.cancel_skin",nil,nil,function ( tbl )
        self:reqData()
	end )
end

-- 投入能量
function CarnivalSkinMgr:reqUsePower( )
    utils.requestServer("freeskin.used_power",nil,nil,function ( tbl )
        self.m_curData.notUsedPower = tbl.notUsedPower
        self.m_curData.usedPower = tbl.usedPower
        self:getEvent('refreshTaskView'):emit()
	end )
end

-- 领取皮肤奖励（进度完成后领取皮肤奖励）
function CarnivalSkinMgr:reqGetSkin( )
    utils.requestServer("freeskin.reward_skin",nil,nil,function ( tbl )
        createTableFlyReward(tbl.rewardArray)
        self:getEvent('refreshTaskView'):emit({getSkinBack = true})
        self:reqData()
	end )
end

function CarnivalSkinMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    local activityPara1 = self.m_curData.activityPara1
    local skinRwdArr = string.splitNSep(activityPara1, '|;')
    local skinRwdTbl = {}
    self.m_allRewardList = self.m_allRewardList or {}
    for _,v in ipairs(skinRwdArr) do
        local rwdId = v[2]
        local tmpSkinRwd = {
            index = v[1],
            rewardId = rwdId,
            totalPower = atoi(v[3]),
            isSelect = rwdId == self.m_curData.selectSkin and 1 or 0,
            isGot = string.find(self.m_curData.rewardSkin,rwdId) and 1 or 0,
            originNum = atoi(v[4])
        }
        table.insert(skinRwdTbl, tmpSkinRwd)

        if not table.findVar(self.m_allRewardList, rwdId) then
            table.insert(self.m_allRewardList, rwdId)
        end
    end
    self.m_skinRwdTbl = self:sortSkinRewards(skinRwdTbl)

    self.m_initTaskXml = true
    local xmlData = luaXmlController:getGroupByKey("group_task_task_info")
    for _,task in ipairs(self.m_curData.taskArray) do
        if task.rewardType == '0' then
            if not table.findVar(self.m_allRewardList, task.rewardId) then
                table.insert(self.m_allRewardList, task.rewardId)
            end
        end
        local xmlTmp = xmlData[task.taskId]
        task.name = xmlTmp.name
        task.task_go = xmlTmp.task_go
        task.task_go_type = xmlTmp.task_go_type
        task.task_type = xmlTmp.task_type
    end
end

function CarnivalSkinMgr:sortSkinRewards(skinRwdTbl)
    table.sort(skinRwdTbl, function(a,b)
        if a.isSelect ~= b.isSelect then
            return a.isSelect > b.isSelect
        elseif a.isGot ~= b.isGot then
            return a.isGot < b.isGot
        else
            return a.index < b.index
        end
    end)
    return skinRwdTbl
end

function CarnivalSkinMgr:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_allRewardList) do
        if not self:getRewards(v) then
            table.insertUnique(rewardIdList,v)
        end
    end
    if not table.isNilOrEmpty(rewardIdList) then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function CarnivalSkinMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function CarnivalSkinMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getEvent('refreshView'):emit(self.m_curData)
end

function CarnivalSkinMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function CarnivalSkinMgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("CarnivalSkin_face"))
    -- return true
end

function CarnivalSkinMgr:pushUpdateTipCountMsg()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create(self:getViewKey()), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function CarnivalSkinMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function CarnivalSkinMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function CarnivalSkinMgr:handlePushedMsg(tbl)
	if table.isNilOrEmpty(tbl) then
		return
	end
    self:resetRedDotCount(tbl.finishTaskNum)
    self:pushUpdateTipCountMsg()
end

function CarnivalSkinMgr:resetRedDotCount(redDotCount)
    if string.isNilOrEmpty(self.m_curData) 
    or string.isNilOrEmpty(self.m_curData.selectSkin) then
        self.m_redDotCount = 0
        return
    end
    if not string.isNilOrEmpty(redDotCount) then
        self.m_redDotCount = atoi(redDotCount)
        return
    end
    local taskArray = self.m_curData.taskArray
    local info = table.findAll(taskArray or {}, function(cur)
        return atoi(cur.process) == atoi(cur.targetNum) and cur.finishCount == '0'
    end)
    self.m_redDotCount = table.isNilOrEmpty(info) and 0 or #info
end

function CarnivalSkinMgr:getSkinRwdTbl()
    return self.m_skinRwdTbl or {}
end

function CarnivalSkinMgr:getInSelectReward()
    local info, idx = table.find(self:getSkinRwdTbl(), function(cur)
        return cur.isSelect == 1
    end)
    return info, idx
end

return CarnivalSkinMgr