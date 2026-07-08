--新服金币礼包 fhb 20190926
local GoldGiftController = class("GoldGiftController")
local _GoldGiftController = _GoldGiftController or nil

---------------------------------Command start------------------------------------
-- 获取界面数据
local integrateGoldGiftDataCmd = class("integrateGoldGiftDataCmd",LuaCommandBase)
function integrateGoldGiftDataCmd.create()
    local ret = integrateGoldGiftDataCmd.new()    
    ret:initWithName("goldbuyexchange.data")
    ret:send()
end

function integrateGoldGiftDataCmd:handleReceive(dict)
    --Dprint("integrateGoldGiftDataCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("integrateGoldGiftDataCmd:handle error+++")
        return tbl
    end
    --utils.dump(tbl, "integrateGoldGiftDataCmd:handleReceive+++ ")
    GoldGiftController.getInstance():ackData(tbl)
    return true
end

-- 获取礼包 
local integrateGoldGiftBuyGiftCmd = class("integrateGoldGiftBuyGiftCmd",LuaCommandBase)
function integrateGoldGiftBuyGiftCmd.create(giftId)
    local ret = integrateGoldGiftBuyGiftCmd.new()
    ret:initWithName("goldbuyexchange.buy")
    ret:putParam("exchangeId",CCString:create(giftId))
    ret:send()
end

function integrateGoldGiftBuyGiftCmd:handleReceive(dict)
    --Dprint("integrateGoldGiftBuyGiftCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("integrateGoldGiftBuyGiftCmd:handle error+++")
        return tbl
    end
    --utils.dump(tbl, "integrateGoldGiftBuyGiftCmd:handleReceive+++ ")
    createTableFlyReward(tbl.rewardArray)
    GoldGiftController.getInstance():ackBuyGiftData(tbl)
    return true
end
-- ---------------------------------Command end------------------------------------

function GoldGiftController.getInstance()
    if not _GoldGiftController then 
        _GoldGiftController = GoldGiftController.new() 
    end
    return _GoldGiftController
end

-- 新服金币礼包是否开启
function GoldGiftController:isOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("gold_buy_exchange") then 
        local obj = ActivityController:call("getActObj", "57440") 
        local nowtime = tonumber(GlobalData:call("getWorldTime"))
        if obj then
            --cclog("GoldGiftController obj is not nil")
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            --cclog("GoldGiftController:checkOpen will reqData %s,%s",sT,eT)
            if nowtime >= sT  and nowtime < eT and self:isResReady() then    
                --cclog("GoldGiftController:checkOpen will reqData")
                self:reqData()            
                return true                
            end
        end
    end
    return false
end

-- 请求打开界面数据
function GoldGiftController:reqData()
    integrateGoldGiftDataCmd.create()
end

-- 获取礼包购买返回信息
function GoldGiftController:ackData(giftTable)
    self.endTime = giftTable.endTime
    self.giftInfo = giftTable.exchangeArray

    if not self.rewardList then 
        self:reqRewards()
    end

    CCSafeNotificationCenter:postNotification("NewServer_Gold_Gift_refresh")
end

function GoldGiftController:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.giftInfo) do
        table.insert(rewardIdList,v.rewardId)
    end

    --dump(rewardIdList, "GoldGiftController:ackData")
    if rewardIdList and self:getRewardRequester() then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function GoldGiftController:getRewardRequester()
    local rewardRequster = self.m_rewardRequester
    if not rewardRequster then
        rewardRequster = utils.getReqMultiRewardImplClass():new()
        self.m_rewardRequester = rewardRequster

        rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
            self:onGetRewardDetailBack(data,fromType)
        end
    end
    return rewardRequster
end

function GoldGiftController:onGetRewardDetailBack(data,fromType)
    --utils.dump(data, "GoldGiftController:onGetRewardDetailBack", 10)
    self.rewardList = data
end

function GoldGiftController:getRewards( index )
    if self.rewardList then 
        return self.rewardList[index]
    else 
        return nil
    end
end

-- 获取购买信息
function GoldGiftController:reqBuyGiftData(giftId)
    --cclog("GoldGiftController:reqBuyGiftData(giftId=%s)",giftId)
    integrateGoldGiftBuyGiftCmd.create(giftId)
end

function GoldGiftController:ackBuyGiftData(tbl)
    self.reqData()
end

function GoldGiftController:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("newServerGoldGift_face"))
end

function GoldGiftController:getGiftInfo()
    return self.giftInfo
end

function GoldGiftController:getEndTime()
    return self.endTime
end

return GoldGiftController