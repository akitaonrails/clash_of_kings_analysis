HolyLandController = class("HolyLandController")

-- 最大编队数量
HolyLandController.ArmyMax = 3

-- 地图配置
local mapTileSize = ccp(501, 501)
local tileSize = ccp(256, 128)
local mapSize = ccp(mapTileSize.x*tileSize.x, mapTileSize.y*tileSize.y)
local xBasis = ccp(tileSize.x/2, -tileSize.y/2)
local yBasis = ccp(-tileSize.x/2, -tileSize.y/2)
local divider = xBasis.x*yBasis.y - yBasis.x*xBasis.y
local shift = ccp(mapSize.x/2, mapSize.y)

local _instance = nil

function HolyLandController.getInstance()
    if _instance == nil then
        _instance = HolyLandController.new();
        _instance:init()
    end
    return _instance;
end

function HolyLandController:tilePosToViewPos(tilePos)
	local nx = cc.pMul(xBasis, tilePos.x)
	local ny = cc.pMul(yBasis, tilePos.y)
	local pos = cc.pAdd(nx, ny)
	pos = cc.pAdd(pos, shift)
	pos.y = pos.y - tileSize.y/2
	return pos
end

function HolyLandController:viewPosToTilePos(viewPos)
	local pos = cc.pSub(viewPos, shift)
	local nx = (yBasis.y*pos.x-yBasis.x*pos.y)/divider - 0.5
	local ny = (xBasis.x*pos.y-xBasis.y*pos.x)/divider - 0.5
	return ccp(nx, ny)
end

function HolyLandController:getMapSize()
    return mapSize
end

function HolyLandController:purge()
	_instance = nil
    self:unSchedule()
    self.selfQueueInfos = {}
    self.marchInfos = {}
    self.m_userData = {}
    self.m_cityDetail = {}     -- 当前城点详细信息 只会有一个份
    self.m_declareWars = {}    -- 宣战数据
    self.carriageData = {}      -- 集结马车数据
    self.m_selectedSoliderNum = {} -- 已经选择的兵数量
    self.m_ownCarriage = {}
   

    gNotifierCenter:ignore("open_march_view", self.openMarchView, self)
    gNotifierCenter:ignore("push.sanctuary.declare.war", self.onDeclarWarPush, self)
    gNotifierCenter:ignore("push.sanctuary.user.move.over", self.onUserMoveFinished, self)
    gNotifierCenter:ignore("push.sanctuary.user.back.over", self.onUserMoveBackFinished, self)
    gNotifierCenter:ignore("sanctuary_rank.campReward", self.onGetCampReward, self)
    gNotifierCenter:ignore("connection_created", self.enterGame, self)
end

function HolyLandController:init()
    self:loadRes()
	-- body
	local HolyLandConfigModle = require('game.holyland.model.HolyLandConfigModle')
    local HolyLandCmd = require('game.holyland.model.HolyLandCmd')
    self.m_holyLandConfigModle = HolyLandConfigModle:create()
    self.m_holyLandCmd = HolyLandCmd:create()
    self.m_cityServerData = {}
    self.m_userData = {}
    self.selfQueueInfos = {}    -- 自己的三个队列
    self.marchInfos = {}        -- 自己和其他人的所有队列
    self.staticCityData = {} -- 与城相关的各种静态数据
    self.m_currentState = 0 -- 当主前阶段
    self.m_curSubState = 0  -- 子阶段
    self.m_declareWars = {}    -- 宣战数据
    self.carriageData = {}      -- 集结马车数据
    local winter_cap = "800000;1|600000;0.9|400000;0.8|200000;0.7"
    self.winter_campaign = string.split(winter_cap,"|")
    self.m_preBattlefieldCampId = 0  -- 上一个战场的阵营id
    self.m_preBattlefieldIdentificationId = 0
    self.m_stageData = {}
    self.m_firstEnter = true -- 过场动画 android 第一次登录有问题 

    -- 内城需要展示入口 需要阶段状态 所以进游戏就请求一下
    --self.m_holyLandCmd:reqStageData(1)
    ---启动帧定时器
    self:schedule()
    gNotifierCenter:listen("open_march_view", self.openMarchView, self)
    gNotifierCenter:listen("push.sanctuary.declare.war", self.onDeclarWarPush, self)
    gNotifierCenter:listen("push.sanctuary.user.move.over", self.onUserMoveFinished, self)
    gNotifierCenter:listen("push.sanctuary.user.back.over", self.onUserMoveBackFinished, self)
    gNotifierCenter:listen("sanctuary_rank.campReward", self.onGetCampReward, self)
    gNotifierCenter:listen("connection_created", self.enterGame, self)
   
end

function HolyLandController:schedule()
    -- local function update(dt) self:update(dt) end 
	-- self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
end

function HolyLandController:unSchedule()
    -- cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end

function HolyLandController:update(dt)
    local initWorld = WorldController:call("getInstance"):getProperty("initWorld")
    local selfServer = GlobalData:call("getPlayerInfo"):call("isInSelfServer")
    local now = WorldController:call("getTime")
    local addNum = 0

    local userData = self:getUserData()
    for key, v in pairs(userData) do
        local nowTimeTmp = getTimeStamp()
        local time = tonumber(v.endTime)/1000 - nowTimeTmp
        if time <= 0 then
            self.queueNode:removeChildByTag(tonumber(v.uid))
            self:resetUserData(v.uid)
        end
    end
end

function HolyLandController:getCityBatchNode()
    if self.m_cityBatchNode then
        return self.m_cityBatchNode
    end
    self.m_cityBatchNode = HolyLandMapView:call("getCityBatchNode")
    return self.m_cityBatchNode
end

function HolyLandController:getLineBatchNode()
    if self.m_cityBatchNode then
        return self.m_cityBatchNode
    end
    self.m_cityBatchNode = HolyLandMapView:call("getLineBatchNode")
    return self.m_cityBatchNode
end

function HolyLandController:addKnight(nKnightId)
	
end
function HolyLandController:getModel()
    return self.m_dLSCodeModel
end

function HolyLandController:getConfigModel()
    -- pet config
    return self.m_holyLandConfigModle
end

function HolyLandController:getCmdManager()
    -- pet cmd
    return self.m_holyLandCmd
end

function HolyLandController:onLeaveMap(dict)
    self.marchInfos = {}
    self.m_declareWars = {}
    self.m_userData = {}
    if self.mainUI then
        self.mainUI:removeFromParent()
    end
    self.mainUI = nil
    UIComponent:call("setChatBg", "Common666_liaotian_BG.png")
end

function HolyLandController:onLeaveChat(type)
    local playerInfo = GlobalData:call("getPlayerInfo")  
    local battlefieldCampId = playerInfo:getProperty("battlefieldCampId")
    local battlefieldIdentificationId = playerInfo:getProperty("battlefieldIdentificationId")
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    UIComponent:call("resetChatMessage") 	
    CCCommonUtilsForLua:call("accessBattlefieldChatServer",2,tonumber(serverType), battlefieldCampId,battlefieldIdentificationId)

    --local function chatInit ()
        playerInfo:call("setBattlefieldIdentificationId", self.m_preBattlefieldIdentificationId)
        playerInfo:setProperty("battlefieldCampId",self.m_preBattlefieldCampId)
        GlobalData:call("setServerType", tonumber(type))
        ToNewServerController.getInstance():chatInitFinishHandler()
    -- end
    -- local scene = cc.Director:sharedDirector():getRunningScene()
    -- runTimeDelayFunc(scene, chatInit, 5)

end

function HolyLandController:onLeavePreBattle()
    -- 保存上一个战场的battlefieldIdentificationId
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.m_preBattlefieldIdentificationId = playerInfo:getProperty("battlefieldIdentificationId")
    self.m_preBattlefieldCampId = playerInfo:getProperty("battlefieldCampId")
    
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if  (serverType ==  ServerType.SERVER_SKY_BATTLEFIELD
    or serverType ==  ServerType.SERVER_SKY_BATTLEFIELD_TEST) then
        UIComponent:call("resetChatMessage") 
        local battlefieldCampId = playerInfo:getProperty("battlefieldCampId")
        local battlefieldOfficial = playerInfo:getProperty("battlefieldOfficial")
        local serverType = GlobalData:call("shared"):getProperty("serverType")
        CCCommonUtilsForLua:call("accessBattlefieldChatServer",2,tonumber(serverType), battlefieldCampId,battlefieldOfficial)
    else

    end
  
   
end

function HolyLandController:onEnterMap(dict)
    local world = HolyLandMapView:call("instance")
    world:init()
    local action = dict:objectForKey("action"):getCString()
    if not self.mainUI and action == 'init_land_gameui_node' then
        local parent =  dict:objectForKey("parent")
        tolua.cast(parent, "cc.Node")
        
        self.mainUI = require("game.holyland.ui.HolyLandMainUI"):create()
        parent:addChild(self.mainUI)
    end
end

function HolyLandController:loadRes()
    -- 加载资源
    CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_face1")
    CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_city_face")
    CCLoadSprite:call("doResourceByCommonIndex", 777, true)
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end

end

-- 地图滑动
function HolyLandController:onScreenMoved()
    gNotifierCenter:trigger("screen_moved")
end

-- 设置自己的三个编队数据
function HolyLandController:setSelfQueueData(data)
    for k,v in pairs(data) do
        self:setSingleSelfQueueData(v)
    end
end

function HolyLandController:setSingleSelfQueueData(data)
    self.selfQueueInfos[data.uuid] = data
    gNotifierCenter:trigger("queue_info.updated", data)
end

function HolyLandController:setCityServerData(id,v)
    self.m_cityServerData[tonumber(id)] = v
    if not string.isNilOrEmpty(v.tipsId) then
        gNotifierCenter:trigger("tip_id.changed", {nodeId=id, tipsId=v.tipsId})
    end
    gNotifierCenter:trigger("city_server_data_changed", v)
end

function HolyLandController:setCityDetail(v)
    self.m_cityDetail = v
    gNotifierCenter:trigger("sanctuaryBuilding.buildingDetail", v)
end

function HolyLandController:getCityDetail()
     return self.m_cityDetail 
end

function HolyLandController:updateCityCampForFight(nodeId, camp)
    if self.m_cityDetail and self.m_cityDetail.nodeId == nodeId then
        self.m_cityDetail.camp = camp
        self.m_cityServerData[tonumber(nodeId)].camp = camp
        gNotifierCenter:trigger("sanctuaryBuilding.buildingDetail", v)
    end
end

function HolyLandController:setCityStaticData(data)
    for _,v in ipairs(data.info) do
        self.staticCityData[v.i] = v
    end
end

function HolyLandController:getCityStaticDataById(id)
    return self.staticCityData[id]
end

function HolyLandController:hasCityStaticData()
    return #self.staticCityData > 0
end

function HolyLandController:setCityTipsId(nodeId, tipsId)
    if not string.isNilOrEmpty(tipsId) or self.m_cityServerData[nodeId].tipsId ~= tipsId then
        self.m_cityServerData[nodeId].tipsId = tipsId
        gNotifierCenter:trigger("tip_id.changed", {nodeId=nodeId, tipsId=tipsId})
    end
end

function HolyLandController:getCitySpriteById(id)
    local image = "holy_city.png"
    local smallImage = "icon_cheng_bai1.png"
    local fireAnim = "ani1"
    local level = 1
    local cityStaticData = self:getCityStaticDataById(id)
    if cityStaticData then
        local buildingConfig = self.m_holyLandConfigModle:getBuildingConfigById(cityStaticData.b)
        if buildingConfig then
            level = buildingConfig.level
            image = string.format("h_city_%d_%d.png", buildingConfig.type, buildingConfig.level)

            local color = "bai"
            if id == self.m_lordData.user.nodeId then
                color = "huang"
            elseif self.m_holyLandConfigModle:isRespawnNode(id) then
                local cityData = self:getCitySDataById(id)
                if cityData and cityData.camp == self.m_lordData.user.camp then
                    color = "lan"
                else
                    color = "hong"
                end
            else
                local cityData = self:getCitySDataById(id)
                if cityData and cityData.camp ~= 0 then
                    color = cityData.camp == self.m_lordData.user.camp and "lan" or "hong"
                end
            end
            local smallImageLevel = math.floor((buildingConfig.level-1) / 2) + 1
            smallImage = string.format("icon_cheng_%s%d.png", color, clampForScalar(1, 3, smallImageLevel))
            fireAnim = string.format("ani%d", clampForScalar(1, 3, smallImageLevel))
        end
    end
    return image, smallImage, fireAnim, level
end

function HolyLandController:getCitySDataById(id)
    return  self.m_cityServerData[tonumber(id)]
end

function HolyLandController:onDeclarWarPush(data)
    self:setDeclareWar(data)
   
end

function HolyLandController:setDeclareWar(data)
     local city = self.m_cityServerData[tonumber(data.nodeId)]
    if city then
        city.declareWar = data.declareWar
    end
end

function HolyLandController:checkConnection(nodeA, nodeB)
    local cityConfig =  self.m_holyLandConfigModle:getCityConfigByIndex(nodeA)
    for key, v in pairs(cityConfig.connections) do
        if nodeB == v then
            return true
        end
    end
    return false
end

function HolyLandController:setSelfLordData(data)
    print("serverTimeTest initCmd", data.user.curTime/1000)
    self.m_lordData = data
    if data.armyInfo then
        self:setSelfQueueData(data.armyInfo)
    end
    self:upUserData(data.user)
    gNotifierCenter:trigger("receive.lord_data", data)
    gNotifierCenter:trigger("commision.data.changed", {remainingTimes=data.commissionInfo.commissionNum, totalTimes=data.commissionInfo.commissionNumMax})
    self:updateServerTime(data.user.curTime)
    self:startSyncServerTimeTask()
end

function HolyLandController:startSyncServerTimeTask()
    if self.serverTimeSyned then return end
    self.serverTimeSyned = true

    self.lastSpan = 10000
    local reqTimes = 0
    local entry = nil
    local scheduler = cc.Director:getInstance():getScheduler()
    entry = scheduler:scheduleScriptFunc(function(dt) 
        reqTimes = reqTimes + 1
        self.m_holyLandCmd:reqServerTime()
        if reqTimes >= 3 then
            scheduler:unscheduleScriptEntry(entry)
        end
    end, 2.5, false)
end

function HolyLandController:syncServerTime(ts)
    local ts1 = ts / 1000
    local ts2 = self:getServerTime()
    local delta = math.abs(ts2 - ts1)
    if self.lastSpan > delta then
        print("serverTimeTest delta accepted", self.lastSpan, delta)
        self.lastSpan = delta
        self:updateServerTime(ts)
    else
        print("serverTimeTest delta not accept", self.lastSpan, delta)
    end
end

function HolyLandController:updateServerTime(ts)
    self.serverTS = ts/1000
    self.clientTS = getTimeStampWithMicroSeconds()
end

function HolyLandController:getServerTime()
    local curClientTS = getTimeStampWithMicroSeconds()
    return self.serverTS + curClientTS - self.clientTS
end

-- 敌方是1, 自己是3, 同阵营是2
function HolyLandController:getLordTypeByUid(lordUid)
    local thatLordInfo = self.m_userData[lordUid]
    if not thatLordInfo then return 1 end
    if self.m_lordData.user.uid == lordUid then
        return 1
    elseif self.m_lordData.user.camp == thatLordInfo.camp then
        return 2
    else
        return 3
    end
end

-- 敌方是1, 自己是2, 同阵营是3
function HolyLandController:getMarchTypeByUuid(uuid)
    return 1
end

function HolyLandController:getLordData()
    return self.m_lordData
end

function HolyLandController:getCommissionInfo()
    if self.m_lordData.commissionInfo then
        return self.m_lordData.commissionInfo.commissionNum, self.m_lordData.commissionInfo.commissionNumMax
    end
    return 0, 0
end

function HolyLandController:setCommissionData(remainingTimes, totalTimes)
    if not self.m_lordData.commissionInfo then
        self.m_lordData.commissionInfo = {}
    end
    self.m_lordData.commissionInfo.commissionNum = remainingTimes
    if totalTimes then
        self.m_lordData.commissionInfo.commissionNumMax = totalTimes
    end
    gNotifierCenter:trigger("commision.data.changed", {remainingTimes = remainingTimes, totalTimes=self.m_lordData.commissionInfo.commissionNumMax})
end

function HolyLandController:onMarchOver(data)
    if tonumber(data.targetId) == self.m_cityDetail.info.nodeId or tonumber(data.nodeId) == self.m_cityDetail.info.nodeId then
        self.m_holyLandCmd:reqBuildingDetail(tostring(data.targetId))
    end
end

-- 当部队撤退完成的回调
function HolyLandController:onArmyBackOver(param)
    if self.selfQueueInfos[param.uuid] then
        local queueData = self.selfQueueInfos[param.uuid]
        queueData.armyState = param.armyState
        queueData.curHp = param.curHp
        queueData.maxHp = param.maxHp
        queueData.type = param.type
        queueData.commissionState = param.commissionState
        if param.armyState == NB_BATTLE_MARCH_STATE.HEALING then
            queueData.startTime = param.startTime
            queueData.endTime = param.endTime
        end
        self:setSingleSelfQueueData(queueData)

         -- 部队撤退完成后 重新请求下数据 刷新下
        if tonumber(self.m_cityDetail.info.nodeId) == tonumber(param.targetId) or tonumber(self.m_cityDetail.info.nodeId) == tonumber(param.nodeId) then
            --self.m_holyLandCmd:reqBuildingDetail(tostring(param.targetId))
        end
        
    end
    gNotifierCenter:trigger("push.sanctuary.army.back.over", param)
end

-- 当部队治疗完成的回调
function HolyLandController:onArmyHealOver(param)
    self:removeMarchInfo(param.uuid)
    if self.selfQueueInfos[param.uuid] then
        local queueData = self.selfQueueInfos[param.uuid]
        queueData.armyState = param.armyState
        queueData.curHp = param.curHp
        queueData.maxHp = param.maxHp
        self:setSingleSelfQueueData(queueData)
    end
end

function HolyLandController:onArmyStartHeal(param)
    if self.selfQueueInfos[param.uuid] then
        local queueData = self.selfQueueInfos[param.uuid]
        queueData.armyState = param.armyState
        queueData.curHp = param.curHp
        queueData.maxHp = param.maxHp
        queueData.startTime = param.startTime
        queueData.endTime = param.endTime
        self:setSingleSelfQueueData(queueData)
    end
end

function HolyLandController:onArmyCancelMuster(param)
    -- self:removeMarchInfo(param.uuid)
    self:setMarchInfo(param)
    if self.selfQueueInfos[param.uuid] then
        local queueData = self.selfQueueInfos[param.uuid]
        queueData.armyState = param.armyState
        queueData.curHp = param.curHp
        queueData.maxHp = param.maxHp
        queueData.commissionState = param.commissionState
        self:setSingleSelfQueueData(queueData)
    end
    gNotifierCenter:trigger("sanctuaryArmy.cancelMuster", param)
end

function HolyLandController:onAllQueueCommissionCanceled(remainingTimes, commissionState)
    self:setCommissionData(remainingTimes)
    for queueInfo in pairs(self.selfQueueInfos) do
        self:onCommissionStateChanged({uuid=queueInfo.uuid, commissionState=commissionState})
    end
end

function HolyLandController:onUserMoveFinished(param)
    if param.uid == self.m_lordData.user.uid then
        self.m_lordData.user.nodeId = param.targetId
        self.m_lordData.user.state = param.state
        if self.m_userData[param.uid] then
            self.m_userData[param.uid].state = param.state
            self.m_userData[param.uid].nodeId = param.targetId
        end
        gNotifierCenter:trigger("screen_moved")
        -- 观看当前城池的时候 迁城完成后 重新请求下数据 刷新下
        if tonumber(self.m_cityDetail.info.nodeId) == tonumber(param.targetId) or tonumber(self.m_cityDetail.info.nodeId) == tonumber(param.startId) then
		    --self.m_holyLandCmd:reqBuildingDetail(tostring(param.targetId))
        end
       
    end
end

function HolyLandController:onUserMoveBackFinished(param)
    if param.uid == self.m_lordData.user.uid then
        self.m_lordData.user.nodeId = param.startId
        self.m_lordData.user.state = param.state
        if self.m_userData[param.uid] then
            self.m_userData[param.uid].state = param.state
            self.m_userData[param.uid].nodeId = param.startId
        end
    end
end

function HolyLandController:onCommissionStateChanged(param)
    if self.selfQueueInfos[param.uuid] then
        if self.selfQueueInfos[param.uuid].commissionState ~= param.commissionState then
            self.selfQueueInfos[param.uuid].commissionState = param.commissionState
            gNotifierCenter:trigger("commision.state.changed", param)
        end
    end
end

function HolyLandController:onGetCampReward(param)
    local reward = GlobalData:call("getCachedRewardData", param.rewardId)
    if reward then
        local rewardData = arrayToLuaTable(reward)
        for k,v in pairs(rewardData) do
            local itemInfo = ToolController:call("getToolInfoForLua", tonumber(v.value.id))
            local count = itemInfo:call("getCNT")
            count = count + tonumber(v.value.num)
            itemInfo:call("setCNT", count)
        end
    end
end

function HolyLandController:getSelfQueueDataByUuid(uuid)
    return self.selfQueueInfos[uuid]
end

function HolyLandController:getSelfQueueByIndex(index)
    local queueInfo = nil
    for k,v in pairs(self.selfQueueInfos) do
        if v.index == index then
            queueInfo = v
            break
        end
    end
    return queueInfo
end

function HolyLandController:getSelfQueueInfos()
    return self.selfQueueInfos
end

function HolyLandController:enterGame()
    PopupViewController:call("removeAllPopupView")
   
    SceneController:call("gotoScene", 19)
end

function HolyLandController:checkRes()
    if not DynamicResourceController2:call("checkDynamicResource", "HolyLand_face") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
        return false
    end
    return true
end

function HolyLandController:openMainView()
    local scene = cc.Director:sharedDirector():getRunningScene()
    if scene:getChildByTag(3479) then
        print("There is a transition layer already!")
        return
    end
    self.m_holyLandCmd:reqStageData(0)
end

function HolyLandController:setLordNodeId(id)
    self.m_lordData.user.nodeId = id
end

function HolyLandController:upLordUser(data)
    if data.uid == self.m_lordData.user.uid then
        for k,v in pairs(data) do
            self.m_lordData.user[k] = v
        end
    end
end

function HolyLandController:getUserData()
    return self.m_userData
end

function HolyLandController:upUserData(data)
    if self.m_userData[data.uid] then
        for k,v in pairs(data) do
            self.m_userData[data.uid][k] = v
        end
    else
        self.m_userData[data.uid] = data
    end
    self:upLordUser(data)
end

function HolyLandController:resetUserData(uid)
    self.m_userData[uid] = nil
end

function HolyLandController:getUserByUid(uid)
    return self.m_userData[uid]
end

function HolyLandController:getQueueByUuid(uuid)
    return self.selfQueueInfos[uuid]
end

function HolyLandController:onMarchPush(data)
    self:setMarchInfo(data)
    gNotifierCenter:trigger("sanctuaryArmy.march", data)
end

function HolyLandController:onMarchBackPush(data)
    self:setMarchInfo(data)
    gNotifierCenter:trigger("push.sanctuary.army.back", data)
end

function HolyLandController:onSameCampNodeChanged(camp, nodeId, isAdd)
    if self.m_lordData.user.camp == camp then
        self.m_holyLandConfigModle:ownNodeChanged(nodeId, isAdd)
        if isAdd then
            gNotifierCenter:trigger("push.sanctuary.camp.nodes", nodeId)
        end
    end
end

function HolyLandController:updateSanctuaryArmy(data)
    for key, v in pairs(data.armyInfo) do
        self:setMarchInfo(v)
    end
    
end

-- 行军队列
function HolyLandController:setMarchInfo(data)
    self.marchInfos[data.uuid] = data
    if self.selfQueueInfos[data.uuid] then
        local queueData = self.selfQueueInfos[data.uuid]
        queueData.armyState = data.armyState
        queueData.nodeId = data.nodeId
        if data.targetId ~= -1 then
            queueData.targetId = data.targetId
        end
        queueData.curHp = data.curHp
        queueData.maxHp = data.maxHp
        queueData.type = data.type
        queueData.armyPower = data.armyPower
        self:setSingleSelfQueueData(queueData)
    end
end

function HolyLandController:setQueueState(uuid, armyState)
    if self.selfQueueInfos[uuid] then
        local queueData = self.selfQueueInfos[uuid]
        queueData.armyState = armyState
        self:setSingleSelfQueueData(queueData)
    end
end

-- 计算所有编队兵的总战力,不考虑恢复的情况
function HolyLandController:calcSelfQueueTotalArmyPower()
    local totalPower = 0
    for k,v in pairs(self.selfQueueInfos) do
        local soldiers = string.split(v.soldiers, "|")
        for k1,v1 in pairs(soldiers) do
            local data = string.split(v1, ";")
            local powerInfo = self.m_holyLandConfigModle:getPowerById(data[1])
            totalPower = totalPower + tonumber(powerInfo.power) * tonumber(data[2])
        end
    end
    return math.floor(totalPower)
end

-- 计算所有编队兵的当前战力,考虑恢复的情况
function HolyLandController:calcSelfQueueCurrArmyPower()
    local totalPower = 0
    for k,v in pairs(self.selfQueueInfos) do
        local lerp = v.curHp/v.maxHp
        if v.armyState == NB_BATTLE_MARCH_STATE.HEALING then
            local now = WorldController:call("getTime")
            lerp = (now - v.startTime)/(v.endTime - v.startTime)
            lerp = clampForScalar(0, 1, lerp)
        end
        local soldiers = string.split(v.soldiers, "|")
        for k1,v1 in pairs(soldiers) do
            local data = string.split(v1, ";")
            local powerInfo = self.m_holyLandConfigModle:getPowerById(data[1])
            totalPower = totalPower + tonumber(powerInfo.power) * tonumber(data[2]) * lerp
        end
    end
    return math.floor(totalPower)
end

function HolyLandController:removeMarchInfo(uuid)
    self.marchInfos[uuid] = nil
end

function HolyLandController:getMarchInfo(uuid)
    local marchInfo = self.marchInfos[uuid]
    if not marchInfo then
        print("dgege")
    end
    return marchInfo
end

function HolyLandController:setCarriageData(startNodeId, targetNodeId, startTime, endTime)
    local key = string.format("%d_%d", startNodeId, targetNodeId)
    if not self.carriageData[key] then
        self.carriageData[key] = {}
    end
    self.carriageData[key].startNodeId = startNodeId
    self.carriageData[key].targetNodeId = targetNodeId
    self.carriageData[key].startTime = startTime
    self.carriageData[key].endTime = endTime
end

function HolyLandController:getCarriageData(startNodeId, targetNodeId)
    local key = string.format("%d_%d", startNodeId, targetNodeId)
    return self.carriageData[key]
end

function HolyLandController:removeCarriageData(startNodeId, targetNodeId)
    local key = string.format("%d_%d", startNodeId, targetNodeId)
    self.carriageData[key] = nil
end

function HolyLandController:resetCarriageData(nodeId)
    if self.m_declareWars[nodeId] then
        self.m_declareWars[nodeId] = nil
    end
end

function HolyLandController:getCurStage()
    return self.m_currentState
end

function HolyLandController:getCurSubStage()
    if not self.m_lordData.stateInfo then
        return 0
    end
    return self.m_lordData.stateInfo.subState
end

function HolyLandController:getCurMainStage()
    if not self.m_lordData.stateInfo then
        return 0
    end
    return self.m_lordData.stateInfo.mainState
end

function HolyLandController:canShowTroopInfo(nodeId)
    return self.m_lordData and self.m_lordData.stateInfo.mainState == NB_BATTLE_STAGE.NB_STAGE_FIGHT and self.m_cityServerData[nodeId]
end

function HolyLandController:getScaleByPower(power)
    if power >= 800000 then
        return 1
    elseif power >= 600000 then
        return 0.8
    elseif power >= 400000 then
        return 0.7
    elseif power >= 200000 then
        return 0.6
    else
        return 0.5
    end
end

function HolyLandController:checkStage(data)
    self.m_stageData = data
    if tonumber(data.mainState) <= NB_BATTLE_STAGE.NB_STAGE_MATCH then
        PopupViewController:call("removeAllPopupView")
        self:openMarchView()
    else
       
        self.m_holyLandCmd:startCreateNewConnection()
     
    end
end

function HolyLandController:openMarchView()
    local HolyLandMatchView = Drequire("game.holyland.ui.HolyLandMatchView")
    local view = HolyLandMatchView:create(self.m_stageData)
    PopupViewController:call("addPopupView", view)
end

function HolyLandController:changeEntranceState(tbl)
    local show = 0
    local state = tonumber(tbl.subState)
     if tbl.haveUserData and tbl.haveUserData == "1" and state == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE  then
        show = 1
    end
    if isCrossServerNow() then
        show = 0 
    end
    local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(show)), "show")
    CCSafeNotificationCenter:call("postNotification", "showHolyLandNode", dic1)
end

function HolyLandController:setStageData(data)
    self.m_stageData = data
end

function HolyLandController:getStageData()
    return self.m_stageData
end

function HolyLandController:onChangeStage(data)
    self.m_stageData.mainState = data.mainState
    if data.endTime then
        self.m_stageData.mainEndTime = data.endTime
    elseif data.mainEndTime then
        self.m_stageData.mainEndTime = data.mainEndTime
    end
    
    self.m_lordData.stateInfo.subState = data.subState
    self.m_lordData.stateInfo.mainState = data.mainState
    if data.subEndTime then
        self.m_lordData.stateInfo.subEndTime = data.subEndTime
    end
    if data.declareWarStartTime then
        self.m_lordData.stateInfo.declareWarStartTime = data.declareWarStartTime
    end

    if data.battleStartTime then
        self.m_lordData.stateInfo.battleStartTime = data.battleStartTime
    end
    CCSafeNotificationCenter:postNotification("push.sanctuary.fight.state", data)
    self.m_holyLandCmd:requsetSanctuaryArmy()
end

function HolyLandController:getStateInfo()
    if self.m_lordData then
        return self.m_lordData.stateInfo
    end
    return nil
end

function HolyLandController:setSolider(num)
    self.m_selectedSoliderNum = num
end

function HolyLandController:getSolider()
    return self.m_selectedSoliderNum 
end

function HolyLandController:getAssembleTime()
    -- 集结小车移动总时间
    local carriageMoveTime = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k6")) * 60
    return carriageMoveTime
end

function HolyLandController:setOwnCarriageData(data)
    self.m_ownCarriage = data.own
end

function HolyLandController:getOwnCarriagedata()
    return self.m_ownCarriage
end

function HolyLandController:showEffect(node,size)
    local img = CCLoadSprite:call("createScale9Sprite", "hanshuang_yingdao_kuang_1.png")
	img:setContentSize(size)
    img:setTag(10000)
	node:addChild(img)
    self:startBreathEffect(img,50,100,3)

  
end

function HolyLandController:startBreathEffect(sprite, minOpacity, maxOpacity, duration)
    -- 设置默认参数
    minOpacity = minOpacity or 100  -- 最小透明度
    maxOpacity = maxOpacity or 255  -- 最大透明度
    duration = duration or 1        -- 呼吸周期(秒)

    -- 确保参数有效
    minOpacity = math.max(0, math.min(255, minOpacity))
    maxOpacity = math.max(0, math.min(255, maxOpacity))
    if minOpacity >= maxOpacity then
        minOpacity = 100
        maxOpacity = 255
    end

    -- 创建呼吸效果动作序列
    local fadeOut = cc.FadeTo:create(duration / 2, minOpacity)  -- 变暗过程
    local fadeIn = cc.FadeTo:create(duration / 2, maxOpacity)   -- 变亮过程
    local sequence = cc.Sequence:create(fadeOut, fadeIn)        -- 组合成一个周期
    local repeatForever = cc.RepeatForever:create(sequence)     -- 永久重复

    -- 应用动作
    local act = sprite:runAction(repeatForever)

    -- 保存动作引用，方便后续停止
    sprite.breathAction = repeatForever
    return act
end

function HolyLandController:onSceneChanged(sceneId)
    local isOpen = CCCommonUtilsForLua:call("isFunOpenByKey", "holyland_switch")
    local show = 0
    local stageData = self:getStageData()
    if table.isNilOrEmpty(stageData)  then
        local obj = ActivityController:call("getActObj", "57754")
        --if obj then
            self.m_holyLandCmd:reqStageData(1)
        --end
        return
    end
    local state = tonumber(stageData.subState)
    if isOpen then
        if stageData.haveUserData and stageData.haveUserData == "1" and state == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then
            show = 1
        end
    end
    if sceneId == SCENE_ID_NEWBATTLE or isCrossServerNow() then
        show = 0
    end
  
    local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(show)), "show")
    CCSafeNotificationCenter:call("postNotification", "showHolyLandNode", dic1)
end

function HolyLandController:checkCanShowView()
	local stageData = self:getStageData()
    local state = tonumber(stageData.mainState)
	if state >= NB_BATTLE_STAGE.NB_STAGE_MATCH  then
		return true
	else
		return false
	end
end

return HolyLandController