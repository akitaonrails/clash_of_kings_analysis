local SBFMBezierQueueModel = class("SBFMBezierQueueModel", Drequire("game.SkyBattlefield.SBFMineEscort.model.SBFMBaseQueueModel"))


local MarchStateType = 
{
    MarchState_March = 0,
    MarchState_Occupy=1,
}

function SBFMBezierQueueModel:parse(data)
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

    local accelerate = false
    if data.endTime then 
        local endTime = atoi(data.endTime) 
        accelerate = (self.endTime ~= endTime)
        self.endTime = endTime
    end

    if data.startPoint then
        if self.startPoint.x ~= atoi(data.startPoint.x) or self.startPoint.y ~= atoi(data.startPoint.y) then
            self.startPointMap = nil  -- 坐标变了，清除视图坐标缓存，下帧重新计算
        end
        self.startPoint.x = atoi(data.startPoint.x)
        self.startPoint.y = atoi(data.startPoint.y)
    end

    if data.endPoint then
        if self.endPoint.x ~= atoi(data.endPoint.x) or self.endPoint.y ~= atoi(data.endPoint.y) then
            self.endPointMap = nil
        end
        self.endPoint.x = atoi(data.endPoint.x)
        self.endPoint.y = atoi(data.endPoint.y)
    end

    if data.caravanPoint then
        if self.caravanPoint.x ~= atoi(data.caravanPoint.x) or self.caravanPoint.y ~= atoi(data.caravanPoint.y) then
            self.caravanPointMap = nil
        end
        self.caravanPoint.x = atoi(data.caravanPoint.x)
        self.caravanPoint.y = atoi(data.caravanPoint.y)
    end

    if accelerate then
        self.startPointMap = nil
        self.endPointMap = nil
        self.caravanPointMap = nil
    end

    if data.startTime then self.startTime = atoi(data.startTime) end

    if data.ownerInfo then self.ownerInfo = data.ownerInfo end
    if data.marchType then self.marchType = atoi(data.marchType) end
    if data.obtainStartTime then self.obtainStartTime = atoi(data.obtainStartTime) end
    if data.obtainEndTime then self.obtainEndTime = atoi(data.obtainEndTime) end
    if data.tmpPointId then
        self.tmpPointId = atoi(data.tmpPointId)
    else
        self.tmpPointId = 0
    end

    if data.targetUuid then self.targetUuid = data.targetUuid end

    if data.attSkin then self.attSkin = atoi(data.attSkin) end
    if data.marchSkin then self.marchSkin = atoi(data.marchSkin) end

    if data.army then self.marchArmy = data.army end
    if data.dragonList then self.marchDragon = data.dragonList end
    if data.generalList then self.marchHero = data.generalList end
   
    if data.teamId then self.teamId = data.teamId end
    
   
    if data.newGeneralList then self.newGeneralList = data.newGeneralList end
    
    
    self.m_marchAtion = MarchStateType.MarchState_March

    if data.waitTime then self.waitTime = atoi(data.waitTime) end
    if data.state then self.m_marchAtion = atoi(data.state) end
    
    if data.teamId then self.teamId = data.teamId end
    if data.team then self.team = data.team end

    if data.teamType then self.teamType = data.teamType or "0" end

end 

function SBFMBezierQueueModel:setDartsCb(dartsCb)
    self.dartsCb = dartsCb
end


function SBFMBezierQueueModel:checkOverTime(dt)
    local now = WorldController:call("getTime")
    local endTime = self.endTime
    -- if self.obtainInfo then
    --     endTime = self.obtainEndTime
    -- end

    if self.m_marchAtion  == MarchStateType.MarchState_Occupy then 
        return 
    end 
    if endTime < now  then
        self:clearMarch()

        if self.ownerType == PlayerType.PlayerSelf then
            if self:isBack() then
                CCCommonUtilsForLua:call("flyHint", "march_icon.png", getLang("136002"), getLang("136003", self.ownerInfo.name), 2, 0, true)
            end
            return self.uuid, self.marchQid
        end

        return self.uuid
    end
end


function SBFMBezierQueueModel:marchUpdate(now, dt, followMarchId)

    local addFlag = false
    
    local t = (now - self.startTime) / (self.endTime - self.startTime)
    t = t > 1 and 1 or t

    if not self.startPointMap then
        self.startPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.startPoint.x, self.startPoint.y))
    end

    if not self.endPointMap then
        self.endPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.endPoint.x, self.endPoint.y))
    end

    if not self.caravanPointMap then
        self.caravanPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.caravanPoint.x, self.caravanPoint.y))
    end

    local oneMinusT = 1 - t
    local x = math.pow(oneMinusT, 2) * self.startPointMap.x + 2 * t * oneMinusT * self.caravanPointMap.x + math.pow(t, 2) * self.endPointMap.x
    local y = math.pow(oneMinusT, 2) * self.startPointMap.y + 2 * t * oneMinusT * self.caravanPointMap.y + math.pow(t, 2) * self.endPointMap.y

    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if not marchNode then
        marchNode = self:createMarchNode()
        addFlag = true
    end
    marchNode:setPosition(x, y)

    if self.dartsCb then
        local dx, dy = self.dartsCb(self.targetUuid)
        if dx and dy then
            local marchLine = WorldMapView:call("getMarchLineByTag", self.marchTag)
            if not marchLine then 
                marchLine = self:createMarchLine() 
                addFlag = true
            end
            
            marchLine:call("updateStartAndEnd", ccp(x, y), ccp(dx, dy))
        end
    end

    if self.uuid == followMarchId then self:jumpToTarget(marchNode) end

    return addFlag


end

function SBFMBezierQueueModel:createMarchNode()
    local marchNode
    local direction = self:getDirection()
    if self.teamType == "3" then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local atcion = "walk"
        local tmpAniName  = "walk_%d"
        local spineName = "sk_skyMarch_jijie_" ..atcion
        local json = rootPath.. spineName..".json"
        local atlas = rootPath.. spineName..".atlas"
        local aniName = string.format(tmpAniName, direction)
        marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", json, atlas, aniName, "", "", "")
    else
       if self.marchSkin > 0 or self.attSkin > 0 then
            marchNode = IFAvatarMarchSkNode:call("createForLua", self.marchSkin, self.attSkin, direction)
        end
    end
    if marchNode then
        WorldMapView:call("addAvatarMarchNodeToBatch", marchNode)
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

function SBFMBezierQueueModel:isOccupy()

    return self.m_marchAtion  == MarchStateType.MarchState_Occupy
end 
function SBFMBezierQueueModel:update(now, dt, followMarchId)
   

    if self.m_marchAtion  == MarchStateType.MarchState_Occupy then 
        
        local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
        if  marchNode then
            self:clearMarch()
        end 
      
        return false 
     
    else 
        return self:marchUpdate(now, dt, followMarchId)
    end 

end

return SBFMBezierQueueModel