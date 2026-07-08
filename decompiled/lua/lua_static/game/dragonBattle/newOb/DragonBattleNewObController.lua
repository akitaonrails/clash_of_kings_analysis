local DragonBattleNewObController = class("DragonBattleNewObController")

local dragonBattleNewObInstance = nil

function DragonBattleNewObController.getInstance()
    if dragonBattleNewObInstance == nil then
        dragonBattleNewObInstance = DragonBattleNewObController.new()
    end

    return dragonBattleNewObInstance
end

function DragonBattleNewObController:ctor()
    self.marchList = {}
    self.memberList = {}
    self.buildList = {}
    self.battleData = {}
    self.requestFlag = false
    self.showPersonMarch = true
end

function DragonBattleNewObController:parseData(obData)
    -- dump(obData, "parseData", 10)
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
                self.buildList[build.pointId] = build
            end
        end

        if data.bInfo then
            for _, info in ipairs(data.bInfo) do
                self.battleData[info.allianceId] = info
            end
        end

        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH")
    end
end

function DragonBattleNewObController:requestOBData()
    if self.requestFlag == false then
        local cmd = Drequire("game.command.DragonBattleOBDataCommand"):create()
        cmd:send()
    end
end

function DragonBattleNewObController:isNewOBOpen()
    local obing = GlobalData:call("shared"):getProperty("obing")
    local switch = CCCommonUtilsForLua:isFunOpenByKey("wr_new_OB")
    return obing and switch
end

-- function DragonBattleNewObController:requestAllianceWar(side)
--     local cmd = Drequire("game.command.AllianceWarCommand"):create(side)
--     cmd:send()
-- end

function DragonBattleNewObController:refreshScore(data)
    if data and data.bInfo then
        for _, info in ipairs(data.bInfo) do
            if self.battleData[info.allianceId] then
                self.battleData[info.allianceId].score = info.score
            end
        end

        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_SCORE")
    end
end

function DragonBattleNewObController:refreshMarch(data)
    -- dump(data, "DragonBattleNewObController:refreshMarch", 10)
    if data.uuid then
        self.marchList[data.uuid] = data
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_MARCH")
    end
end

function DragonBattleNewObController:refreshBuild(data)
    -- dump(data, "DragonBattleNewObController:refreshBuild", 10)
    if data.buildId then
        self.buildList[data.pointId] = data
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_BUILD")

        local dict = CCDictionary:create()
        dict:setObject(CCString:create(data.pointId), "pointId")
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_ONE_BUILD", dict)
    end
end

-- 攻击城堡的推送
function DragonBattleNewObController:flyPVPNoticeHint(data)
    -- dump(data, "DragonBattleNewObController:flyPVPNoticeHint", 10)
    local _worldTime = GlobalData:call("shared"):call("getWorldTime") 
    _worldTime = _worldTime * 1000
    _worldTime = GlobalData:call("shared"):call("renewTime", _worldTime)

    local _time = _worldTime + 1000 * 60
    local _tip = getLang("9201241",data.attAllianceName,data.attName,data.defAllianceName,data.defName)
    CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, _tip, FlyHintType.FLY_HINT_NORMAL)
end

-- 请求队列信息
function DragonBattleNewObController:requestOBMarchData(uuid)
    local cmd = Drequire("game.command.DragonBattleOBMarchDataCommand"):create(uuid)
    cmd:send()
end

function DragonBattleNewObController:refreshTrans(data)
    if data.allianceId then
        self.battleData[data.allianceId].leftPortTimes = data.num
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_TRANS")
    end
end

function DragonBattleNewObController:refreshMember(data)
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

function DragonBattleNewObController:refreshMass(data)
    if data.allianceId then
        self.battleData[data.allianceId].superMass = data.num
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_SUPERMASS")
    end
end

function DragonBattleNewObController:refreshBless(data)
    -- dump(data, "DragonBattleNewObController:refreshBless", 10)
    if data.buildId then
        self.buildList[data.pointId].switch = data.switch
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(data.pointId), "pointId")
        CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_ONE_BUILD", dict)
    end
end

function DragonBattleNewObController:getCampMembers(allianceId)
    local members = {}
    for _, member in pairs(self.memberList) do
        if member.allianceId == allianceId and member.count == "1" then
            table.insert(members, member)
        end
    end

    return members
end

function DragonBattleNewObController:getCampScore(allianceId)
    return self.battleData[allianceId] and self.battleData[allianceId].score or 0
end

function DragonBattleNewObController:getCampNum(allianceId)
    local num = 0
    for _, member in pairs(self.memberList) do
        if member.allianceId == allianceId and member.count == "1" then
            num = num + 1
        end
    end
    return num
end

function DragonBattleNewObController:getCampTrans(allianceId)
    return self.battleData[allianceId] and self.battleData[allianceId].leftPortTimes or 0
end

function DragonBattleNewObController:getCampOccupy(allianceId)
    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000

    local num = 0
    for _, build in pairs(self.buildList) do
        if build.allianceId == allianceId and build.occupyTime and nowMillis > atoi(build.occupyTime) then
            num = num + 1
        end
    end
    return num
end

function DragonBattleNewObController:getOccupyRate(allianceId)
    local rate = 0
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

function DragonBattleNewObController:getCampMass(allianceId)
    return self.battleData[allianceId] and self.battleData[allianceId].superMass or 0
end

function DragonBattleNewObController:getCampName(allianceId)
    if self.battleData[allianceId] then
        local kingdom = self.battleData[allianceId].kingdom
        local abbr = self.battleData[allianceId].abbr
        return kingdom .. "# (" .. abbr .. ")"
    end

    return ""
end

function DragonBattleNewObController:getRallyReadyData(allianceId)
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

function DragonBattleNewObController:getRallyMarchData()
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

function DragonBattleNewObController:getBuildData()
    return self.buildList
end

function DragonBattleNewObController:getBuildNameByPointId(pointId)
    if self.buildList[tostring(pointId)] then
        local buildId = self.buildList[tostring(pointId)].buildId
        local name = getLang(CCCommonUtilsForLua:call("getPropById", buildId, "name"))
        if atoi(self.buildList[tostring(pointId)].npcCount) > 0 then
            name = string.format( "%s(%s)", name, getLang("10200490"))
        end
        return name
    end

    return ""
end

function DragonBattleNewObController:getBuildDescByPointId(pointId)
    if self.buildList[tostring(pointId)] then
        local buildId = self.buildList[tostring(pointId)].buildId
        return getLang(CCCommonUtilsForLua:call("getPropById", buildId, "desc"))
    end

    return ""
end

function DragonBattleNewObController:getBuildRateByPointId(pointId)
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

function DragonBattleNewObController:updatePersonMarchTag()
    self.showPersonMarch = not self.showPersonMarch
end

function DragonBattleNewObController:purge()
    self.marchList = nil
    self.memberList = nil
    self.buildList = nil
    self.battleData = nil
    self.requestFlag = nil
    self.showPersonMarch = nil
    dragonBattleNewObInstance = nil
end

return DragonBattleNewObController