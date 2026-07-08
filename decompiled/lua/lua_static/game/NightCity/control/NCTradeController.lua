-- @Author: yanwei
-- @Date: 2021-05-26 11:49:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-26 11:49:02
-- 码头贸易控制类
local NCTradeController = class('NCTradeController')

local _instance = nil
function NCTradeController:getInstance()
    if not _instance then
        _instance = NCTradeController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NCTradeController:purge()
    _instance = nil
end

function NCTradeController:ctor()
    -- 配置
    self.m_config_speed_up = nil
    self.m_tbl_count_level = {} --船只个数对应开放等级
    self.m_config_trade_item = nil
    -- 服务器数据
    self._dockData = nil
end

function NCTradeController:setBuildingKey(buildingKey)
    self.m_buildingKey = buildingKey
end

function NCTradeController:isOpen()
    -- 开关
    return isFunOpenByKey('night_city_dock')
end

-- 加速配置表
function NCTradeController:initSpeedUpConfig()
    if not self.m_config_speed_up then
        self.m_config_speed_up = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey('night_city_speed_up')
        for k,v in pairs(xmlData) do
            self.m_config_speed_up[v.times] = v
        end
    end
    return self.m_config_speed_up
end

function NCTradeController:getSpeedGoldByTimes(times)
    -- 根据加速次数获取需要的金币
    self:initSpeedUpConfig()
    times = tostring(times)
    local gold = 0
    if self.m_config_speed_up[times] then
        gold = tonumber(self.m_config_speed_up[times].gold) or 0
    end
    return gold
end

-- 贸易船只配置表
function NCTradeController:initTradeItemConfig()
    if not self.m_config_trade_item then
        self.m_config_trade_item = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey('night_city_trade_item')
        local maxCount = 0
        for k, v in pairs(xmlData) do
            local level = tonumber(v.level)
            self.m_config_trade_item[level] = v
            
            local shipCount = tonumber(v.shipCount)
            if not self.m_tbl_count_level[shipCount] then
                self.m_tbl_count_level[shipCount] = level
            end
            self.m_tbl_count_level[shipCount] = math.min(self.m_tbl_count_level[shipCount], level)
            maxCount = math.max(maxCount, shipCount)
        end
        local count = 0
        for i = 1, maxCount do
            self.m_tbl_count_level[i] = self.m_tbl_count_level[i] or count
            count = self.m_tbl_count_level[i]
        end
    end

    return self.m_config_trade_item
end

function NCTradeController:getTradeItemByLevel(level)
    -- 根据等级取船只的配置
    self:initTradeItemConfig()
    level = tonumber(level)
    return self.m_config_trade_item[level] or self.m_config_trade_item[#self.m_config_trade_item]
end

----------- 消息处理 -------------
function NCTradeController:reqData()
    -- 主界面
    local params = nil --{{"badgeUuid", CCString:create(badgeUuid)}}
    utils.requestServer('nightCityDock.data', params, nil, function ( tbl )
        self._dockData = tbl
        local ships = tbl.ships
        tbl.ships = {}
        for i,v in ipairs(ships) do
            tbl.ships[v.uuid] = v
            -- 选择奖励的
            self:mergeShipConfig(v)
        end
        tbl.shipList = ships
        NightCityController:getInstance():trigger(NightCityEvents.DockOnData, tbl)
	end )
end 

function NCTradeController:reqSelect(uuid, itemId)
    -- 选择奖励
    local params = {{"uuid", CCString:create(uuid)}, {"itemId", CCString:create(itemId)}}
    utils.requestServer('nightCityDock.select', params, nil, function ( tbl )
        local ship = tbl.ship
        self:mergeShipConfig(ship)
        self:mergeShipInfo(ship)
        NightCityController:getInstance():trigger(NightCityEvents.DockOnSelect, tbl)
	end )
end

function NCTradeController:reqSendShip(uuid, itemId)
    -- 派船出去
    local params = {{"uuid", CCString:create(uuid)}, {"itemId", CCString:create(itemId)}}
    utils.requestServer('nightCityDock.sendShip', params, nil, function ( tbl )
        local ship = tbl.ship
        self:mergeShipConfig(ship)
        self:mergeShipInfo(ship)
        NightCityController:getInstance():trigger(NightCityEvents.DockOnSendShip, tbl)
	end )
end

function NCTradeController:reqRecallShip(uuid)
    -- 召回船只
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('nightCityDock.recallShip', params, nil, function ( tbl )
        local ship = tbl.ship
        self:mergeShipConfig(ship)
        self:mergeShipInfo(ship)
        NightCityController:getInstance():trigger(NightCityEvents.DockOnRecallShip, tbl)
	end )
end

function NCTradeController:reqSpeedUp(uuid)
    -- 加速船只
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('nightCityDock.speedUp', params, nil, function ( tbl )
        local ship = tbl.ship
        self:mergeShipConfig(ship)
        self:mergeShipInfo(ship)
        local speedTimes = tbl.speedTimes
        if speedTimes then
            self._dockData.speedTimes = speedTimes
        end
        NightCityController:getInstance():trigger(NightCityEvents.DockOnSpeedUp, tbl)
	end )
end

function NCTradeController:reqShipReward(uuid)
    -- 领取奖励
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('nightCityDock.shipReward', params, nil, function ( tbl )
        local ship = tbl.ship
        self:mergeShipConfig(ship)
        self:mergeShipInfo(ship)
        -- local goodsObj = tbl.goodsObj
        -- goodsObj.rewardAdd = goodsObj.addNum
        -- local arr = {}
        -- table.insert(arr, {
        --     type = tostring(RewardTypeConfig.R_GOODS), 
        --     value = goodsObj
        -- })
        -- self:addRewards(arr)
        NightCityController:getInstance():trigger(NightCityEvents.DockOnShipReward, tbl)
	end )
end

--一键领取奖励
function NCTradeController:reqOneKeyReward()
    utils.requestServer('nightCityDock.shipAllReward', {}, nil, function ( tbl )
        self:reqData()
        local rewardArray = {}
        for i,v in ipairs(tbl.ships) do
            self:mergeShipConfig(v)
            self:mergeShipInfo(v)
        end
        createTableFlyReward(rewardArray)
        NightCityController:getInstance():trigger(NightCityEvents.DockOnOneKeyShipReward, tbl)
    end )
end

--一键派遣
function NCTradeController:reqOneKeySend()
    utils.requestServer('nightCityDock.sendAllShip', {}, nil, function ( tbl )
         self:reqData()
	end )
end

----------- 消息处理end ----------

function NCTradeController:mergeShipConfig(shipInfo)
    -- 选择奖励后 合并船的配置信息
    if table.isNilOrEmpty(shipInfo) then
        return
    end
    if not(shipInfo.state == '1' and (not string.isNilOrEmpty(shipInfo.itemId))) then
        return
    end
    local rewards = self:getSelRewardList(shipInfo)
    local shipConfig = nil
    for i,v in ipairs(rewards) do
        if v.itemId == shipInfo.itemId then
            shipConfig = v
            break
        end
    end
    if not shipConfig then
        -- 未找到
        shipInfo.itemId = ''
        return
    end
    shipInfo.itemId = shipConfig.itemId
    shipInfo.count = shipConfig.itemCount
    shipInfo.costTime = shipConfig.costTime
end

function NCTradeController:addRewards( goods )
	-- 飞奖励
    local rwdArr = luaToArray(goods)  
    PortActController:call("flyReward", rwdArr, false)
    local rwdInfo = RewardController:call("retReward", rwdArr)
    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
end

function NCTradeController:getDockData()
    -- 船只数据
    return self._dockData
end

function NCTradeController:getShipList()
    -- 船只列表
    if not self._dockData then
        return {}
    end
    local shipLimit = tonumber(self._dockData.shipLimit)
    local res = {}
    local ships = self._dockData.ships or {}
    for i,v in pairs(ships) do
        table.insert(res, v)
    end
    table.sort(res, function (a,b)
        if a.cTime~=b.cTime then
            return a.cTime<b.cTime
        end
        return a.uuid<b.uuid
    end)
    -- 未解锁的
    self:initTradeItemConfig()
    for i = #res+1, shipLimit do
        local level = self.m_tbl_count_level[i] or 0
        table.insert(res, {level = level, lock = true})
    end
    return res
end

function NCTradeController:getShipInfoByUuid(uuid)
    -- 获取船只信息
    if not self._dockData then
        return nil
    end
    local ships = self._dockData.ships or {}
    return ships[uuid]
end

function NCTradeController:mergeShipInfo(newInfo)
    -- 合并船只信息
    if not newInfo then
        return
    end
    local oldInfo = self:getShipInfoByUuid(newInfo.uuid)
    if oldInfo then
        for k,v in pairs(newInfo)do
            oldInfo[k] = v
        end
    end
end

function NCTradeController:getSelRewardList(shipInfo)
    -- 奖励选择列表
    if not self._dockData then
        return {}
    end
    local level = NCFunBuildController:getBuildLevel(self.m_buildingKey, true)
    local itemId = shipInfo.itemId
    local shipConfig = self:getTradeItemByLevel(level)
    -- 已经选择的
    local tabSel = {}
    local ships = self._dockData.ships or {}
    for i,v in pairs(ships) do
        if not string.isNilOrEmpty(v.itemId) then
            tabSel[v.itemId] = v
        end
    end

    local itemIds = shipConfig.itemId
    itemIds = string.split(itemIds, '|')
    local itemCounts = shipConfig.itemCount
    itemCounts = string.split(itemCounts, '|')
    local costTimes = shipConfig.costTime
    costTimes = string.split(costTimes, '|')
    local res = {}
    for i,v in ipairs(itemIds) do
        if tabSel[v] and v ~= itemId then
            -- 取消过滤
        end
        table.insert(res, {
            itemId = v, 
            itemCount = itemCounts[i],
            costTime = costTimes[i],
            sel = (itemId == v), -- 是否选中
        })
    end
    return res
end

function NCTradeController:getSpeedInfo()
    -- 获取加速信息
    local res = {
        speedTimes = 0, -- 今日已加速的次数
        speedLimit = 0, -- 每日最大加速次数
    }
    if not self._dockData then
        return res
    end
    res.speedTimes = tonumber(self._dockData.speedTimes)
    res.speedLimit = tonumber(self._dockData.speedLimit)
    return res
end

function NCTradeController:checkSpeedInfo(uuid)
    -- 检查加速相关
    local speedInfo = self:getSpeedInfo()
    if speedInfo.speedTimes>=speedInfo.speedLimit then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("52227013")) -- 52227013=今日已经到达加速最大次数
        return
    end
    local gold = self:getSpeedGoldByTimes(speedInfo.speedTimes+1)
    gold = tonumber(gold) or 0
    -- 判断金币数量
    local sumGold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
    if sumGold < gold then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100001"))  --E100001=金币不足
        YesNoDialog:call("gotoPayTips")
        return
    end
    --52226957=需要消耗{0}个{1}进行加速。 9461027=金币
    --52226956=提示
    local params = {
        title = getLang('52226956'),
        content = getLang("52226957", gold, getLang('9461027')),
        btns = {
            {
                callback = function ()
                    self:reqSpeedUp(uuid)
                end
            },
            {}
        }
    }
    local view = Drequire('game.NightCity.dockCity.NCTradeDialog'):create(params)
    PopupViewController:addPopupView(view)
end

function NCTradeController:checkBubbleState()
    -- 检查气泡 0没有状态 1待出发 2满载而归
    local state = 0
    if not self._dockData then
        return state
    end
    local ships = self._dockData.ships
    local nowTime = getTimeStamp()
    for k,v in pairs(ships) do
        local _state = v.state
        if _state == '3' then
            -- 可领奖
            return 2
        end
        if _state == '2' then
            -- 贸易中
            if tonumber(v.endTime)/1000 <= nowTime then
                return 2
            end
        end
        if _state == '1' then
            state = 1
        end
    end
    return state
end

return NCTradeController