-- @Author:fenghaibin 
-- @Date: 2022-01-04
-- @Description: 策划的福利 信息管理类

local PlanningWelfareMgr = class("PlanningWelfareMgr")

local _instance = nil
function PlanningWelfareMgr.getInstance()
    if not _instance then 
        _instance = PlanningWelfareMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function PlanningWelfareMgr:purge()
    self.m_curData = nil
    self.m_curLibaoData = nil
end

function PlanningWelfareMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function PlanningWelfareMgr:checkOpen()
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
function PlanningWelfareMgr:getTipsCount()
    return self.m_redDotCount or 0
end

-- 必须实现的函数，创建对应页面
function PlanningWelfareMgr:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.PlanningWelfare.PlanningWelfareView"):create(viewSize)
    return view
end

-- 必须实现的函数
function PlanningWelfareMgr:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "52247061"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function PlanningWelfareMgr:getObjIcon()
    local pic = "icon_PlanningWelfare.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

function PlanningWelfareMgr:getActId(  )
    return "57660"
end

function PlanningWelfareMgr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('plan_blessing_open')
end

function PlanningWelfareMgr:getViewKey()
    return 'integratePlanningWelfare'
end

-- 请求打开界面数据
function PlanningWelfareMgr:reqData()
    utils.requestServer("planblessing.data",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        self:resetRedDotCount()
        self:pushUpdateTipCountMsg()
        if self.rewardList then
            self:getEvent('refreshView'):emit(self.m_curData)
        else
            self:reqRewards()
        end
	end )
end

-- 选择领取皮肤(选择进行领奖任务的皮肤奖励)
function PlanningWelfareMgr:reqGetReward( groupId )
    utils.requestServer("planblessing.reward",
    {{"groupId", CCString:create(groupId)}},nil,function ( tbl )
        self.m_curData.receiveState = tbl.receiveState
        createTableFlyReward(tbl.rewards)
        self:resetRedDotCount()
        self:pushUpdateTipCountMsg()
        self:getEvent('refreshView'):emit(self.m_curData)
	end )
end

function PlanningWelfareMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    local dataTbl = self.m_curData.datas
    local allRewardList = self.m_allRewardList or {}
    if table.isNilOrEmpty(allRewardList) then
        for _,shopData in ipairs(dataTbl) do
            if not table.findVar(allRewardList, shopData.rewardId) then
                table.insert(allRewardList, shopData.rewardId)
            end
        end
    end
    self.m_allRewardList = allRewardList
end

function PlanningWelfareMgr:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_allRewardList) do
		local rwd = GlobalData:call("getCachedRewardData", v)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData ~= 0 then 
            local rewardList = self.rewardList or {}
        	table.insertWithSort(rewardList,{id=v,data=rwdData},function ( f,s )
        		return tonumber(f.id) < tonumber(s.id)
        	end)
            self.rewardList = rewardList
        elseif not self:getRewards(v) then
            table.insertUnique(rewardIdList,v)
        end
    end
    if not table.isNilOrEmpty(rewardIdList) then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function PlanningWelfareMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function PlanningWelfareMgr:onGetRewardDetailBack(data,fromType)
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

function PlanningWelfareMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function PlanningWelfareMgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("PlanningWelfare_face"))
end

function PlanningWelfareMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function PlanningWelfareMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function PlanningWelfareMgr:resetRedDotCount(redDotCount)
    if string.isNilOrEmpty(self.m_curData) then
        self.m_redDotCount = 0
        return
    end
    if not string.isNilOrEmpty(redDotCount) then
        self.m_redDotCount = atoi(redDotCount)
        return
    end
    local curTime = getTimeStamp()
    local dataTbl = self.m_curData.datas
    local countNum = 0
    for _,v in ipairs(dataTbl) do
        if self:isCanGetReward(v.groupId) then
            countNum = countNum + 1
        end
    end
    self.m_redDotCount = countNum
end

function PlanningWelfareMgr:isCanGetReward(groupId)
    if not table.isNilOrEmpty(self.m_curData) 
    and (string.isNilOrEmpty(self.m_curData.receiveState) or not string.find(self.m_curData.receiveState, groupId)) then
        local groupData = self:getGroupDataById(groupId)
        local receiveTime = atoi(groupData.receiveTime) / 1000
        local curTime = getTimeStamp()
        if curTime >= receiveTime then
            return true
        end
    end
    return false
end

function PlanningWelfareMgr:checkHadGetRewardByIndex( index )
    if not table.isNilOrEmpty(self.m_curData) then
        local dataTbl = self.m_curData.datas
        local groupData = dataTbl[index]
        if not string.isNilOrEmpty(self.m_curData.receiveState) 
        and string.find(self.m_curData.receiveState, groupData.groupId) then
            return true
        end
    end
    return false
end

function PlanningWelfareMgr:getGroupDataById(groupId)
    return table.find(self.m_curData.datas, function(cur)
        return cur.groupId == groupId
    end)
end

function PlanningWelfareMgr:pushUpdateTipCountMsg()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create(self:getViewKey()), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

return PlanningWelfareMgr