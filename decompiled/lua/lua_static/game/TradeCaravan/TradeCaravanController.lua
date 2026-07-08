local TradeCaravanController = class("TradeCaravanController")

local car_texture_config = {
    {
        people = "TradeCaravan_yabiao_manbg_04.png",
        icon = "TradeCaravan_yabiao_icon_lv.png",
        bg1 = "TradeCaravan_yabiao_bg_003.png",
        bg2 = "TradeCaravan_yabiao_bg_lv001.png",
        bg3 = "TradeCaravan_yabiao_bg_03.png",
        bg4 = "TradeCaravan_yabiao_bg_lv.png",
        spar_name = "53109937",
        caravan_name = "53109941",
    },
    {
        people = "TradeCaravan_yabiao_manbg_03.png",
        icon = "TradeCaravan_yabiao_icon_lan.png",
        bg1 = "TradeCaravan_yabiao_bg_004.png",
        bg2 = "TradeCaravan_yabiao_bg_lan001.png",
        bg3 = "TradeCaravan_yabiao_bg_04.png",
        bg4 = "TradeCaravan_yabiao_bg_lan.png",
        spar_name = "53109938",
        caravan_name = "53109942",
    },
    {
        people = "TradeCaravan_yabiao_manbg_02.png",
        icon = "TradeCaravan_yabiao_icon_zi.png",
        bg1 = "TradeCaravan_yabiao_bg_002.png",
        bg2 = "TradeCaravan_yabiao_bg_zi001.png",
        bg3 = "TradeCaravan_yabiao_bg_02.png",
        bg4 = "TradeCaravan_yabiao_bg_zi.png",
        spar_name = "53109939",
        caravan_name = "53109943",
    },
    {
        people = "TradeCaravan_yabiao_manbg_01.png",
        icon = "TradeCaravan_yabiao_icon_cheng.png",
        bg1 = "TradeCaravan_yabiao_bg_001.png",
        bg2 = "TradeCaravan_yabiao_bg_jin001.png",
        bg3 = "TradeCaravan_yabiao_bg_01.png",
        bg4 = "TradeCaravan_yabiao_bg_jin.png",
        spar_name = "53109940",
        caravan_name = "53109944",
    }
}
local car_color = {
    cc.c3b(0, 194, 41),
    cc.c3b(0, 132, 255),
    cc.c3b(144, 0, 255),
    cc.c3b(255, 132, 0),
}
local CELL_HEIGHT = 59

--c++ 每帧20个队列形象和行军线保护
--lua 暂时每帧10个看看压力
local MarchAddPerFrame = 10

local TradeCaravanInstance = nil

function TradeCaravanController.getInstance()
	if TradeCaravanInstance == nil then
		TradeCaravanInstance = TradeCaravanController.new()
	end
	return TradeCaravanInstance
end

function TradeCaravanController:ctor()
    self.activityId = "57752"
    --功能开关
    self.funSwitch = false
    -- 刷新时间
    self.m_refreshTime = -1
    -- 登录后是否初始化
    self.m_isInit = false
    --行军信息
    self.marchInfos = {}
    --移除队列数据
    self.removeUuids = {}
    --移除队列UI
    self.removeQids = {}
    --跟踪队列ID
    self.followMarchId = ""
    --将要打开的队列详情
    self.willShowMarchId = ""
    --
    self.m_otherServerIsHide = false
    --
    self.m_reqGetActivityData = false
    -- 攻击失败时间
    self.m_attackFailed = {}
    -- 镖车位置记录
    self:loadPosIndex()
    --监听消息
    registerScriptObserver(self, self.createQueueUI, "TRADECARAVAN_BASEQUEUE_UI")
    registerScriptObserver(self, self.removeOthers, "TRADECARAVAN_COMMERCIAL_PURGE")
    registerScriptObserver(self, self.clearAllMarch, "TRADECARAVAN_COMMERCIAL_CLEAR")
    registerScriptObserver(self, self.clickMap, "TRADECARAVAN_COMMERCIAL_CLICKMAP")
    registerScriptObserver(self, self.attack, "TRADECARAVAN_ATTACK")
    registerScriptObserver(self, self.miniMap, "TRADECARAVAN_MINIMAP")
    self:schedule()
end

function TradeCaravanController:purge()
    self:unSchedule()
    self.marchInfos = {}
    unregisterScriptObserver(self, "TRADECARAVAN_BASEQUEUE_UI")
    unregisterScriptObserver(self, "TRADECARAVAN_COMMERCIAL_PURGE")
    unregisterScriptObserver(self, "TRADECARAVAN_COMMERCIAL_CLEAR")
    unregisterScriptObserver(self, "TRADECARAVAN_COMMERCIAL_CLICKMAP")
    unregisterScriptObserver(self, "TRADECARAVAN_ATTACK")
    unregisterScriptObserver(self, "TRADECARAVAN_MINIMAP")
    TradeCaravanInstance = nil
end

-- 镖车队列相关 ------------------------------------------

function TradeCaravanController:initQueue(data)
    if data.runningCaravans then
        for _, data in ipairs(data.runningCaravans) do
            self:addEscortQueue(data)
        end
    end
end

function TradeCaravanController:update(dt)
    if not self.funSwitch then return end

    local initWorld = WorldController:call("getInstance"):getProperty("initWorld")
    local selfServer = GlobalData:call("getPlayerInfo"):call("isInSelfServer")
    local now = WorldController:call("getTime")
    local addNum = 0

    for uuid, model in pairs(self.marchInfos) do
        if initWorld and selfServer and addNum < MarchAddPerFrame and model:update(now, dt, self.followMarchId) then
            addNum = addNum + 1
        end

        if initWorld and self.willShowMarchId == model.uuid then
            self:showTroopInfo(model.uuid)
            self.willShowMarchId = ""
        end

        local rmUuid, rmQid = model:checkOverTime(dt)
        if rmUuid then
            table.insert(self.removeUuids, rmUuid) 
        end

        if rmQid then 
            table.insert(self.removeQids, rmQid)
        end
    end

    for _, uuid in ipairs(self.removeUuids) do
        self.marchInfos[uuid] = nil
    end
    self.removeUuids = {}
    if #self.removeQids > 0 then
        --移除UI队列
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_REMOVE)
    end
end

function TradeCaravanController:addEscortQueue(data)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local mineUid = playerInfo:getProperty("uid")
    local selfAllianceId = playerInfo:call("getAllianceId")

    local marchInfo = self.marchInfos[data.uuid]
    if not marchInfo then
        marchInfo = Drequire("game.TradeCaravan.TradeCaravanNormalQueueModel").new()
    end
    marchInfo:parse(data)
    --标记镖车
    marchInfo:setDarts()
    local rmQid = marchInfo:setOwnerType(mineUid, selfAllianceId)
    self.marchInfos[marchInfo.uuid] = marchInfo

    if marchInfo.ownerType == PlayerType.PlayerSelf then
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_ADD)
    end
    
    if rmQid then
        table.insert(self.removeQids, rmQid)
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_REMOVE)
    end
end

-- --删除不是自己类型的行军信息
function TradeCaravanController:removeOthers()
    self.followMarchId = ""

    local removeT = {}
    for uuid, marchInfo in pairs(self.marchInfos) do
        if marchInfo.ownerType ~= PlayerType.PlayerSelf then
            table.insert(removeT, uuid)
        end
    end

    for _, uuid in ipairs(removeT) do
        if self.marchInfos[uuid] then
            self.marchInfos[uuid]:clearMarch()
            self.marchInfos[uuid] = nil
        end
    end
end

function TradeCaravanController:clearAllMarch()
    for uuid, marchInfo in pairs(self.marchInfos) do
        if marchInfo.ownerType == PlayerType.PlayerSelf then
            table.insert(self.removeQids, marchInfo.marchQid)
        end
    end
    self.marchInfos = {}
end

function TradeCaravanController:schedule()
    local function update(dt) self:update(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
end

function TradeCaravanController:unSchedule()
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end

-- 镖车队列ui相关 ------------------------------------------

local function sortByTag(m1, m2)
    if m1 and m2 then
        return m1.marchTag < m2.marchTag
    else
        return false
    end
end

-- --队列显示在主UI
function TradeCaravanController:createQueueUI(recipient)
    if recipient then
        local queueNode = recipient:objectForKey("node")

        for _, marchQid in ipairs(self.removeQids) do
            queueNode:removeChildByTag(marchQid)
        end

        if #self.removeQids > 0 then self.removeQids = {} end

        local queueCount = 0
        local tmpY = 0
        local isExpansion = recipient:objectForKey("isExpansion"):getValue()
        local showMarch = {}
        for uuid, marchInfo in pairs(self.marchInfos) do
            if marchInfo.ownerType == PlayerType.PlayerSelf then
                table.insert(showMarch, marchInfo)
            end
        end
        
        --预防UI队列上下跳动
        table.sort(showMarch, sortByTag)

        local temp_queueCount = recipient:objectForKey("queueCount")
        if temp_queueCount then
            queueCount = atoi(temp_queueCount:getCString())
            tmpY = tmpY - CELL_HEIGHT * queueCount
        end

        for _, marchInfo in ipairs(showMarch) do
            local cell = queueNode:getChildByTag(marchInfo.marchQid)
            if not cell then
                cell = Drequire("game.TradeCaravan.TradeCaravanQueueCell"):create(marchInfo.uuid)
                queueNode:addChild(cell)
            end
            cell:setPositionY(tmpY)
            cell:setTag(marchInfo.marchQid)
            tmpY = tmpY - CELL_HEIGHT
            queueCount = queueCount + 1
            if isExpansion and queueCount > 2 then
                cell:setVisible(false)
            else
                cell:setVisible(true)
            end
        end
        
        recipient:setObject(CCString:create(tostring(queueCount)), "queueCount")
    end
end

function TradeCaravanController:showTroopInfo(uuid)
    local marchInfo = self.marchInfos[uuid]
    if marchInfo then
        local view = Drequire("game.TradeCaravan.TCTroopInfoView"):create(uuid)
        PopupViewController:addPopupView(view)
    end
end

--地图点击判断是否点到队列
function TradeCaravanController:clickMap(param)
    local p = dictToLuaTable(param)
    local pt = ccp(atoi(p.x), atoi(p.y))

    local findUuid = ""
    for uuid, model in pairs(self.marchInfos) do
        if model:isClickOnSelf(pt) then
            self:showTroopInfo(uuid)
            self.followMarchId = uuid
            findUuid = uuid
            break
        end
    end    

    if findUuid ~= "" then
        param:setObject(CCString:create(uuid), "uuid")
    end
end

function TradeCaravanController:showMapView(data, isSelf)
    if isSelf then
        self:showDetailCarView(data, isSelf)
        return
    end
    local cView = Drequire("game.TradeCaravan.TradeCaravanMapCarView"):create(data, isSelf)
    PopupViewController:addPopupView(cView)
end

function TradeCaravanController:showDetailCarView(data, isSelf)
    local view = Drequire("game.TradeCaravan.TradeCaravanDetailCarView"):create(data, isSelf)
    PopupViewController:addPopupInView(view)
end

-- 镖车出发和攻击相关 ------------------------------------------

function TradeCaravanController:getActivityIndex()
    return "21231133555"
end

function TradeCaravanController:showRacingChangeSoldier(uuid, activity_index, excludeData)
    local view = Drequire("game.CommonPopup.BattleView"):createViewForTradeCaravan(-175, uuid, activity_index, excludeData) 
    if view ~= nil then
        PopupViewController:call("addPopupInView", view)
    end
end

function TradeCaravanController:receive(uuid, activity_index)
    local data = self:getCaravanTroopData(uuid, activity_index)
    if data == nil then
        return
    end

    local cmdData = {}
    cmdData.uuid = uuid
    cmdData.petDragonUid = data.formatDragonUUid
    cmdData.generalId = data.formatHeroId
    cmdData.soldiers = data.soldiers
    cmdData.aormationId = data.formatAormation
    cmdData.battleBookUuid = data.battleBookUuid
    cmdData.troopPower = data.troopPower
    if sizen(data.soldiers) == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105112"))
        return 
    end
    
    require("game.TradeCaravan.TradeCaravanCommands"):receive(cmdData)
end

function TradeCaravanController:attackCaravan(uuid)
    local view = Drequire("game.CommonPopup.BattleView"):createViewForTradeCaravanAttack(-176, uuid, {isAllSelect = true}) 
    if view ~= nil then
        PopupViewController:call("addPopupInView", view)
    end
end

function TradeCaravanController:attack(dict)
    local data = dictToLuaTable(dict)

    -- if self:isAttackCD(data.id) then
    --     -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("105113"))
    --     return
    -- end

    local cmdData = {}
    cmdData.uuid = data.id
    cmdData.petDragonUid = data.petDragonUid
    cmdData.generalId = data.generalId
    cmdData.soldiers = data.soldiers
    cmdData.aormationId = data.aormationId
    cmdData.battleBookUuid = data.battleBookUuid
    if sizen(data.soldiers) == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105112"))
        return 
    end

    require("game.TradeCaravan.TradeCaravanCommands"):attack(cmdData)
end

-- 获取配置 -----------------------------------------------------

function TradeCaravanController:getBuildInfoByPos(pos)
    local str = string.format("%d,%d", pos.x, pos.y)
    local convoy_build = luaXmlController:getGroupByKey("luaxml_convoy_build")
    if convoy_build then
        for _, value in pairs(convoy_build) do
            if value.pos == str then
                return value
            end
        end
    end
    return nil
end

function TradeCaravanController:getCaravanTextureConfig()
    return car_texture_config
end

function TradeCaravanController:getResourceIndex()
    if self.m_resourceIndex then
        return self.m_resourceIndex
    end
    -- local cart_resource_index = self:getSetConfigByName("cart_resource_index")
    -- if cart_resource_index then
    --     self.m_resourceIndex = {}
    --     local array = string.split(cart_resource_index.k1,";")
    --     for index, value in ipairs(array) do
    --         table.insert(self.m_resourceIndex, atoi(value))
    --     end
    --     local temp = {}
    --     for index, value in ipairs(self.m_resourceIndex) do
    --         table.insert(temp, car_texture_config[value])
    --     end
    --     car_texture_config = temp
    --     return self.m_resourceInde
    -- end
    local index = 1
    local temp = {}
    for index, value in ipairs(car_texture_config) do
         table.insert(temp, index)
         index = index + 1
    end
    self.m_resourceInde = temp
    return temp
end

function TradeCaravanController:getSetConfigByName(name)
    local config = luaXmlController:getGroupByKey("luaxml_convoy_setting")
    for key, value in pairs(config) do
        if value.name == name then
            return value
        end
    end
end

function TradeCaravanController:getRefreshData(index)
    if not self.m_refeshData then
        local data = self:getSetConfigByName("convoy_cart_refresh_item")
        self.m_refeshData = {}
        local array = string.split(data.k1, "|")
        for _, value in ipairs(array) do
            if value ~= "" then
                local item = string.split(value, ":")
                table.insert(self.m_refeshData, {id = atoi(item[1]), count = item[2]})
            end
        end
    end
    local new_index = math.min(index, #self.m_refeshData)
    return self.m_refeshData[new_index]
end

function TradeCaravanController:getMarchNeedTime(id)
    local points = self:getRoutePoints(id)
    local distance = 0
    for i=1,#points-1 do
        distance = distance + cc.pGetDistance(points[i+1], points[i])
    end
    local speedData = self:getCaravanSpeedData()
    local time = math.ceil(distance / speedData.speed + speedData.time)
    -- local time = distance / speedData.speed + speedData.time * 60
    return time * 1000
end

function TradeCaravanController:getCaravanSpeedData()
    if self.m_caravanSpeedData ~= nil then
        return self.m_caravanSpeedData
    end
    local convoy_march_speed = self:getSetConfigByName("convoy_march_speed")
    local march_to_build = self:getSetConfigByName("march_to_build")
    self.m_caravanSpeedData = {}
    self.m_caravanSpeedData.speed = atoi(convoy_march_speed.k1)
    self.m_caravanSpeedData.time = atoi(march_to_build.k1)
    return self.m_caravanSpeedData
end

function TradeCaravanController:getRoutePoints(id)
    local convoy_route = luaXmlController:getGroupByKey("luaxml_convoy_route")
    local route_build = string.split(convoy_route[id].route_build,";")
    local convoy_build = luaXmlController:getGroupByKey("luaxml_convoy_build")
    local points = {}
    for _, value in ipairs(route_build) do
        local pos = string.split(convoy_build[value].pos,",")
        local point = cc.p(pos[1], pos[2])
        table.insert(points, point)
    end
    return points
end

function TradeCaravanController:getFaqK1()
    if self.m_faqK1 then
        return self.m_faqK1
    end
    local config = self:getSetConfigByName("faq")
    self.m_faqK1 = string.split(config.k1, "|")
    return self.m_faqK1
end

function TradeCaravanController:getCaravanRefreshInfo()
    if self.m_prob then
        return self.m_prob
    end
    local config = self:getSetConfigByName("convoy_cart_refresh")
    local count = atoi(self:getSetConfigByName("convoy_cart_refresh_same").k1)
    local array = {}
    for i=1,count do
        table.insert(array, config["k" .. i])
    end
    local array2 = {}
    for index, value in ipairs(array) do
        local temp_array = string.split(value, "|")
        local total = 0
        for index2, value2 in ipairs(temp_array) do
            local temp_value = string.split(value2, ";")
            total = total + atoi(temp_value[2])
        end
        local prob = {}
        for index2, value2 in ipairs(temp_array) do
            local temp_value = string.split(value2, ";")
            prob[temp_value[1]] = atoi(temp_value[2]) / total
        end
        table.insert(array2, prob)
    end
    -- if array2[#array2]["4"] and array2[#array2]["4"] ~= 1 then
    --      local lastProb = {}
    --     lastProb["4"] = 1
    --     table.insert(array2, lastProb)
    -- end
    self.m_prob = array2
    return self.m_prob
end

function TradeCaravanController:getRobRatio()
    if self.m_robRatio ~= nil then
        return self.m_robRatio
    end
    local config = self:getSetConfigByName("rob_ratio")
    self.m_robRatio = atoi(config.k1) / 100
    return self.m_robRatio
end

function TradeCaravanController:getCaravanConfigById(id)
    local config = luaXmlController:getGroupByKey("luaxml_convoy_cart_info")
    return config[id]
end

function TradeCaravanController:getMaxConvoyCount()
    if self.m_maxConvoyCount ~= nil then
        return self.m_maxConvoyCount
    end
    local config = self:getSetConfigByName("convoy_times")
    if not config then
        return 0
    end
    self.m_maxConvoyCount = atoi(config.k1)
    return self.m_maxConvoyCount
end

function TradeCaravanController:getMaxRobCount()
    if self.m_maxRobCount ~= nil then
        return self.m_maxRobCount
    end
    local config = self:getSetConfigByName("rob_times")
    self.m_maxRobCount = atoi(config.k1)
    return self.m_maxRobCount
end

function TradeCaravanController:getRobCartTimes()
    if self.m_robCartTimes ~= nil then
        return self.m_robCartTimes
    end
    local config = self:getSetConfigByName("rob_cart_times")
    if not config then
        return 0
    end
    self.m_robCartTimes = atoi(config.k1)
    return self.m_robCartTimes
end

function TradeCaravanController:getRobSameCartCd()
    if self.m_robSameCartCd ~= nil then
        return self.m_robSameCartCd
    end
    local config = self:getSetConfigByName("rob_same_cart_cd")
    if not config then
        return 0
    end
    self.m_robSameCartCd = atoi(config.k1)
    return self.m_robSameCartCd
end

-- 设置数据 -----------------------------------------------------

function TradeCaravanController:updateCaravanData(data, newData)
    if newData.robbedGridIdx then
        data.robbedGridIdx = newData.robbedGridIdx
    end
    if newData.interceptedTimes then
        data.interceptedTimes = newData.interceptedTimes
    end
    if newData.attackedMe then
        data.attackedMe = newData.attackedMe
    end
    if newData.invalid then
        data.invalid = newData.invalid
        return
    end
end

function TradeCaravanController:updateCaravanDetail(tbl)
    local array = tbl.data.caravans
    for index, value in ipairs(array) do
        if self.m_selfCarData then
            for index2, value2 in ipairs(self.m_selfCarData) do
                if value2.uuid == value.uuid then
                    self:updateCaravanData(value2, value)
                end
            end
        end

        local removeCar = {}
        if self.m_targets then
            for index2, value2 in ipairs(self.m_targets) do
                if value2.uuid == value.uuid then
                    if self:updateCaravanData(value2.data, value) then
                        table.insert(removeCar, index2)
                    end
                end
            end
        end

        for index, value in ipairs(removeCar) do
            self.m_targets[value].uuid = "-1"
            self.m_targets[value].data = nil
        end
        if #removeCar > 0 then
            CCSafeNotificationCenter:postNotification("TradeCaravanView_resetTargetList")
        end
    end
end

function TradeCaravanController:setSuccessRecord(array)
    self.m_currentSuccessRecord = array
end

function TradeCaravanController:getSuccessRecord()
    return self.m_currentSuccessRecord
end

function TradeCaravanController:setCaravanRobHistory(array)
    self.m_currentRobHistory = array
end

function TradeCaravanController:getCaravanRobHistory()
    return self.m_currentRobHistory
end

function TradeCaravanController:setUserRobHistory(data)
    self.m_userRobHistory = data
end

function TradeCaravanController:getUserRobHistory()
    return self.m_userRobHistory
end

function TradeCaravanController:setRunningCarData(tbl)
    local uuid = tbl.data.uuid
    for index, value in ipairs(self.m_selfCarData) do
        if value.uuid == uuid then
            for key, value in pairs(tbl.data) do
                self.m_selfCarData[index][key] = value
            end
            break
        end
    end
    self.m_convoyData.escortTimes = atoi(self.m_convoyData.escortTimes) + 1
    CCSafeNotificationCenter:postNotification("TradeCaravanView_refreshSelfCar")
end

function TradeCaravanController:setTradeCaravanReward(tbl)
    self:removeSelfCarDataByUUid(tbl.infoDic.uuid, true)

    self.m_arrivalRewardData = tbl.data
    local rewards = tbl.data.rewards
    local array = {}
    local array2 = {}
    for key, value in ipairs(rewards) do
        if value.itemId then
            local temp = {
                type = "7",
                value = value,
            }
            local newItem = clone(temp)
            newItem.value.count = value.rewardAdd
            table.insert(array2, newItem)
            table.insert(array, temp)
        else
            local newItem = clone(value)
            newItem.value.count = value.value.rewardAdd
            table.insert(array2, newItem)
            table.insert(array, value)                                                                                                                                                                                                                                                                                                                           
        end
    end
    self.m_arrivalRewardData.rewards = array2

    createTableFlyReward(array)
end

function TradeCaravanController:getTradeCaravanReward()
    return self.m_arrivalRewardData
end

function TradeCaravanController:setActivityData(tbl)
    if tbl and tbl.data then
        self.m_activityData = tbl.data
        self:postRefreshPreTipView(tbl.data)
    end
end

function TradeCaravanController:refreshActivityData(tbl)
    if tbl and tbl.data then
        for key, value in pairs(tbl.data) do
            self.m_activityData[key] = value
        end
        self:postRefreshPreTipView(tbl.data)
    end
end

function TradeCaravanController:getActivityData()
    return self.m_activityData
end

function TradeCaravanController:postRefreshPreTipView(data)
    local dict = CCDictionary:create()
    if data.compensateRewardTimes then
        dict:setObject(CCString:create(data.compensateRewardTimes), "subGetTimes")
    end
    if data.lastCompensateRewardTime then
        local time = atoi(data.lastCompensateRewardTime) + atoi(data.compensateRewardCd) * 60 * 60 * 1000
        dict:setObject(CCString:create(time), "subRewardTime")
    end
    CCSafeNotificationCenter:postNotification("TradeCaravanView_refreshPreTipView", dict)
end

function TradeCaravanController:setConvoyData(tbl)
    if tbl and tbl.convoyData then
        self.m_convoyData = tbl.convoyData
        self.m_selfCarData = {}
        if self.m_convoyData.runningCaravans then
            for index, value in ipairs(self.m_convoyData.runningCaravans) do
                table.insert(self.m_selfCarData, value)
            end
        end
        if self.m_convoyData.readyCaravans then
            for index, value in ipairs(self.m_convoyData.readyCaravans) do
                table.insert(self.m_selfCarData, value)
            end
        end
        self:refreshRewardData(self.m_selfCarData)

        local count = #self.m_selfCarData
        for index, value in ipairs(self.m_selfCarData) do
            for index2, value2 in ipairs(self.m_carPos.array) do
                if value2 == value.uuid then
                    count = count - 1
                end
            end
        end
        if count > 0 then
            local array = {"-1", "-1"}
            for i=1,2 do
                value = self.m_selfCarData[i]
                if value then
                    array[i] = value.uuid
                end
            end
            self.m_carPos.array = array
            self:savePosIndex()
        end
    end
end

function TradeCaravanController:getSelfCarData(index)
    if self.m_selfCarData then
        local uid = self.m_carPos.array[index]
        if uid == "-1" then
            return nil
        end
        for index, value in ipairs(self.m_selfCarData) do
            if value.uuid == uid then
                return value
            end
        end
    end
end

function TradeCaravanController:getSelfCarDataByUUid(uuid)
    if not self.m_selfCarData then
       return
    end
    for index, value in ipairs(self.m_selfCarData) do
        if value.uuid == uuid then
            return value
        end
    end
end

function TradeCaravanController:refreshRewardData(array)
    local temp_map = {}
    for index, value in ipairs(array) do
        for i=1,3 do
            if not temp_map[value["reward" .. i]] then
                temp_map[value["reward" .. i]] = 1
            end
        end
    end

    local rewardArr = {}
    for key, value in pairs(temp_map) do
        local rwd = GlobalData:call("getCachedRewardData", value)
        local rwdData = arrayToLuaTable(rwd)
        if #rwdData == 0 then
            table.insert(rewardArr, value)
        end
    end
    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)   
    end
end

function TradeCaravanController:removeSelfCarDataByUUid(uuid, sendEvent)
    if not self.m_selfCarData then
        return
    end
    local remove_index = -1
    for index, value in ipairs(self.m_selfCarData) do
        if value.uuid == uuid then
            remove_index = index
            break
        end
    end
    if remove_index > 0 then
        table.remove(self.m_selfCarData, remove_index)
        if sendEvent then
            CCSafeNotificationCenter:postNotification("TradeCaravanView_refreshSelfCar")
        end
    end
end

function TradeCaravanController:refreshCaravanData(netData)
    local data = self.m_selfCarData[self.m_currentSetIndex]
    local config = self:getCaravanConfigById(netData.cartId)
    data.configId = netData.cartId
    data.routeId = netData.routeId
    data.color = config.color
    data.refreshTimes = atoi(data.refreshTimes) + 1
    for i=1,3 do
        data["reward" .. i] = netData["reward" .. i]
    end
    data.marchNeedTime = self:getMarchNeedTime(data.routeId)
end

function TradeCaravanController:getConvoyData()
    return self.m_convoyData
end

function TradeCaravanController:setCaravanData(data)
    if not self.m_selfCarData then
        self.m_selfCarData = {}
    end
    if data and data.data then
        table.insert(self.m_selfCarData, data.data)
        self.m_carPos.array[self.m_carPos.index] = data.data.uuid
        self:savePosIndex()
    end
end

function TradeCaravanController:getTargetCaravan()
    return self.m_targetCaravan
end

function TradeCaravanController:setAttackResult(data)
    self.m_convoyData.robTimes = atoi(self.m_convoyData.robTimes) + 1
    self.m_currentAtkResult = data 
    self:showAttackResultView(data)

    local result = data.data
    if result.success and result.success == "1" then
        local array = self.m_targetCaravan.caravans
        for index, value in ipairs(array) do
            if value.uuid == result.caravanUuid then
                value.interceptedTimes = atoi(value.interceptedTimes) + 1
                local marchInfo = self.marchInfos[value.uuid]
                if marchInfo then
                    marchInfo:updateFire()
                end
                break
            end
        end
    end

    -- if data.success ~= "1" then
    --     self.m_attackFailed[result.caravanUuid] = GlobalData:call("getTimeStamp")
    -- end
end

function TradeCaravanController:isAttackCD(uuid)
    local lastTime = self.m_attackFailed[uuid]
    if not lastTime then
        return false
    end
    local cd = self:getRobSameCartCd()
    local nowTime = GlobalData:call("getTimeStamp")
    return nowTime - lastTime < cd
end

function TradeCaravanController:getAttackResult()
    return self.m_currentAtkResult
end

function TradeCaravanController:getMarchInfo(uuid)
    return self.marchInfos[uuid]
end

function TradeCaravanController:getCaravanTroopData(uuid, activity_index)
    if not uuid or uuid == "" then
        return {isAllSelect = true}
    end
    local mineUid = self:getPlayerUid()
    local key = "lastTradeCaravanFormation" .. "_" .. uuid .. "_" .. activity_index .. "_" .. mineUid
    local lastFormatStr = CCUserDefault:sharedUserDefault():getStringForKey(key, "")
    if lastFormatStr == "" then
        return {isAllSelect = true}
    end
    local data = utils.jsonDecode(lastFormatStr)
    local flag = data.formatStr ~= ""
    if flag then
        local soldiers = {}
        local dataVec = string.split(data.formatStr, "|")
        for index, value in ipairs(dataVec) do
            local soldierData = string.split(value, ",")
            soldiers[soldierData[1]] = atoi(soldierData[2])
        end
        data.soldiers = soldiers
    end
    data.isAllSelect = true
    return data
end

function TradeCaravanController:gotoCaravan(uuid)
    local marchInfo = self:getMarchInfo(uuid)
    if not marchInfo then return end

    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId == SCENE_ID_WORLD then
        local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
        local selfPoint = marchInfo:getCurrentPos()
        local point  = WorldController:call("getTilePointByViewPoint", selfPoint)
        WorldMapView:call("gotoTilePoint", point, true, -1, -1, 1)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD)
        local selfPoint = marchInfo:getCurrentPos()
        local point  = WorldController:call("getTilePointByViewPoint", selfPoint)
        WorldMapView:call("gotoTilePoint", point, true, -1, -1, 1)
    end

    if currentSceneId == SCENE_ID_WORLD then
        PopupViewController:call("removeAllPopupView")
    end

    local function playResult ()
        self:showTroopInfo(marchInfo.uuid)
        self.followMarchId = marchInfo.uuid
    end
    local scene = cc.Director:sharedDirector():getRunningScene()
    runTimeDelayFunc(scene, playResult, 1)

    -- self:showTroopInfo(marchInfo.uuid)
    -- self.followMarchId = marchInfo.uuid
end

-- 获取目标车avan
function TradeCaravanController:getTargetCaravan()
    return self.m_targetCaravan
end

function TradeCaravanController:setTargets(data, isAuto)
    self.m_targetCaravan = data

    if isAuto and isAuto == 0 then
        self.m_refreshTime = GlobalData:call("getTimeStamp")
    end

    local count = self:getTargetCount()
    self.m_targets = {}
    for i=1,count do
        table.insert(self.m_targets, {
            uuid = "-1"
        })
    end
    if data and data.caravans then
        local array = {}
        for index, value in ipairs(data.caravans) do
            if not self:isSelfCaravan(value.ownerId) then
                table.insert(array, value)
            end
        end
        for i=1,count do
            local temp = array[i]
            if temp then
                self.m_targets[i].data = temp
                self.m_targets[i].uuid = temp.uuid
            end
        end
    end
end

function TradeCaravanController:isInRefreshCD1()
    local data = self:getTargetCaravan()
    if not data then
        return true
    end
    local nowTime = GlobalData:call("getTimeStamp")
    local lastTime = self:getRefreshCDTime()
    local time = lastTime - nowTime
    return time > 0
end

function TradeCaravanController:getRefreshCDTime1()
    local data = self:getTargetCaravan()
    return atoi(data.lastTime) / 1000 + atoi(self:getSetConfigByName("rob_cart_refresh_cd").k1)
end

function TradeCaravanController:isInRefreshCD()
    local nowTime = GlobalData:call("getTimeStamp")
    local lastTime = self:getRefreshCDTime()
    local time = lastTime - nowTime
    return time > 0
end

function TradeCaravanController:getRefreshCDTime()
    if self.m_refreshTime > 0 then
        return self.m_refreshTime + atoi(self:getSetConfigByName("rob_cart_refresh_cd").k1)
    end
    return 0
end

function TradeCaravanController:saveTarget()
    if not self.m_targets then
        return
    end
    local json = require("CommonLib.dkjson")
    local lastFormatStr = json.encode(self.m_targets)
    local key = "TradeCaravanController_" .. self:getPlayerUid()
    CCUserDefault:sharedUserDefault():setStringForKey(key, lastFormatStr)
end

function TradeCaravanController:getTargets()
    return self.m_targets
end

function TradeCaravanController:targetsCanAtk()
    if not self.m_targets then
        return false
    end
    local canAtk = false
    for index, value in ipairs(self.m_targets) do
        if value.uuid ~= "-1" then
            if self:isCaravanOver(value.data) then
                value.data = nil
                value.uuid = "-1"
            else
                canAtk = true
            end
        end
    end
    return canAtk
end

function TradeCaravanController:isCaravanOver(data)
    if not self:isRunningData(data) then
        return false
    end
    local time = atoi(data.marchNeedTime) + atoi(data.marchStartTime)
    return time < WorldController:call("getTime")
end

function TradeCaravanController:isSelfCaravanOver(index)
    local data = self:getSelfCarData(index)
    if not data then
        return false
    end
    return self:isCaravanOver(data)
end

function TradeCaravanController:isRunningData(data)
    if data.marchStartTime and atoi(data.marchStartTime) > 0 then
        return true
    end
    return false
end

function TradeCaravanController:getTargetByUUid(uuid)
    if not self.m_targets then
        return
    end
    for index, value in ipairs(self.m_targets) do
        if value.uuid == uuid then
            return value.data
        end
    end
end

function TradeCaravanController:removeTargetCarByUuid(uuid)
    for index, value in ipairs(self.m_targets) do
        if value.uuid == uuid and value.uuid ~= "-1" then
            value.data = nil
            value.uuid = "-1"
            break
        end
    end
end

function TradeCaravanController:getTargetCount(uuid)
    return 8
end

-- 请求 -----------------------------------------------------

function TradeCaravanController:reqActivityData()
    require("game.TradeCaravan.TradeCaravanCommands"):getActivityData()
end

function TradeCaravanController:reqCompensationReward()
    require("game.TradeCaravan.TradeCaravanCommands"):getCompensationReward()
end

function TradeCaravanController:syncQueueData()
    if self.funSwitch then
        self.m_isInit = true
        require("game.TradeCaravan.TradeCaravanCommands"):syncQueue()
    end
end

function TradeCaravanController:reqGetTargets(isAuto)
    require("game.TradeCaravan.TradeCaravanCommands"):getTargets(isAuto)
end

function TradeCaravanController:newCaravan(index)
    self.m_carPos.index = index
    require("game.TradeCaravan.TradeCaravanCommands"):newCaravan()
end

function TradeCaravanController:reqRefreshCaravan(uuid)
    for index, value in ipairs(self.m_selfCarData) do
        if value.uuid == uuid then
            self.m_currentSetIndex = index
        end
    end
    require("game.TradeCaravan.TradeCaravanCommands"):refreshCaravan(uuid)
end

function TradeCaravanController:reqGetArrivalReward(uuid)
    require("game.TradeCaravan.TradeCaravanCommands"):getArrivalReward(uuid)
end

function TradeCaravanController:reqGetSuccessRecord(page, pageSize)
    require("game.TradeCaravan.TradeCaravanCommands"):getSuccessRecord(page, pageSize)
end

function TradeCaravanController:reqGetRobHistory(page, pageSize)
    require("game.TradeCaravan.TradeCaravanCommands"):getRobHistory(page, pageSize)
end

function TradeCaravanController:reqGetCaravanRobHistory(uuid)
    require("game.TradeCaravan.TradeCaravanCommands"):getCaravanRobHistory(uuid)
end

function TradeCaravanController:reqGetCaravanDetail(array)
    require("game.TradeCaravan.TradeCaravanCommands"):getCaravanDetail(array)
end

function TradeCaravanController:requestMail(uid)
    require("game.TradeCaravan.TradeCaravanCommands"):requestMail(uid)
end

function TradeCaravanController:miniMap()
    if self.funSwitch then
        local convoy_build = luaXmlController:getGroupByKey("luaxml_convoy_build")
        local dict = CCDictionary:create()
        local ret = CCArray:create()
        dict:setObject(ret, "array")
        for index, value in pairs(convoy_build) do
            if convoy_build[index].add_build == "1" and convoy_build[index].pic2 then
                local dict2 = CCDictionary:create()
                dict2:setObject(CCString:create(convoy_build[index].pos), "pos")
                dict2:setObject(CCString:create(convoy_build[index].pic2 .. ".png"), "img")
                ret:addObject(dict2)
            end
        end
        -- CCSafeNotificationCenter:postNotification("TRADECARAVAN_MINIMAPDATA", dict)
    end
end

-- 工具方法 -----------------------------------------------------

function TradeCaravanController:saveMailId(id, configId)
    if not self.m_mail then
        self.m_mail = {}
    end
    local car_config = self:getCaravanConfigById(configId)
    local color = self:getColorByCarType(atoi(car_config.cart_resource_index))
    self.m_mail[id] = {
        name = getLang(car_config.name),
        color = color.r..","..color.g..","..color.b,
    }
end

function TradeCaravanController:savePosIndex()
    local key = "TradeCaravanController_savePosIndex_" .. self:getPlayerUid()
    local str = ""
    for index, value in ipairs(self.m_carPos.array) do
        str = str .. value
        if index < #self.m_carPos.array then
            str = str .. ","
        end
    end
    CCUserDefault:sharedUserDefault():setStringForKey(key, str)
end

function TradeCaravanController:loadPosIndex()
    self.m_carPos = {
        index = 1,
        array = {"-1", "-1"}
    }
    local key = "TradeCaravanController_savePosIndex_" .. self:getPlayerUid()
    local str = CCUserDefault:sharedUserDefault():getStringForKey(key, "")
    if str == "" then
        return
    end
    local array = string.split(str, ",")
    for index, value in ipairs(array) do
        self.m_carPos.array[index] = value
    end
end

function TradeCaravanController:updateRedPointEvent()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TradeCaravan"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function TradeCaravanController:createCaravanSpine()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_commercial_camel%d.atlas"
    local skin_json = rootPath .. "skinparticle/sk_trade_caravan.json"
    local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", skin_json, skin_file, aniName, skin, slot, attachment)
    return marchNode
end

function TradeCaravanController:isSelfCaravan(id)
    return id == self:getPlayerUid()
end

function TradeCaravanController:getPlayerUid()
    local playerInfo = GlobalData:call("getPlayerInfo")
    return playerInfo:getProperty("uid")
end

function TradeCaravanController:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

function TradeCaravanController:getColorByCarType(type)
    return car_color[type]
end

function TradeCaravanController:getTimeString(time)
    local secTimestamp = math.floor(time / 1000)
    local datetimeStr = os.date("%Y-%m-%d %H:%M:%S", secTimestamp)
    return datetimeStr
end

function TradeCaravanController:setPlayerIcon(info, text, headNode)
    local server = ""
    local allname = ""
    local name = info.name or ""
    if info.sid then
        server = "#"..info.sid
    end
    if not string.isNilOrEmpty(info.abbr) then
        -- allname = allname.."["..info.abbr.."]"
        allname = allname..info.abbr
    end

    text:setString(name .. "\n" .. server .. "\n" .. allname)

    headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, info.pic, info.picfraId, info.picVer, 95)
    headNode:addChild(head)
end

function TradeCaravanController:setInterceptedSprite(count, parent, offsetX)
    parent:removeAllChildren()
    local num = atoi(count)
    local x = 0
    for i=1,num do
        local sp = CCLoadSprite:call("createSprite", "TradeCaravan_yabiao_icon_0004.png")
        sp:setPosition(cc.p(x, 0))
        parent:addChild(sp)
        x = x + offsetX
    end
end

-- ui相关 -----------------------------------------------------

function TradeCaravanController:showAttackResultView(tbl)
    local view = Drequire("game.TradeCaravan.TradeCaravanAttackResultView"):create(tbl.data)
    PopupViewController:addPopupView(view)
end

function TradeCaravanController:setOtherServerIsHide(isHide)
    self.m_otherServerIsHide = isHide
end

function TradeCaravanController:getOtherServerIsHide()
    return self.m_otherServerIsHide
end

-- 活动继承请求 -----------------------------------------------------

-- 必须实现的函数，创建对应页面
function TradeCaravanController:createView(viewSize)
    local view = Drequire("game.TradeCaravan.TradeCaravanView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function TradeCaravanController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function TradeCaravanController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "TradeCaravan_face")
    local icon = "TradeCaravan_icon.png"
	local scale = 0.7
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
        tpic:setPositionY(15)
    end
    return tpic
end

function TradeCaravanController:checkOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("convoy") and ActivityController.getInstance():isActivityOpenWithTime(self.activityId) then
        self.funSwitch = true
        self:getResourceIndex()
        if not self.m_isInit then
            self:syncQueueData()
        end
        if not self.m_reqGetActivityData then
            self.m_reqGetActivityData = true
            self:reqActivityData()
        end
        return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function TradeCaravanController:getTipsCount()
    -- self:reqActivityData()
    return self:getRedPintNumber()
end

function TradeCaravanController:getRedPintNumber()
    local count = 0
    local activityData = self:getActivityData()
    if not activityData then
        return count
    end
    if activityData.currentStage == "2" or activityData.currentStage == "3" then
        for i=1,2 do
            if self:isSelfCaravanOver(i) then
                count = count + 1
            end
        end
        if count < 2 and activityData.currentStage == "2" then
            local runningCount = 0
            for i=1,2 do
                local car = self:getSelfCarData(i)
                if car then
                    if self:isRunningData(car) then
                        runningCount = runningCount + 1
                    end
                end
            end
            runningCount = runningCount - count
            local max = 2 - runningCount
            local data = self:getConvoyData()
            if data and data.escortTimes then
                local maxCount = self:getMaxConvoyCount() - data.escortTimes
                if maxCount > 0 then
                    count = count + maxCount
                    count = math.min(max, count)
                end
            end
        end
    end
    return count
end

function TradeCaravanController:getInfo()
    local temp = {
        subGetTimes = 0,
        subMaxTimes = 3,
        subRewardId = "45052522",
        state = 1, -- 灰度期没有时间
        subRewardTime = 1698806400000,
        endTime = 1698806400000,
        refreshTime = 24
    }
    if self.m_activityData then
        temp.subGetTimes = self.m_activityData.compensateRewardTimes
        temp.subMaxTimes = self.m_activityData.compensateRewardMaxTimes
        if self.m_activityData.currentStageEndTime and self.m_activityData.currentStageEndTime ~= "-1" then
            temp.endTime = self.m_activityData.currentStageEndTime
        end
        temp.refreshTime = atoi(self.m_activityData.compensateRewardCd)
        temp.subRewardTime = atoi(self.m_activityData.lastCompensateRewardTime) + temp.refreshTime * 60 * 60 * 1000
        temp.subRewardId = self.m_activityData.compensateRewardId
        if self.m_activityData.currentStage == "0" then
            temp.state = 2
            -- temp.endTime = 0
        end
    end
    return temp
end

-- 检查活动进行期开关
function TradeCaravanController:getActRunningOpenKey()
    return "convoy_client_show"
end

function TradeCaravanController:openBattleReport(param)
	if param then
		local result = param:objectForKey("result")
		result = tolua.cast(result, "CCArray")
		if result then
			local count = result:count()
			if count > 0 then
				local info = result:objectAtIndex(0)
				MailController:call("getInstance"):call("openMailByData", info, false)
			else
                LuaController:flyHint("", "", getLang("115282"))
			end
		end
	end
end

return TradeCaravanController