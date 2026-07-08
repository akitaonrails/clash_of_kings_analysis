-- @Author:fenghaibin 
-- @Date: 2019-12-18
-- @Description: 每日好礼V2数据控制类

local DailyRechargeController = class("DailyRechargeController")
local _DailyRechargeController = _DailyRechargeController or nil
local RechargeShowType = "65"
---------------------------------Command start------------------------------------
local GetExchangeDataCmd = class("GetExchangeDataCmd",LuaCommandBase)
function GetExchangeDataCmd.create()
    local ret = GetExchangeDataCmd.new()    
    ret:initWithName("everydayexchange.data")
    ret:send()
end

function GetExchangeDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GetExchangeDataCmd:handle error+++")
        return tbl
    end
    DailyRechargeController.getInstance():ackData(tbl)
    return true
end

local GetFreeRewardCmd = class("GetFreeRewardCmd",LuaCommandBase)
function GetFreeRewardCmd.create()
    local ret = GetFreeRewardCmd.new()
    ret:initWithName("everydayexchange.reward")
    ret:send()
end

function GetFreeRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GetFreeRewardCmd:handle error+++")
        return tbl
    end
    createTableFlyReward(tbl.rewardArray)
    CCSafeNotificationCenter:postNotification("DailyRechargeFreeReward_refresh")
    return true
end
-- ---------------------------------Command end------------------------------------
function DailyRechargeController.ctor()
    return self
end

function DailyRechargeController.getInstance()
    if not _DailyRechargeController then 
        _DailyRechargeController = DailyRechargeController.new() 
    end
    return _DailyRechargeController
end

-- 每日好礼新页面是否开启
function DailyRechargeController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("every_day_exchange") then 
        if not self.isReqData then
            self:isResReady()
            self:reqData()
            self.isReqData = true
        end
        return true and (not CCCommonUtilsForLua:isFunOpenByKey("KPICenter"))
    end
    return false
end

function DailyRechargeController:checkOpenForKPICenter()
    if CCCommonUtilsForLua:isFunOpenByKey("every_day_exchange") then 
        if not self.isReqData then
            self:isResReady()
            self:reqData()
            self.isReqData = true
        end
        return true
    end
    return false
end

function DailyRechargeController:isCanCreateView()
    return true
end
-- 请求打开界面数据
function DailyRechargeController:reqData()
    GetExchangeDataCmd.create()
end

function DailyRechargeController:ackData(tbl)
    self.exchangeData = tbl
    if not self.rewardList then 
        self:reqRewards()
    else
        CCSafeNotificationCenter:postNotification("DailyRechargeView_refresh")
    end

    local ctlr = WelfareIntegrateMainController.getCtrlerByKey("integrateDailyRecharge")
    if ctlr and ctlr.postRedCount then 
        ctlr:postRedCount()
    end
end

function DailyRechargeController:reqRewards()
    local rewardIdList = self:getRewardIds()
    if rewardIdList then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function DailyRechargeController:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function DailyRechargeController:onGetRewardDetailBack(data,fromType)
    self.rewardList = data
    CCSafeNotificationCenter:postNotification("DailyRechargeView_refresh")
end

function DailyRechargeController:getRewardsById( id )
    if self.rewardList then 
        return table.find(self.rewardList,function ( cur )
            return cur.id == id
        end)
    else 
        return nil
    end
end

function DailyRechargeController:getFreeReward()
    return self:getRewardsById(self.exchangeData.freeReward)
end

function DailyRechargeController:getPayReward()
    return self:getRewardsById(self.exchangeData.payReward)
end

function DailyRechargeController:reqFreeReward()
    GetFreeRewardCmd.create()
end

function DailyRechargeController:getExchangeData()
    return self.exchangeData
end

function DailyRechargeController:getRewardIds( )
    if self.exchangeData then
        local rewards = string.split(self.exchangeData.commonExchangeIds, ";")
        table.insert(rewards, self.exchangeData.specialExchangeId)
        table.insert(rewards, self.exchangeData.payReward)
        table.insert(rewards, self.exchangeData.freeReward)
        return rewards
    end
    return nil
end

function DailyRechargeController:processData( )
    local exchangeList = {}
    if LiBaoController.getInstance():checkHasGoldItemByShowType(tostring(RechargeShowType)) then
        exchangeList = LiBaoController.getInstance():getCurLiBaoMapInLua(tostring(RechargeShowType))
    end

    local commonTbl = {}
    local textTbl = { "9200220", "9200221", "9200222", "351034" }
    local commonExchangeIds = string.split(self.exchangeData.commonExchangeIds, ";")
    for k,v in ipairs(commonExchangeIds) do
        local exchangeTbl = {}
        exchangeTbl.id = v
        exchangeTbl.popup = tostring(k*100)
        exchangeTbl.popup_end = tostring((k+1)*100-1)
        exchangeTbl.titleDialog = textTbl[k]
        table.insert(commonTbl, exchangeTbl)
    end
    local specialExchange = {id=self.exchangeData.specialExchangeId,popup="400", popup_end="499",titleDialog="9000025"}

    local findList = {}
    local function isLiBaoExisted( value )
        if #(exchangeList) < 1 then 
            return false 
        end
        return  table.find( exchangeList, function( cur )
                    return cur.id == value.id
                end)
    end
    self.isBuyAllCommon = true
    for k,v in pairs(commonTbl) do 
        local tmpCommon = isLiBaoExisted(v)
        if tmpCommon then 
            tmpCommon.canBuy = true
            self.isBuyAllCommon = false
            table.insert(findList, tmpCommon)
        else
            v.canBuy = false
            self.alreadyBuySomeone = true
            table.insert(findList, v)
        end
    end
    if not string.isNilOrEmpty(specialExchange.id) then
        local tmpSpecial = isLiBaoExisted(specialExchange)
        if tmpSpecial then
            if self.isBuyAllCommon then
                tmpSpecial.canBuy = true
            end
            table.insert(findList, tmpSpecial)
        elseif not tmpSpecial then
            specialExchange.canBuy = false
            table.insert(findList, specialExchange)
        end
    end

    table.sort(findList, function(a,b)
        return atoi(a.popup) < atoi(b.popup)
    end)
    return findList
end

function DailyRechargeController:getIsBuyAllCommon( )
    return self.isBuyAllCommon
end

function DailyRechargeController:getIsAlreadyBuySomeone( )
    return self.alreadyBuySomeone
end

function DailyRechargeController:getIsFreeRewarded( )
    return self.exchangeData.freeRewarded
end

function DailyRechargeController:getIsPayRewarded( )
    return self.exchangeData.payRewarded
end

function DailyRechargeController:isResReady( )
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("DailyRechargeV2_face"))
end

function DailyRechargeController:getBuyAllExchangeData( )
    -- body
    if table.isNilOrEmpty(self.exchangeData) then
        return
    end
    local exchangeId = self.exchangeData.oneClickBuyExchangeId
    if not string.isNilOrEmpty(exchangeId) then
        local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeId)
        return exchangeData
    end
end

return DailyRechargeController