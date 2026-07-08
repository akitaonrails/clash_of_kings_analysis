local SBFMAssembleQueueModel = class("SBFMAssembleQueueModel", Drequire("game.SkyBattlefield.SBFMineEscort.model.SBFMBaseQueueModel"))

 local MarchStateType = 
{
    MarchState_March = 0,
    MarchState_Occupy=1,
}


local SkyMarchAction = 
{
   NONE = 0,
   WALK = 1,
   STOP = 2,
   OVER = 3,
}


--没有行军线只有倒计时  发起集结的行军
function SBFMAssembleQueueModel:parse(data)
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
    if data.state then self.m_state = atoi(data.state) end
    if data.newGeneralList then self.newGeneralList = data.newGeneralList end

    self.m_marchAtion = MarchStateType.MarchState_March
    if data.state then self.m_marchAtion = atoi(data.state) end
    if data.waitTime then self.waitTime = atoi(data.waitTime) end
    
    if data.teamId then self.teamId = data.teamId end
    if data.team then self.team = data.team end

    if data.teamType then self.teamType = atoi(data.teamType or 0) end
end

function SBFMAssembleQueueModel:update(now, dt, followMarchId)
   
end


function SBFMAssembleQueueModel:checkOverTime(dt)
    local now = WorldController:call("getTime")
    local endTime = self.endTime
    -- if self.obtainInfo then
    --     endTime = self.obtainEndTime
    -- end
     if self.m_marchAtion  == MarchStateType.MarchState_Occupy then 
        
        return 
    end 

    if endTime < now  or self.m_state == SkyMarchAction.OVER then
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

return SBFMAssembleQueueModel