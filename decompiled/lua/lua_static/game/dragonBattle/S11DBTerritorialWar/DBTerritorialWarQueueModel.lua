local DBTerritorialWarQueueModel = class("DBTerritorialWarQueueModel", Drequire("game.commercialDarts.model.BaseQueueModel"))

function DBTerritorialWarQueueModel:parse(data)
    if data.uuid then
        self.uuid = data.uuid
    end
    
    --地图用
    if self.marchTag == 0 then
        self.marchTag = WorldController:call("getMarchTag")
    end

    --队列用
    if self.marchQid == 0 then
        self.marchQid = QueueController:call("getQID", QueueType.TYPE_MARCH) + self.marchTag
    end
    if data.sp then
        self.startPointIndex = atoi(data.sp)
        local srcPoint = WorldController:call("getPointByIndex", atoi(data.sp))
        data.startPoint = srcPoint
    end
    if data.dp then
        self.endPointIndex = atoi(data.dp)
        local endPoint = WorldController:call("getPointByIndex", atoi(data.dp))
        data.endPoint = endPoint
    end

    if data.startPoint then
        self.startPoint.x = atoi(data.startPoint.x)
        self.startPoint.y = atoi(data.startPoint.y)
    end

    if data.endPoint then
        self.endPoint.x = atoi(data.endPoint.x)
        self.endPoint.y = atoi(data.endPoint.y)
    end
    self.startPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.startPoint.x, self.startPoint.y))
    self.endPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.endPoint.x, self.endPoint.y))

    self.startTime = atoi(data.st) 
    self.endTime = atoi(data.et)
    self.allianceTeamCreateTime = data.tct and atoi(data.tct) or -1
    local mt = self.endTime -  self.startTime
    if data.mt then
        mt = atoi(data.mt)
    end
    self.mt = mt
    self.allianceTeamId = data.tId or ""
    self.teamUid = data.team or ""

    if data.mType then self.marchType = atoi(data.mType) end
    if data.ownerInfo then self.ownerInfo = data.ownerInfo end

    if data.attSkin then self.attSkin = atoi(data.attSkin) end
    if data.marchSkin then self.marchSkin = atoi(data.marchSkin) end

    if data.army then self.marchArmy = data.army end
    if data.dragonList then self.marchDragon = data.dragonList end
    if data.generalList then self.marchHero = data.generalList end

    if data.sType then self.stateType = atoi(data.sType) end
    if data.oType then self.ownerType = atoi(data.oType) end
    if data.tType then self.targetType = atoi(data.tType) end
    if data.targetUuid then self.targetUuid = data.targetUuid end
    if data.carriageInfo then 
        self.carriageInfo = data.carriageInfo 
        self.m_carriageUuid = data.carriageInfo.uuid
        self.targetUuid = data.carriageInfo.uuid
    end
    if data.ouid then self.ouid = data.ouid end
    if data.tali then self.marchToIndexLeague = data.tali end
    self.leagueAsn = data.asn or ""
    self.playerName = data.o or ""

    self:updatePlayerDragon()
end

function DBTerritorialWarQueueModel:update(now, dt, followMarchId)
    -- 集结中的没有行军线
    local rallyState = self:getRallyState()
    if rallyState == 2 then
        return false
    end
    if self.stateType == MarchStateType.StateOccupy then
        return false
    end

    local addFlag = false
    local timeLeft = self.endTime - now
    local t = 1 - timeLeft / (self.endTime - self.startTime)
    t = math.min(t, 1)
    t = math.max(t, 0)
    
    local src = self.startPointMap
    local dst = self.endPointMap
    if self.dartsCb and self.stateType == MarchStateType.StateMarch then--self.stateType ~= MarchStateType.StateReturn
        local dx, dy = self.dartsCb(self.targetUuid)
        if dx then
            dst = ccp(dx, dy)
        end
    end
    self:refreshMarchLine(src, dst, self.marchTag)

    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if not marchNode then
        marchNode = self:createMarchNode()
        addFlag = true
    end
    local xMove = (dst.x - src.x) * t
    local yMove = (dst.y - src.y) * t
    local posX = src.x + xMove
    local posY = src.y + yMove
    marchNode:setPosition(posX, posY)

    if self.uuid == followMarchId then self:jumpToTarget(marchNode) end

    return addFlag
end

function DBTerritorialWarQueueModel:refreshMarchLine(src, dst, tag)
    local marchLine = WorldMapView:call("getMarchLineByTag", tag)
    if not marchLine then 
        marchLine = CCLineBatchedSprite:call("createForLua", "foot64.png", src, dst, 40, 10)
        if self.ownerType == PlayerType.PlayerOther then
            marchLine:setColor(cc.c3b(255, 0, 0))
        else
            marchLine:setColor(cc.c3b(0, 255, 0))
        end
        marchLine:setTag(tag)
        WorldMapView:call("addMarchLine", marchLine)
    else
        marchLine:call("updateStartAndEnd", src, dst)
    end
    return marchLine
end

function DBTerritorialWarQueueModel:createMarchNode()
    local marchNode
    if self.marchSkin > 0 or self.attSkin > 0 then
        local direction = self:getDirection()
        marchNode = IFAvatarMarchSkNode:call("createForLua", self.marchSkin, self.attSkin, direction)
        if marchNode then
            WorldMapView:call("addAvatarMarchNodeToBatch", marchNode)
        end
    end

    if not marchNode then
        local info = 
        {
            uuid = self.uuid,
            sp = tostring(WorldController:call("getIndexByPoint", ccp(math.floor(self.startPoint.x), math.floor(self.startPoint.y)))),
            dp = tostring(WorldController:call("getIndexByPoint", ccp(math.floor(self.endPoint.x), math.floor(self.endPoint.y)))),
            st = tostring(self.startTime),
            et = tostring(self.endTime),
            marchTag = tostring(self.marchTag),
            army = self.marchArmy,
            dragonList = self.marchDragon,
            generalList = self.marchHero,
        }

        marchNode = WorldMapView:call("createMarchArmyByFakeInfo", luaToDict(info))
    end
    marchNode:setTag(self.marchTag)
    return marchNode
end

function DBTerritorialWarQueueModel:checkOverTime(dt)
    local now = WorldController:call("getTime")
    local endTime = self.endTime
    if endTime < now then
        self:clearMarch()
        if self.ownerType == PlayerType.PlayerSelf then
            if self.stateType == MarchStateType.StateReturn then
                return self.uuid, self.marchQid
            end
            -- if self:isBack() and self.playerName then
            --     CCCommonUtilsForLua:call("flyHint", "march_icon.png", getLang("136002"), getLang("136003", self.playerName), 2, 0, true)
            -- end
            return nil, nil, self.uuid
        end
        if self.stateType == MarchStateType.StateReturn then
            return self.uuid, self.marchQid
        end
        return nil
    end
    return nil
end

function DBTerritorialWarQueueModel:setDartsCb(dartsCb)
    self.dartsCb = dartsCb
end

function DBTerritorialWarQueueModel:isBack()
    return self.stateType == MarchStateType.StateReturn
end

function DBTerritorialWarQueueModel:isOccupy()
    return self.stateType == MarchStateType.StateOccupy
end

function DBTerritorialWarQueueModel:updatePlayerDragon()
    self.playerDragon = {}
    for _, dragon in ipairs(self.marchDragon) do
        if dragon.userId and dragon.itemId then
            self.playerDragon[dragon.userId] = dragon.itemId
        end
    end
end

function DBTerritorialWarQueueModel:getPlayerDragons()
    return self.playerDragon or {}
end

function DBTerritorialWarQueueModel:getRallyState()
    local state = -1 -- 1返回 2集结 3驻守 4行军 
    if self.marchType == MarchMethodType.MethodRally or self.marchType == MarchMethodType.MethodUnion then
        local now = WorldController:call("getTime")
        state = 4
        if self.marchType == MarchMethodType.MethodRally then
            if self.stateType == MarchStateType.StateOccupy then
                state = 3
                if self.allianceTeamCreateTime>0 and now < self.startTime then
                    state = 2
                end
            end
        end
        if self.marchType == MarchMethodType.MethodUnion and self.stateType == MarchStateType.StateOccupy then
             state = 3
            if self.allianceTeamCreateTime>0 and now < self.startTime then
                state = 2
            end
        end
        if self.stateType == MarchStateType.StateReturn then
            state = 1
        end
    end
    return state
end

return DBTerritorialWarQueueModel