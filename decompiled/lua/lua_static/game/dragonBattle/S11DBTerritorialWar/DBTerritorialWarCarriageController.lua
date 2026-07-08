--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            马车控制器                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarCarriageController = class("DBTerritorialWarCarriageController")
local _Instance = nil
function DBTerritorialWarCarriageController.getInstance()
    if not _Instance then
        _Instance = DBTerritorialWarCarriageController.new()
    end
    return _Instance
end
local MarchAddPerFrame = 20
local CELL_HEIGHT = 59

 --[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCarriageController:ctor()
    --马车信息
    self.infos = {} 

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
    self.m_requestMap = {}
    self.m_requestTryTime = 0
    --监听消息
    registerScriptObserver(self, self.createQueueUI, "DBTW_BASEQUEUE_UI")
    registerScriptObserver(self, self.accelerate, "DBTW_COMMERCIAL_ACCELERATE")
    registerScriptObserver(self, self.removeOthers, "DBTW_COMMERCIAL_PURGE")
    registerScriptObserver(self, self.clearAllMarch, "DBTW_COMMERCIAL_CLEAR")
    registerScriptObserver(self, self.clickMap, "DBTW_COMMERCIAL_CLICKMAP")
end

 --[[********************************************************************************************
 * tryStartSchedule -- 尝试 开始倒计时                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCarriageController:tryStartSchedule()
    if self.entry == nil and table.isNilOrEmpty(self.infos) == false then
        self:schedule()
    end
end

 --[[********************************************************************************************
 * tryStopSchedule -- 尝试 关闭倒计时                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCarriageController:tryStopSchedule()
    if self.entry ~= nil then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

--[[********************************************************************************************
* schedule -- 开始倒计时                                                                        *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageController:schedule()
   local function update(dt) self:update(dt) end 
   self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
end

--[[********************************************************************************************
* getAllStationLists -- 获取所有站点列表信息                                                      *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageController:getAllStationLists()
    return self.infos
end

function DBTerritorialWarCarriageController:getAllMarchInfo()
    return self.marchInfos
end

function DBTerritorialWarCarriageController:getMarchInfo(uuid)
    return self.marchInfos[uuid]
end

function DBTerritorialWarCarriageController:getMarchNumbers()
    local num  = 0 
    for uuid, marchInfo in pairs(self.marchInfos or {}) do
        if marchInfo.ownerType == PlayerType.PlayerSelf and not marchInfo:isDarts() then
            num = num + 1
        end
    end

    return num 
end 

function DBTerritorialWarCarriageController:getCarriageScorePer(isBig)
    local pointStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_S13", "k8")
    local vex = string.split(pointStr, "|")
    local scorePer = (isBig and vex[1] or vex[2]) or 0
    return scorePer 
end

--[[********************************************************************************************
* updateInfoWithRouteChange -- 马车线路变更                                                      *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageController:updateInfoWithRouteChange(data)
    if data == nil or self.infos == nil then 
        return 
    end
    for _, v in pairs(data.allCarriageInfo) do
        local marchInfo = self.marchInfos[v.uuid]
        if marchInfo then
            local carr = marchInfo:parse(v)
            self.infos[ v.uuid ] = carr
        end
    end
    local sceneId = SceneController:call("getCurrentSceneId")
    if sceneId ~= SCENE_ID_WORLD then
        return
    end
    CCSafeNotificationCenter:postNotification("DBTerritorialWarInfoWithRouteChange")
    CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
end

--[[********************************************************************************************
* updateInfo -- 更新马车数据                                                                     *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageController:updateInfo(data)
    if data == nil then return end
    self:rmAllCarriage()
    self.infos = {}
    local num = 1
    for _, v in pairs(data.allCarriageInfo) do
        v.carriageIndex = num
        self:addEscortQueue(v)
        num = num + 1
    end

    local sceneId = SceneController:call("getCurrentSceneId")
    if sceneId ~= SCENE_ID_WORLD then
        return
    end
    -- self:tryStopSchedule()
    self:tryStartSchedule()

    CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
end

--[[********************************************************************************************
* updateCarriageInfo -- 更新马车数据                                                                     *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageController:updateCarriageInfo(data)
    if data == nil then return end
    self:addEscortQueue(data.carriageInfo, true)
    local sceneId = SceneController:call("getCurrentSceneId")
    if sceneId ~= SCENE_ID_WORLD then
        return
    end
    CCSafeNotificationCenter:postNotification("MSG_DBTERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
end

--[[********************************************************************************************
* update -- update                                                                             *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageController:update(dt)
    local sceneId = SceneController:call("getCurrentSceneId")
    local initWorld = WorldController:call("getInstance"):getProperty("initWorld")
    local selfServer = GlobalData:call("getPlayerInfo"):call("isInSelfServer")
    local now = WorldController:call("getTime")
    local addNum = 0
    for uuid, model in pairs(self.marchInfos) do
        local continue = true
        if not model or (table.isNilOrEmpty(self.infos) and model:isDarts()) then
            continue = false
        end
        if continue then
            if initWorld and selfServer and addNum < MarchAddPerFrame and model:update(now, dt, self.followMarchId) then
                addNum = addNum + 1
            end

            if sceneId == SCENE_ID_WORLD and initWorld and self.willShowMarchId == model.uuid then
                self:showTroopInfo(model.uuid)
                self.willShowMarchId = ""
            end

            local rmUuid, rmQid, overTimeUuid = model:checkOverTime(dt)
            if rmUuid then
                if model and model.ownerType == PlayerType.PlayerSelf and model.stateType == MarchStateType.StateReturn then
                    WorldController:call("updateTroop", model.uuid)
                end
                table.insert(self.removeUuids, rmUuid)
            end

            if rmQid then 
                table.insert(self.removeQids, rmQid)
            end
            if overTimeUuid and not self.m_requestMap[overTimeUuid] and model.stateType == MarchStateType.StateMarch then
                self.m_requestMap[overTimeUuid] = now
            end
        end
    end

    for _, uuid in ipairs(self.removeUuids) do
        local model = self.marchInfos[uuid]
        self.marchInfos[uuid] = nil
    end
    self.removeUuids = {}
    self:checkIsNeedReqTimeUpCheck()
    if #self.removeQids > 0 then
        --移除UI队列
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_REMOVE)
    end
end

function DBTerritorialWarCarriageController:checkIsNeedReqTimeUpCheck()
    if self.m_requestTryTime >= 3 then
        return 
    end
    local state = false
    local now = WorldController:call("getTime")
    for _uuid, _time in pairs(self.m_requestMap) do
        local model = self.marchInfos[_uuid]
        if model and now >= _time+5*1000 and model.stateType == MarchStateType.StateMarch then
            state = true
            self.m_requestMap[_uuid] = now
        end
    end
    if state then
        self.m_requestTryTime = self.m_requestTryTime + 1
        utils.requestServer('world.user.march', {}, nil, function ( tbl )
            local m = tbl.m or {}
            local temp = {}
            for index, value in ipairs(m) do
                if value.carriageInfo or atoi(value.tType) == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
                    table.insert(temp, value)
                end
            end
            self:addAttackQueue(temp)
            self.m_requestTryTime = 0
            self.m_requestMap = {}
        end)
    end
    return state
end

function DBTerritorialWarCarriageController:addEscortQueue(data, isUpd)
    local uuid = data.uuid
    local marchInfo = self.marchInfos[uuid]
    local isInit = false
    if not marchInfo then
        marchInfo = Drequire("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageQueueModel").new() -- 马车形象
        isInit = true
    end
    local carr = marchInfo:parse(data,isInit)
    if carr.status ~= 3 and carr.status ~= 0 then
        self.infos[ uuid ] = carr
    end
    marchInfo:setDarts()
    self.marchInfos[uuid] = marchInfo
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD and isUpd and marchInfo then
        marchInfo:updateNode()
    end
end

--删除不是自己类型的行军信息
function DBTerritorialWarCarriageController:removeOthers()
    self.followMarchId = ""

    local removeT = {}
    for uuid, marchInfo in pairs(self.marchInfos) do
        if marchInfo.ownerType ~= PlayerType.PlayerSelf and  (not marchInfo:isDarts())  then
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

--移除所有队列
function DBTerritorialWarCarriageController:clearAllMarch()
    for uuid, marchInfo in pairs(self.marchInfos) do
        if marchInfo.ownerType == PlayerType.PlayerSelf then
            table.insert(self.removeQids, marchInfo.marchQid)
        end
    end
    self.marchInfos = {}
    self.followMarchId = ""
    self.m_requestTryTime = 0
    self.m_requestMap = {}
end

--[[********************************************************************************************
* rmAllCarriage -- 移除所有的马车                                                                *
*                  将所有马车数据 和 node节点 删除                                                *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageController:rmAllCarriage()
    local removeT = {}
    for uuid, marchInfo in pairs(self.marchInfos) do
        if marchInfo:isDarts() then
            table.insert(removeT, marchInfo.uuid)
        end
    end
    for _, uuid in ipairs(removeT) do
        if self.marchInfos[uuid] then
            self.marchInfos[uuid]:clearMarch()
            self.marchInfos[uuid] = nil
        end
    end
end

--[[********************************************************************************************
* clean -- 清除，暂停计时器，删除所有马车 和 马车行军线，数据全部清空                                   *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageController:clean()
    self:tryStopSchedule()
end

--[[********************************************************************************************
* getAngle -- 计算方向值                                                                        *
*                                                                                             *
* PARAM:                                                                                      *
*      xFrom 起点x                                                                             *
*      yFrom 起点y                                                                             *
*      xTo   终点x                                                                             *
*      yTo   终点y                                                                             *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageController:getAngle( xFrom, yFrom, xTo, yTo )
	local angle        = math.atan2( yTo - yFrom, xTo - xFrom )* 180 / math.pi 
	local direction    = math.mod( angle + 360, 360 )
    local directionStr = 0;
    angle              = 360 / 16;
    if( (direction >= 360 - angle and direction <= 360) or (direction >= 0 and direction <= angle) ) then
        directionStr = 4; -- 向东
    elseif(direction > angle and direction <= 90 - angle) then
        directionStr = 5; -- 向东北
    elseif(direction > 90 - angle and direction <= 90 + angle) then
        directionStr = 6; -- 向北
    elseif(direction > 90 + angle and direction <= 180 - angle) then
        directionStr = 7; -- 向西北
    elseif(direction > 180 - angle and direction <= 180 + angle) then
        directionStr = 0; -- 向西行军
    elseif(direction > 180 + angle and direction <= 270 - angle) then
        directionStr = 1; -- 向西南
    elseif(direction > 270 - angle and direction <= 270 + angle) then
        directionStr = 2; -- 向南
    elseif(direction > 270 + angle and direction <= 360 - angle) then
        directionStr = 3; -- 向东南
    end
    return directionStr, angle; 
end

function DBTerritorialWarCarriageController:getCarriageInfoByUuid(uuid)
    local _info = self.infos[uuid]
    if _info then 
        return _info
    end
    return nil
end

--地图点击判断是否点到队列
function DBTerritorialWarCarriageController:clickMap(param)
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

function DBTerritorialWarCarriageController:addAttackQueueOne(oneData, isNotify)
    if not oneData then return end
    local notify = false
    local playerInfo = GlobalData:call("getPlayerInfo")
    local mineUid = playerInfo:getProperty("uid")
    local selfAllianceId = playerInfo:call("getAllianceId")

    local function getDartsLocation(uuid)
        if self.marchInfos[uuid] and self.marchInfos[uuid].getLocation then
            return self.marchInfos[uuid]:getLocation()
        end
    end

    local marchInfo = self.marchInfos[oneData.uuid]
    if marchInfo and marchInfo.marchType ~= atoi(oneData.mType) then
        marchInfo:clearMarch()
        if marchInfo.ownerType == PlayerType.PlayerSelf then
            table.insert(self.removeQids, marchInfo.marchQid)
        end
        
        self.marchInfos[oneData.uuid] = nil
        marchInfo = nil
    end

    if not marchInfo then
        marchInfo = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarQueueModel").new()
        marchInfo:setDartsCb(getDartsLocation)
    end

    if marchInfo then
        marchInfo:parse(oneData)
        self.marchInfos[oneData.uuid] = marchInfo

        if marchInfo.ownerType == PlayerType.PlayerSelf then
            notify = true
        end
    end

    if isNotify and notify then
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_ADD)
    end
end

function DBTerritorialWarCarriageController:addAttackQueue(data)
    if not data then return end
    local notify = false
    for _, oneData in ipairs(data or {}) do
        self:addAttackQueueOne(oneData, false)
        notify = true
    end
    if notify then
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_ADD)
    end
end

function DBTerritorialWarCarriageController:updAttackQueueWin(data)
    local _uuid = data.uuid
    local _marchInfo = self.marchInfos[_uuid]
    if _marchInfo then
        if _marchInfo.marchType == MarchMethodType.MethodRally or _marchInfo.marchType == MarchMethodType.MethodUnion then
            for uuid, marchInfo in pairs(self.marchInfos) do
                if marchInfo and (_marchInfo.marchType == marchInfo.marchType and _uuid == marchInfo.teamUid and marchInfo.teamUid ~= marchInfo.uuid and marchInfo.ownerType == PlayerType.PlayerSelf) then
                    _uuid = marchInfo.uuid
                    break
                end
            end
        end
    else
        for uuid, marchInfo in pairs(self.marchInfos) do
            if marchInfo and  marchInfo.marchType == MarchMethodType.MethodRally or marchInfo.marchType == MarchMethodType.MethodUnion and
            (_uuid == marchInfo.teamUid and marchInfo.teamUid ~= marchInfo.uuid and marchInfo.ownerType == PlayerType.PlayerSelf) then
                _uuid = marchInfo.uuid
                break
            end
        end
    end
    local marchInfo = self.marchInfos[_uuid]
    if marchInfo then
        marchInfo.stateType = MarchStateType.StateOccupy
    end
end

function DBTerritorialWarCarriageController:updAttackQueueLose(data)
    self:addAttackQueueOne(data, true)
end

function DBTerritorialWarCarriageController:updAttackQueueSpeedUp(data)
    local marchInfo = self.marchInfos[data.uuid]
    if marchInfo then
        marchInfo.endTime = atoi(data.et)
        marchInfo.isChangingSpeed = true
    end
end

function DBTerritorialWarCarriageController:updAttackQueueDel(data)
    local marchInfo = self.marchInfos[data.uuid]
    if marchInfo then
        marchInfo.endTime = 0
        marchInfo.stateType = MarchStateType.StateReturn
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_REMOVE)
    end
end

function DBTerritorialWarCarriageController:updAttackQueueCancle(data)
    self:addAttackQueueOne(data, true)
end

local function sortByTag(m1, m2)
    if m1 and m2 then
        return m1.marchTag < m2.marchTag
    else
        return false
    end
end

--队列显示在主UI
function DBTerritorialWarCarriageController:createQueueUI(recipient)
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
                cell = require("game.dragonBattle.S11DBTerritorialWar.ui.DBTWQueueCell"):create(marchInfo.uuid, marchInfo.marchQid)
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

function DBTerritorialWarCarriageController:showTroopInfo(uuid)
    local marchInfo = self.marchInfos[uuid]
    if marchInfo then
        local path = "game.dragonBattle.S11DBTerritorialWar.throne.DBTWTroopInfoOtherView"
        if marchInfo:isDarts() then
            path = "game.dragonBattle.S11DBTerritorialWar.throne.DBTWTroopInfoView"
        end
        local view = Drequire(path):create(uuid)
        PopupViewController:addPopupView(view)
    end
end

function DBTerritorialWarCarriageController:accelerate(param)
    local data = dictToLuaTable(param)
    if data.uuid and data.itemId then
        local itemId = atoi(data.itemId)
        local tInfo = ToolController:call("getToolInfoByIdForLua",itemId)
        local itemUuid = tInfo:call("getUuid")
        if tInfo then
            local tCnt = math.max(tInfo:call("getCNT") - 1, 0)
            tInfo:call("setCNT", tCnt)
        end
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(data.uuid), "marchId")
        dict:setObject(CCString:create(itemUuid), "itemId")
        WorldMapView:call("afterMarchSpeedUp", dict)
    end
end


function DBTerritorialWarCarriageController:checkCarrCanSupport(uuid)
    local state = true
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_battle_s13_ltz") then
		local marchInfos = self:getAllMarchInfo()
        for _uuid, marchInfo in pairs(marchInfos or {}) do
            if marchInfo.ownerType == PlayerType.PlayerSelf and marchInfo.stateType == MarchStateType.StateOccupy and marchInfo.targetUuid == uuid then
                state = false
            end
        end
	end
    return state
end

-- 参与集结
function DBTerritorialWarCarriageController:dragonBattleTWCarrUnion(params)
    local uuid = params.carriageId or ""
    local marchInfo = self.marchInfos[uuid]
    if not marchInfo then return end
    if not self:checkCarrCanSupport(uuid) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("360139"))
        return
    end

    local param = {
        uuid = uuid,
        type = -181, -- 参与集结
        msgKey = "DBTW_CARRIAGE_UNION",
        targetIndex = params.targetIndex,
        haveOwner = 1,
        bType = MarchMethodType.MethodUnion,
        other = params.other,
        diyRally = params.diyRally,
        rallyEndTime = params.rallyEndTime,
        rally = params.rally,
        wtIndex = -1,
        slow = 1,
        isSuperRally = 0,
        specialMass = 0,
        duelMarch = false,
        vacantFightId = -1,
        plunder = false,
    }
    self:openBattleView(param)
end

function DBTerritorialWarCarriageController:openBattleView(params)
    local marchInfo = self.marchInfos[params.uuid]
    if not marchInfo then return end
    local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    local selfIndex = WorldController:call("getIndexByPoint", selfPoint)
    local param = {
        uuid = params.uuid,
        type = params.type,
        msgKey = params.msgKey,
        startIndex = selfIndex,
        targetIndex = params.targetIndex,
        haveOwner = params.haveOwner,
        wtIndex = params.wtIndex,
        bType = params.bType,
        other = params.other,
        rallyEndTime = params.rallyEndTime or 0,
        isSuperRally = params.isSuperRally or 0,
        specialMass = params.specialMass or 0,
        diyRally = params.diyRally or 0,
        rally = params.rally or 0,
        targetType = WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT,
        carrIndex = marchInfo.m_data.index,
    }

    local view = Drequire("game.CommonPopup.BattleView"):createViewForCarriageAttack(param)
    PopupViewController:addPopupInView(view)
end

function DBTerritorialWarCarriageController:getDBTWCarriagePos(dict,tbl)
    local carriageUuid = tbl.carriageUuid
    local marchInfo = self.marchInfos[carriageUuid]
    local point = nil
    if marchInfo then
        point = WorldController:call("getPointByIndex", tbl.m_worldIndex)
        local pos = marchInfo:getLocation()
        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD and pos then
            point = WorldController:call("getTilePointByViewPoint", pos)
        end
    end
    if dict and point then
        local str = string.format("%d,%d", point.x, point.y)
        local strXY = string.format("x:%d,y:%d", point.x, point.y)
        dict:setObject(CCString:create(str), "posStr")
        dict:setObject(CCString:create(strXY), "posStrXY")
    end
    return point
end

function DBTerritorialWarCarriageController:gotoWorldDBTWCarriage(dict,tbl)
    local carriageUuid = tbl.carriageUuid
    local marchInfo = self.marchInfos[carriageUuid]
    if marchInfo then
        local realIndex = tbl.m_worldIndex or (marchInfo.m_data.realIndex)
        local point = WorldController:call("getPointByIndex", realIndex)
        local pos = marchInfo:getLocation()
        if pos then
            point = WorldController:call("getTilePointByViewPoint", pos)
        end
        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            if tbl.fromType == "1" then
                PopupViewController:call("forceClearAll", true)
            end
            WorldMapView:call("gotoTilePoint", point)
        else
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, realIndex)
        end
    end
end

function DBTerritorialWarCarriageController:purge()
    self:tryStopSchedule()
    self.marchInfos = {}
    self.infos = {}
    self.m_requestTryTime = 0
    self.m_requestMap = {}
    unregisterScriptObserver(self, "DBTW_BASEQUEUE_UI")
    unregisterScriptObserver(self, "DBTW_COMMERCIAL_ACCELERATE")
    unregisterScriptObserver(self, "DBTW_COMMERCIAL_PURGE")
    unregisterScriptObserver(self, "DBTW_COMMERCIAL_CLEAR")
    unregisterScriptObserver(self, "DBTW_COMMERCIAL_CLICKMAP")
    _Instance = nil
end

return DBTerritorialWarCarriageController