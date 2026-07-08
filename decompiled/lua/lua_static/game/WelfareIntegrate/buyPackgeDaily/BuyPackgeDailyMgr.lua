-- @Author:fenghaibin 
-- @Date: 2019-12-25
-- @Description: 日进斗金信息控制类

local BuyPackgeDailyMgr = class("BuyPackgeDailyMgr")
local _BuyPackgeDailyMgr = {}

---------------------------------Command start------------------------------------
-- 获取界面数据
local GetDataInfoCmd = class("GetDataInfoCmd",LuaCommandBase)
function GetDataInfoCmd.create(_actID)
    local ret = GetDataInfoCmd.new()
    ret.m_actID = _actID
    ret:initWithName("cheapexchangechain.data")
    ret:putParam("actID", CCString:create(_actID))
    ret:send()
end

function GetDataInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GetDataInfoCmd:handle error+++")
        return tbl
    end
    BuyPackgeDailyMgr.getInstance(self.m_actID):ackData(tbl)
    return true
end

-- 领取免费礼品 
local ReqFreeGiftCmd = class("ReqFreeGiftCmd",LuaCommandBase)
function ReqFreeGiftCmd.create(_actID)
    local ret = ReqFreeGiftCmd.new()
    ret.m_actID = _actID
    ret:initWithName("cheapexchangechain.daily_reward")
    ret:send()
end

function ReqFreeGiftCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ReqFreeGiftCmd:handle error+++")
        return tbl
    end
    createTableFlyReward(tbl.rewardArray)
    BuyPackgeDailyMgr.getInstance(self.m_actID):ackFreeGiftData(tbl)
    return true
end
-- ---------------------------------Command end------------------------------------
function BuyPackgeDailyMgr.getInstance(actId)
    if _BuyPackgeDailyMgr[actId] == nil then 
        _BuyPackgeDailyMgr[actId] = BuyPackgeDailyMgr.new(actId) 
        guiCommonGlobal.controllerAutoPurge(_BuyPackgeDailyMgr[actId])
    end
    return _BuyPackgeDailyMgr[actId]
end

function BuyPackgeDailyMgr:ctor(actId)
    self.m_actID = actId
end

function BuyPackgeDailyMgr:purge()
    self.m_data = nil
end

-- 活动是否开启
function BuyPackgeDailyMgr:isOpen()
    local tbl = {
        ["57486"] = "cheap_exchange_chain",
        ["57670"] = "new_server_cheap_exchange_chain"
    }
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey(tbl[self.m_actID]) and self:isResReady() then 
        local obj = ActivityController:call("getActObj", self.m_actID) 
        local nowtime = getWorldTime()
        if obj then
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            self.endTime = eT
            if nowtime >= sT  and nowtime < eT then
                if table.isNilOrEmpty(self.m_data) then
                    self:reqData()
                end
                return true
            end
        end
    end
    return false
end

function BuyPackgeDailyMgr:getRefreshRandomEvent()
    local refrehRandomEvent = self.m_refrehRandomEvent
    if not refrehRandomEvent then
        refrehRandomEvent = utils.getEventClass():create()
        self.m_refrehRandomEvent = refrehRandomEvent
    end
    return refrehRandomEvent
end

-- 请求打开界面数据
function BuyPackgeDailyMgr:reqData()
    GetDataInfoCmd.create(self.m_actID)
end

function BuyPackgeDailyMgr:reqRandomData()
    utils.requestServer( 'cheapexchangechain.random', nil, nil, function ( tbl )
        self.m_exchangeReward = self.m_exchangeReward or {}
        local itemId = self.m_data.randomItem
        self.m_exchangeReward[itemId] = tbl.result
        self.m_data.isRandom = '0'
        self:getRefreshRandomEvent():emit(self.m_data)
        self.m_data.randomItem = tbl.nextItem
	end )
end

-- 获取礼包购买返回信息
function BuyPackgeDailyMgr:ackData(tbl)
    self.m_data = tbl
    local exchangeReward = self.m_data.exchangeReward
    if not string.isNilOrEmpty(exchangeReward) then
        local rwdData = string.splitNSep(exchangeReward, "|;")
        self.m_exchangeReward = {}
        for k,v in ipairs(rwdData) do
            local itemId = v[1]
            local itemNum = v[2]
            self.m_exchangeReward[itemId] = itemNum
        end
    end
    CCSafeNotificationCenter:postNotification("BuyPackgeDailyLayer_refresh")
end

function BuyPackgeDailyMgr:reqFreeGift( )
    ReqFreeGiftCmd.create(self.m_actID)
end

function BuyPackgeDailyMgr:ackFreeGiftData(tbl)
    if table.isNilOrEmpty(tbl) then
        return
    end
    self.m_data.nextFreeTime = tbl.nextFreeTime
end

function BuyPackgeDailyMgr:isResReady()
    CCLoadSprite:call("loadDynamicResourceByName", string.format("FormationBuy_face"))
    CCLoadSprite:call("loadDynamicResourceByName", string.format("godGift_face"))
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("BuyPackgeDaily_face"))
end

function BuyPackgeDailyMgr:getExchangeDataByLevel(level)
    return table.find( self.m_data.configArray, function( cur )
        return cur.level == level
    end )
end

function BuyPackgeDailyMgr:initLocalData()
    self.localDatas = CCCommonUtilsForLua:getGroupByKey("cheap_exchange_chain")
end

function BuyPackgeDailyMgr:getLocalDataByLevel( paramlevel )
    return table.find( self.localDatas, function ( cur )
        return cur.level == paramlevel
    end )
end

function BuyPackgeDailyMgr:isCanGetFreeRwd()
    if self.m_data then
        local nowtime = tonumber(getTimeStamp())
        local nextFreeTime = tonumber(self.m_data.nextFreeTime) / 1000
        return nowtime > nextFreeTime and true or false
    end
    return false
end

function BuyPackgeDailyMgr:isFirstTimeEnter()
    local myUid = GlobalDataCtr.getUuid()
    local lastMarkTime = cc.UserDefault:getInstance():getIntegerForKey("BuyPackgeDaily"..myUid, 0)
    local timestamp = GlobalDataCtr.getTimeStamp()
    if lastMarkTime == 0 or timestamp > lastMarkTime then 
        return true
    end
    return false
end

return BuyPackgeDailyMgr