local SkyInnerCityView = class("SkyInnerCityView", PopupBaseView)
local SkyInnerCityCtrl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()

local MINIMAP_SCALE = 1
local MINIMAP_HD_SCALE = 1
local MAP_BG_WIDTH = 1620
local MAP_BG_HEIGHT = 1430
local MAP_HEIGHT_EXT2 = 150
local MAP_HEIGHT_EXT = 0 + 110
local MAP_WIDTH_EXT = 50


function SkyInnerCityView:create(type, data)
    local view = SkyInnerCityView.new()
    if view:initView(type, data) then return view end
end

function SkyInnerCityView:ctor()
    self.m_mapW = 0
    self.m_mapH = 0
end

function SkyInnerCityView:initView(type, data)
    if self:init(true, 0) == false then return false end
    CCLoadSprite:call("loadDynamicResourceByName", "SCInnerCity_face")
    CCLoadSprite:call("loadDynamicResourceByName", "SCInnerCity_slow_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_map")
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeSky_face")
    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)
    self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)
    SkyInnerCityCtrl:setInnerCityType(type)
    self.m_container = cc.Node:create()
    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)
    self.data = data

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
    self.m_viewPort:call("setAllowZoom", true)
    self.m_viewPort:call("setZoomLimitationMin", 0.9)
    self.m_viewPort:call("setZoomLimitationMax", 1.5)
    self.m_viewPort:call("setWorldBound", cc.rect(0, 0, self.m_mapW, self.m_mapH))

    self.uiNode = Drequire("game.SkyCity.InnerCity.SkyInnerCityUiNode"):create()

    local params = {
        mapW = self.m_mapW, 
        mapH = self.m_mapH,
        viewCenterPoint = self.viewCenterPoint,
        rootIns = self,
    }

    self.m_mapBatchNode = Drequire("game.SkyCity.InnerCity.SkyInnerCityNode").new(params)
    self.m_container:addChild(self.m_mapBatchNode)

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
    self:setTag(HFVIEWPORT_VIEW_TAG)
    self:moveToPos(ccp(MAP_BG_WIDTH/2, MAP_BG_HEIGHT/2+MAP_HEIGHT_EXT2))

    self:addChild(self.uiNode)
    
    return true
end

function SkyInnerCityView:moveToPos(mapPos)
    local dst = ccp(self.winSize.width / 2 - mapPos.x, self.winSize.height / 2 - mapPos.y)
    dst.y = dst.y > 0 and 0 or dst.y
    dst.x = dst.x > 0 and 0 or dst.x
    self.originPos = mapPos
    self.m_viewPort:call("scrollTo", dst, nil, false)
end

function SkyInnerCityView:moveAddPos(addPos)
    local mapPos = ccp(self.originPos.x-addPos.x, self.originPos.y)
    self:moveToPos(mapPos)
end

function SkyInnerCityView:setMovable(moveable)
    self.m_viewPort:call("setMovable", moveable)
end

function SkyInnerCityView:onEnter()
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

    -- self.uiNode:checkScienceHasUpdate()
end

function SkyInnerCityView:onExit()
    DataController.LuaEffectController:pullEffectSystems()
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
end

function SkyInnerCityView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    return true
end

function SkyInnerCityView:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        self.m_container:stopAllActions()
    end
end

function SkyInnerCityView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
end
                        
return SkyInnerCityView
