-- @Author:fenghaibin 
-- @Date: 2020-03-24
-- @Description: 登录有礼信息控制类

local SignInGiftMgr = class("SignInGiftMgr")
local _SignInGiftMgr = _SignInGiftMgr or nil

function SignInGiftMgr.getInstance()
    if not _SignInGiftMgr then 
        _SignInGiftMgr = SignInGiftMgr.new() 
    end
    return _SignInGiftMgr
end

-- 活动是否开启
function SignInGiftMgr:isOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("login_gift") and self:isResReady() then 
        local obj = ActivityController:call("getActObj", "57526")
        local nowtime = getWorldTime()
        if obj then
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            self.startTime = sT
            self.endTime = eT
            -- cclog("SignInGiftMgr:checkOpen will reqData %s,%s",sT,eT)
            if nowtime >= sT  and nowtime < eT then
                self:reqData()
                return true
            end
        end
    end
    return false
end

-- 请求打开界面数据
function SignInGiftMgr:reqData()
	utils.requestServer( 'logingift.data', nil, nil, function ( tbl )
		-- utils.dump( tbl, 'logingift.data,,,' )
        self.m_curData = tbl
        self:parseData()
        self:reqRewards()
	end )
end

-- 领取免费礼品
function SignInGiftMgr:reqFreeRwd()
	utils.requestServer( 'logingift.freereward', nil, nil, function ( tbl )
		-- utils.dump( tbl, 'logingift.freereward,,,' )
        if self.m_curData then
            self.m_curData.freeRewardDays = tbl.freeRewardDays
        end
        createTableFlyReward(tbl.rewardArray)
        self:getInfoEvent():emit(tbl)
	end )
end

-- 购买礼品
function SignInGiftMgr:reqBuyRwd()
	utils.requestServer( 'logingift.buyreward', nil, nil, function ( tbl )
		-- utils.dump( tbl, 'logingift.buyreward,,,' )
        if self.m_curData then
            self.m_curData.buyRewardDays = tbl.buyRewardDays
        end
        createTableFlyReward(tbl.rewardArray)
        self:getInfoEvent():emit(tbl)
	end )
end

function SignInGiftMgr:getInfoEvent(  )
	local infoEvent = self.m_infoEvent
	if not infoEvent then
	    infoEvent = utils.getEventClass(  ):create()
	    self.m_infoEvent = infoEvent
	end
	return infoEvent
end

function SignInGiftMgr:parseData()
    if self.m_curData then
        if not table.isNilOrEmpty(self.m_curData.configArray) then
            table.sort(self.m_curData.configArray, function(a,b)
                if a.mergeStart and b.mergeStart then
                    return atoi(a.mergeStart) < atoi(b.mergeStart)
                end
            end)

            self.m_refreshCurrComp = {}
            for k,v in ipairs(self.m_curData.configArray) do
                local refreshCurrComp = utils.getExtendClass( "currencyComponent" ):create()
                refreshCurrComp:setCurrency(v.currType,v.currId)
                table.insert(self.m_refreshCurrComp, refreshCurrComp)
            end
        end
    end
end

function SignInGiftMgr:reqRewards()
    local rewardIdList = {}
    if self.m_curData and self.m_curData.configArray then
        for k,v in ipairs(self.m_curData.configArray) do
            if not self:getRewards(v.freeReward) then
                table.insertUnique(rewardIdList,v.freeReward)
            end
            if not self:getRewards(v.buyReward) then
                table.insertUnique(rewardIdList,v.buyReward)
            end
        end
    end
    -- utils.dump(rewardIdList,"SignInGiftMgr:reqRewards~~~")
    if not table.isNilOrEmpty(rewardIdList) 
        and self:getRewardRequester() 
        and self:getRewardRequester().startReqIds then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function SignInGiftMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function SignInGiftMgr:onGetRewardDetailBack(data,fromType)
    -- utils.dump(data, "SignInGiftMgr:onGetRewardDetailBack")
    self.rewardList = data
end

function SignInGiftMgr:getRewards( index )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == index
        end)
    else 
        return nil
    end
end

function SignInGiftMgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("SignInGift_face"))
    -- return true
end

function SignInGiftMgr:getConfigArray()
    return self.m_curData and self.m_curData.configArray or nil
end

function SignInGiftMgr:getConfigTimeByIndex( index )
    if not self.m_curData or table.isNilOrEmpty(self.m_curData.configArray) then
        return nil
    end
    local mergeStart = tonumber(self.m_curData.configArray[index].mergeStart)
    local configTime = utils.trimTimeStampToZero(self.startTime) + 86400 * mergeStart
    return configTime
end

function SignInGiftMgr:getNowDayIndexInConfig()
    if not self.m_curData then
        return nil
    end
    local dayNum = tonumber(self.m_curData.dayNum)
    local _,idx = table.find(self.m_curData.configArray, function(cur)
        local mergeStart = cur.mergeStart
        local mergeEnd = cur.mergeEnd
        if dayNum >= tonumber(mergeStart) and dayNum < tonumber(mergeEnd) then
            return true
        else
            return false
        end
    end)
    return idx
end

function SignInGiftMgr:isGetRreeRwd( s_day )
    if self.m_curData then
        local freeDaysTbl = string.split(self.m_curData.freeRewardDays,";")
        if not table.isNilOrEmpty(freeDaysTbl) then
            for i=1,#freeDaysTbl do
                if freeDaysTbl[i] == s_day then
                    return true
                end
            end
        end
    end
    return false
end

function SignInGiftMgr:isBuyRwd( s_day )
    if self.m_curData then
        local buyDaysTbl = string.split(self.m_curData.buyRewardDays,";")
        if not table.isNilOrEmpty(buyDaysTbl) then
            for i=1,#buyDaysTbl do
                if buyDaysTbl[i] == s_day then
                    return true
                end
            end
        end
    end
    return false
end

function SignInGiftMgr:getRedDotCount()
    if self.m_curData and self.m_curData.dayNum and self:getNowDayIndexInConfig() then
        return self:isGetRreeRwd(self.m_curData.dayNum) and 0 or 1
    end
    return 0
end

return SignInGiftMgr