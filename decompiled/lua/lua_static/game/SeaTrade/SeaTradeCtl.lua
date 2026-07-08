
--码头航海贸易 控制类
local SeaTradeCtl = class('SeaTradeCtl')

local _instance = nil
function SeaTradeCtl:getInstance()
    if not _instance then
        _instance = SeaTradeCtl.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function SeaTradeCtl:purge()
    _instance = nil
end

function SeaTradeCtl:ctor()
   self.data = {}
   self.SHIPSTATE = {
    LOCK = 0,--没解锁
    FREE = 1,--空闲中
    TRADE = 2,--贸易中
    REWARD = 3,--可领奖
    }
end
function SeaTradeCtl:getData()
    return  self.data
end
-- 加速配置表
function SeaTradeCtl:getSpeedUpGold(times)
   if not self.speedUpConfig then
        self.speedUpConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey('dock_trade_ship_speed_up')
        for k,v in pairs(xmlData) do
            self.speedUpConfig[tonumber(v.times)] = tonumber(v.gold)
        end
    end
    return self.speedUpConfig[times] or 0
end
--船只配置表
function SeaTradeCtl:getShipConfig(configId)
    if not self.shipConfig then
       self.shipConfig = {}
    end
    if  self.shipConfig[configId] then
        return self.shipConfig[configId] 
    end
    local xmlData =  CCCommonUtilsForLua:getGroupByKey('dock_trade_ship')
    local config = xmlData[configId]
    if config then
        local shipConfig  = {level = config.level,itemArr = {},itemCostTime = {},itemNum = {},canSpeed = config.no_speed ~= "1",shipType = config.shipType}
        local itemIdArr = string.split(config.itemId,"|")
        local itemTypeArr = string.split(config.itemType,"|")
        local itemCountArr = string.split(config.itemCount,"|")
        local costTimeArr = string.split(config.costTime,"|")
        for i,itemId in ipairs(itemIdArr) do
            table.insert(shipConfig.itemArr,{itemId = itemId,itemType = itemTypeArr[i],itemCount = itemCountArr[i],
            costTime = tonumber(costTimeArr[i])})
            shipConfig.itemCostTime[itemId] = tonumber(costTimeArr[i])
            shipConfig.itemNum[itemId] = tonumber(itemCountArr[i])
        end
        self.shipConfig[configId] = shipConfig
    end
    return self.shipConfig[configId] 
end
function SeaTradeCtl:getRewardList(shipInfo)
    local config = self:getShipConfig(shipInfo.configId)
    local arr = config.itemArr
    for i,v in ipairs(arr) do
        v.isSelect = shipInfo.itemId == v.itemId
    end
    return arr
end
--获得已解锁的船只
function SeaTradeCtl:getUnlockNum()
    local unclockNum = 0
    for i,v in ipairs(self.data.ships) do
        if v.state ~= self.SHIPSTATE.LOCK then
            unclockNum = unclockNum  + 1
        end
    end
    return  unclockNum
end

----------- 消息处理 -------------
function SeaTradeCtl:reqData()
    -- 主界面
    local params = nil 
    utils.requestServer('dockTrade.data', params, nil, function ( tbl )

         self.data = tbl
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
    end )
end 

function SeaTradeCtl:reqSelect(uuid, itemId,index)
    -- 选择奖励
    local params = {{"uuid", CCString:create(uuid)}, {"itemId", CCString:create(itemId)}}
    utils.requestServer('dockTrade.select', params, nil, function ( tbl )
        self:updateShip(tbl,index)
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
	end )
end

function SeaTradeCtl:reqSendShip(uuid,index)
    -- 派船出去
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('dockTrade.sendShip', params, nil, function ( tbl )
         self:updateShip(tbl,index)
         self:getEvent('MSG_SEATRADE_REFRESH'):emit()
	end )
end

function SeaTradeCtl:reqRecallShip(uuid,index)
    -- 召回船只
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('dockTrade.recallShip', params, nil, function ( tbl )
         self:updateShip(tbl,index)
         self:getEvent('MSG_SEATRADE_REFRESH'):emit()
	end )
end

function SeaTradeCtl:reqSpeedUp(uuid,index)
    -- 加速船只
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('dockTrade.speedUp', params, nil, function ( tbl )
        self:updateShip(tbl,index)
        if tbl.speedTimes then
            self.data.speedTimes = tbl.speedTimes
        end
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
	end )
end

function SeaTradeCtl:reqShipReward(uuid,index)
    -- 领取奖励
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('dockTrade.shipReward', params, nil, function ( tbl )
        self:updateShip(tbl,index)
        local rewardArray = {}
        self:mergeReward(tbl,rewardArray)
        createTableFlyReward(rewardArray)
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
    end )
end
--一键派遣
function SeaTradeCtl:reqOneKeySend()
    utils.requestServer('dockTrade.oneKeySendShip', {}, nil, function ( tbl )
         self:reqData()
	end )
end
--一键领取奖励
function SeaTradeCtl:reqOneKeyReward()
    utils.requestServer('dockTrade.oneKeyShipReward', {}, nil, function ( tbl )
         self:reqData()
        local rewardArray = {}
        for i,v in ipairs(tbl.array) do
            self:mergeReward(v,rewardArray)
        end
        createTableFlyReward(rewardArray)
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
    end )
end
function SeaTradeCtl:updateShip(v,index)
    if v.ship then
       if self.data.ships[index] then
          self.data.ships[index] = v.ship
       end
    end
end
function SeaTradeCtl:mergeReward(v,rewardArray)
    local t = {}
    t.type = "7" -- R_GOODS
    t.value = {}
    t.value.rewardAdd = v.goodsObj.addNum 
    t.value.itemId = v.goodsObj.itemId
    local cnt = getToolCount(v.goodsObj.itemId)
    t.value.count = tostring(cnt)
    table.insert(rewardArray, t)
end

----------- 消息处理end ----------
function SeaTradeCtl:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end
function SeaTradeCtl:isOpen( ... )
    --if DynamicResourceController2:call("checkDynamicResource", "SeaTrade_face") == false then return end
    if isFunOpenByKey("dock_trade") == false then return end
    return true
end
function SeaTradeCtl:showPopView()
    -- if  isCrossServerNow() then
    --     LuaController:flyHint("", "", getLang("610002"))
    --     return
    -- end
    local view = Drequire("game.SeaTrade.SeaTradeView"):create()
    PopupViewController:call("addPopupInView", view)
end
return SeaTradeCtl