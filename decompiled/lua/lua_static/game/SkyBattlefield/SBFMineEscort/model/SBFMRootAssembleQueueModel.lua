local SBFMRootAssembleQueueModel =
    class("SBFMRootAssembleQueueModel", Drequire("game.SkyBattlefield.SBFMineEscort.model.SBFMBaseQueueModel"))

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

local utils = cc.FileUtils:getInstance()

local AngleConst = 180 / math.pi
local AniAngle = 22.5

local SkyMarchAction = {
    NONE = 0,
    WALK = 1,
    STOP = 2,
    OVER = 3,
    BUILD = 4 -- 建筑状态
}

function getDir(type)
    if type == "1" then
        return 2
    elseif type == "2" then
        return 4
    elseif type == "3" then
        return 3
    elseif type == "4" then
        return 1
    end

    return 1
end

function SBFMRootAssembleQueueModel:parse(data, isInit)
    local isCleanMarchLine = false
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
        if atoi(data.startPoint.x) ~= self.startPoint.x or atoi(data.startPoint.y) ~= self.startPoint.y then
            isCleanMarchLine = true
        end
        self.startPoint.x = atoi(data.startPoint.x)
        self.startPoint.y = atoi(data.startPoint.y)
    end

    if data.endPoint then
        if atoi(data.endPoint.x) ~= self.endPoint.x or atoi(data.endPoint.y) ~= self.endPoint.y then
            isCleanMarchLine = true
        end

        self.endPoint.x = atoi(data.endPoint.x)
        self.endPoint.y = atoi(data.endPoint.y)
    end

    if data.marchUuid then
        self.escortUuid = data.marchUuid
    else
        self.escortUuid = ""
    end

    if data.startTime then
        self.startTime = atoi(data.startTime)
    end
    if data.endTime then
        self.endTime = atoi(data.endTime)
    end

    if data.configId then
        if self.configId ~= "" and self.configId ~= data.configId then
            self.recreate = true
        end
        self.configId = data.configId
    end

    self.obtainStartTime = 0
    self.obtainEndTime = 0

    if data.state then
        self.m_state = atoi(data.state)
    end
    if data.obtainStartTime then
        self.obtainStartTime = atoi(data.obtainStartTime)
    end
    if data.obtainEndTime then
        self.obtainEndTime = atoi(data.obtainEndTime)
    end
    if data.obtainNeedTime then
        self.obtainNeedTime = atoi(data.obtainNeedTime)
    end
    if data.ownerInfo then
        self.ownerInfo = data.ownerInfo
    end

    if data.teamId then
        self.teamId = data.teamId
    end

    if data.obtainCampId then
        self.obtainCampId = atoi(data.obtainCampId or -1)
    end

    if data.campId then
        self.campId = tonumber(data.campId == "" and -1 or data.campId)
    end

    if data.sky_temporary_camp_id then
        self.sky_temporary_camp_id = atoi(data.sky_temporary_camp_id or -1)
    end

    if data.protectTime then
        self.protectTime = atoi(data.protectTime or -1)
    end

    if data.type then
        self.type = atoi(data.type)
    end

    if data.startStation then
        self.startStation = atoi(data.startStation)
    end

    if data.angelType then
        self.angelType = data.angelType
    end

    self.currCampId = skyController.getInstance():getMarchCampId(data)

    self.tmpPos = {}
    if data.tmpPointId then
        self.tmpPointId = atoi(data.tmpPointId)
        self.startPointMap = nil
        self.endPointMap = nil
    else
        self.tmpPointId = 0
    end

    if data.totalTime then
        self.totalTime = atoi(data.totalTime)
    end
    if data.baseRate then
        self.baseRate = atoi(data.baseRate)
    end
    if data.attSkin then
        self.attSkin = atoi(data.attSkin)
    end
    if data.marchSkin then
        self.marchSkin = atoi(data.marchSkin)
    end

    self.indexNum = -1
    if data.indexNum then
        self.indexNum = atoi(data.indexNum)
    end

    if isCleanMarchLine and (not isInit) then --如果起止点发生变化，步行中只重建行军线，避免重播出发动画
        self.startPointMap = nil
        self.endPointMap = nil
        self:clearMarch()
    end
    self.count = 0
    self.count1 = 0

    self.icon1 = nil
    self.icon2 = nil
end

function SBFMRootAssembleQueueModel:setOwnerType(mineUid, campId)
    if self.ownerInfo.uid == mineUid then
        --抢了别人的镖车 嘿嘿
        self.ownerType = PlayerType.PlayerSelf
        self:notifyCDView()
    elseif campId ~= -1 and tonumber(self.currCampId) == tonumber(campId) then
        self.ownerType = PlayerType.PlayerAlliance
    else
        local beforeOwnerType = self.ownerType
        self.ownerType = PlayerType.PlayerOther
        if beforeOwnerType == PlayerType.PlayerSelf then
            return self.marchQid
        end
    end
end

function SBFMRootAssembleQueueModel:isBuild()
    return self.m_state == SkyMarchAction.STOP
end

function SBFMRootAssembleQueueModel:getAngleByPos(p1, p2)
    local x = p2.x - p1.x
    local y = p2.y - p1.y
    return math.atan2(y, x) * AngleConst
end

function SBFMRootAssembleQueueModel:getDirection()
    local angle = self:getAngleByPos(self.endPointMap, self.startPointMap)
    angle = angle + 360
    angle = angle % 360

    local direction = 0
    if (angle >= 360 - AniAngle and angle <= 360) or (angle >= 0 and angle <= AniAngle) then
        direction = 0
    elseif angle > AniAngle and angle <= 90 - AniAngle then
        direction = 1
    elseif angle > 90 - AniAngle and angle <= 90 + AniAngle then
        direction = 2
    elseif angle > 90 + AniAngle and angle <= 180 - AniAngle then
        direction = 3
    elseif angle > 180 - AniAngle and angle <= 180 + AniAngle then
        direction = 4
    elseif angle > 180 + AniAngle and angle <= 270 - AniAngle then
        direction = 5
    elseif angle > 270 - AniAngle and angle <= 270 + AniAngle then
        direction = 6
    elseif angle > 270 + AniAngle and angle <= 360 - AniAngle then
        direction = 7
    end

    return direction
end

function SBFMRootAssembleQueueModel:createMarchNode()
    -- local directionStr = ""
    local flipX = false

    local direction = 0
    if self:isBuild() then
        -- direction = getDir(tostring(self.startStation))
        direction = self:getDirection()
    else
        direction = self:getDirection()
    end

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

    -- local godds  =  skyController.getInstance():getGoodsSpineAndName(tonumber(self.angelType))

    -- local goddsSpine ,name  =  skyController.getInstance():getGoodsSpineAndName(tonumber(1))

    local atcion = (self.m_state == SkyMarchAction.WALK) and "walk" or "stand"
    local tmpAniName = (self.m_state == SkyMarchAction.WALK) and "walk_%d" or "xx_%d"
    local spineName = "sk_skyMarch_zhanche_" .. atcion
    local json = rootPath .. spineName .. ".json"
    local atlas = rootPath .. spineName .. ".atlas"

    --   local json =  rootPath.. "sk_"..goddsSpine.."_"..atcion..".json"
    -- local atlas =  rootPath.. "sk_"..goddsSpine.."_"..atcion..".atlas"

    local aniName = string.format(tmpAniName, direction)

    local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", json, atlas, aniName, "", "", "")

    --  local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", skin_json, skin_file, aniName, skin, slot, attachment)
    if marchNode then
        WorldMapView:call("addAvatarMarchNodeToBatch", marchNode)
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

    local curTime = self.protectTime / 1000 - getTimeStamp()
    if curTime > 0 then
        local project = skyController.getInstance():addProtect(ccp(0, 220), 9998)
        project:setScale(1.5)
        project:setTag(9998)
        marchNode:addChild(project)
        project:setVisible(false)
    end

    self.mBubble, self.iconArr = skyController.getInstance():getCampBubble(self.currCampId, ccp(0, 500), callBack)
    if self.mBubble then
        self.timeNode, self.timeLable = skyController.getInstance():createCountdownNode()
        self.timeNode:setPosition(ccp(0, 100))
        self.timeNode:setVisible(false)

        --self.timeNode:addChild(self.timeLable)
        self.mBubble:addChild(self.timeNode)
        marchNode:addChild(self.mBubble)
        self.mBubble:setVisible(true)
    end

    return marchNode
end

function SBFMRootAssembleQueueModel:updateWalkIcon()
    local faceId = skyController.getInstance():getFaceId(self.currCampId)
    for k, v in pairs(self.iconArr or {}) do
        if k == faceId then
            v:setVisible(true)
        else
            v:setVisible(false)
        end
    end
end

function SBFMRootAssembleQueueModel:updateIcon()
    -- if not self.iconArr then
    --     return
    -- end
    -- if (not self.icon1) and (not self.icon2) then
    --     self.icon1, self.icon2 = skyController.getInstance():getTmpCarCampId(self)
    -- end

    -- self.count1 = self.count1 + 1
    -- if self.count1 >= 100 then
    --     self.count = self.count + 1
    --     self.count1 = 0
    -- end

    -- if self.endTime > 0 then
    --     local isView = (self.count % 2 == 0)

    --     if self.icon1 ~= "-1" then
    --         self.iconArr[self.icon1]:setVisible(isView)
    --     end

    --     if self.icon2 ~= "-1" then
    --         self.iconArr[self.icon2]:setVisible(not isView)
    --     end
    -- end
end

function SBFMRootAssembleQueueModel:isProtect() -- 收否处于保护期
    local curTime = self.protectTime / 1000 - getTimeStamp()
    return curTime > 0
end
function SBFMRootAssembleQueueModel:setDarts()
    self.marchType = 169
end

function SBFMRootAssembleQueueModel:isDarts()
    return self.marchType == 169
end

function SBFMRootAssembleQueueModel:getLocation()
    if self:isBuild() then
        local mapPos = WorldController:call("getViewPointByTilePoint", self.startPoint)
        return mapPos.x, mapPos.y
    end
    if self.tmpPointId > 0 then
        if self.tmpPos.x and self.tmpPos.y then
            return self.tmpPos.x, self.tmpPos.y
        else
            local point = WorldController:call("getPointByIndex", self.tmpPointId)
            local mapPos = WorldController:call("getViewPointByTilePoint", point)
            self.tmpPos.x = mapPos.x
            self.tmpPos.y = mapPos.y
            return mapPos.x, mapPos.y
        end
    else
        if self.posX and self.posY then
            return self.posX, self.posY
        end
    end
end

function SBFMRootAssembleQueueModel:checkOverTime(dt)
    local now = WorldController:call("getTime")
    local endTime = self.endTime
    -- if self.obtainInfo then
    --     endTime = self.obtainEndTime
    -- end
    if endTime < now or self.m_state == SkyMarchAction.OVER then
        self:clearMarch()

        if self.ownerType == PlayerType.PlayerSelf then
            if self:isBack() then
                CCCommonUtilsForLua:call(
                    "flyHint",
                    "march_icon.png",
                    getLang("136002"),
                    getLang("136003", self.ownerInfo.name),
                    2,
                    0,
                    true
                )
            end
            return self.uuid, self.marchQid
        end

        return self.uuid
    end
end

function SBFMRootAssembleQueueModel:update(now, dt, followMarchId)
    local addFlag = false
    if not self.startPointMap and not self.endPointMap then
        self.startPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.startPoint.x, self.startPoint.y))
        self.endPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.endPoint.x, self.endPoint.y))
    end

    local marchLine = WorldMapView:call("getMarchLineByTag", self.marchTag)
    if not marchLine and (not self:isBuild()) then
        marchLine = self:createMarchLine()
        addFlag = true
    end

    if self.recreate then
        self:clearMarch()
        self.recreate = false
    end

    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if not marchNode then
        marchNode = self:createMarchNode()
        addFlag = true
    end

    local curTime = self.protectTime / 1000 - getTimeStamp()
    local project = marchNode:getChildByTag(9998)
    if project then
        project:setVisible(curTime > 0)
    end

    -- if self.mBubble then
    --     self.mBubble:setVisible(curTime <= 0)
    -- end

    if self.m_state == SkyMarchAction.WALK then
        if self.mBubble then
            -- self.timeNode:setVisible(false)
            self.mBubble:setVisible(false)
        end

        local t = 1 - (self.endTime - now) / self.totalTime
        if self.endTime < now then
            t = 1
        end

        local xMove = (self.endPointMap.x - self.startPointMap.x) * t
        local yMove = (self.endPointMap.y - self.startPointMap.y) * t
        local posX = self.startPointMap.x + xMove
        local posY = self.startPointMap.y + yMove
        marchNode:setPosition(posX, posY)

        self.posX = posX
        self.posY = posY

        self:updateWalkIcon()
        if self.uuid == followMarchId then
            self:jumpToTarget(marchNode)
        end
    elseif self.m_state == SkyMarchAction.STOP or self.m_state == SkyMarchAction.BUILD then
        local tmpMappoint = self.startPointMap
        if self.tmpPointId > 0 then
            addFlag = false
            local point = WorldController:call("getPointByIndex", self.tmpPointId)
            tmpMappoint = WorldController:call("getViewPointByTilePoint", point)
        end

        local waitTotalTime = self.obtainEndTime - self.obtainStartTime
        local dsTime = math.floor((self.obtainEndTime - WorldController:call("getTime")) / 1000)

        local posX = tmpMappoint.x
        local posY = tmpMappoint.y

        marchNode:setPosition(posX, posY)

        -- 隐藏攻城车的倒计时
        -- if dsTime > 0 then
        --     if self.timeNode then
        --         self.timeNode:setVisible(true)

        --         self.timeLable:setString(CC_SECTOA(dsTime))
        --     end
        -- else
        --     if self.timeNode then
        --         self.timeNode:setVisible(false)
        --     end
        -- end

        if self.m_state == SkyMarchAction.STOP then
            self:updateIcon()
        end

        if self.uuid == followMarchId then
            self:jumpToTarget(marchNode)
        end
    elseif self.m_state == SkyMarchAction.OVER then
    elseif self.m_state == SkyMarchAction.BUILD then
        marchNode:setPosition(self.startPointMap.x, self.startPointMap.y)
        addFlag = false
    end

    return addFlag
end

function SBFMRootAssembleQueueModel:clearMarch()
    local world = WorldMapView:call("instance")
    if not world then
        return
    end
    if self.protectNode then
        self.protectNode:removeFromParent()
        self.protectNode = nil
    end
    local marchNode = world:call("getMapMarchNode")
    if marchNode then
        marchNode:removeChildByTag(self.marchTag)
    end

    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        drawRoadNode:removeChildByTag(self.marchTag)
    end

    world:call("eraseAvatarMarchNode", self.marchTag)
end

--调整女神出没区域
function SBFMRootAssembleQueueModel:isClickOnSelf(pt)
    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if marchNode and marchNode:getParent() then
        local x, y = marchNode:getPosition()
        local size = cc.size(240, 640)
        local np = ccp(x - 120, y - 320)
        local p2 = marchNode:getParent():convertToWorldSpace(np)
        local bBox = cc.rect(p2.x, p2.y, size.width, size.height)
        if cc.rectContainsPoint(bBox, pt) then
            return true
        end
    end
end
return SBFMRootAssembleQueueModel
