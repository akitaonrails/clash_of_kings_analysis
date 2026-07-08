 SBFMNormalQueueModel = class("SBFMNormalQueueModel", Drequire("game.SkyBattlefield.SBFMineEscort.model.SBFMBaseQueueModel"))


 local MarchStateType = 
{
    MarchState_March = 0,
    MarchState_Occupy=1,
}

function SBFMNormalQueueModel:parse(data)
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

    if data.startPoint then
        self.startPoint.x = atoi(data.startPoint.x)
        self.startPoint.y = atoi(data.startPoint.y)
    end

    if data.endPoint then
        self.endPoint.x = atoi(data.endPoint.x)
        self.endPoint.y = atoi(data.endPoint.y)
    end

    if data.startTime then 
        self.startTime = atoi(data.startTime) 
    end

    if data.endTime then
        self.endTime = atoi(data.endTime)
    end

    if data.marchType then self.marchType = atoi(data.marchType) end
    if data.ownerInfo then self.ownerInfo = data.ownerInfo end

    if data.attSkin then self.attSkin = atoi(data.attSkin) end
    if data.marchSkin then self.marchSkin = atoi(data.marchSkin) end

    if data.army then self.marchArmy = data.army end
    if data.dragonList then self.marchDragon = data.dragonList end
    if data.generalList then self.marchHero = data.generalList end
   
    if data.newGeneralList then self.newGeneralList = data.newGeneralList end
    
    self.m_marchAtion = MarchStateType.MarchState_March
    if data.state then self.m_marchAtion = atoi(data.state) end
    if data.waitTime then self.waitTime = atoi(data.waitTime) end
    
    if data.teamId then self.teamId = data.teamId end
    if data.team then self.team = data.team end

  

    if self.m_marchAtion  == MarchStateType.MarchState_Occupy then 
        self:clearMarch()
    end 
end

function SBFMNormalQueueModel:checkOverTime(dt)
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


function SBFMNormalQueueModel:marchUpdate(now, dt, followMarchId)

    local addFlag = false
    local timeLeft = self.endTime - now
    local t = 1 - timeLeft / (self.endTime - self.startTime)
    t = math.min(t, 1)
    t = math.max(t, 0)

    if not self.startPointMap and not self.endPointMap then
        self.startPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.startPoint.x, self.startPoint.y))
        self.endPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.endPoint.x, self.endPoint.y))
    end

    local marchLine = WorldMapView:call("getMarchLineByTag", self.marchTag)
    if not marchLine then 
        marchLine = self:createMarchLine() 
        addFlag = true
    end

    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if not marchNode then
        marchNode = self:createMarchNode()
        local xMove = (self.endPointMap.x - self.startPointMap.x) * t
        local yMove = (self.endPointMap.y - self.startPointMap.y) * t
        local posX = self.startPointMap.x + xMove
        local posY = self.startPointMap.y + yMove
        marchNode:setPosition(posX, posY)
        addFlag = true
    else
        if timeLeft > 0 then
            local x, y = marchNode:getPosition()
            local xSpeed = (self.endPointMap.x - x) / timeLeft
            local ySpeed = (self.endPointMap.y - y) / timeLeft
            local nx = x + xSpeed * dt * 1000
            local ny = y + ySpeed * dt * 1000
            marchNode:setPosition(nx, ny)
        end
    end

    if self.uuid == followMarchId then self:jumpToTarget(marchNode) end

    return addFlag

end 
function SBFMNormalQueueModel:update(now, dt, followMarchId)

   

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




function SBFMNormalQueueModel:isOccupy()

    return self.m_marchAtion  == MarchStateType.MarchState_Occupy
end 

return SBFMNormalQueueModel