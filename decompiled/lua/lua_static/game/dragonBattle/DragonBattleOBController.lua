local DragonBattleOBController = class("DragonBattleOBController")

local dragonBattleOBInstance = nil

function DragonBattleOBController.getInstance()
    if dragonBattleOBInstance == nil then
        dragonBattleOBInstance = DragonBattleOBController.new()
    end

    return dragonBattleOBInstance
end

function DragonBattleOBController:ctor()
    self.dbs13Ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    self.m_dbCrystalCtrl = require("game.dragonBattle.DragonBattleCrystalController").getInstance()
    self.buffCtrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()

    self.marchList = {}
    self.memberList = {}
    self.buildList = {}
    self.battleData = {}
    self.buildPointIdMap = {}
    self.requestFlag = false
    self.showPersonMarch = true
end

function DragonBattleOBController:parseData(obData)
    -- dump(obData, "parseData", 10)
    local serverType = PlayerInfoController:getServerType()
    local isInDBTW = serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR
    if obData then
        self.requestFlag = true

        local data = obData

        if data.marchList then
            for _, march in ipairs(data.marchList) do
                self.marchList[march.uuid] = march
            end
        end

        if data.memberPointId then
            for _, member in ipairs(data.memberPointId) do
                self.memberList[member.uid] = member
            end
        end

        if data.build then
            for _, build in ipairs(data.build) do
                self:updateBuildData(build)
                local key = isInDBTW and build.buildId or build.buildingId
                self.buildPointIdMap[key] = build.pointId
            end
        end

        if data.bInfo then
            for _, info in ipairs(data.bInfo) do
                self.battleData[info.allianceId] = info
            end
        end

        self.dbs13Ctrl:updateDBFStage(data, true)
        self.m_dbCrystalCtrl:initDBFCenterBuildings(data.DBFCrystalCenterBuildings or {})

        if data.DBFPlayer then
            self.buffCtrl:initDBFPlayerBuff(data.DBFPlayer)
        end

        if data.DBFAllianceBuff then -- 联盟buff
            self.buffCtrl:initDBFAllianceBuff(data.DBFAllianceBuff)
        end

        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH")
    end
end

function DragonBattleOBController:requestOBData()
    if self.requestFlag == false then
        local cmd = Drequire("game.command.DragonBattleOBDataCommand"):create()
        cmd:send()
    end
end

function DragonBattleOBController:isNewOBOpen()
    local obing = GlobalData:call("shared"):getProperty("obing")
    local switch = CCCommonUtilsForLua:isFunOpenByKey("wr_new_OB")
    return obing and switch
end

-- function DragonBattleOBController:requestAllianceWar(side)
--     local cmd = Drequire("game.command.AllianceWarCommand"):create(side)
--     cmd:send()
-- end

function DragonBattleOBController:refreshScore(data)
    if data and data.bInfo then
        for _, info in ipairs(data.bInfo) do
            if self.battleData[info.allianceId] then
                self.battleData[info.allianceId].score = info.score
            end
        end

        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_SCORE")
    end
end

function DragonBattleOBController:refreshMarch(data)
    -- dump(data, "DragonBattleOBController:refreshMarch", 10)
    if data.uuid then
        self.marchList[data.uuid] = data
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_MARCH")
    end
end

function DragonBattleOBController:refreshBuild(data)
    -- dump(data, "DragonBattleOBController:refreshBuild", 10)
    if data.buildId or data.buildingId then
        self:updateBuildData(data)
        local _pointId = data.pointId
        if not _pointId then
            local buildId = self:getBuildId(data.buildingId)
            _pointId = self.buildPointIdMap[data.buildingId]
        end
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_BUILD")
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(_pointId), "pointId")
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_ONE_BUILD", dict)
    end
end

function DragonBattleOBController:updateBuildData(tbl)
    local _pointId = tbl.pointId
    local buildId = tbl.buildId
    if not _pointId then
        buildId = self:getBuildId(tbl.buildingId)
        _pointId = self.buildPointIdMap[tbl.buildingId]
    end
    local data = self.buildList[_pointId] or {}
    data.pointId = _pointId
    data.buildId = buildId
    if tbl.buildingId then
        data.buildingId = tbl.buildingId
    end
    if tbl.allianceId then
        data.allianceId = tbl.allianceId
    end
    if tbl.occupyTime then
        data.occupyTime = tbl.occupyTime
    end
    if tbl.totalSoldiers then
        data.totalSoldiers = tbl.totalSoldiers
    end
    if tbl.fixEndTime then
        data.fixEndTime = tbl.fixEndTime
    end
    if tbl.fixStartTime then
        data.fixStartTime = tbl.fixStartTime
    end
    if tbl.fixValue then
        data.fixValue = tbl.fixValue
    end
    if tbl.maxFixValue then
        data.maxFixValue = tbl.maxFixValue
    end
    if tbl.state then
        data.state = tbl.state
    end
    if tbl.stageLock then
        data.stageLock = tbl.stageLock == "1"
    end
    if tbl.marchIds then
        data.marchIds = tbl.marchIds
    end
    if tbl.nextRefreshCrystalTime then
        data.nextRefreshCrystalTime = tbl.nextRefreshCrystalTime
    end
    self.buildList[_pointId] = data
    self.buffCtrl:updateDBFBuildingBuff(tbl)
end

function DragonBattleOBController:getBuildId(buildingId)
    local buildId = CCCommonUtilsForLua:call("getPropById", buildingId, "item_id")
    return buildId
end

-- 攻击城堡的推送
function DragonBattleOBController:flyPVPNoticeHint(data)
    -- dump(data, "DragonBattleOBController:flyPVPNoticeHint", 10)
    local _worldTime = GlobalData:call("shared"):call("getWorldTime") 
    _worldTime = _worldTime * 1000
    _worldTime = GlobalData:call("shared"):call("renewTime", _worldTime)

    local _time = _worldTime + 1000 * 60
    local _tip = getLang("9201241",data.attAllianceName,data.attName,data.defAllianceName,data.defName)
    CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, _tip, FlyHintType.FLY_HINT_NORMAL)
end

-- 请求队列信息
function DragonBattleOBController:requestOBMarchData(uuid)
    local cmd = Drequire("game.command.DragonBattleOBMarchDataCommand"):create(uuid)
    cmd:send()
end

function DragonBattleOBController:refreshTrans(data)
    if data.allianceId then
        if not self.battleData[data.allianceId] then
            self.battleData[data.allianceId] = {}
        end
        self.battleData[data.allianceId].leftPortTimes = data.num
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_TRANS")
    end
end

function DragonBattleOBController:refreshMember(data)
    if data.uid then
        self.memberList[data.uid] = self.memberList[data.uid] or {}
        self.memberList[data.uid].uid = data.uid
        self.memberList[data.uid].pointId = data.pointId
        self.memberList[data.uid].count = data.count
        if data.allianceId then
            self.memberList[data.uid].allianceId = data.allianceId
        end

        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_POINT")
    end
end

function DragonBattleOBController:refreshMass(data)
    if data.allianceId then
        if not self.battleData[data.allianceId] then
            self.battleData[data.allianceId] = {}
        end
        self.battleData[data.allianceId].superMass = data.num
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_SUPERMASS")
    end
end

function DragonBattleOBController:refreshBless(data)
    -- dump(data, "DragonBattleOBController:refreshBless", 10)
    if data.buildId then
        self.buildList[data.pointId].switch = data.switch
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(data.pointId), "pointId")
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_ONE_BUILD", dict)
    end
end

function DragonBattleOBController:getCampMembers(allianceId)
    local members = {}
    for _, member in pairs(self.memberList) do
        if member.allianceId == allianceId and member.count == "1" then
            table.insert(members, member)
        end
    end

    return members
end

function DragonBattleOBController:getCampScore(allianceId)
    return self.battleData[allianceId] and self.battleData[allianceId].score or 0
end

function DragonBattleOBController:getCampNum(allianceId)
    local num = 0
    for _, member in pairs(self.memberList) do
        if member.allianceId == allianceId and member.count == "1" then
            num = num + 1
        end
    end
    return num
end

function DragonBattleOBController:getCampTrans(allianceId)
    return self.battleData[allianceId] and self.battleData[allianceId].leftPortTimes or 0
end

function DragonBattleOBController:getCampOccupy(allianceId)
    local num = 0
    local serverType = PlayerInfoController:getServerType()
    if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        for _, build in pairs(self.buildList) do
            if build.allianceId == allianceId then
                num = num + 1
            end
        end
        return num
    end

    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000
    for _, build in pairs(self.buildList) do
        if build.allianceId == allianceId and build.occupyTime and nowMillis > atoi(build.occupyTime) then
            num = num + 1
        end
    end
    return num
end

function DragonBattleOBController:getOccupyRate(allianceId)
    local rate = 0
    local serverType = PlayerInfoController:getServerType()
    if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then--todomark
        for _, build in pairs(self.buildList) do
            if build.allianceId == allianceId then
                local cfg = self:getBuildingConfigTW(build.buildId)
                if cfg and cfg.obtain == "1" then
                    rate = rate + atoi(cfg.point)
                end
            end
        end 
        return rate
    end

    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000

    for _, build in pairs(self.buildList) do
        if build.allianceId == allianceId and build.occupyTime and nowMillis > atoi(build.occupyTime) then
            local obtain = CCCommonUtilsForLua:call("getPropById", build.buildId, "obtain")
            local cityType = CCCommonUtilsForLua:call("getPropById", build.buildId, "type")
            if obtain == "1" and atoi(cityType) ~= WorldCityType.Barracks then
                local spd = CCCommonUtilsForLua:call("getPropById", build.buildId, "parm1")
                rate = rate + atoi(spd)
            end
        end
    end 

    return rate
end

function DragonBattleOBController:getCampMass(allianceId)
    return self.battleData[allianceId] and self.battleData[allianceId].superMass or 0
end

function DragonBattleOBController:getCampName(allianceId)
    if self.battleData[allianceId] then
        local kingdom = self.battleData[allianceId].kingdom
        local abbr = self.battleData[allianceId].abbr
        return kingdom .. "# (" .. abbr .. ")"
    end

    return ""
end

function DragonBattleOBController:getRallyReadyData(allianceId)
    local marchData = {}
    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000
    for _, march in pairs(self.marchList) do
        if march.allianceId == allianceId and atoi(march.arriveTime) > nowMillis and atoi(march.arriveTime) > atoi(march.marchStartTime) then
            table.insert(marchData, march)
        end
    end

    local function sort(m1, m2)
        local remain1 = atoi(m1.marchStartTime) - nowMillis
        local remain2 = atoi(m2.marchStartTime) - nowMillis
        return remain1 < remain2
    end
    table.sort(marchData, sort)
    return marchData
end

function DragonBattleOBController:getRallyMarchData()
    local marchData = {}
    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000
    for uuid, march in pairs(self.marchList) do
        if atoi(march.arriveTime) > nowMillis then
            table.insert(marchData, march)
        else
            --过期的行军队列释放掉
            self.marchList[uuid] = nil
        end
    end

    return marchData
end 

function DragonBattleOBController:getBuildData()
    return self.buildList
end

function DragonBattleOBController:getBuildDataByPointId(pointId)
    return self.buildList[tostring(pointId)]
end

function DragonBattleOBController:getBuildingIndex(_buildingId)
    local pointIndex  = self.buildPointIdMap[_buildingId]
    return pointIndex
end

function DragonBattleOBController:getBuildNameByPointId(pointId)
    local name = ""
    if self.buildList[tostring(pointId)] then
        local buildId = self.buildList[tostring(pointId)].buildId
        local serverType = PlayerInfoController:getServerType()
        if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
            local cfg = self:getBuildingConfigTW(buildId)
            name = (cfg and cfg.name) and getLang(cfg.name) or ""
        else
            name = getLang(CCCommonUtilsForLua:call("getPropById", buildId, "name"))
            if atoi(self.buildList[tostring(pointId)].npcCount) > 0 then
                name = string.format( "%s(%s)", name, getLang("10200490"))
            end
        end
        return name
    end

    return name
end

function DragonBattleOBController:getBuildDescByPointId(pointId)
    if self.buildList[tostring(pointId)] then
        local buildId = self.buildList[tostring(pointId)].buildId
        return getLang(CCCommonUtilsForLua:call("getPropById", buildId, "desc"))
    end

    return ""
end

function DragonBattleOBController:getBuildRateByPointId(pointId)
    if self.buildList[tostring(pointId)] then
        local buildId = self.buildList[tostring(pointId)].buildId
        local obtain = CCCommonUtilsForLua:call("getPropById", buildId, "obtain")
        local cityType = CCCommonUtilsForLua:call("getPropById", buildId, "type")
        if obtain == "1" and atoi(cityType) ~= WorldCityType.Barracks then
            local spd = CCCommonUtilsForLua:call("getPropById", buildId, "parm1")
            return atoi(spd)
        end
    end

    return 0
end

function DragonBattleOBController:updatePersonMarchTag()
    self.showPersonMarch = not self.showPersonMarch
end

function DragonBattleOBController:onOBBuildFixUpdate(dict)
    local data = dictToLuaTable(dict)
    self:refreshBuild(data)
    CCSafeNotificationCenter:postNotification("msg.build.fixupdate", dict)
    local pointIndex = data.pointId
    if not pointIndex then
        pointIndex = self.buildPointIdMap[data.buildingId]
    end
    local worldmap = WorldMapView:call("instance")
    if worldmap then
        worldmap:call("onRefreshDragonBuild", atoi(pointIndex))
    end
end

-- 更新建筑阶段锁定状态
function DragonBattleOBController:updateStageLockByNum(_stageNum,unlockBuildingStr)
    local vec = string.split(unlockBuildingStr,"|")
    for key, v1 in pairs(self.buildList) do
        v1.stageLock = true
        for index, v2 in ipairs(vec) do
            if v1.buildingId == v2 then
                v1.stageLock = false
                break
            end
        end
    end
end

-------------- 巨龙领土战ob start ----------------------

DragonBattleOBController.CampType = {-- -1中立, 0红, 1蓝 
    NONE = "-1",        --没有选择任何阵营
    RED  = "0",         --阵营红 
    BLUE = "1",         --阵营蓝 
}
local tipworld_tag = 7336
-- 弹出tips    --typeNum  -- 0积分;1沙漠之手转向;2重置建筑 
function DragonBattleOBController:showTipsByTypeOb(dict, typeNum)
    local data = dictToLuaTable(dict)
    data.tipsType = typeNum
    local buildingId = typeNum == 0 and data.param or data.buildingId
    if self:getMiniMapShowState() then
        data.pointId =  self.buildPointIdMap[buildingId]
        local param = luaToDict(data)
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_ONE_BUILD", param) -- 小地图
        return
    end

    local world = WorldMapView:call("instance")
    if nil == world then
        return 
    end
    local mapNode =  world:call("getCityNode")
    if mapNode then
        local pointId = self.buildPointIdMap[buildingId]
        local pt = WorldController:call("getPointByIndex", tonumber(pointId))
        local pos = WorldController:call("getViewPointByTilePoint", pt)
        Drequire("game.dragonBattle.S11DBTerritorialWar.view.DBTerritorialWarFlyTipsNode"):create(buildingId, data, mapNode, tipworld_tag, pos)
    end
end

function DragonBattleOBController:refreshDBTWScore(dict)
    local data = dictToLuaTable(dict)
    -- dump(data, "DragonBattleOBController:refreshDBTWScore", 10)
    if data.allianceId then
        local blueAID = GlobalData:call("shared"):getProperty("obAId1") 
        local redAID = GlobalData:call("shared"):getProperty("obAId2") 
        if data.allianceId == blueAID then
            self.battleData[blueAID].score = data.totalScore
            self.battleData[redAID].score = data.otherTotalScore
        else
            self.battleData[blueAID].score = data.otherTotalScore
            self.battleData[redAID].score = data.totalScore
        end
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_SCORE")
    end
    self:showTipsByTypeOb(dict,0)
end

function DragonBattleOBController:updateDBTWResetBuild(dict)
    local data = dictToLuaTable(dict)
    if data.buildingId then
        local pointId = self.buildPointIdMap[data.buildingId]
        self.buildList[pointId].allianceId = self:getAIdByCampId()
        self.buildList[pointId].totalSoldiers = 0
    end
    self:showTipsByTypeOb(dict,2)
end

function DragonBattleOBController:updateDBTWCampChange(dict)
    local data = dictToLuaTable(dict)
    local _pointId = data.pointId
    if not _pointId then
        _pointId = self.buildPointIdMap[data.buildingId]
        data.pointId = _pointId
    end
    if data.buildingId then
        if data.campId and self.buildList[_pointId] then
            self.buildList[_pointId].allianceId = self:getAIdByCampId(data.campId)
        end
        if data.totalSoldiers and self.buildList[_pointId] then
            self.buildList[_pointId].totalSoldiers = data.totalSoldiers
        end
    end
    local param = luaToDict(data)
    CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_ONE_BUILD", param) -- 小地图
    -- self:showTipsByTypeOb(dict,1)
end

 --[[********************************************************************************************
 * getMiniMapShow -- 获取小地图显示状态                                                            *
 *                                                                                             *
 *=============================================================================================]]
 function DragonBattleOBController:getMiniMapShowState()
    return self.isShowMiniMap or false
end

function DragonBattleOBController:setMiniMapShowState(state)
    self.isShowMiniMap = state
end

function DragonBattleOBController:getAIdByCampId(campId)
    if campId == DragonBattleOBController.CampType.RED then
        return GlobalData:call("shared"):getProperty("obAId2") 
    elseif campId == DragonBattleOBController.CampType.BLUE then
        return GlobalData:call("shared"):getProperty("obAId1") 
    end
    return ""
end

--获取建筑配置 
function DragonBattleOBController:getBuildingConfigTW(buildId)
    local config = luaXmlController:getGroupByKey("luaxml_dbterritorial_war_building")
    -- dump(config)
    if config[buildId] ~= nil then 
        return config[buildId]
    end
    return nil
end

-------------- 巨龙领土战ob  end ----------------------

function DragonBattleOBController:purge()
    self.marchList = nil
    self.memberList = nil
    self.buildList = nil
    self.battleData = nil
    self.buildPointIdMap = nil
    self.requestFlag = nil
    self.showPersonMarch = nil
    dragonBattleOBInstance = nil
end

return DragonBattleOBController