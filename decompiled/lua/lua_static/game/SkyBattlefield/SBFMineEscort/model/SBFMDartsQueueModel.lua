local SBFMDartsQueueModel = class("SBFMDartsQueueModel", Drequire("game.SkyBattlefield.SBFMineEscort.model.SBFMBaseQueueModel"))

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

local SkyMarchAction = 
{
   NONE = 0,
   WALK = 1,
   STOP = 2,
   OVER = 3,
}



function SBFMDartsQueueModel:parse(data,isInit)
    

    local isCleanMarchLine   = false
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
         
        if  atoi(data.startPoint.x) ~=  self.startPoint.x or  atoi(data.startPoint.y) ~= self.startPoint.y  then 
            isCleanMarchLine = true 
        end 
        self.startPoint.x = atoi(data.startPoint.x)
        self.startPoint.y = atoi(data.startPoint.y)
    end

    if data.endPoint then
       
        if  atoi(data.endPoint.x) ~=  self.endPoint.x or  atoi(data.endPoint.y) ~= self.endPoint.y  then 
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

    if data.startTime then self.startTime = atoi(data.startTime) end
    if data.endTime then self.endTime = atoi(data.endTime) end
    if data.allianceId then self.allianceId = data.allianceId end
    
    if data.configId then 
        if self.configId ~= "" and self.configId ~= data.configId then
            self.recreate = true
        end
        self.configId = data.configId 
    end

    
   
    if data.state then self.m_state = atoi(data.state) end

    self.obtainStartTime = 0 
    self.obtainEndTime =  0

    if data.obtainStartTime then self.obtainStartTime = atoi(data.obtainStartTime) end
    if data.obtainEndTime then self.obtainEndTime = atoi(data.obtainEndTime) end
    if data.obtainNeedTime then self.obtainNeedTime = atoi(data.obtainNeedTime) end
    if data.ownerInfo then self.ownerInfo = data.ownerInfo end
  
    
    self.tmpPos = {}
    if data.tmpPointId then
        self.tmpPointId = atoi(data.tmpPointId)
        self.startPointMap = nil
        self.endPointMap = nil
        isCleanMarchLine  = true
    else
        self.tmpPointId = 0
    end
     
    if data.totalTime then self.totalTime = atoi(data.totalTime) end
    if data.baseRate then self.baseRate = atoi(data.baseRate) end
    if data.attSkin then self.attSkin = atoi(data.attSkin) end
    if data.marchSkin then self.marchSkin = atoi(data.marchSkin) end

    self.marchType = 168
    
    if data.teamId then self.teamId = atoi(data.teamId) end
    
    if data.obtainCampId then self.obtainCampId = tonumber(data.obtainCampId or -1) end

    if data.campId then self.campId = tonumber(data.campId == "" and -1 or data.campId) end

    if data.sky_temporary_camp_id then self.sky_temporary_camp_id = tonumber(data.sky_temporary_camp_id or -1) end
  
   
    if data.protectTime then self.protectTime =  tonumber(data.protectTime or -1) end
    
    if data.type then self.type = atoi(data.type) end
    
    self.indexNum = -1
    if data.indexNum then self.indexNum = atoi(data.indexNum) end

 --   if data.newGeneralList then self.newGeneralList = atoi(data.newGeneralList) end
    self.currCampId = skyController.getInstance():getMarchCampId(data)
    
    self.maxResource = 0
    self.curResource = 0
    
    self.tmpCurResource = 0
    if data.maxResource then self.maxResource = atoi(data.maxResource) end
    if data.curResource then self.curResource = atoi(data.curResource) end
    
   -- self:updateResourceProgress()

    if isCleanMarchLine and  (not isInit) then  --如果其实点发生变化，删除掉行军线
        self.startPointMap = nil
        self.endPointMap = nil
        self:clearMarch()
    end 

    self.count = 0
    self.count1 = 0

    self.icon1 = nil 
    self.icon2 = nil 
end



function SBFMDartsQueueModel:setOwnerType(mineUid, campId)
    if self.ownerInfo.uid == mineUid then
        self.ownerType = PlayerType.PlayerSelf
        self:notifyCDView()
    --抢了别人的镖车 嘿嘿
    elseif campId ~= -1 and  tonumber(self.currCampId)  == tonumber(campId)  then
        self.ownerType = PlayerType.PlayerAlliance
    else
        local beforeOwnerType = self.ownerType
        self.ownerType = PlayerType.PlayerOther
        if beforeOwnerType == PlayerType.PlayerSelf then return self.marchQid end
    end
end

function SBFMDartsQueueModel:checkOverTime(dt)
    local now = WorldController:call("getTime")
    local endTime = self.endTime
    -- if self.obtainInfo then
    --     endTime = self.obtainEndTime
    -- end
    if endTime < now or self.m_state == SkyMarchAction.OVER then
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


function SBFMDartsQueueModel:createMarchNode()
    local directionStr = ""
    local flipX = false

    local direction = self:getDirection()
    if direction == 0 then
        directionStr = "W"
    elseif direction == 1 then
        directionStr = "SW"
        flipX = true
    elseif direction == 2 then
        directionStr = "S"
    elseif direction == 3 then
        directionStr = "SW"
    elseif direction == 4 then
        directionStr = "W"
        flipX = true
    elseif direction == 5 then
        directionStr = "NW"
    elseif direction == 6 then
        directionStr = "N"
    elseif direction == 7 then
        directionStr = "NW"
        flipX =  true
    end



    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json     = rootPath .. "sk_sky_minig_car.json"
    local atlas    = rootPath .. "sk_sky_minig_car.atlas"
    

    local aniName   = string.format("walk_%d", direction)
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

     
    local curTime =  self.protectTime /1000 - getTimeStamp()
    if  curTime >0 then 
    local project = skyController.getInstance():addProtect(ccp(0,220),9998)
        project:setScale(1.5)
        project:setTag(9998)
        marchNode:addChild(project)  
        project:setVisible(false)
    end 
    
    
    self.mBubble ,self.iconArr = skyController.getInstance():getCampBubble(self.currCampId,ccp(0,120),callBack)
    if self.mBubble then 
        self.timeNode,self.timeLable = skyController.getInstance():createCountdownNode()
        self.timeNode:setPosition(ccp(0,100))
        self.timeNode:setVisible(false)

        self.mBubble:addChild(self.timeNode)
        marchNode:addChild(self.mBubble)
    end 
    
    local pro = self:getResourceProgress()
    marchNode:addChild(pro)

    return marchNode

end

function SBFMDartsQueueModel:updateWalkIcon()
    local  faceId = skyController.getInstance():getFaceId(self.currCampId)
    for k,v in pairs(self.iconArr or {}) do 
        if k == faceId  then 
            v:setVisible(true)
        else
            v:setVisible(false)
        end 
    end 
   
end 
function SBFMDartsQueueModel:updateIcon()
    
    if   (not self.icon1) and (not self.icon2) then 
        self.icon1,self.icon2 =   skyController.getInstance():getTmpCarCampId(self)
    end 
    self.count1 =  self.count1 + 1
    if self.count1 >= 100 then 
        self.count = self.count  + 1
        self.count1  = 0
    end 
    if self.endTime > 0 then 
        local  isView = (self.count%2 == 0)

        if self.icon1 ~= "-1" then 
            self.iconArr[tostring(self.icon1)]:setVisible(isView)
        end 
        
        if self.icon2 ~= "-1" then 
            self.iconArr[tostring(self.icon2)]:setVisible(not isView)
        end 
    end  
end 

function SBFMDartsQueueModel:isProtect() -- 收否处于保护期
    local curTime =  self.protectTime /1000 - getTimeStamp()  
    return curTime >0 
end 

function SBFMDartsQueueModel:getLocation()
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

function SBFMDartsQueueModel:setDarts()
    self.marchType = 168
end

function SBFMDartsQueueModel:isDarts()
    return self.marchType == 168
end


function SBFMDartsQueueModel:update(now, dt, followMarchId)
   
    local addFlag = false  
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
        addFlag = true
    end
    

    local curTime =  self.protectTime /1000 - getTimeStamp()
    local project = marchNode:getChildByTag(9998)
    if project  then 
        project:setVisible(curTime > 0)
    end 
     
    -- if self.mBubble then
    --     self.mBubble:setVisible(curTime <= 0 )
    -- end 
   

    if self.m_state ==  SkyMarchAction.WALK then 
        
      
        if self.timeNode then
            self.timeNode:setVisible(false)
        end 

        local t = 1 - (self.endTime - now) / self.totalTime
        if self.endTime < now then t = 1 end
         

        local xMove = (self.endPointMap.x - self.startPointMap.x) * t
        local yMove = (self.endPointMap.y - self.startPointMap.y) * t
        local posX = self.startPointMap.x + xMove
        local posY = self.startPointMap.y + yMove
        marchNode:setPosition(posX, posY)

        self.posX = posX
        self.posY = posY

        self:updateWalkIcon()
        
        self:updateResourceProgress()

         if self.uuid == followMarchId then self:jumpToTarget(marchNode) end


    elseif self.m_state ==  SkyMarchAction.STOP then 
          
        local tmpMappoint =  self.startPointMap
        if self.tmpPointId > 0 then  
            addFlag = false 
            local point = WorldController:call("getPointByIndex", self.tmpPointId)
            tmpMappoint = WorldController:call("getViewPointByTilePoint", point)
        end
       

        local waitTotalTime =  self.obtainEndTime - self.obtainStartTime 
        local dsTime =  (self.obtainEndTime -   WorldController:call("getTime")) /1000

        local posX = tmpMappoint.x 
        local posY = tmpMappoint.y 

        self.posX = posX
        self.posY = posY
        
        marchNode:setPosition(posX, posY)

        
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
         
        self:updateIcon()

        if self.uuid == followMarchId then 
            self:jumpToTarget(marchNode) 
        end
        
    elseif self.m_state ==  SkyMarchAction.over  then 
     
    end 
    


    return addFlag
end

function SBFMDartsQueueModel:clearMarch()
    local world = WorldMapView:call("instance")
    if not world then return end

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


function SBFMDartsQueueModel:updateResourceProgress()
    
    if self.proBar and self.lable and self.tmpCurResource ~= self.curResource then 

        self.tmpCurResource = self.curResource
        local scale =  self.curResource  / self.maxResource
        self.proBar:setScaleX(scale)

        self.lable:setString( getLang("102173",self.curResource,self.maxResource))  
    end 
    
end 
function SBFMDartsQueueModel:getResourceProgress()

    self.proNode = cc.Node:create()

    local bgNode = cc.Node:create()
    
    self.proNode:addChild(bgNode)

    local bg = CCLoadSprite:call('createScale9Sprite', 'PRO_diban03.png')
    bg:setPreferredSize(cc.size(300, 26))
    bgNode:addChild(bg)
    
    local bg1 = CCLoadSprite:call("createSprite", "PRO_diban02.png")
    bg1:setAnchorPoint(ccp(0.5,0.5))
    bg1:setPositionX(-150)
    bgNode:addChild(bg1)

    local bg2 = CCLoadSprite:call("createSprite", "PRO_diban02.png")
    bg2:setAnchorPoint(ccp(0.5,0.5))
    bg2:setPositionX(150)
    bg2:setFlipX(true)

    bgNode:addChild(bg2)

    self.proBar = CCLoadSprite:call("createScale9Sprite", "PRO_hongse.png")
    self.proBar:setPreferredSize(cc.size(296, 18))
    self.proBar:setAnchorPoint(ccp(0,0.5))
    self.proBar:setPositionX(-148)
    local scale =  self.curResource  / self.maxResource
    self.proBar:setScaleX(scale)
    self.proBar:setZOrder(1)
    self.proNode:addChild(self.proBar)
    
    self.lable = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    self.lable:setAnchorPoint(0.5, 0.5)
    self.lable:setColor(cc.c3b(230,205,124))
    self.lable:setString( getLang("102173",self.curResource,self.maxResource))  
    self.lable:setZOrder(2)
    self.proNode:addChild(self.lable)
    self.proNode:setPositionY(-100)
    return self.proNode
end 
-- local bg = CCLoadSprite:call("createSprite", "pubg_pro_diban01.png")
-- bg:setScaleX(51)
-- bg:setAnchorPoint(ccp(0.5, 0.5))
-- self.batchNode:addChild(bg)

-- self.bloodNode = cc.Node:create()
-- self.bloodNode:setPositionX(-98)
-- self.batchNode:addChild(self.bloodNode)

return SBFMDartsQueueModel