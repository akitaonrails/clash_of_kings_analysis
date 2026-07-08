local PVEMiniMapView = class("PVEMiniMapView", PopupBaseView)

local MINIMAP_SCALE = 1
local MINIMAP_HD_SCALE = 1
local MAP_BG_WIDTH = 1280
local MAP_BG_HEIGHT = 1280
local MAP_HEIGHT_EXT = 235 + 90
local MAP_WIDTH_EXT = 50

local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
local PVEMapInstance = PVEMapController:call("getInstance")
local __FrogRootTag = 99999
local posStart = 0
local posEnd = 499

function PVEMiniMapView:create()
    local view = PVEMiniMapView.new()
    if view:initView() then return view end
end

function PVEMiniMapView:ctor()
    self.m_mapW = 0
    self.m_mapH = 0
    self.buildMap = {}
    self.buildMarkMap = {}
    self._current_map_width = PVEMapConst.MAP_SIZE.width * PVEMapConst.TILE_SIZE.width
    self._current_map_height = PVEMapConst.MAP_SIZE.height * PVEMapConst.TILE_SIZE.height
    self._current_tile_count_x = PVEMapConst.MAP_SIZE.width
    self._current_tile_count_y = PVEMapConst.MAP_SIZE.height
    self._tile_width = PVEMapConst.TILE_SIZE.width
    self._tile_height = PVEMapConst.TILE_SIZE.height
end

function PVEMiniMapView:initView()
    if self:init(true, 0) == false then return false end

    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)
    CCLoadSprite:call("loadDynamicResourceByName", "PveMiniMapBg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)
    self.pointId = 0
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)

    self.m_container = cc.Node:create()
    self.m_mapBatchNode = cc.Node:create()
    self.m_buildBatchNode = cc.Node:create()
    self.m_playerBatchNode = cc.Node:create()

    self.m_container:addChild(self.m_mapBatchNode)
    self.m_container:addChild(self.m_buildBatchNode, 1)
    self.m_container:addChild(self.m_playerBatchNode, 2)

    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)

    self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()
    if self.ipadLike then
        self.m_mapW = MAP_BG_WIDTH + MAP_WIDTH_EXT
        self.m_mapH = MAP_BG_HEIGHT + MAP_HEIGHT_EXT
    else
        self.m_mapW = MAP_BG_WIDTH * MINIMAP_SCALE + MAP_WIDTH_EXT
        if self.winSize.height < MAP_BG_HEIGHT then
            self.m_mapH = MAP_BG_HEIGHT * MINIMAP_SCALE + MAP_HEIGHT_EXT
        else
            self.m_mapH = self.winSize.height + MAP_HEIGHT_EXT
        end
    end

    self.viewCenterPoint = ccp(self.m_mapW / 2, self.m_mapH / 2 - MAP_HEIGHT_EXT/2)
    self.m_viewPort:call("setAllowZoom", false)
    self.m_viewPort:call("setZoomLimitationMin", 1.0)
    self.m_viewPort:call("setZoomLimitationMax", 1.0)
    self.m_viewPort:call("setWorldBound", cc.rect(0, 0, self.m_mapW, self.m_mapH))

    if self.ipadLike then
        self.m_container:setScale(1.5)
        self.m_viewPort:call("setZoomLimitationMin", 1.5)
        self.m_viewPort:call("setZoomLimitationMax", 1.5)
    end

    --居中
    local centerX = self.winSize.width / 2 - self.viewCenterPoint.x * self.m_container:getScale()
    local centerY = self.winSize.height / 2 - self.viewCenterPoint.y * self.m_container:getScale()
    self.m_container:setPosition(centerX, centerY)

    self:addChild(self.m_container)
    self:setAnchorPoint(ccp(0, 0))
    self:addChild(self.m_viewPort)

    -- self:addBackBtn()
    self:initMapBg()

    self:setTag(HFVIEWPORT_VIEW_TAG)

    self.upNode = Drequire("game.PVE2023.PVEMapPoint.PVEMiniMapUpNode"):create()
    self:addChild(self.upNode)

    return true
end

function PVEMiniMapView:initMapBg()
    local colorLayer = cc.LayerColor:create(cc.c4b(255, 255, 255, 255))
    colorLayer:setContentSize(cc.size(self.m_mapW, self.m_mapH))
    local sprBg = utils.getSafeSprite("pve_map_bg.png", "blankFrame.png")
    sprBg:setScaleX(self.m_mapW/sprBg:getContentSize().width)
    sprBg:setScaleY(self.m_mapH/sprBg:getContentSize().height)
    sprBg:setPosition(self.viewCenterPoint)
    self.m_mapBatchNode:addChild(colorLayer)
    self.m_mapBatchNode:addChild(sprBg)

    local arrAnchor = {ccp(1, 0), ccp(0, 0), ccp(1, 1), ccp(0, 1)}
    for i=1, 4 do
        local picStr = ""
        picStr = string.format( "PveMiniMapBg_0%d.png", i)
        local spr = CCLoadSprite:createSprite(picStr)
        spr:setAnchorPoint(arrAnchor[i])
        spr:setPosition(self.viewCenterPoint)
        self.m_mapBatchNode:addChild(spr)
    end

    local fogSprite = Drequire("game.PVE2023.PVEMapPoint.PVEMiniFogSprite")
    local sf = CCLoadSprite:call("getSF", "PveMiniMapMiwu.png")
    self.spMiwu = fogSprite:create(sf)
    if self.spMiwu then
        tolua.cast(self.spMiwu, "cc.Sprite")
        -- self.spMiwu:setScaleX(MAP_BG_WIDTH/self.spMiwu:getContentSize().width)
        -- self.spMiwu:setScaleY(MAP_BG_HEIGHT/self.spMiwu:getContentSize().height)
        self.spMiwu:setPosition(self.viewCenterPoint)
        self.spMiwu:setOpacity(220)
        self.spMiwu:setTag(__FrogRootTag)
        self.m_mapBatchNode:addChild(self.spMiwu)
    end
end

function PVEMiniMapView:updateFog()
    -- local time = utils.getTime()
    self.m_mapBatchNode:removeChildByTag(__FrogRootTag)
    local fogArr = PVEMapInstance:call("getTilePointFogArray")
    local frogIndexTbl = arrayToLuaTable(fogArr)
    local fogSprite = Drequire("game.PVE2023.PVEMapPoint.PVEMiniFogSprite")
    local sf = CCLoadSprite:call("getSF", "PveMiniMapMiwu.png")
    self.spMiwu = fogSprite:create(sf)
    if self.spMiwu then
        tolua.cast(self.spMiwu, "cc.Sprite")
        self.spMiwu:setPosition(self.viewCenterPoint)
        self.spMiwu:setOpacity(220)
        local clip = ClipWithShapeNode:call("create")
        local stencilNode = cc.Node:create()

        local fun = function(start_x, start_y, end_x, end_y)
            local drawNode = cc.DrawNode:create()
            local start_pos = self:getMapPosByTilePoint(cc.p(start_x, start_y))
            local end_pos = self:getMapPosByTilePoint(ccp(end_x, end_y))
            drawNode:drawSolidRect(ccp(start_pos.x - 1.5, start_pos.y - 1.5), ccp(end_pos.x + 1.5, end_pos.y + 1.5), ccc4f(1,1,1,1))
            stencilNode:addChild(drawNode)
        end
        for _,v in ipairs(frogIndexTbl) do
            if v.end_y > v.start_y then
                local len = v.end_y - v.start_y - 1
                fun(v.start_x, v.start_y, posEnd, v.start_y)
                fun(posStart, v.end_y, v.end_x, v.end_y)
                if len > 0 then
                    fun(posStart, v.start_y+1, posEnd, v.start_y+len)
                end
            else
                fun(v.start_x, v.start_y, v.end_x, v.end_y)
            end
        end
        clip:call("setStencil", stencilNode)
        clip:addChild(self.spMiwu)
        clip:call("setAlphaThreshold", 0.05)
        -- 有透明度的显示
        clip:call("setInverted", true)
        clip:setTag(__FrogRootTag)
        self.m_mapBatchNode:addChild(clip)
    end
    -- cclog("draw cost --->" .. utils.getTime()-time)
end

function PVEMiniMapView:addBackBtn()
    self.m_returnBtn = CCLoadSprite:createSprite("bnt_02.png")
    self:addChild(self.m_returnBtn)

    local btnSize = self.m_returnBtn:getContentSize()
    if self.ipadLike then
        self.m_returnBtn:setScale(2)
        self.m_returnBtn:setPosition(btnSize.width, 336)
    else
        self.m_returnBtn:setPosition(btnSize.width / 2, 168)
    end

    local btnSp = CCLoadSprite:createSprite("fanhui.png")
    if self.ipadLike then btnSp:setScale(2) end
    btnSp:setPosition(self.m_returnBtn:getPosition())
    self:addChild(btnSp)
end

function PVEMiniMapView:updateData()
    self:updateBuild()
    self:updateMember()
    runTimeDelayFunc(self, function()
        self:updateFog()
    end, 0.01)
    -- self:updateFog()
end

function PVEMiniMapView:updateBuild()
    self.buildData = PVEMapCtl:getMiniMapBuildData()
    -- dump(self.buildData, "self.buildData", 10)
    if sizen(self.buildMap) == 0 then
        local k1 = PVEMapCtl:getMiniMapBuildConfig().k1
        local bArr1 = string.split(k1,";")
        for _,  build in pairs(self.buildData) do
            local pointId = atoi(build.pointId)
            if pointId > 0 then
                local config = PVEMapCtl:getPVEConfig():getCarrierConfig(build.configId)
                if config and config.mini_type and config.mini_icon then
                    local typeStr = PVEMapCtl:getMiniBuildUseType(config.mini_type, bArr1)
                    build.type = typeStr
                    local icon = config.mini_icon
                    local buildSp = CCLoadSprite:createSprite(icon .. ".png")
                    local buildMark = CCLoadSprite:createSprite("PVE_minimap_icon_02.png")
                    buildMark:setPosition(ccp(60,120))
                    buildMark:setVisible(false)
                    buildMark:setScale(2)
                    buildSp:setScale(0.3)
                    buildSp:addChild(buildMark)
                    self:addThing2Map(self.m_buildBatchNode, pointId, buildSp, 1, 0)
                    self.buildMap[build.pointId] = {}
                    self.buildMap[build.pointId].build = buildSp
                    if not self.buildMarkMap[typeStr] then
                        self.buildMarkMap[typeStr] = {buildMark}
                    else
                        table.insert(self.buildMarkMap[typeStr], buildMark)
                    end
                end
            end
        end
    end
end

function PVEMiniMapView:updateMember()
    local userList = PVEMapCtl:getMiniMapUserData()
    self.m_playerBatchNode:removeAllChildren()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("puid")
    for _, member in pairs(userList) do
        local pointId = member.pointId
        local pic = myUid == member.uid and "new_res_battle_mark_spr.png" or "ob_castle_blue.png"
        if myUid == member.uid then
            self.pointId = atoi(pointId)
        end
        local icon = CCLoadSprite:createSprite(pic)
        icon:setScale(0.55)
        local zorderBase = myUid == member.uid and 100 or 1
        self:addThing2Map(self.m_playerBatchNode, pointId, icon, zorderBase, 10)
        if myUid == member.uid then
            icon:setScale(0.65)
            local mapPos = self:getMapPosByPointId(atoi(pointId))
            local dst = ccp(self.winSize.width / 2 - mapPos.x, self.winSize.height / 2 - mapPos.y)
            dst.y = dst.y > 0 and 0 or dst.y
            dst.x = dst.x > 0 and 0 or dst.x
            self.m_viewPort:call("scrollTo", dst, nil, false)
        end
    end
end

function PVEMiniMapView:addThing2Map(batchNode, pointId, icon, zorderBase, margin)
    pointId = atoi(pointId)
    if pointId > 0 then
        local mapPos = self:getMapPosByPointId(pointId)
        mapPos.y = mapPos.y + margin
        icon:setTag(pointId)
        icon:setPosition(mapPos.x, mapPos.y)
        icon:setZOrder(pointId*zorderBase)
        batchNode:addChild(icon)
    end
end

function PVEMiniMapView:getMapPosByTilePoint(pt)
    local worldPt = ccp(0, 0)
    worldPt.x = pt.x * self._current_map_width / self._current_tile_count_x
    worldPt.y = (1- pt.y / self._current_tile_count_y) * self._current_map_height
    local mapPos = self:getPointByWorldPoint2(worldPt)
    return mapPos
end

function PVEMiniMapView:getMapPosByPointId(pointId)
    local pt = PVEMapInstance:call("getTilePtByIndex", pointId)
    local worldPt = ccp(0, 0)
    worldPt.x = pt.x * self._current_map_width / self._current_tile_count_x
    worldPt.y = (1- pt.y / self._current_tile_count_y) * self._current_map_height
    local mapPos = self:getPointByWorldPoint2(worldPt)
    return mapPos
end

function PVEMiniMapView:getNearestBuild(type)
    local dis = 100000000
    local posSelf = self:getMapPosByPointId(self.pointId)
    local goToPos= ccp(0, 0)
    local hasNearest = false
    for _,  build in pairs(self.buildData) do
        if build.type == type then
            local pointId = atoi(build.pointId)
            local pos = self:getMapPosByPointId(pointId)
            local disTmp = ccpDistance(posSelf, pos)
            if disTmp < dis then
                dis = disTmp
                hasNearest = true
                goToPos = pos
            end
        end
    end
    
    if hasNearest then
        local dst = ccp(self.winSize.width / 2 - goToPos.x, self.winSize.height / 2 - goToPos.y)
        dst.y = dst.y > 0 and 0 or dst.y
        dst.x = dst.x > 0 and 0 or dst.x
        self.m_viewPort:call("scrollTo", dst, nil, false)
    end
end

function PVEMiniMapView:touchBuild(type)
    self:getNearestBuild(type)
    local marks = self.buildMarkMap[tostring(type)]
    if marks then
        for k, v in ipairs(marks) do
            self:showBuildMarkAni(v)
        end
    end
end

function PVEMiniMapView:showBuildMarkAni(v)
    if v then
        v:stopAllActions()
        local mb1 = cc.MoveBy:create(0.3,cc.p(0,-10))
        local mb2 = cc.MoveBy:create(0.3,cc.p(0,10))
        v:setVisible(true)
        v:runAction(cc.Sequence:create(mb1,mb2,mb1,mb2,mb1,mb2,
            cc.CallFunc:create(function ()
                v:setVisible(false)
            end))
        )
    end
end

function PVEMiniMapView:onEnter()
    UIComponent:call("showPopupView", 5)
    
    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()
	
	local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", true)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

	if PVEMapInstance then
		PVEMapInstance:call("setUnMoveScence", true)

		local viewPort = PVEMapInstance:call("getHFView")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
    end
    
    gNotifierCenter:listen("PVEMiniMapView:updateData", self.updateData, self)  
    gNotifierCenter:listen("PVEMiniMapView:touchBuild", self.touchBuild, self)  
end

function PVEMiniMapView:onExit()
    gNotifierCenter:ignoreScope(self)

    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()

    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", false)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

	if PVEMapInstance then
		PVEMapInstance:call("setUnMoveScence", false)

		local viewPort = PVEMapInstance:call("getHFView")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end
end

function PVEMiniMapView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    return true
end

function PVEMiniMapView:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        self.m_container:stopAllActions()
    end
end

function PVEMiniMapView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    if isTouchInsideVis(self.m_returnBtn, x, y) then
        self:doClickBackBtn() 
    else 
        local touchIndex = -1
        
        local bChildren = self.m_buildBatchNode:getChildren()
        for i = 1,#bChildren do
            if isTouchInsideVis(bChildren[i], x, y) then
                touchIndex = bChildren[i]:getTag()
                break
            end
        end

        if touchIndex == -1 then
            local pChildren = self.m_playerBatchNode:getChildren()
            for i = 1,#pChildren do
                if isTouchInsideVis(pChildren[i], x, y) then
                    touchIndex = pChildren[i]:getTag()
                    break
                end
            end
        end

        local pt = ccp(0, 0)
        local nodeSpace = self.m_container:convertToNodeSpace(ccp(x, y))
        if touchIndex ~= - 1 then
            pt = PVEMapInstance:call("getTilePtByIndex", touchIndex)
        else
            pt = self:getWorldPointByPoint(nodeSpace)
        end

        PVEMapInstance:call("gotoTilePoint", pt)
        local function callback() self:moveBack() end
        local func = cc.CallFunc:create(callback)
        local dst = ccp(-nodeSpace.x + self.winSize.width / 2, -nodeSpace.y + self.winSize.height / 2)

        self.m_viewPort:call("scrollTo", dst, func, true) 
    end
end

function PVEMiniMapView:getWorldPointByPoint(pt)
    local rp = self:getRealPosByPoint(self.viewCenterPoint)
    local miniPtSub = ccp(pt.x - rp.x, pt.y - rp.y)
    local scale = self.ipadLike and MINIMAP_HD_SCALE or MINIMAP_SCALE
    
    miniPtSub.x = miniPtSub.x * self._current_map_width / MAP_BG_WIDTH * scale
    miniPtSub.y = miniPtSub.y * self._current_map_height / MAP_BG_WIDTH * scale
    
    miniPtSub.x = miniPtSub.x + self._current_map_width / 2
    miniPtSub.y = miniPtSub.y + self._current_map_height / 2
    local fp = self:getTileMapPointByViewPoint(miniPtSub)
    return fp
end

function PVEMiniMapView:getPointByWorldPoint2(pt)
    local rp = ccp(0, 0)
    rp.x = pt.x - self._current_map_width / 2
    rp.y = pt.y - self._current_map_height / 2
    
    local miniPtSub = ccp(0, 0)
    local scale = self.ipadLike and MINIMAP_HD_SCALE or MINIMAP_SCALE
    
    miniPtSub.x = rp.x * MAP_BG_WIDTH * scale / self._current_map_width 
    miniPtSub.y = rp.y * MAP_BG_HEIGHT * scale / self._current_map_height  
    
    local minPt = ccp(0, 0)
    local rpp = self:getRealPosByPoint(self.viewCenterPoint)
    minPt.x = miniPtSub.x + rpp.x
    minPt.y = miniPtSub.y + rpp.y

    return minPt
end

function PVEMiniMapView:getRealPosByPoint(pt)
    local disPoint = ccp(0, 0)
    disPoint.x = pt.x - self.viewCenterPoint.x
    disPoint.y = pt.y - self.viewCenterPoint.y

    local rp = ccp(0, 0)
    rp.x = self.viewCenterPoint.x + (disPoint.x - disPoint.y) * self._tile_width / 2
    rp.y = self.viewCenterPoint.y + (disPoint.x + disPoint.y) * self._tile_height / 2
    return rp
end

function PVEMiniMapView:getTileMapPointByViewPoint(viewPoint)
    local x = viewPoint.x / self._tile_width
    local y = (self._current_map_width - viewPoint.y) / self._tile_width
    x = math.ceil(x)
    y = math.ceil(y)
    return ccp(x, y)
end

function PVEMiniMapView:moveBack()
    local s = 6.0
    local time = 0.4

    local x, y = self.m_container:getPosition()
    local pt = ccp(x - self.winSize.width / 2, y - self.winSize.height / 2)
    pt.x = pt.x * s + self.winSize.width / 2
    pt.y = pt.y * s + self.winSize.height / 2
    
    local moveTo = cc.MoveTo:create(time, pt)
    local scaleTo = cc.ScaleTo:create(time, s)
    local spawn = cc.Spawn:create(moveTo, scaleTo)
    local function close() self:call("closeSelf") end
    local func = cc.CallFunc:create(close)
    local seq = cc.Sequence:create(spawn, func)

    self.m_container:stopAllActions()
    self.m_container:runAction(seq)
end

function PVEMiniMapView:doClickBackBtn()
    -- self:call("closeSelf")
    PopupViewController:call("removeLastPopupView")
end
                        
return PVEMiniMapView
