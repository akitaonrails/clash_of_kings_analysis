local SBFMAggregationQueueModel = class("SBFMAggregationQueueModel")

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

local winSize = cc.Director:getInstance():getWinSize()
local halfWinSize = cc.size(winSize.width / 2, winSize.height / 2)

local SkyMarchAction = 
{
   NONE = 0,
   WALK = 1,
   STOP = 2,
   OVER = 3,
   BUILD = 4, -- 建筑状态 
}


local AngleConst = 180 / math.pi
local AniAngle = 22.5

function SBFMAggregationQueueModel:ctor()
    self.marchTag = 0 
end 

function SBFMAggregationQueueModel:parse(data,isInit)
    
    self.campBattleTeam = data.teamDetail.campBattleTeam
     

    if self.marchTag == 0 then
        self.marchTag = WorldController:call("getMarchTag")
    end
    
    self.waitTime = tonumber(self.campBattleTeam.waitTime) or 0 
    self.createTime = tonumber(self.campBattleTeam.createTime) 
    self.uuid = self.campBattleTeam.teamId
    self.isTimeOver = false 
    self.endTime = self.waitTime
    self.isMoveTag =  data.isMoveTag
    self.m_state = SkyMarchAction.STOP
    self.startIndex = tonumber(self.campBattleTeam.attackId)  
    self.teamType = "3"
end




function SBFMAggregationQueueModel:getCampBubble(pos,callBack)
    
    
   
    local tn = cc.Node:create()

    tn:setPosition(pos)
    local px,py = tn:getPosition()
	tn:runAction(utils.getUpDownAction(px,py + 25,py,1))

    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
	btn:setPreferredSize(cc.size(100, 100))

    btn:addHandleOfControlEvent(function ( pSender )
        -- if SceneController:call("isHFViewPortModel") then
        --     return
        -- end
        pSender:setTouchEnabled(false)
        pSender:runAction(utils.getDelayAction(0.5,function (  )
            pSender:setTouchEnabled(true)
        end))
        
       if callBack then callBack() end 

    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    tn:addChild(btn)
    btn:setSwallowsTouches(false)
			-- bg
    local bg = CCLoadSprite:createSprite("but_03.png")
    tn:addChild(bg)
			-- icon
    local myCampId =   skyController.getInstance().myCampId
    local  faceId = skyController.getInstance():getFaceId(myCampId)
    local icon = CCLoadSprite:createSprite("sky_face_"..faceId..".png")
    CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
    tn:addChild(icon)

    return tn,iconArr
end 
function SBFMAggregationQueueModel:checkOverTime(dt)
    
    local now = WorldController:call("getTime")
    local endTime = self.waitTime
    if endTime < now  or  self.isTimeOver then
        self:clearMarch()
        return self.uuid
    end

end


function SBFMAggregationQueueModel:clearMarch()
    local world = WorldMapView:call("instance")
    if not world then return end
    
    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        drawRoadNode:removeChildByTag(self.marchTag)
    end

    local marchNode = world:call("getMapMarchNode")
    if marchNode then
        marchNode:removeChildByTag(self.marchTag)
    end

    world:call("eraseAvatarMarchNode", self.marchTag)

    local marchInfo = WorldController:call("getWorldMarchInfoByUuid", self.uuid)
    if marchInfo then
        marchInfo:setProperty("stateType", MarchStateType.StateReturn)
        marchInfo:setProperty("endStamp", 0)
    end

    world:call("removeMarchArmy", self.marchTag)
end




-- function getDir(type)

--     if  type == "1" then 
--         return 2
--     elseif type == "2" then
--         return 4
--     elseif type == "3" then
--         return 3
--     elseif type == "4" then
--         return 1
--     end 

--     return 1
-- end 

function SBFMAggregationQueueModel:getAngleByPos(p1,p2)
    local x = p2.x - p1.x
    local y = p2.y - p1.y
    return math.atan2(y, x) * AngleConst
end

function SBFMAggregationQueueModel:getDirection(startPointMap,endPointMap)
    local angle = self:getAngleByPos(endPointMap, startPointMap)
    angle = angle + 360
    angle = angle % 360

    local direction = 0
    if (angle >= 360 - AniAngle and angle <= 360)
        or (angle >= 0 and angle <= AniAngle) then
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

function SBFMAggregationQueueModel:createMarchNode()
    local directionStr = ""
    local flipX = false
    

    local startPos = WorldController:call("getPointByIndex", tonumber(self.startIndex or 0))
    local endPos = ccp(349,351)

    local direction = self:getDirection(startPos,endPos)

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atcion = (self.m_state ==  SkyMarchAction.WALK) and "walk" or "stand"
    local tmpAniName  = (self.m_state ==  SkyMarchAction.WALK) and "walk_%d" or "xx_%d"
    local spineName = "sk_skyMarch_jijie_" ..atcion
    local json =  rootPath.. spineName..".json"
    local atlas =  rootPath.. spineName..".atlas"
    

    local aniName   = string.format(tmpAniName, direction)
    local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", json, atlas, aniName, "", "", "")

  --  local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", skin_json, skin_file, aniName, skin, slot, attachment)
    if marchNode then

        WorldMapView:call("addAvatarMarchNodeToBatch", marchNode)
    -- else
    --     --骆驼队列
    --     marchNode = IFAvatarMarchSkNode:call("createForLua", 12000986, 0, direction)
    --     if marchNode then
    --         WorldMapView:call("addAvatarMarchNodeToBatch", marchNode)
    --     else
    --         marchNode = cc.Node:create()
    --         WorldMapView:call("getMapMarchNode"):addChild(marchNode)
    --     end
    end

    marchNode:setTag(self.marchTag)

   
    
    self.mBubble  = self:getCampBubble(ccp(0,150),callBack)
    if self.mBubble then 
        self.timeNode,self.timeLable = skyController.getInstance():createCountdownNode()
        self.timeNode:setPosition(ccp(0,100))
        self.timeNode:setVisible(false)
     
        --self.timeNode:addChild(self.timeLable)
        self.mBubble:addChild(self.timeNode)
        marchNode:addChild(self.mBubble)
        self.mBubble:setVisible(true)
    end 
    
    return marchNode

end



function SBFMAggregationQueueModel:getLocation()
    -- if self.tmpPointId > 0 then
    --     if self.tmpPos.x and self.tmpPos.y then
    --         return self.tmpPos.x, self.tmpPos.y
    --     else
    --         local point = WorldController:call("getPointByIndex", self.tmpPointId)
    --         local mapPos = WorldController:call("getViewPointByTilePoint", point)
    --         self.tmpPos.x = mapPos.x
    --         self.tmpPos.y = mapPos.y
    --         return mapPos.x, mapPos.y
    --     end
    -- else
    --     if self.posX and self.posY then
    --         return self.posX, self.posY
    --     end
    -- end
end

function SBFMAggregationQueueModel:setDarts()
   
end

function SBFMAggregationQueueModel:isDarts()
  
end


function SBFMAggregationQueueModel:marchUpdate(now, dt, followMarchId)

    -- local addFlag = false
    -- local timeLeft = self.endTime - now
    -- local t = 1 - timeLeft / (self.endTime - self.startTime)
    -- t = math.min(t, 1)
    -- t = math.max(t, 0)

    -- if not self.startPointMap and not self.endPointMap then
    --     self.startPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.startPoint.x, self.startPoint.y))
    --     self.endPointMap = WorldController:call("getViewPointByTilePoint", ccp(self.endPoint.x, self.endPoint.y))
    -- end

    -- local marchLine = WorldMapView:call("getMarchLineByTag", self.marchTag)
    -- if not marchLine then 
    --     marchLine = self:createMarchLine() 
    --     addFlag = true
    -- end

     local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    -- if not marchNode then
    --     marchNode = self:createMarchNode()
    --     local xMove = (self.endPointMap.x - self.startPointMap.x) * t
    --     local yMove = (self.endPointMap.y - self.startPointMap.y) * t
    --     local posX = self.startPointMap.x + xMove
    --     local posY = self.startPointMap.y + yMove
    --     marchNode:setPosition(posX, posY)
    --     addFlag = true
    -- else
    --     if timeLeft > 0 then
    --         local x, y = marchNode:getPosition()
    --         local xSpeed = (self.endPointMap.x - x) / timeLeft
    --         local ySpeed = (self.endPointMap.y - y) / timeLeft
    --         local nx = x + xSpeed * dt * 1000
    --         local ny = y + ySpeed * dt * 1000
    --         marchNode:setPosition(nx, ny)
    --     end
    -- end

    if self.uuid == followMarchId and marchNode then self:jumpToTarget(marchNode) end

    return addFlag

end

function SBFMAggregationQueueModel:jumpToTarget(marchNode)
    local x, y = marchNode:getPosition()
    local mapNode = WorldController:call("getMapNode")

   
    if mapNode then

        if x == 0 and y == 0 then 
            return
        end 

        local scaleX = mapNode:getScaleX()
        local scaleY = mapNode:getScaleY()
        local finalX = halfWinSize.width - x * scaleX
        local finalY = halfWinSize.height - y * scaleY
        WorldController:call("setMapPos", ccp(finalX, finalY))
    end
end
--调整女神出没区域
function SBFMAggregationQueueModel:isClickOnSelf(pt)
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


function SBFMAggregationQueueModel:update(now, dt, followMarchId)
   
    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if not marchNode then
        marchNode = self:createMarchNode()

        local startPos = WorldController:call("getPointByIndex", tonumber(self.startIndex or 0))
        local  tmpMappoint =  WorldController:call("getViewPointByTilePoint", startPos)
        marchNode:setPosition(tmpMappoint.x, tmpMappoint.y)
    end
    local dsTime = math.floor((self.waitTime - WorldController:call("getTime")) /1000)

    if dsTime  > 0 then 
        
        if self.timeNode then
            self.timeNode:setVisible(true)
            
            self.timeLable:setString(CC_SECTOA(dsTime))
        end 
    else 
        
        if self.timeNode then
            self.timeNode:setVisible(false)
        end 
    end 

    self:marchUpdate(now, dt, followMarchId)
end




return SBFMAggregationQueueModel