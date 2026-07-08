-- @Author: yanwei
-- @Date: 2022-07-28 10:44:35
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-28 10:44:35
-- 第三阶段刷新boss位置与行军线
local TutorialBossMarch = class('TutorialBossMarch')

function TutorialBossMarch:ctor()
    self.control = TutorialBossController:getInstance()
    self.bossModel = self.control:getBossModel()
    if not self.bossModel:isLoadData() then
        return
    end
    self.m_load = true
    local bornPoint = self.bossModel:getBossDataByKey('bornPoint')
    bornPoint = tonumber(bornPoint or 0)
    local thronePoint = self.bossModel:getBossDataByKey('thronePoint')
    thronePoint = tonumber(thronePoint or 0)
    local pathNeedTime = self.bossModel:getBossDataByKey('pathNeedTime')
    pathNeedTime = tonumber(pathNeedTime or 0)
    local startTileP = WorldController:call("getPointByIndex", bornPoint)
    local endTileP = WorldController:call("getPointByIndex", thronePoint)
    self.m_endViewPoint = WorldController:call("getViewPointByTilePoint", endTileP)
    local startViewPoint = WorldController:call("getViewPointByTilePoint", startTileP)
    local totalTime = pathNeedTime
    local distance = ccpDistance(startViewPoint, self.m_endViewPoint)
    self.speed = math.max(distance / totalTime ,1)
    self.m_marchTag = 0 --行军线的tag
    self.m_bossId = self.bossModel:getBossDataByKey('bossId')

    self:schedule()
end

function TutorialBossMarch:schedule()
    if self.m_entry then
        self:unSchedule()
    end
	self.m_entry = scheduleLuaScriptFunc(self, self.update)
end

function TutorialBossMarch:unSchedule()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

function TutorialBossMarch:update()
    -- 每帧刷新 
    if self.m_marchTag == 0 then
        self.m_marchTag = WorldController:call("getMarchTag")
    end
    -- boss位置
    local curIndex, curViewPoint = self.bossModel:getCurMarchViewPoint()
    if not curIndex then
        return
    end
    self.m_curViewPoint = curViewPoint
    -- boss行军
    if not self.m_marchNode then
        self.m_marchNode  = self:createMarchNode()
    end
    self.m_marchNode:setPosition(curViewPoint.x, curViewPoint.y)
    -- 行军线
    self:refreshMarchLine()
end

function TutorialBossMarch:createMarchNode()
    local mapMarchNode =  WorldMapView:call("getMapMarchNode")
    local marchNode = cc.Node:create()
    mapMarchNode:addChild(marchNode)
    --创建boss
    self.control:addBossSpine(self.m_bossId,marchNode,false)
    marchNode:setTag(self.m_marchTag)
    return marchNode
end

function TutorialBossMarch:refreshMarchLine()
    local src = self.m_curViewPoint
    local dst = self.m_endViewPoint
    local marchLine = WorldMapView:call("getMarchLineByTag", self.m_marchTag)
    if not marchLine then
        marchLine = CCLineBatchedSprite:call("createForLua", "foot64.png", src, dst, 40, self.speed)
        marchLine:setColor(cc.c3b(0, 255, 0))
        marchLine:setTag(self.m_marchTag)
        WorldMapView:call("addMarchLine", marchLine)
    else
        marchLine:call("updateStartAndEnd", src, dst)
    end
    return marchLine
end

function TutorialBossMarch:clearMarch()
    if not self.m_load then
        return
    end
    self:unSchedule()
    
    local world = WorldMapView:call("instance")
    if not world then return end
    
    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        drawRoadNode:removeChildByTag(self.m_marchTag)
    end

    local marchNode = world:call("getMapMarchNode")
    if marchNode then
        marchNode:removeChildByTag(self.m_marchTag)
    end
end

return TutorialBossMarch