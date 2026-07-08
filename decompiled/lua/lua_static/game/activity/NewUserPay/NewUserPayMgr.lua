-- @Author:fenghaibin 
-- @Date: 2022-03-07
-- @Description: 新手付费活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local NewUserPayMgr = class("NewUserPayMgr",superClass)

local _instance = nil
function NewUserPayMgr.getInstance()
    if _instance == nil then
        _instance = NewUserPayMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewUserPayMgr:ctor()
    superClass.ctor(self,"57668","NewUserPay_face","new_user_pay")
end

function NewUserPayMgr:reset(  )
    self.m_openFlag = nil
    self.m_curData = nil
    self.m_allListData = nil
end

function NewUserPayMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function NewUserPayMgr:reqData( )
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        local isShow = self:getCanGetRewardNum() > 0
        self:showRedDot(isShow)
        if table.isNilOrEmpty(self.rewardList) then
            self:reqRewards()
        else
            self:getEvent('refreshViewEvent'):emit(self.m_curData)
        end
    end)
end

function NewUserPayMgr:reqGetReward( pageIndex, rewardType, taskType )
    utils.requestServer("festivalview.reward",
    {{"activityId", CCString:create(self:getActId())},
    {"rewardType", CCInteger:create(rewardType)},
    {"type", CCInteger:create(taskType)},},nil,function ( tbl )
        createTableFlyReward(tbl.rewardArray)
        local oneInfo = self.m_curData.dataInfo[pageIndex]
        if rewardType == 0 then
            local taskInfo = oneInfo.taskInfo
            local task = table.find(taskInfo, function(cur)
                return cur.taskType == taskType
            end)
            if task then
                task.isReward = '1'
            end
        end
        if rewardType == 1 then
            oneInfo.isGetExchangeReward = '1'
        end
        if rewardType == 2 then
            oneInfo.isGetAllReward = '1'
        end
        local isShow = self:getCanGetRewardNum() > 0
        self:showRedDot(isShow)
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function NewUserPayMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    local allRewardList = self.m_allRewardList or {}
    if table.isNilOrEmpty(allRewardList) then
        local dataInfo = self.m_curData.dataInfo
        if table.isNilOrEmpty(dataInfo) then
            return
        end
        for idx,data in ipairs(dataInfo) do
            local taskInfo = data.taskInfo
            for k,v in ipairs(taskInfo) do
                if not table.findVar(allRewardList, v.reward) then
                    table.insert(allRewardList, v.reward)
                end
            end
            local exchangeArr = data.exchangeArr
            for _, exchangeInfo in ipairs(exchangeArr) do
                if not table.findVar(allRewardList, exchangeInfo.allReward) then
                    table.insert(allRewardList, exchangeInfo.allReward)
                end
                if not table.findVar(allRewardList, exchangeInfo.exchangeReward) then
                    table.insert(allRewardList, exchangeInfo.exchangeReward)
                end
                local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeInfo.exchangeId)
                if not table.isNilOrEmpty(exchangeData) then
                    local popup_image = exchangeData.popup_image
                    local md5 = exchangeData.md5
                    if not string.isNilOrEmpty(popup_image) and not string.isNilOrEmpty(md5) 
                    and not LiBaoController:getInstance():call("checkGiftFilesOk", popup_image, md5, exchangeData.type) then
                        LuaController:call("luaUpdateNewResource", popup_image, md5, 3)
                    end
                end
            end
        end
    end
    self.m_allRewardList = allRewardList
end

function NewUserPayMgr:reqRewards()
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

function NewUserPayMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function NewUserPayMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getEvent('refreshViewEvent'):emit(self.m_curData)
end

function NewUserPayMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function NewUserPayMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function NewUserPayMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local view = Drequire("game.activity.NewUserPay.NewUserPayView"):create()
        PopupViewController:addPopupView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function NewUserPayMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function NewUserPayMgr:checkLibaoHadBuy(pageIndex, libaoId)
    if table.isNilOrEmpty(self.m_curData) then
        return false
    end
    local oneInfo = self.m_curData.dataInfo[pageIndex]
    local buyExchangeId = oneInfo.buyExchangeId
    if string.isNilOrEmpty(buyExchangeId) then
        return false
    end
    return string.find(buyExchangeId, libaoId)
end

function NewUserPayMgr:getBuyLibaoId(pageIndex)
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    local oneInfo = self.m_curData.dataInfo[pageIndex]
    return oneInfo.buyExchangeId
end

function NewUserPayMgr:handlePushedMsg( tbl )
    self:reqData()
end

function NewUserPayMgr:showRedDot( isShow )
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

function NewUserPayMgr:getRedDotCount(  )
    if not self.m_hadInit then
        self.m_hadInit = true
        self:reqData()
        return 0
    else
        local tn = self:getCanGetRewardNum()
        return tn
    end
end

function NewUserPayMgr:getCanGetRewardNum()
    if table.isNilOrEmpty(self.m_curData) or table.isNilOrEmpty(self.m_curData.dataInfo) then
        return 0
    end
    local count = 0
    local dataInfo = self.m_curData.dataInfo
    for idx,info in ipairs(dataInfo) do
        local taskInfo = info.taskInfo
        local taskDone = false
        for _,task in ipairs(taskInfo) do
            if atoi(task.processNum) >= atoi(task.targetNum) then
                taskDone = true
                if task.isReward == '0' then
                    count = count + 1
                end
            end
        end
        if not string.isNilOrEmpty(info.buyExchangeId) and info.isGetExchangeReward == '0' then
            count = count + 1
        end
        if not string.isNilOrEmpty(info.buyExchangeId) and taskDone and info.isGetAllReward == '0' then
            count = count + 1
        end
    end
    return count
end

function NewUserPayMgr:getAllExchangeArrData(pageIndex)
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    local allListData = self.m_allListData or {}
    if not table.isNilOrEmpty(allListData) 
    and not table.isNilOrEmpty(allListData[pageIndex]) then
        return allListData[pageIndex]
    end
    local oneInfo = self.m_curData.dataInfo[pageIndex]
    local listData = {}
    for _,arrData in ipairs(oneInfo.exchangeArr) do
        local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(arrData.exchangeId)
        table.insert(listData, 1, exchangeData)
    end
    if not table.isNilOrEmpty(listData) then
        allListData[pageIndex] = listData
        self.m_allListData = allListData
    end
    return listData
end

return NewUserPayMgr
