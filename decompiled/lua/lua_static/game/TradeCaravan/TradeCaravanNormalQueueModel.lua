local huo_tag = 111

local TradeCaravanNormalQueueModel = class("TradeCaravanNormalQueueModel", Drequire("game.TradeCaravan.TradeCaravanBaseQueueModel"))

function TradeCaravanNormalQueueModel:parse(data)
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

    if data.routeId then
        self.routeId = data.routeId
        self.points = self.m_ctrl:getRoutePoints(self.routeId)
        self.startPoint.x = atoi(data.startX)
        self.startPoint.y = atoi(data.startY)
        self.endPoint.x = self.points[#self.points].x
        self.endPoint.y = self.points[#self.points].y
    end

    if data.marchStartTime then 
        self.startTime = atoi(data.marchStartTime) 
        self.m_currentStartTime = self.startTime
    end

    if data.marchNeedTime then
        self.endTime = atoi(data.marchStartTime) + atoi(data.marchNeedTime)
        self.m_currentEndTime = self.endTime
    end

    local speedData = self.m_ctrl:getCaravanSpeedData()
    self.m_timeArray = {}
    table.insert(self.m_timeArray, self.startTime)
    table.insert(self.m_timeArray, self.startTime + speedData.time * 1000)
    local index = #self.m_timeArray
    for i=1,#self.points-1 do
        local distance = cc.pGetDistance(self.points[i+1], self.points[i])
        local time = distance / speedData.speed * 1000
        table.insert(self.m_timeArray, self.m_timeArray[index] + time)
        index = index + 1
    end
    table.insert(self.points, 1, {x = self.startPoint.x, y = self.startPoint.y})

    self.m_color = "1"
    if data.configId then
        local car_config = self.m_ctrl:getCaravanConfigById(data.configId)
        self.m_color = car_config.color
    end

    if data.ownerId then
        self.ownerInfo = {
            uid = data.ownerId,
            allianceId = "",
        }

        if data.allianceId then
            self.ownerInfo.allianceId = data.allianceId
        end
    end

    if data.marchType then self.marchType = atoi(data.marchType) end

    if data.attSkin then self.attSkin = atoi(data.attSkin) end
    if data.marchSkin then self.marchSkin = atoi(data.marchSkin) end

    if data.army then self.marchArmy = data.army end
    if data.dragonList then self.marchDragon = data.dragonList end
    if data.generalList then self.marchHero = data.generalList end

    self.m_data = data
end

function TradeCaravanNormalQueueModel:getCurrentPos()
    local now = WorldController:call("getTime")
    local startTime = self.startTime
    local endTime = self.endTime
    local startPoint = cc.p(self.startPoint.x, self.startPoint.y)
    local endPoint = cc.p(self.endPoint.x, self.endPoint.y)
    for index=2, #self.m_timeArray do
        if self.m_timeArray[index] > now then
            endTime = self.m_timeArray[index]
            startTime = self.m_timeArray[index - 1]
            startPoint = cc.p(self.points[index - 1].x, self.points[index - 1].y)
            endPoint = cc.p(self.points[index].x, self.points[index].y)
            break
        end
    end

    local timeLeft = endTime - now
    local t = 1 - timeLeft / (endTime - startTime)
    t = math.min(t, 1)
    t = math.max(t, 0)

    local startPointMap = WorldController:call("getViewPointByTilePoint", ccp(startPoint.x, startPoint.y))
    local endPointMap = WorldController:call("getViewPointByTilePoint", ccp(endPoint.x, endPoint.y))

    local xMove = (endPointMap.x - startPointMap.x) * t
    local yMove = (endPointMap.y - startPointMap.y) * t
    local posX = startPointMap.x + xMove
    local posY = startPointMap.y + yMove
    return ccp(posX, posY)
end

function TradeCaravanNormalQueueModel:update(now, dt, followMarchId)
    local setDirection = false
    local startTime = self.m_currentStartTime
    local endTime = self.m_currentEndTime
    for index=2, #self.m_timeArray do
        if self.m_timeArray[index] > now then
            if self.m_lastIndex ~= index then
                self.m_lastIndex = index
                self.m_currentEndTime = self.m_timeArray[index]
                self.m_currentStartTime = self.m_timeArray[index - 1]
                self.startPoint = cc.p(self.points[index - 1].x, self.points[index - 1].y)
                self.endPoint = cc.p(self.points[index].x, self.points[index].y)
                self.startPointMap = nil
                self.endPointMap = nil
                setDirection = true

                -- MyPrint("TradeCaravanNormalQueueModel setIndex ", index)
                -- MyPrint("TradeCaravanNormalQueueModel startPoint ", self.startPoint.x, self.startPoint.y)
                -- MyPrint("TradeCaravanNormalQueueModel endPoint ", self.endPoint.x, self.endPoint.y)
            end
            break
        end
    end

    local addFlag = false
    local timeLeft = endTime - now
    local t = 1 - timeLeft / (endTime - startTime)
    t = math.min(t, 1)
    t = math.max(t, 0)

    if not self.startPointMap and not self.endPointMap then
        self.startPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.startPoint.x, self.startPoint.y))
        self.endPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.endPoint.x, self.endPoint.y))
        -- MyPrint("TradeCaravanNormalQueueModel startPointMap ", self.startPointMap.x, self.startPointMap.y)
        -- MyPrint("TradeCaravanNormalQueueModel endPointMap ", self.endPointMap.x, self.endPointMap.y)
    end

    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if not marchNode then
        marchNode = self:createMarchNode()
        self:setMarchNodePosition(marchNode, self.startPointMap, self.endPointMap, t)
        addFlag = true
    else
        if timeLeft > 0 then
            self:setMarchNodePosition(marchNode, self.startPointMap, self.endPointMap, t)
            local str = self:getDirectionStr()
            if setDirection or self.m_directionStr ~= str then
                self:setAnimation(marchNode, str)
            else
                if self.m_data then
                    local isShow = atoi(self.m_data.interceptedTimes) > 0
                    local spine = marchNode:getChildByTag(huo_tag)
                    if isShow and not spine then
                        self:setAnimation(marchNode, str)
                    end
                end
            end
        end
    end

    if self.uuid == followMarchId then 
        self:jumpToTarget(marchNode) 
    end

    -- if setDirection then
    --     MyPrint("TradeCaravanNormalQueueModel =================================================")
    -- end

    return addFlag
end

function TradeCaravanNormalQueueModel:setMarchNodePosition(marchNode, startPointMap, endPointMap, t)
    local xMove = (endPointMap.x - startPointMap.x) * t
    local yMove = (endPointMap.y - startPointMap.y) * t
    local posX = startPointMap.x + xMove
    local posY = startPointMap.y + yMove
    marchNode:setPosition(posX, posY)
end

function TradeCaravanNormalQueueModel:setAnimation(marchNode, str)
    local animationObj = marchNode:call("getAnimationObj")
    if animationObj then
        animationObj:setAnimation(0, str, true)
        self:showFire(marchNode, str)
        self.m_directionStr = str
        -- MyPrint("TradeCaravanNormalQueueModel directionStr ", str)
    end
end

function TradeCaravanNormalQueueModel:updateFire()
    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if marchNode then
        self:setAnimation(marchNode, self.m_directionStr)
    end
end

function TradeCaravanNormalQueueModel:getDirectionStr()
    local directionStr = ""
    local direction = self:getDirection()
    return "walk_" .. direction
end

function TradeCaravanNormalQueueModel:showFire(marchNode, directionStr)
    local isShow = atoi(self.m_data.interceptedTimes) > 0
    local spine = marchNode:getChildByTag(huo_tag)
    if spine then
        spine:setAnimation(0, directionStr, true) 
        spine:setVisible(isShow)
        return
    end
    local spine = self.m_ctrl:createAnimation("sk_trade_carHuo.atlas", "sk_trade_carHuo.json")
    if spine then
        marchNode:addChild(spine)
        spine:setTag(huo_tag)
        spine:setAnimation(0, directionStr, true) 
        spine:setVisible(isShow)
    end
end

function TradeCaravanNormalQueueModel:createMarchNode()
    local direction = self:getDirection()
    local directionStr = self:getDirectionStr()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. "sk_trade_car" .. self.m_color .. ".atlas"
    local json = rootPath .. "skinparticle/" .. "sk_trad_car" .. self.m_color .. ".json"
    local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", json, atlas, directionStr, "", "", "")
    if marchNode then 
        WorldMapView:call("addAvatarMarchNodeToBatch", marchNode)
        self:setAnimation(marchNode, directionStr)
    else
        --骆驼队列
        marchNode = IFAvatarMarchSkNode:call("createForLua", 12000986, 0, direction)
        if marchNode then
            WorldMapView:call("addAvatarMarchNodeToBatch", marchNode)
        else
            marchNode = cc.Node:create()
            WorldMapView:call("getMapMarchNode"):addChild(marchNode)
        end
    end
    marchNode:setTag(self.marchTag)
    return marchNode
end

return TradeCaravanNormalQueueModel