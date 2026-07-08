-- @Author:fenghaibin 
-- @Date: 2020-12-01
-- @Description: 感恩有礼信息控制类

local ThankfulGiftMgr = class("ThankfulGiftMgr")

local _instance = nil
function ThankfulGiftMgr.getInstance()
    if not _instance then 
        _instance = ThankfulGiftMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ThankfulGiftMgr:purge()
    self.m_curData = nil
end

function ThankfulGiftMgr:getActId(  )
    return "57583"
end

-- 活动是否开启
function ThankfulGiftMgr:isOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("thanks_for_gift") and self:isResReady() then 
        local obj = ActivityController:call("getActObj", self:getActId())
        if obj then
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            self.startTime = sT
            self.endTime = eT
            local nowtime = getWorldTime()
            if nowtime >= sT  and nowtime < eT then
                self:reqData()
                return true
            end
        end
    end
    return false
end

-- 请求打开界面数据
function ThankfulGiftMgr:reqData()
    utils.requestServer( 'thanksforgift.data', nil, nil, function ( tbl )
        self.m_curData = tbl
        self:parseData()
        self:getRefreshViewEvent():emit(tbl)
	end )
end

function ThankfulGiftMgr:reqMultipleReward( multiple )
    utils.requestServer("thanksforgift.getReward",
    {{"multiple", CCInteger:create(multiple)}},nil,function ( tbl )
        local isSuccess = tbl.isSuccess
        if not string.isNilOrEmpty(isSuccess) then    
            CCCommonUtilsForLua:call("flyHint", "", "",getLang('50030066'))
            local rwdData = table.find(self.m_curData.reward_info, function(cur)
                return cur.multiple == multiple
            end)
            if not table.isNilOrEmpty(rwdData) then
                rwdData.rewardStatus = '2'
                self:getRefreshViewEvent():emit(self.m_curData)
            end
        end
    end)
end

function ThankfulGiftMgr:reqAnonymous( isAnonymous )
    utils.requestServer("thanksforgift.isAnonymous",
    {{"isAnonymous", CCInteger:create(isAnonymous)}},nil,function ( tbl )
        self.m_curData.isAnonymous = tbl.isAnonymous
        self:getRefreshViewEvent():emit(self.m_curData)
    end)
end

function ThankfulGiftMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) 
    and string.isNilOrEmpty(self.m_curData.reward_info) then
        return
    end
    local infoTbl = self.m_curData.reward_info
    table.sort(infoTbl, function(a, b)
        return atoi(a.multiple) < atoi(b.multiple)
    end)
    table.remove(infoTbl, 1)
end

function ThankfulGiftMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function ThankfulGiftMgr:getCurData()
    return self.m_curData
end

function ThankfulGiftMgr:getUeserGiftInfo()
    if table.isNilOrEmpty(self.m_curData) 
    and string.isNilOrEmpty(self.m_curData.userqlf_info) then
        return
    end
    local usrTbl = string.split(self.m_curData.userqlf_info,';')
    return usrTbl
end

function ThankfulGiftMgr:getMultipleRwdData()
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    return self.m_curData.reward_info
end

function ThankfulGiftMgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("ThankfulGift_face"))
    -- return true
end

function ThankfulGiftMgr:getRedDotCount()
    local lastMarkTime = cc.UserDefault:getInstance():getIntegerForKey("ThankfulGiftClickedMarkTime", 0)
    local timestamp = GlobalDataCtr.getTimeStamp()
    if lastMarkTime == 0 or timestamp > lastMarkTime then 
        return 1
    end
    return 0
    -- return 1
end

function ThankfulGiftMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

return ThankfulGiftMgr