local ProspectLayer = class("ProspectLayer", cc.Layer)
local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()
local tile_count_x = 1201


local LayerEnum = {

      LINE_NODE = 1,
      NAMEBG_NODE = 2,
      CITY_NODE = 3,
      NAME_NODE = 4,
      BUFF_NODE = 5,
      SIDELINE_NODE = 6,
      LAYERBTN_NODE = 7,
      FIGHTMARK_NODE = 8,
      MAGMA_NODE = 9,
      MAX = 10,
}

local LayerNodeMax = LayerEnum.MAX - 1

local function getIndexByPoint(x, y)
    return x + y * tile_count_x + 1
end
function ProspectLayer:ctor(doReq,groupId)
    CCLoadSprite:call("doResourceByCommonIndex", 666, true)
    local crossFightSrcServerId = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    self.srcServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")

    if crossFightSrcServerId > 0 then self.srcServerId = crossFightSrcServerId end

    --已经绘制出来的服务器
    self.groupId  = groupId
    self.hadDraw = {}
    self.readyDraw = {}
    self.numDraw = 0
    self.worldScale = 0.78
    self.lineDrawData = {}

    self.mgrIns = require("game.NewWorld.NewWorldMapMgr"):getInstance()
    self:initView(doReq)
end

function ProspectLayer:initView(doReq)
    self.winSize = cc.Director:sharedDirector():getIFWinSize()
    self:setContentSize(self.winSize)
    self.offsetPosY = 0
    self.m_declareInfoTbl = {}
    self.m_declareFightInfoTbl = {}
    self.m_flagTbl = {}
    self.m_warningInfoTbl = {}
    self.m_fightInfoTbl = {}
    self.m_defenceInfoTbl = {}
     
  
    self:initBg()

    self.m_doReq = doReq
    if FactionCtrlIns:checkNewWorldMapShowWarInfo() then
        gNotifierCenter:listen(FactionCtrlIns.m_refreshDeclareInfoKey, self.refreshDeclareInfo, self)
        FactionCtrlIns:reqSerMatchLeaderChooseInfo()
    else
        self:initData()
    end
    registerNodeEventHandler(self)
end

function ProspectLayer:initData()
    if self.m_doReq then
        gNotifierCenter:listen(self.mgrIns.m_onDataBackKey, self.initWorld, self)
        self.mgrIns:reqData()
    else
        self:initWorld()
    end
end


function ProspectLayer:updateWorldMap(groupId)
    self.groupId = groupId

    self.hadDraw = {}
    self.readyDraw = {}
    self.numDraw = 0
    self.lineDrawData = {}
    self.m_magmaMap = {}

    self:cleanLayerNode()
     
    local buffNode =   self:getLayerNode(LayerEnum.BUFF_NODE)
    buffNode:setVisible(false)
   
    self:updateListMap(groupId)

    self.arrowSp:setVisible(self.groupId == self.mgrIns.groupId)
end

function ProspectLayer:updateListMap(groupId)

    if CCCommonUtilsForLua:isFunOpenByKey('clash_kingdom') then
        self.mgrIns:assignColor(self.groupId)
    end
   

    self.serverListMap = require("game.NewWorld.NewWorldMapMgr"):getInstance():getServerData(self.groupId)
    self.serverCount = sizen(self.serverListMap)

    
    local minX = math.huge
    local minY = math.huge
    local maxX = 0
    local maxY = 0

    local myServerInfo = self.serverListMap[self.srcServerId]

    if myServerInfo then 
       
            local x = myServerInfo.showX
            local y = myServerInfo.showY
        
            if x < minX then minX = x end
            if x > maxX then maxX = x end
            if y < minY then minY = y end
            if y > maxY then maxY = y end
            self.serverListMap[self.srcServerId] = nil
       
    end 

   
    for k, serverInfo in ipairs4ScatteredT(self.serverListMap) do
        local x = serverInfo.showX
        local y = serverInfo.showY

        if x < minX then minX = x end
        if x > maxX then maxX = x end
        if y < minY then minY = y end
        if y > maxY then maxY = y end


            table.insert(self.readyDraw, k)

    end 
    if myServerInfo then 
        self.serverListMap[self.srcServerId] = myServerInfo
    end 

    maxY = math.max(maxY,1)
    maxX = math.max(maxX,1)
    self:updateLayerScorllView(minX,minY,maxX,maxY)


    if myServerInfo then 
        table.insert(self.readyDraw, self.srcServerId)
        self.serverListMap[self.srcServerId] = myServerInfo
    end 

      if FactionCtrlIns:checkShowFightLine() then
        if self:checkSelfRevolt() then
            local strServerId = tostring(self.srcServerId)
            self.m_warningInfoTbl[strServerId] = {
                serverId = strServerId,
            }
        else
            self:addFightInfo()
            self:addDefenceInfo()
        end
    end

end 


function ProspectLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function ProspectLayer:initBg()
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

function ProspectLayer:initArrow()
    -- self.arrowSp = CCLoadSprite:call("createSprite", "NewWorld_back.png")
    self.arrowSp = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'NewWorld_back.png'))
    -- self.arrowSp:setPosition(self.winSize.width / 2, self.winSize.height / 2)
    self.arrowSp:setPreferredSize(cc.size(76, 100))
    self.arrowSp:setPosition(68, 68)
    self.arrowSp:setVisible(true)
    self.arrowSp:setLocalZOrder(168)
    self.arrowSp:setAnchorPoint(ccp(0.5, 1))
    self.arrowSp:SetClipVisible(1)
    self:getParent():addChild(self.arrowSp)
 
    self.arrowSp:addHandleOfControlEvent(
        function ()
            self.worldViewPort:call("updatePosition", self.dst, true, 0.27, false)         
        end, 
        cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE
    )
end

local CELL_W = 900
local CELL_H = 900

local CELL_W_OneThird = nil
local CELL_H_OneThird = nil
local CELL_W_OneSixth = nil
local CELL_H_OneSixth = nil

function ProspectLayer:initWorld()
    --区域上色
    if CCCommonUtilsForLua:isFunOpenByKey('clash_kingdom') then
        self.mgrIns:assignColor(self.groupId)
    end
    CELL_W_OneThird = CELL_W / 3
    CELL_H_OneThird = CELL_H / 3
    CELL_W_OneSixth = CELL_W / 6
    CELL_H_OneSixth = CELL_H / 6


    self.randomX = {30,8,25,-47,-48,13,56,24,57,-33,-30,-25,-3,-28,-9,-41,59,44,50,35,0,14,48,-37,18,24,-48,-1,-12,-50,-54,54,-36,20,57,-40,48}
    self.randomXNum = #self.randomX
    self.randomY = {-43,40,9,1,55,-53,-50,-54,-28,-43,-36,43,-61,9,28,-56,65,27,-5,-1,22,20,11,-48,55,-33,42,-72,49,57,-59,-32,8}
    self.randomYNum = #self.randomY

    self.serverListMap = require("game.NewWorld.NewWorldMapMgr"):getInstance():getServerData(self.groupId)
    -- dump(self.serverListMap, "self.serverListMap is:")
    self.serverCount = sizen(self.serverListMap)

    local minX = math.huge
    local minY = math.huge
    local maxX = 0
    local maxY = 0

    local myServerInfo = self.serverListMap[self.srcServerId]

    if myServerInfo then
        local x = myServerInfo.showX
        local y = myServerInfo.showY
    
        if x < minX then minX = x end
        if x > maxX then maxX = x end
        if y < minY then minY = y end
        if y > maxY then maxY = y end
        self.serverListMap[self.srcServerId] = nil
    end 
   

   

    for k, serverInfo in ipairs4ScatteredT(self.serverListMap) do
        local x = serverInfo.showX
        local y = serverInfo.showY

        if x < minX then minX = x end
        if x > maxX then maxX = x end
        if y < minY then minY = y end
        if y > maxY then maxY = y end


            table.insert(self.readyDraw, k)

    end 
    table.insert(self.readyDraw, self.srcServerId)

    if myServerInfo then 
        self.serverListMap[self.srcServerId] = myServerInfo
    end 
   
    
    self.mLayerNodeArr  =  {} 
    self.sceneLayer = cc.Node:create()

    for  index =1,LayerNodeMax  do 
        local node = cc.Node:create()
        self.mLayerNodeArr[#self.mLayerNodeArr + 1] = node
        node:setTag(index)
        self.sceneLayer:addChild(node)
    end 
 

    self:addChild(self.sceneLayer)

    self.m_magmaMap = {}


    self.worldViewPort = HFViewport:call("create")
    self.worldViewPort:call("setViewPortTarget", self.sceneLayer)
    self:addChild(self.worldViewPort)
     
    maxY = math.max(maxY,1)
    maxX = math.max(maxX,1)
    self:updateLayerScorllView(minX,minY,maxX,maxY)


    if self.m_doReq and not self.arrowSp then
        self:initArrow()
    end
    self:setMoveable(true)

    if FactionCtrlIns:checkShowFightLine() then
        if self:checkSelfRevolt() then
            local strServerId = tostring(self.srcServerId)
            self.m_warningInfoTbl[strServerId] = {
                serverId = strServerId,
            }
        else
            self:addFightInfo()
            self:addDefenceInfo()
        end
    end
    
     local buffNode =   self:getLayerNode(LayerEnum.BUFF_NODE)
     buffNode:setVisible(false)

     self.arrowSp:setVisible(self.groupId == self.mgrIns.groupId)
end


function ProspectLayer:updateLayerScorllView(minX,minY,maxX,maxY)
    local bottomLeftX = 0
    local bottomLeftY = 0
    local topRightX = 0
    local topRightY = 0
    self.offsetPosY = 0
    if minX ~= math.huge and minY ~= math.huge and maxX ~= 0 and maxY ~= 0 then
        bottomLeftX, bottomLeftY = self:getWorldPosition(minX, minY)
        topRightX, topRightY = self:getWorldPosition(maxX, maxY)
    end

    bottomLeftX = bottomLeftX - CELL_W_OneThird
    bottomLeftY = bottomLeftY - CELL_H_OneThird
    topRightX = topRightX + CELL_W_OneThird
    topRightY = topRightY + CELL_H_OneThird


    local winSize = cc.Director:getInstance():getIFWinSize()
    local boundWidth = topRightX - bottomLeftX
    local boundHight = topRightY - bottomLeftY

   
    if boundHight < winSize.height + CELL_H_OneThird*2 then
        self.offsetPosY = (winSize.height + CELL_H_OneThird*2 - boundHight)/2
        boundHight = winSize.height + CELL_H_OneThird*2
    end
        

    local worldBoundRect = cc.rect(bottomLeftX, bottomLeftY, boundWidth, boundHight)
   
	self.worldViewPort:call("setZoomLimitationMin", self.worldScale)
    self.worldViewPort:call("setZoomLimitationMax", self.worldScale)
	self.worldViewPort:call("setWorldBound", worldBoundRect)
    self.worldViewPort:call("setIsScrollBegan", false)
    self.worldViewPort:call("applyZoom", self.worldScale)
end 
function ProspectLayer:getLayerNode(index)
    return  self.mLayerNodeArr[index]
end 


function ProspectLayer:addChildToLayer(index,node)
      self.mLayerNodeArr[index]:addChild(node)
end 
function ProspectLayer:cleanLayerNode()
    
    for _,v in pairs(self.mLayerNodeArr) do 
        v:removeAllChildren()
    end 
end 



function ProspectLayer:getKingdomBuff(serverInfo)
     
    local buffInfo = nil
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_buff")
    for k, v in pairs(_xmlData) do
        if v.id == serverInfo.buffConfigId then
            buffInfo = v
            break
        end
    end
     if  serverInfo.CLASH_KINGDOM_BUFF and next(serverInfo.CLASH_KINGDOM_BUFF) ~= nil then 
        local a = FactionCtrlIns.m_viewBuffId
        local buffValue  = serverInfo.CLASH_KINGDOM_BUFF[FactionCtrlIns.m_viewBuffId]
        if buffValue then
    	    return FactionCtrlIns:FormatNum(tonumber(buffValue)).."%" , tonumber(buffValue)
        elseif buffInfo then
            local effectVec = string.split(buffInfo.effect, '|')
            if #effectVec >= 1 then
                local effectId = effectVec[1]
                local formatCfg = DataController.LuaEffectController:getEffectFormatConfigByEffect(effectId)
                if formatCfg and formatCfg.plus_minus and serverInfo.CLASH_KINGDOM_BUFF[effectId] then
                    if formatCfg.plus_minus == "1" then
                        return "-"..FactionCtrlIns:FormatNum(tonumber(serverInfo.CLASH_KINGDOM_BUFF[effectId])).."%", tonumber(serverInfo.CLASH_KINGDOM_BUFF[effectId])
                    else
                        return FactionCtrlIns:FormatNum(tonumber(serverInfo.CLASH_KINGDOM_BUFF[effectId])).."%", tonumber(serverInfo.CLASH_KINGDOM_BUFF[effectId])
                    end
                end
            end
            return "0%",0 
        end
     end 
     
     return "0%",0
end 

function ProspectLayer:getKingdomBuffSpriteName(serverInfo)
     
    local buffConfig = FactionCtrlIns:getKingdomBuffConfig()
    
	
	if  buffConfig then 
		local id =  serverInfo.buffConfigId
         
		if id and buffConfig[id]   then
			return buffConfig[id].pic or "fenzheng_bg_gezi03"
		end 
		
	end 
    
	return "fenzheng_bg_gezi03"

end 

function ProspectLayer:getWorldPosition(x, y)
    local index = y % 3 * 3 + x % 3
    local randomX = self.randomX[(x + y * 19 + 2) % self.randomXNum + 1]
    local randomY = self.randomY[(x * 17 + y + 3) % self.randomYNum + 1]
    local posx = math.floor(x / 3) * CELL_W + x % 3 * CELL_W_OneThird + randomX
    local posy = math.floor(y / 3) * CELL_H + y % 3 * CELL_H_OneThird + CELL_H_OneSixth + randomY + self.offsetPosY

    return posx, posy
end

function ProspectLayer:addServerPic(serverInfo)

    if  not serverInfo then 
        return
    end 
    local alphaObjList = {}
     
    local x = serverInfo.showX
    local y = serverInfo.showY
    local posx, posy = self:getWorldPosition(x, y)
    
    local cityPath = "NewWorld_master.png"
    local offset = 60
    local serverId = serverInfo.serverId
    local myPath = nil
    local myPathOffset = 40
    if serverId == self.srcServerId then
        local scale = self.sceneLayer:getScale()
        local dst = ccp(self.winSize.width / 2 - posx * scale, self.winSize.height / 2 - posy * scale)
        self.worldViewPort:call("scrollTo", dst, nil, false)
        
        self.cityPos = ccp(posx, posy)
        myPath = "NewWorld_my.png"
        self.dst = dst
        if serverInfo.leaderId and serverInfo.belong ~= serverInfo.leaderId then
            myPath = "NewWorld_my2.png"
        end
    end

    if serverInfo.leaderId and serverInfo.belong ~= serverInfo.leaderId then
        cityPath = "NewWorld_others.png"
    end

    local strServerId = tostring(serverId)
    local addFlag = not table.isNilOrEmpty(self.m_declareInfoTbl[strServerId])
    local showFlag = not table.isNilOrEmpty(self.m_declareFightInfoTbl[strServerId])
    if addFlag or showFlag then
        local flagOffset = 70
        local flagSpr = CCLoadSprite:call("createSprite", "icon_warning_flag.png")
        flagSpr:setPosition(posx + flagOffset, posy)
        self:addChildToLayer(LayerEnum.CITY_NODE,flagSpr)
        table.insert(alphaObjList, flagSpr)
        flagSpr:setVisible(showFlag)
        self.m_flagTbl[strServerId] = flagSpr
    end

    local showWarning = not table.isNilOrEmpty(self.m_warningInfoTbl[strServerId])
    if showWarning then
        local flagOffset = 50
        local anim = utils.createSpine( 'NewWorld_Warning_face', 'animation' )
        if anim then
            anim:setScale(0.9)
            self:runAction(utils.getDelayAction(1, function()
                anim:setAnimation(0, actname, false)
            end))
            anim:setPosition(posx, posy - flagOffset)
            self:addChildToLayer(LayerEnum.CITY_NODE,anim)
            table.insert(alphaObjList, anim)
        end
    end

    local nameBg = CCLoadSprite:call("createSprite", "BD_servername.png")
    nameBg:setColor(cc.c3b(0, 0, 0))
    nameBg:setPosition(posx, posy)
    nameBg:setScaleX(0.5)
    
    self:addChildToLayer(LayerEnum.CITY_NODE,nameBg)

    table.insert(alphaObjList, nameBg)

    local nameLabel = cc.Label:createWithSystemFont(string.join("", "#", serverId), "Helvetica", 25, cc.size(0.0,0))
    nameLabel:setPosition(posx, posy)
    self:addChildToLayer(LayerEnum.NAME_NODE,nameLabel)
  
    table.insert(alphaObjList, nameLabel)

    local size = nameLabel:getContentSize()
    local citySp = CCLoadSprite:call("createSprite", cityPath)
    citySp:setTag(serverId)
    citySp:setPosition(posx - offset, posy)
    citySp:setScale(0.8)
    self:addChildToLayer(LayerEnum.CITY_NODE,citySp)

    table.insert(alphaObjList, citySp)
     
   

    if myPath then
        local myCitySp = CCLoadSprite:call("createSprite", myPath)
        myCitySp:setTag(serverId)
        myCitySp:setPosition(posx - offset - 2, posy + myPathOffset)
        myCitySp:setScale(1.2)
        self:addChildToLayer(LayerEnum.CITY_NODE,myCitySp)
        table.insert(alphaObjList, myCitySp)
    end

    local function getColorPosition(x, y)
        local posx = x / 3 * CELL_W - CELL_W_OneSixth
        local posy = y / 3 * CELL_H + self.offsetPosY
        return posx, posy
    end
    

    local colorPosX, colorPosY = getColorPosition(x, y)
    

    if CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_buff") then 
        local perentBuff ,buffValue=  self:getKingdomBuff(serverInfo)  
        
        --if buffValue >0 then 

            local spriteName = self:getKingdomBuffSpriteName(serverInfo)
            local buffSpriet  = CCLoadSprite:call("createSprite", spriteName..".png")
            buffSpriet:setAnchorPoint(ccp(0,0))
            buffSpriet:setLocalZOrder(1)
            buffSpriet:setPosition(colorPosX,colorPosY)
            self:addChildToLayer(LayerEnum.BUFF_NODE,buffSpriet)


            local bg = CCLoadSprite:call("createScale9Sprite", "Common666_xinxiBG_03.png")
            bg:setContentSize(cc.size(100, 30))
            bg:setLocalZOrder(5)
            bg:setPosition(colorPosX + 245,colorPosY + 20)
            self:addChildToLayer(LayerEnum.BUFF_NODE,bg)


            local buffLabel = cc.Label:createWithSystemFont(perentBuff, "Helvetica", 25, cc.size(0.0,0))
            buffLabel:setPosition(colorPosX +250  , colorPosY + 20)
            buffLabel:setLocalZOrder(10)
            self:addChildToLayer(LayerEnum.BUFF_NODE,buffLabel)

            table.insert(alphaObjList, buffLabel)
         
        
          
        --end 
       
    end 

  
    if serverInfo.color then
        local color = self.mgrIns:getColorC4b(serverInfo.color)
        local layer = cc.LayerColor:create(color)
        local colorPosX, colorPosY = getColorPosition(x, y)
        local oneLayerSize = cc.size(CELL_W_OneThird, CELL_H_OneThird)
        layer:setContentSize(oneLayerSize)
        layer:setPosition(colorPosX, colorPosY)
        layer:setAnchorPoint(ccp(0, 0))

        self:addChildToLayer(LayerEnum.LINE_NODE,layer)

        if FactionCtrlIns:checkNewWorldMapShowWarInfo() then
            local btn = utils.makeControlBtn( {nil,oneLayerSize}, handler(self,self.onLayerBtnClick) )
            btn:setSwallowsTouches(false)
            btn:setPosition(colorPosX, colorPosY)
            btn:setAnchorPoint(ccp(0, 0))
            btn:setTag(serverId)
            self:addChildToLayer(LayerEnum.LAYERBTN_NODE,btn)

        end

        local idx2Server = self.mgrIns.idx2Server[self.groupId]
        local function checkLine(selfIdx, tmpIdx)
            local tmpInfo = idx2Server[tmpIdx]
            if tmpInfo and tmpInfo.color then
                if self.lineDrawData[selfIdx] and self.lineDrawData[selfIdx][tmpIdx] then
                    -- return self.lineDrawData[selfIdx][tmpIdx]
                    return -1
                else
                    local line_s = tmpInfo.color == serverInfo.color and 0 or 1
                    self.lineDrawData[selfIdx] = self.lineDrawData[selfIdx] or {}
                    self.lineDrawData[selfIdx][tmpIdx] = line_s
                    self.lineDrawData[tmpIdx] = self.lineDrawData[tmpIdx] or {}
                    self.lineDrawData[tmpIdx][selfIdx] = line_s
                    return line_s
                end
            end
        end

        local color4f = ccc4f(100/255, 100/255, 100/255, 1)
        local function drawDotLine(start_x, start_y, h_v)
            local lastPoint = ccp(start_x, start_y)
            local per_dis = h_v and CELL_W_OneThird / 21 or CELL_H_OneThird / 21
            for i = 1, 11 do
                if lastPoint ~= nil then
                    local spr = CCLoadSprite:call("createScale9Sprite", 'BG_danse01.png')
                    spr:setAnchorPoint(cc.p(0, 0))
                    local size = spr:getContentSize()
                    spr:setPosition(lastPoint)
                    spr:setPreferredSize(cc.size(1, per_dis))
                    spr:setContentSize(cc.size(1, per_dis))
                    spr:setOpacity(60)
                    if h_v then
                        spr:setRotation(90)
                    end
                    self:addChildToLayer(LayerEnum.SIDELINE_NODE,spr)
     
                end
                tmp_x = h_v and start_x + 2 * i * per_dis or start_x
                tmp_y = h_v and start_y or start_y + 2 * i * per_dis
                lastPoint = cc.p(tmp_x, tmp_y)
            end
        end

        local function drwaLine(start_x, start_y, h_v, status)
            if status == 0 then
                drawDotLine(start_x, start_y, h_v)
            elseif status == 1 then
                local startPoint = ccp(start_x, start_y)
                local per_dis = h_v and CELL_W_OneThird or CELL_H_OneThird
                local spr = CCLoadSprite:call("createScale9Sprite", 'BG_danse01.png')
                spr:setAnchorPoint(cc.p(0, 0))
                local size = spr:getContentSize()
                spr:setPosition(startPoint)
                spr:setPreferredSize(cc.size(1, per_dis))
                spr:setContentSize(cc.size(1, per_dis))
                spr:setOpacity(60)
                if h_v then
                    spr:setRotation(90)
                end
                self:addChildToLayer(LayerEnum.SIDELINE_NODE,spr)

            end
        end

        local selfIdx = getIndexByPoint(x, y)
        local upIdx = getIndexByPoint(x, y + 1)
        local lineStatus1 = checkLine(selfIdx, upIdx)
        drwaLine(colorPosX, colorPosY + CELL_H_OneThird, true, lineStatus1)

        local rightIdx = getIndexByPoint(x + 1, y)
        local lineStatus2 = checkLine(selfIdx, rightIdx)
        drwaLine(colorPosX + CELL_W_OneThird, colorPosY, false, lineStatus2)

        local leftIdx = getIndexByPoint(x - 1, y)
        local lineStatus3 = checkLine(selfIdx, leftIdx)
        drwaLine(colorPosX, colorPosY, false, lineStatus3)

        local bottomIdx = getIndexByPoint(x, y - 1)
        local lineStatus4 = checkLine(selfIdx, bottomIdx)
        drwaLine(colorPosX, colorPosY, true, lineStatus4)
    end

    -- serverInfo.fireWall = "1|0|0|1"
    if serverInfo.fireWall then
        local array = string.split(serverInfo.fireWall, "|")
        local colorPosX, colorPosY = getColorPosition(x, y)
        for i, v in ipairs(array) do
            if v == "1" then
                local key = nil
                local pos = cc.p(colorPosX, colorPosY + CELL_H_OneThird/2)
                local rotation = 0
                if i == 1 then
                    key = x .. "-" .. (y + 0.5)
                    pos = cc.p(colorPosX + CELL_W_OneThird/2, colorPosY + CELL_H_OneThird)
                elseif i == 2 then
                    key = (x + 0.5) .. "-" .. y
                    pos = cc.p(colorPosX + CELL_W_OneThird, colorPosY + CELL_H_OneThird/2)
                    rotation = 90
                elseif i == 3 then
                    key = x .. "-" .. (y - 0.5)
                    pos = cc.p(colorPosX + CELL_W_OneThird/2, colorPosY)
                else
                    key = (x - 0.5) .. "-" .. y
                    rotation = 90
                end
                if not self.m_magmaMap[key] then
                    local magma  = self:createMagmaAni(CELL_W_OneThird)
                    magma:setPosition(pos)
                    magma:setRotation(rotation)
                    self:addChildToLayer(LayerEnum.MAGMA_NODE,magma)
                    self.m_magmaMap[key] = magma
                end
            end
        end
    end

    self.hadDraw[strServerId] = true
    self.numDraw = self.numDraw + 1

    for _, alphaObj in ipairs(alphaObjList) do
        local targetAlpha = alphaObj:getOpacity()
        alphaObj:setOpacity(0)
        alphaObj:runAction(cc.FadeTo:create(0.8, targetAlpha))
    end
end

function ProspectLayer:createMagmaAni(width)    
    local move_frameTbl = {}
    for i=0,7 do
        local sprName = "edge_light_" .. i .. ".png"
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        table.insert(move_frameTbl, sf)
    end
    local moveAnimation = cc.Animation:createWithSpriteFrames(move_frameTbl, 1 / #move_frameTbl)
    local frameAnimate = cc.Animate:create(moveAnimation)
    local frameRepeat = cc.RepeatForever:create(frameAnimate)
    local spr = CCLoadSprite:call("createSprite", "edge_light_0.png")
    spr:setAnchorPoint(cc.p(0.5, 0))
    spr:runAction(frameRepeat)
    spr:setScaleX(width / spr:getContentSize().width)
    return spr
end

function ProspectLayer:getCenterPosition(x, y)
    local posx = x / 3 * CELL_W - CELL_W_OneSixth + CELL_W_OneThird / 2
    local posy = y / 3 * CELL_H + self.offsetPosY + CELL_H_OneThird / 2
    return ccp(posx, posy)
end

function ProspectLayer:addFightInfo()
    local myServerInfo = self.serverListMap[self.srcServerId]

    if  not myServerInfo then  return end 

    local drawSeverId = self.srcServerId
    if myServerInfo.leaderId and myServerInfo.belong ~= myServerInfo.leaderId then
        drawSeverId = atoi(myServerInfo.belong)
    end
    local drawServerInfo = self.serverListMap[drawSeverId]
    local startPos = self:getCenterPosition(drawServerInfo.showX, drawServerInfo.showY)
    if not table.isNilOrEmpty(self.m_fightInfoTbl) then
        for _, fightInfo in pairs(self.m_fightInfoTbl) do
            local tmpInfo = self.serverListMap[atoi(fightInfo.serverId)]
            local endPos = self:getCenterPosition(tmpInfo.showX, tmpInfo.showY)
            self:drawFightLine(startPos, endPos, false)
        end
    end
end

function ProspectLayer:addDefenceInfo()
    if table.isNilOrEmpty(self.m_defenceInfoTbl) then
        return
    end
    for serverId,defenceInfo in pairs(self.m_defenceInfoTbl) do
        if not string.isNilOrEmpty(defenceInfo.fightServer) then
            self:addOneServerDefenceLine(serverId, defenceInfo)
        end
    end
end

function ProspectLayer:addOneServerDefenceLine(serverId, data)
    local drawServerInfo = self.serverListMap[atoi(serverId)]

    if not drawServerInfo then return end 
    local startPos = self:getCenterPosition(drawServerInfo.showX, drawServerInfo.showY)
    if not table.isNilOrEmpty(data) then
        local fightServerTbl = string.split(data.fightServer,';') 
        for _, fightServerId in ipairs(fightServerTbl) do
            if tonumber(fightServerId) ~= FactionCtrlIns.factionNum then
                local tmpInfo = self.serverListMap[atoi(fightServerId)]
                local endPos = self:getCenterPosition(tmpInfo.showX, tmpInfo.showY)
                self:drawFightLine(endPos, startPos, true)
            end
        end
    end
end

function ProspectLayer:checkSelfRevolt()
    local myServerInfo = self.serverListMap[self.srcServerId]
    if myServerInfo and myServerInfo.belong ~= myServerInfo.leaderId and atoi(myServerInfo.belong) ~= FactionCtrlIns.factionNum then
        return true
    end
    return false
end

function ProspectLayer:drawFightLine(start_p, end_p, is_red)
    local color4f = is_red and ccc4f(1,0,0,0.5) or ccc4f(0,1,0,0.5)
    local mid_x = (end_p.x + start_p.x) / 2
    local mid_y = (end_p.y + start_p.y) / 2
    local midPos = ccp(mid_x, mid_y)

    local sub = cc.pSub(end_p, start_p)
    local normal = cc.pPerp(cc.pNormalize(sub))
    midPos = cc.pAdd(midPos, cc.pMul(normal, 60))

    local draw = cc.DrawNode:create()
    draw:setLineWidth(7)
    draw:drawCubicBezier(start_p, midPos, midPos, end_p, 20, color4f)

    self:addChildToLayer(LayerEnum.FIGHTMARK_NODE,draw)


    local dotSprName = is_red and 'NewWorld_red_dot.png' or 'NewWorld_green_dot.png'
    local dotSpr = CCLoadSprite:call("createSprite", dotSprName)
    if dotSpr then
        dotSpr:setPosition(start_p)
        dotSpr:setLocalZOrder(10)
        self:addChildToLayer(LayerEnum.FIGHTMARK_NODE,dotSpr)
    end

    local arrowName = is_red and 'icon_red_arrow.png' or 'icon_green_arrow.png'
    local arrowSpr = CCLoadSprite:call("createSprite", arrowName)
    if arrowSpr then
        local arrowNormal = cc.pNormalize(cc.pSub(end_p, midPos))
        local t_angle = math.radian2angle(cc.pGetAngle(arrowNormal, ccp(0,1)))
        arrowSpr:setRotation(t_angle)
        local n_offset = is_red and 20 or 15
        local arrowPos = cc.pSub(end_p, cc.pMul(arrowNormal, n_offset))
        arrowSpr:setPosition(arrowPos)
        arrowSpr:setLocalZOrder(100)
        self:addChildToLayer(LayerEnum.FIGHTMARK_NODE,arrowSpr)
       
    end

    local _node = cc.Node:create()
    _node:setPosition(start_p)
    self:addChildToLayer(LayerEnum.FIGHTMARK_NODE,_node)

    local useTime = 2
    local beziercofig = {}
    beziercofig[1] = midPos
    beziercofig[2] = midPos
    beziercofig[3] = end_p
    local bezier = cc.BezierTo:create(useTime, beziercofig)
    bezier = tolua.cast(bezier, "cc.ActionInterval")
    local function callback()
        _node:setPosition(start_p)
    end
    local func = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(bezier, func)
    local action = cc.RepeatForever:create(sequence)

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
	local parFile = is_red and "hong.plist" or "lv.plist"
    local par = ParticleController:call("createParticleForLua", plistPath..parFile)
    if par then 
        par:setScale(0.3)
        _node:addChild(par)
    end
    _node:runAction(action)
end

function ProspectLayer:onLayerBtnClick(pSender)
    local btnTag = pSender:getTag()
    local serverInfo = self.serverListMap[btnTag]
    local selectServerId = tostring(serverInfo.serverId)
    local function doReq()
        local pArr = CCArray:create()
        if self.m_declareFightInfoTbl[selectServerId] then
            for _,fightInfo in pairs(self.m_declareFightInfoTbl) do
                local tmpServerId = fightInfo.serverId
                if tmpServerId ~= selectServerId then
                    pArr:addObject(CCInteger:create(atoi(tmpServerId)))
                end
            end
        else
            pArr:addObject(CCInteger:create(atoi(selectServerId)))
            if not table.isNilOrEmpty(self.m_declareFightInfoTbl) then
                for _,fightInfo in pairs(self.m_declareFightInfoTbl) do
                    pArr:addObject(CCInteger:create(fightInfo.serverId))
                end
            end
        end
        FactionCtrlIns:reqSerMatchLeaderChoose(pArr,1)
    end
    local param = {
        callback = doReq,
        serverId = selectServerId,
        isInDeclare = not table.isNilOrEmpty(self.m_declareInfoTbl[selectServerId]),
        isFight = not table.isNilOrEmpty(self.m_declareFightInfoTbl[selectServerId]),
    }
    local view = Drequire("game.NewWorld.FactionKingdomPopView"):create(param)
    PopupViewController:addPopupView(view)
end

function ProspectLayer:refreshDeclareInfo()
    local dataInfo = FactionCtrlIns:getFactionKingdomInfoData()
    local kingdomInfo = dataInfo.kingdomInfo
    local curFactionState = FactionCtrlIns:getFactionState()
    if curFactionState == FACTION_STATE.MATCHING_STATE then
        if kingdomInfo.kingdomState == '2' or kingdomInfo.kingdomState == '0' then
            local matchLeaderObj = dataInfo.matchLeaderObj
            local declareInfoTbl = {}
            local fightInfoTbl = {}
            for _,declareInfo in ipairs(matchLeaderObj.declareInfoArr) do
                declareInfoTbl[declareInfo.serverId] = declareInfo
                local flagSpr = self.m_flagTbl[declareInfo.serverId]
                if flagSpr then
                    flagSpr:setVisible(false)
                end
            end
            for _,fightInfo in ipairs(matchLeaderObj.fightInfoArr) do
                fightInfoTbl[fightInfo.serverId] = fightInfo
                local flagSpr = self.m_flagTbl[fightInfo.serverId]
                if flagSpr then
                    flagSpr:setVisible(true)
                end
            end
            self.m_declareInfoTbl = declareInfoTbl
            self.m_declareFightInfoTbl = fightInfoTbl
        end
    elseif FactionCtrlIns:checkShowFightLine() then
        local antagonizeObj = curFactionState == FACTION_STATE.ANNOUNCING_STATE and dataInfo.announceObj or dataInfo.fightObj
        local fightArr = antagonizeObj.fightArr
        local defenceArr = antagonizeObj.defenceArr
        if not table.isNilOrEmpty(fightArr) then
            for _,fightInfo in ipairs(fightArr) do
                local tmpFaction = atoi(fightInfo.faction)
                if atoi(fightInfo.faction) == FactionCtrlIns.factionNum   then
                    self.m_warningInfoTbl[fightInfo.serverId] = fightInfo
                else
                    self.m_fightInfoTbl[fightInfo.serverId] = fightInfo
                end
            end
        end
        if not table.isNilOrEmpty(defenceArr) then
            for _,defenceInfo in ipairs(defenceArr) do
                if defenceInfo.rebel == '1' then
                    self.m_warningInfoTbl[defenceInfo.serverId] = defenceInfo
                end
                self.m_defenceInfoTbl[defenceInfo.serverId] = defenceInfo
            end
        end
    end
    if not self.m_hadInit then
        self.m_hadInit = true
        self:initData()
    end
end

function ProspectLayer:checkWindowsVisual()
    local count = #self.readyDraw
    if count == 0 then return false end
    if self.readyDraw[count] == self.srcServerId then return true end

    local min = self.sceneLayer:convertToNodeSpace(ccp(-300, -300))
    local max = self.sceneLayer:convertToNodeSpace(ccp(self.winSize.width + 300, self.winSize.height + 300))

    for index = 1, count do
        local serverId = self.readyDraw[index]
        local serverInfo = self.serverListMap[serverId]

        local x = serverInfo.showX
        local y = serverInfo.showY
        local posx, posy = self:getWorldPosition(x, y)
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

-- y = k(x - origin) + b
local function intersectSegmentX(k, origin, b, x, y0, y1)
    local y = k * (x - origin) + b
    if y0 < y and y < y1 then
        return x, y
    end  
end

-- x = (y - b) / k + origin
local function intersectSegmentY(k, origin, b, y, x0, x1)
    local x = (y - b) / k + origin
    if x0 < x and x < x1 then
        return x, y
    end
end

function ProspectLayer:updateArrow()
    if not self.cityPos then return end
    if not self.show then 
        self.arrowSp:setVisible(false) 
        return
    end

    local min = self.sceneLayer:convertToNodeSpace(ccp(0, 0))
    local mid = self.sceneLayer:convertToNodeSpace(ccp(self.winSize.width / 2, self.winSize.height / 2))
    local max = self.sceneLayer:convertToNodeSpace(ccp(self.winSize.width, self.winSize.height))

    if self.cityPos.x < min.x or 
        self.cityPos.y < min.y or
        self.cityPos.x > max.x or
        self.cityPos.y > max.y then
        self.arrowSp:setVisible(self.groupId == self.mgrIns.groupId)

        local k = (self.cityPos.y - mid.y) / (self.cityPos.x - mid.x)
        local angle = math.atan(k) * 180 / math.pi 

        local intersectX, intersectY
        local segments = 
        {
            --与y方向相交
            {self.winSize.width, 0, self.winSize.height},
            {0, 0, self.winSize.height},
            --与x方向相交
            {self.winSize.height, 0, self.winSize.width},
            {0, 0, self.winSize.width},
        }

        local up = self.cityPos.y > mid.y
        local right = self.cityPos.x > mid.x

        for index, s in ipairs(segments) do
            if index == 1 and right == true then
                intersectX, intersectY = intersectSegmentX(k, self.winSize.width / 2, self.winSize.height / 2, s[1], s[2], s[3])
            elseif index == 2 and right == false then
                intersectX, intersectY = intersectSegmentX(k, self.winSize.width / 2, self.winSize.height / 2, s[1], s[2], s[3])
            elseif index == 3 and up == true then
                intersectX, intersectY = intersectSegmentY(k, self.winSize.width / 2, self.winSize.height / 2, s[1], s[2], s[3])
            elseif index == 4 and up == false then
                intersectX, intersectY = intersectSegmentY(k, self.winSize.width / 2, self.winSize.height / 2, s[1], s[2], s[3])
            end

            if intersectX and intersectY then break end
        end

        if right == false then
            angle = angle - 180
        end
        angle = 90 - angle
        
        self.arrowSp:setRotation(angle)
        self.arrowSp:setPosition(intersectX, intersectY)
       
    else
        self.arrowSp:setVisible(false)
    end
end

function ProspectLayer:dynamicDrawServer()
    local serverId = table.remove(self.readyDraw, #self.readyDraw)
    self:addServerPic(self.serverListMap[serverId])
end

function ProspectLayer:updatePerFrame(dt)
    if self.serverCount then
        if self.numDraw < self.serverCount and self:checkWindowsVisual() then
            self:dynamicDrawServer()
        end
        self:updateArrow()
    end
end

function ProspectLayer:setMoveable(move)
    if self.worldViewPort then
        self.show = move
        self.worldViewPort:call("setMovable", move)
    end
end

function ProspectLayer:updateBuffView()

    local buffNode = self:getLayerNode(LayerEnum.BUFF_NODE)
    buffNode:setVisible(not buffNode:isVisible())
end 

function ProspectLayer:onEnter()
    if not self.m_doReq and not self.arrowSp then
        self:initArrow()
        self.arrowSp:setVisible(self.groupId == self.mgrIns.groupId)
    end
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:updatePerFrame(dt) end, 0, false)

    gNotifierCenter:listen("updateBuffView", self.updateBuffView, self) 
 
end

function ProspectLayer:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)

    gNotifierCenter:ignore("updateBuffView", self.updateBuffView, self)
end

return ProspectLayer