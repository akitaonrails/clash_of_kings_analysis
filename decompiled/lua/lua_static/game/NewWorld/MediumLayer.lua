local MediumLayer = class("MediumLayer", cc.Layer)
local  ctl =  require('game.NewWorld.FactionController').getInstance()


local  MediumLayerEunm = {

     LINE_NODE = 1,
     CITY_NODE = 2,
     NAMEBG_NODE =3,
     NAME_NODE = 4,
}

local  MediumLayerMax = 4

function MediumLayer:ctor(doReq,groupId)
    local crossFightSrcServerId = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    self.srcServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
    if crossFightSrcServerId > 0 then self.srcServerId = crossFightSrcServerId end
    
    self.groupId = groupId
    --已经绘制出来的服务器
    self.hadDraw = {}
    self.readyDraw = {}
    self.numDraw = 0
    self.lineMap = {}
    self.lineSet = {}
    self.xNum = 1201
    self.worldScale = 0.78

    --透视simulate
    self.perspectGroudNodes = {}
    self.perspectGrouds = {}
    self.perspectCastleZ = 100
    self.prespectMoveFactor = 1
    self.prespectDepthFactor = 10
    self.prespectDepthScaleDec = 0.001142857

    self.perspectGroudCnt = 10
    self.perspectGroundZInc = 50
    self.prespectDepthMin = 0
    self.prespectDepthMax = self.prespectDepthMin + (self.perspectGroudCnt - 1) * self.perspectGroundZInc
    self.prespectDepthHalf = self.prespectDepthMin + (self.prespectDepthMax - self.prespectDepthMin) / 2
    self.prespectDepthCur = self.prespectDepthHalf

    self.otherCastle = {}
    self.otherGrounds = {}

    self.perspectAngle = 45

    local raduis = math.pi / 180 * self.perspectAngle
    local quarter = cc.quaternion_createFromAxisAngle(cc.vec3(1, 0, 0), raduis)
    local identity = cc.mat4.createIdentity()
    local matrix4 = cc.mat4.createRotation(quarter, identity)
    self.perspectInvert = cc.mat4.new(matrix4)
    
    local mat4 = self.perspectInvert:getInversed()
    self.perspectMat4 = cc.mat4.new(mat4)

    --地图沿Z轴倾斜45度
    local raduis = math.pi / 180 * -45
    local q = cc.quaternion_createFromAxisAngle(cc.vec3(0, 0, 1), raduis)
    local identity = cc.mat4.createIdentity()
    local matrix4 = cc.mat4.createRotation(q, identity)
    self.rotateMat4 = cc.mat4.new(matrix4)
    self.s2rect = {}
    


    self:initView(doReq)
end
function MediumLayer:updateWorldMap(groupId)
    
    self.groupId = groupId
    
    self.numDraw = 0 

    self.readyDraw = {}
    self.hadDraw = {}
    self.lineMap = {}
    self.lineSet = {}

    self:cleanLayerNode()
    
    self.serverListMap = require("game.NewWorld.NewWorldMapMgr"):getInstance():getServerData(self.groupId) or {}
    self.serverCount = sizen(self.serverListMap)

    local minX = math.huge
    local minY = math.huge
    local maxX = 0
    local maxY = 0

    for k, serverInfo in pairs(self.serverListMap) do
        local x = serverInfo.showX
        local y = serverInfo.showY

        if x < minX then minX = x end
        if x > maxX then maxX = x end
        if y < minY then minY = y end
        if y > maxY then maxY = y end

        if k ~= self.srcServerId then
            table.insert(self.readyDraw, k)
        end
    end 

    if self.serverListMap[self.srcServerId] then 
        table.insert(self.readyDraw, self.srcServerId)
    end 
   
    self:updateLayerScorllView(minX,minY,maxX,maxY)
end 
function MediumLayer:initView(doReq)
    self.winSize = cc.Director:sharedDirector():getIFWinSize()
    self:setContentSize(self.winSize)

    self.surfaceNode = cc.Node:create()
    self:addChild(self.surfaceNode)

    self:initPerspectiveBg()
    self.mgrIns = require("game.NewWorld.NewWorldMapMgr"):getInstance()

    self.isUpdate = false
    if not doReq then
       
        self:initWorld()
    else
        gNotifierCenter:listen(self.mgrIns.m_onDataBackKey, self.initWorld, self)
        self.mgrIns:reqData()
    end
   
    registerNodeEventHandler(self)
end

function MediumLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function MediumLayer:initBg()
    self.bgNode = cc.Node:create()
    self:addChild(self.bgNode)

    local RowWidth = {}
    local ColHeight = {}

    local s_bg_row = 3
    local s_bg_col = 3
    --begin with last row
    for i = s_bg_row, 1, -1 do
        for j = 1, s_bg_col do
            RowWidth[i] = RowWidth[i] or 0
            ColHeight[j] = ColHeight[j] or 0

            local bgIdx = (i - 1) * s_bg_col + j
            local sp = CCLoadSprite:call("createSprite", string.format("nw_bg%d.png", bgIdx))
            sp:setAnchorPoint(ccp(0, 0))
            sp:setPosition(RowWidth[i], ColHeight[j])
            self.bgNode:addChild(sp)

            local size = sp:getContentSize()
            RowWidth[i] = RowWidth[i] + size.width
            ColHeight[j] = ColHeight[j] + size.height
        end
    end

    self.bgSize = cc.size(RowWidth[1], ColHeight[1])
    self.bgNode:setContentSize(self.bgSize)

    self.bgViewPort = HFViewport:call("create")
	self.bgViewPort:call("setViewPortTarget", self.bgNode)
	self.bgViewPort:call("setZoomLimitationMin", 1)
    self.bgViewPort:call("setZoomLimitationMax", 1)
	self.bgViewPort:call("setWorldBound", cc.rect(0, 0, self.bgSize.width, self.bgSize.height))
    self.bgViewPort:call("applyZoom", 1)
    self:addChild(self.bgViewPort)
end

function MediumLayer:getCurrentPos(depth)
    local radian = ((depth + self.prespectDepthCur - self.prespectDepthHalf) / self.prespectDepthHalf) * math.pi / 2
    return math.sin(radian) * self.topY
end

function MediumLayer:updateGround()
    for index, node in ipairs(self.perspectGroudNodes) do
        local depth = node:getTag()
        local posY = self:getCurrentPos(depth)

        depth = depth + self.prespectDepthCur - self.prespectDepthHalf
        local scale = 1.0 - depth * self.prespectDepthScaleDec
        if scale > 1 then scale = 1 end
        node:setScale(scale)
        node:setPositionY(posY)
    end
end

function MediumLayer:initPerspectiveBg()
    local bg = CCLoadSprite:call("createSprite", "nw_sky_bg.png")
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(self.winSize.width / 2, self.winSize.height)
    self:addChild(bg)

    self.castle = CCLoadSprite:call("createSprite", "nw_castle_bg.png")
    self.castle:setAnchorPoint(ccp(0, 1))
    self.castleSize = self.castle:getContentSize()
    self.castle:setPositionX(self.castleSize.width / 2)
    self.castle:setPositionY(self.winSize.height)
    self:addChild(self.castle)

    self.otherCastle = CCLoadSprite:call("createSprite", "nw_castle_bg.png")
    self.otherCastle:setAnchorPoint(ccp(0, 1))
    self.otherCastle:setPositionX(-self.castleSize.width / 2)
    self.otherCastle:setPositionY(self.winSize.height)
    self:addChild(self.otherCastle)

    local depth = 0
    local zorder = 10

    self.topY = self.winSize.height - 475
    for index = 1, self.perspectGroudCnt do
        local ground = CCLoadSprite:call("createSprite", "nw_ground_bg.png")
        
        if not self.groundSize then
            self.groundSize = ground:getContentSize()
        end
        
        local randomX = math.random(0, self.groundSize.width)
        local otherX = randomX - self.groundSize.width

        local node = cc.Node:create()
        node:setAnchorPoint(ccp(0.5, 0))
        node:setContentSize(self.groundSize)
        node:setPositionX(self.winSize.width / 2)
        node:setTag(depth)
        node:setLocalZOrder(zorder)

        ground:setTag(depth)
        ground:setAnchorPoint(ccp(0, 0))
        ground:setPositionX(randomX)
        node:addChild(ground)
        
        local otherGround = CCLoadSprite:call("createSprite", "nw_ground_bg.png")
        otherGround:setTag(depth)
        otherGround:setAnchorPoint(ccp(0, 0))
        otherGround:setPositionX(otherX)
        node:addChild(otherGround)
        self:addChild(node)

        table.insert(self.perspectGroudNodes, node)
        table.insert(self.perspectGrouds, ground)
        table.insert(self.otherGrounds, otherGround)

        depth = depth + self.perspectGroundZInc
        zorder = zorder - 1
    end

    -- local tex = ground:getTexture()
    -- tex:setTexParameters(ccb.SamplerFilter.LINEAR, ccb.SamplerFilter.LINEAR, ccb.SamplerAddressMode.REPEAT, ccb.SamplerAddressMode.REPEAT)
    self:updateGround()
end

local CELL_W = 2424
local CELL_H = 2428
  
local function getWPosition(x, y)
    local index = y % 3 * 3 + x % 3
    local posx = x / 3 * CELL_W
    local posy = y / 3 * CELL_H
    return posx, posy
end

function MediumLayer:initWorld()
    self.isUpdate = true
    
    self.serverListMap = require("game.NewWorld.NewWorldMapMgr"):getInstance():getServerData(self.groupId) or {}
    self.serverCount = sizen(self.serverListMap)

    local minX = math.huge
    local minY = math.huge
    local maxX = 0
    local maxY = 0

    for k, serverInfo in pairs(self.serverListMap) do
        local x = serverInfo.showX
        local y = serverInfo.showY

        if x < minX then minX = x end
        if x > maxX then maxX = x end
        if y < minY then minY = y end
        if y > maxY then maxY = y end

        if k ~= self.srcServerId then
            table.insert(self.readyDraw, k)
        end
    end 

    if self.serverListMap[self.srcServerId] then 
        table.insert(self.readyDraw, self.srcServerId)
    end 
   
    
    local bottomLeftX = 0
    local bottomLeftY = 0
    local topRightX = 0
    local topRightY = 0
  
    if minX ~= math.huge and minY ~= math.huge and maxX ~= 0 and maxY ~= 0 then
        bottomLeftX, bottomLeftY = getWPosition(minX, minY)
        topRightX, topRightY = getWPosition(maxX, maxY)
    end

    self.diagonal = ccpDistance(ccp(topRightX, topRightY), ccp(bottomLeftX, bottomLeftY))
    bottomLeftX = bottomLeftX - CELL_W / 3 * 2
    bottomLeftY = bottomLeftY - CELL_H / 3 * 2
    self.diagonal = self.diagonal + CELL_W / 3 * 4

    local frameSize = cc.Director:getInstance():getOpenGLView():getFrameSize() 
    self.clipNode = CCClipNode:call("create", self.winSize.width, self.winSize.height - 178)
    self.clipNode:setAnchorPoint(ccp(0, 0))
    self.clipNode:setLocalZOrder(68)
    self:addChild(self.clipNode)

    self.sceneLayer = PerspectLayer:call("create", self.perspectAngle * -1)
    

    self.mLayerNodeArr = {}
     
    for index = 1 ,MediumLayerMax do
        
        local  node = cc.Node:create()
        node:setTag(index)
        self.mLayerNodeArr[#self.mLayerNodeArr + 1] = node 
        self.sceneLayer:addChild(node)
    end
    
    self.clipNode:addChild(self.sceneLayer)

    local worldBoundRect = cc.rect(bottomLeftX, bottomLeftY, self.diagonal, self.diagonal)
    self.worldViewPort = HFViewport:call("create")
	self.worldViewPort:call("setViewPortTarget", self.sceneLayer)
	self.worldViewPort:call("setZoomLimitationMin", self.worldScale)
    self.worldViewPort:call("setZoomLimitationMax", self.worldScale)
	self.worldViewPort:call("setWorldBound", worldBoundRect)
    self.worldViewPort:call("setIsScrollBegan", false)
    self.worldViewPort:call("applyZoom", self.worldScale)
    self:addChild(self.worldViewPort)
    self:setMoveable(true)

    local function onRegisterTouch(event, x, y)
        if event == "began" then
            self:onSingleTouchBegan(x, y)
        elseif event == "moved" then
            self:onSingleTouchMoved(x, y)
        else
            self:onSingleTouchEnded(x, y)
        end
    end

    local touchHandler = self:registerHandler(onRegisterTouch)
    self.worldViewPort:call("setLuaTouchDelegate", touchHandler)

    self.viewServerId = nil 
end

function MediumLayer:updateLayerScorllView(minX,minY,maxX,maxY)
    local bottomLeftX = 0
    local bottomLeftY = 0
    local topRightX = 0
    local topRightY = 0
  
    if minX ~= math.huge and minY ~= math.huge and maxX ~= 0 and maxY ~= 0 then
        bottomLeftX, bottomLeftY = getWPosition(minX, minY)
        topRightX, topRightY = getWPosition(maxX, maxY)
    end

    self.diagonal = ccpDistance(ccp(topRightX, topRightY), ccp(bottomLeftX, bottomLeftY))
    bottomLeftX = bottomLeftX - CELL_W / 3 * 2
    bottomLeftY = bottomLeftY - CELL_H / 3 * 2
    self.diagonal = self.diagonal + CELL_W / 3 * 4

    local worldBoundRect = cc.rect(bottomLeftX, bottomLeftY, self.diagonal, self.diagonal)
   
	self.worldViewPort:call("setZoomLimitationMin", self.worldScale)
    self.worldViewPort:call("setZoomLimitationMax", self.worldScale)
	self.worldViewPort:call("setWorldBound", worldBoundRect)
    self.worldViewPort:call("setIsScrollBegan", false)
    self.worldViewPort:call("applyZoom", self.worldScale)
    
    if self.groupId ~= self.mgrIns.groupId then 
       
        self.viewServerId = self.readyDraw[1]
    else 
        self.viewServerId = nil 
        -- local serverId = self.readyDraw[#self.readyDraw]
        -- local serverInfo = self.serverListMap[serverId]

        -- local x = serverInfo.showX
        -- local y = serverInfo.showY

        -- local posx, posy = self:getWorldPosition(x, y)
        -- posx = posx + 27

        -- local scale = self.sceneLayer:getScale()
        -- local dst = ccp(self.winSize.width / 2 - posx * scale, self.winSize.height / 2 - posy * scale)
        -- self.worldViewPort:call("scrollTo", dst, nil, false)
    end 
    

end 
function MediumLayer:getLayerNode(index)
    return  self.mLayerNodeArr[index]
end 


function MediumLayer:addChildToLayer(index,node)
      self.mLayerNodeArr[index]:addChild(node)
end 

function MediumLayer:cleanLayerNode()
    
    for _,v in pairs(self.mLayerNodeArr) do 
        v:removeAllChildren()
    end 
end 

function MediumLayer:getWorldPosition(x, y)
    local index = y % 3 * 3 + x % 3
    local posx = x / 3 * CELL_W
    local posy = y / 3 * CELL_H

    local v4 = self.rotateMat4:transformVector(cc.vec4(posx, posy, 0, 0), cc.vec4(0, 0, 0, 0))
    -- dump(dst, "dst")
    -- Dprint('posx, posy', posx, posy)
    -- Dprint("v4.x, v4.y", v4.x, v4.y)
    return v4.x, v4.y + self.diagonal / 2
    -- return posx, posy
end

function MediumLayer:getPathRealPt(pt, idx)
    local x = math.floor(pt.x)
    local y = math.floor(pt.y)  
    x = x / 3 * CELL_W 
    y = y / 3 * CELL_H

    local v4 = self.rotateMat4:transformVector(cc.vec4(x, y, 0, 0), cc.vec4(0, 0, 0, 0))

    return ccp(v4.x, v4.y + self.diagonal / 2)
    -- return ccp(x, y)
end

function MediumLayer:getIndexByPt(pt)
    return pt.x + pt.y * self.xNum + 1
end

function MediumLayer:getPointByIndex(index)
    local z = index - 1
    local x = z % self.xNum
    local y = math.floor(z / self.xNum)
    return ccp(x, y)
end

function MediumLayer:addServerPic(serverInfo)
    local alphaObjList = {}

    local x = serverInfo.showX
    local y = serverInfo.showY
    local posx, posy = self:getWorldPosition(x, y)
    posx = posx + 27
    
    local serverId = serverInfo.serverId
    if serverId == self.srcServerId then
        local scale = self.sceneLayer:getScale()
        local dst = ccp(self.winSize.width / 2 - posx * scale, self.winSize.height / 2 - posy * scale)
        self.worldViewPort:call("scrollTo", dst, nil, false)
    else 
        if self.groupId ~= self.mgrIns.groupId  and serverId == self.viewServerId  then 
            local scale = self.sceneLayer:getScale()
            local dst = ccp(self.winSize.width / 2 - posx * scale, self.winSize.height / 2 - posy * scale)
            self.worldViewPort:call("scrollTo", dst, nil, false)
        end 
    end

    local index = self:getIndexByPt(ccp(x, y)) 
    self.lineMap[index] = 1
   
    -- local cityIndex = atoi(serverInfo.avatar)
    local cityPic = ctl:getFlagSpriteName(serverInfo.avatar)
     




    local citySp = CCLoadSprite:call("createSprite", cityPic)
    citySp:setTag(serverId)
    citySp:setPosition(posx, posy)
    citySp:setAdditionalTransform(self.perspectInvert)
    citySp:SetClipVisible(1)
    self:addChildToLayer(MediumLayerEunm.CITY_NODE,citySp)
    table.insert(alphaObjList, citySp)
    
  if  CCCommonUtilsForLua:isFunOpenByKey('clash_kingdom_banner_open') then 
        if  serverInfo.state == "1" or  serverInfo.state == "2" then 
            local   spr  =  CCLoadSprite:call("createSprite", "NewWorld_Flags_FS.png") 
            if spr then 
                citySp:addChild(spr)
                spr:setPosition(150, 120)
                spr:SetClipVisible(1)
                spr:setScale(1.5)
                table.insert(alphaObjList, spr)
            end 
        end 
  end 
    
 

    self.s2rect[serverId] = cc.rect(posx - 150, posy - 150, 300, 600)

    local nameBg = CCLoadSprite:call("createSprite", "BD_servername.png")
    nameBg:setPosition(posx, posy - 75 - 68)
    nameBg:setAdditionalTransform(self.perspectInvert)
    nameBg:setColor(cc.c3b(0, 0, 0))
    self:addChildToLayer(MediumLayerEunm.CITY_NODE,nameBg)
    table.insert(alphaObjList, nameBg)

    local posY = nameBg:getPositionY() - nameBg:getContentSize().height / 2 - 2
    local kNameBg = CCLoadSprite:call("createSprite", "BD_servername.png")
    kNameBg:setScaleY(1.2)
    kNameBg:setOpacity(128)
    kNameBg:setPosition(posx, posY - kNameBg:getContentSize().height / 2 - 10)
    kNameBg:setAdditionalTransform(self.perspectInvert)
    kNameBg:setColor(cc.c3b(0, 0, 0))
    self:addChildToLayer(MediumLayerEunm.CITY_NODE,kNameBg)
    table.insert(alphaObjList, kNameBg)

    local serverName = serverInfo.name
    -- local serverName = string.join("", "#", serverId)
    local nameLabel = cc.Label:createWithSystemFont(serverName, "Helvetica", 28, cc.size(0.0,0))
    nameLabel:setPosition(posx, posy - 75 - 68)
    nameLabel:setAdditionalTransform(self.perspectInvert)

    self:addChildToLayer(MediumLayerEunm.NAME_NODE,nameLabel)
    table.insert(alphaObjList, nameLabel)

    local kingName = serverInfo.kingName or ""
    if kingName == "" then kingName = getLang("108714") end
    kingName = getLang("110025", kingName)

    local kingNameLabel = cc.Label:createWithSystemFont(kingName, "Helvetica", 24, cc.size(0.0,0))
    kingNameLabel:setAnchorPoint(ccp(0.5, 0.5))
    kingNameLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    kingNameLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    kingNameLabel:setColor(cc.c3b(253, 228, 149))
    kingNameLabel:setPosition(kNameBg:getPositionX(), kNameBg:getPositionY())
    kingNameLabel:setAdditionalTransform(self.perspectInvert)
    self:addChildToLayer(MediumLayerEunm.NAME_NODE,kingNameLabel)
    table.insert(alphaObjList, kingNameLabel)

    local kSize = kingNameLabel:getContentSize()
    local kingIcon = CCLoadSprite:call("createSprite", "NewWorld_KingIcon.png")
    kingIcon:setAnchorPoint(ccp(1, 0.5))
    kingIcon:setPosition(kingNameLabel:getPositionX() - kSize.width / 2, kingNameLabel:getPositionY())
    kingIcon:setAdditionalTransform(self.perspectInvert)
    self:addChildToLayer(MediumLayerEunm.CITY_NODE,kingIcon)

    table.insert(alphaObjList, kingIcon)
    
    self.hadDraw[tostring(serverId)] = true
    self.numDraw = self.numDraw + 1

    for _, alphaObj in ipairs(alphaObjList) do
        local targetAlpha = alphaObj:getOpacity()
        alphaObj:setOpacity(0)
        alphaObj:runAction(cc.FadeTo:create(0.8, targetAlpha))
    end
end

function MediumLayer:addLines()
    for pathIndex, _ in pairs(self.lineMap) do
        local centerPt = self:getPointByIndex(pathIndex)
        local ptU = ccp(centerPt.x, centerPt.y + 1)
        local ptR = ccp(centerPt.x + 1, centerPt.y)
        self:addNewPath(centerPt, ptU, pathIndex)
        self:addNewPath(centerPt, ptR, pathIndex)
    end

    self.lineMap = {}
end

function MediumLayer:addNewPath(pt1, pt2, firstIndex)
    if pt1.x > pt2.x or pt1.y < pt2.y then 
        return
    end

    local secondPtIndex = self:getIndexByPt(pt2)
    if not self.lineMap[secondPtIndex] then
        -- return
    end

    local firstPtIndex = self:getIndexByPt(pt1)
    local tag = firstIndex * 10000 + secondPtIndex
    if self.lineSet[tag] then return end
    self.lineSet[tag] = 1

    local x = math.floor(pt1.x)
    local y = math.floor(pt1.y)
    local index = y % 3 * 3 + x % 3 + 1
    local aPt = ccp(0, 0.5)
    if pt1.x == pt2.x then
        index = index + 9
        aPt = ccp(0.5, 1)
    end

    local pos = self:getPathRealPt(pt1, index)
    local path = string.format("NewWorld_LineBg.png", index)
    local pathSp = CCLoadSprite:createSprite(path)
    pathSp:setPosition(pos)
    pathSp:setTag(tag)
    pathSp:setScale(2.0)
    pathSp:setAnchorPoint(aPt)
    pathSp:SetClipVisible(1)

    self:addChildToLayer(MediumLayerEunm.LINE_NODE,pathSp)
   
end

function MediumLayer:checkWindowsVisual()
    local count = #self.readyDraw
    if count == 0 then return false end
    if self.readyDraw[count] == self.srcServerId then return true end
    
    if count > 0 then return true end 

    local min = self.sceneLayer:convertToNodeSpace(ccp(-600, -600))
    local max = self.sceneLayer:convertToNodeSpace(ccp(self.winSize.width + 600, self.winSize.height + 600))

    -- local min = self.sceneLayer:call("transferTouch", ccp(-1200 , -300))
    -- local max = self.sceneLayer:call("transferTouch", ccp(self.winSize.width, self.winSize.height))

    for index = 1, count do
        local serverId = self.readyDraw[index]
        local serverInfo = self.serverListMap[serverId]

        local x = serverInfo.showX
        local y = serverInfo.showY
        local posx, posy = self:getWorldPosition(x, y)
        -- Dprint("posx, posy", posx, posy)
        if posx >= min.x and posy >= min.y and posx <= max.x and posy <= max.y then
            if index == count then
                return true
            end

            local temp = self.readyDraw[count]
            self.readyDraw[count] = serverId
            self.readyDraw[index] = temp
            return true
        end
    end

    return false
end

function MediumLayer:dynamicDrawServer()
    local serverId = table.remove(self.readyDraw, #self.readyDraw)
    self:addServerPic(self.serverListMap[serverId])
end

function MediumLayer:updatePerFrame(dt)
    if self.serverCount and self.numDraw < self.serverCount and self:checkWindowsVisual() and self.isUpdate then
        self:dynamicDrawServer()
        self:addLines()
    end
end

function MediumLayer:setMoveable(move)
    self.worldViewPort:call("setMovable", move)
end

function MediumLayer:onEnter()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:updatePerFrame(dt) end, 0, false)
end

function MediumLayer:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function MediumLayer:gotoWorld(serverId)
    PopupViewController:call("forceClearAll", true)

    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        WorldMapView:call("gotoTilePoint1", ccp(600, 600), serverId, false)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD)
    end
end

function MediumLayer:onSingleTouchBegan(x, y)
    local px, py = self.sceneLayer:getPosition()
    self.beforePoint = ccp(px, py)
end

function MediumLayer:onSingleTouchMoved(x, y)
    local px, py = self.sceneLayer:getPosition()

    local moveX = (self.beforePoint.x - px) / self.prespectMoveFactor
    local moveY = (self.beforePoint.y - py) / self.prespectDepthFactor

    self.prespectDepthCur = self.prespectDepthCur - moveY
    if self.prespectDepthCur > self.prespectDepthHalf then 
        self.prespectDepthCur = self.prespectDepthHalf
    end

    if self.prespectDepthCur < self.prespectDepthMin then
        self.prespectDepthCur = self.prespectDepthMin
    end

    self:updateGround()

    self.beforePoint = ccp(px, py)

    for index, ground in ipairs(self.perspectGrouds) do
        local groundX = ground:getPositionX()
        groundX = groundX - moveX / 2
        
        if math.abs(groundX) > self.groundSize.width then
            groundX = groundX % self.groundSize.width
        end

        local otherGroundX = 0
        if groundX < 0 then
            otherGroundX = groundX + self.groundSize.width
        else
            otherGroundX = groundX - self.groundSize.width
        end
        
        ground:setPositionX(groundX)
        self.otherGrounds[index]:setPositionX(otherGroundX)
    end

    local castleX = self.castle:getPositionX()
    castleX = castleX - moveX / self.perspectCastleZ

    if math.abs(castleX) > self.castleSize.width then
        castleX = castleX % self.castleSize.width
    end

    if castleX < 0 then
        self.otherCastle:setPositionX(castleX + self.castleSize.width)
    else
        self.otherCastle:setPositionX(castleX - self.castleSize.width)
    end
    self.castle:setPositionX(castleX)
end

-- local function unprojectGL(src, dst)
--     local  winSize  =  cc.Director:getInstance():getWinSize()
--     local screen = cc.vec4(src.x / winSize.width, src.y / winSize.height, src.z, 1.0)
--     screen.x  = screen.x *  2 - 1
--     screen.y  = screen.y *  2 - 1
--     screen.z  = screen.z  * 2 - 1

--     local projectionMatrix = cc.mat4.new(cc.Director:getInstance():getMatrix(1))
--     dump(projectionMatrix,  "projectionMatrix")
--     local inverse = cc.mat4.new(projectionMatrix:getInversed())
--     screen = inverse:transformVector(screen, cc.vec4(0, 0, 0, 0))
--     if screen.w ~= 0 then
--         screen.x  = screen.x / screen.w
--         screen.y  = screen.y / screen.w
--         screen.z  = screen.z / screen.w
--     end
--     dump(screen, "screen")
--     return screen
-- end

-- local function dist(ray, origin)
--     local ndd = ray.z
--     if ndd == 0 then return 0 end

--     local ndo = origin.z
--     return -ndo / ndd
-- end

-- local function intersects(ray, origin)
--     local dis = dist(ray, origin)
--     Dprint("dis", dis)
--     return  cc.vec3(origin.x +  dis * ray.x, origin.y +  dis * ray.y, origin.z +  dis * ray.z)
-- end

-- function MediumLayer:TouchProj3DNew(touchPos, node)
--     local pCamera  = cc.Director:getInstance():getRunningScene()
--     local worldTolocal = cc.mat4.new(node:getWorldToNodeTransform())
--     worldTolocal = cc.mat4.new(worldTolocal:multiply(self.perspectInvert))

--     local glPos =  cc.vec3(touchPos.x, touchPos.y, 1.0)
--     local rayWorldPoint = unprojectGL(glPos)

--     local worldCamPos = cc.vec4(0, 0, 0, 1.0)
--     -- local toWorld = cc.mat4.new(pCamera:getNodeToWorldTransform())
--     local toWorld =  cc.mat4.new(1, 0, 0, 0,  0, 1, 0, 0,  0, 0, 1, 0,  230, 569.5,  986.402954, 1)
--     dump(toWorld, "toWorld")
--     worldCamPos = toWorld:transformVector(worldCamPos, cc.vec4(0, 0, 0, 0))

--     local localCamPos = worldTolocal:transformVector(worldCamPos, cc.vec4(0, 0, 0, 0))
--     local localEndPos = worldTolocal:transformVector(rayWorldPoint, cc.vec4(0, 0, 0, 0))

--     dump(localCamPos, "localCamPos")
--     dump(localEndPos, "localEndPos")
--     local rayDir = cc.vec3(localEndPos.x - localCamPos.x, localEndPos.y - localCamPos.y, localEndPos.z - localCamPos.z)
--     rayDir = cc.vec3normalize(rayDir)
--     dump(rayDir, "rayDir")
--     local normalDir = cc.vec3(0, 0, 1)
--     return intersects(rayDir, localCamPos)
-- end 

-- local function __CCPointApplyAffineTransform(point, affine)
--     local p = {}
--     p.x = affine.a * point.x + affine.c * point.y +  affine.tx
--     p.y = affine.b * point.x + affine.d * point.y +  affine.ty
--     return p
-- end

-- function MediumLayer:getPerspectBoudingBox(transform)
--     local mat41 = cc.mat4.new(transform)
--     -- local tMat4 = self.perspectMat4:multiply(mat41)
--     local tMat4 = transform
--     -- dump(transform, "transform")
--     -- dump(tMat4, "tMat4")
--     local t = {}
--     t.a = tMat4[1]
--     t.b = tMat4[2]
--     t.c = tMat4[5]
--     t.d = tMat4[6]
--     t.tx = tMat4[13]
--     t.ty = tMat4[14]
--     t.tz = tMat4[15]

--     local rect = cc.rect(0, 0, self.citySize.width,  self.citySize.height)
--     local top = 0
--     local left = 0
--     local right = self.citySize.width
--     local bottom = self.citySize.height

--     local topLeft = __CCPointApplyAffineTransform(ccp(left, top), t)
--     local topRight = __CCPointApplyAffineTransform(ccp(right, top), t)
--     local bottomLeft = __CCPointApplyAffineTransform(ccp(left, bottom), t)
--     local bottomRight = __CCPointApplyAffineTransform(ccp(right, bottom), t)

--     local minX  = math.min(math.min(topLeft.x, topRight.x), math.min(bottomLeft.x, bottomRight.x))
--     local maxX  = math.max(math.max(topLeft.x, topRight.x), math.max(bottomLeft.x, bottomRight.x))
--     local minY  = math.min(math.min(topLeft.y, topRight.y), math.min(bottomLeft.y, bottomRight.y))
--     local maxY  = math.max(math.max(topLeft.y, topRight.y), math.max(bottomLeft.y, bottomRight.y))

--     return cc.rect(minX, minY,  maxX - minX,  maxY - minY)
-- end

function MediumLayer:onSingleTouchEnded(x, y)
    if self:isVisible(true) == false then return end
    if self.touchPoint and ccpDistance(ccp(x, y), self.touchPoint) > 10 then return end
    
    local index = 0
    local serverId = -1
    local dstX = 0
    local dstY = 0

    local children = self:getLayerNode(MediumLayerEunm.CITY_NODE)

    local cPos3d = self.sceneLayer:call("transferTouch", ccp(x ,y))




    for sId, rect in pairs(self.s2rect) do
        if cc.rectContainsPoint(rect, ccp(cPos3d.x, cPos3d.y)) == true then 
            serverId = sId
            dstX, dstY = rect.x + rect.width / 2,  rect.y + rect.height / 2
            break
        end 
    end

    if serverId > 0 then
        SoundController:call("playEffects", "city_castle")

        local serverType = GlobalData:call("shared"):getProperty("serverType")
        if serverType == ServerType.SERVER_NORMAL or serverType == ServerType.SERVER_TEST then
            local func = cc.CallFunc:create(function() self:gotoWorld(serverId) end)
            
            local scale = self.sceneLayer:getScale()
            local dst = ccp(self.winSize.width / 2 - dstX * scale, self.winSize.height / 2 - dstY * scale)
            local x, y = self.sceneLayer:getPosition()
            self.worldViewPort:call("scrollTo", dst, func, true)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("165239"))
        end
    end
end

return MediumLayer
