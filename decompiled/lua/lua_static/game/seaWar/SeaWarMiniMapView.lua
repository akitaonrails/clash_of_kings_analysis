local SeaWarMiniMapView = class("SeaWarMiniMapView", PopupBaseView)

local MINIMAP_SCALE = 1
local MINIMAP_HD_SCALE = 1
local margin = 20

function SeaWarMiniMapView:create()
    local view = SeaWarMiniMapView.new()
    if view:initView() then return view end
end

function SeaWarMiniMapView:ctor()
    self.m_mapW = 0
    self.m_mapH = 0
    self.m_openBtns = false
    self.buildMap = {}
    self.blessData = {}

    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    self.currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
    self._current_map_width = WorldController:call("getInstance"):getProperty("_current_map_width")
    self._current_map_height = WorldController:call("getInstance"):getProperty("_current_map_height")
    self._current_tile_count_x = WorldController:call("getInstance"):getProperty("_current_tile_count_x")
    self._current_tile_count_y = WorldController:call("getInstance"):getProperty("_current_tile_count_y")

    self.isSeaWarKingMap = self.swCtrl:isInSeaWarKingServerMap()
end

function SeaWarMiniMapView:initView()
    if self:init(true, 0) == false then return false end

    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "SeaWar2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "SeaWarMiniMap_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWarMiniMap_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonMinimapNew")
    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonMinimap")
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralLandMinimap")
 
    self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)

    self.m_container = cc.Node:create()
    self.m_mapBatchNode = cc.Node:create()
    self.m_nameBatchNode = cc.Node:create()
    self.m_buildBatchNode = cc.Node:create()
    self.m_container:addChild(self.m_mapBatchNode)
    self.m_container:addChild(self.m_nameBatchNode, 1)
    self.m_container:addChild(self.m_buildBatchNode, 2)

    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)

    self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()
    if self.ipadLike then
        self.m_mapW = 1920
        self.m_mapH = 1400
    else
        self.m_mapW = 1920 * MINIMAP_SCALE
        if self.winSize.height < 1160 then
            self.m_mapH = 1160 * MINIMAP_SCALE
        else
            self.m_mapH = self.winSize.height
        end
    end

    self.viewCenterPoint = ccp(self.m_mapW / 2, self.m_mapH / 2)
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

    self:addFunctionBtns()
    self:setTag(HFVIEWPORT_VIEW_TAG)
    if self.isSeaWarKingMap then
        self:initSeaWarKingMap()
        self.swCtrl:reqFightKingMapOccupyInfo()
    else
        self:initSeaWarMap()
        self.swCtrl:reqBattleInfomation(2)
    end
    
    return true
end

function SeaWarMiniMapView:addHeadInfo()
	local pos1 = ccp(self.winSize.width / 2, self.winSize.height - 40)
	if self.ipadLike then
		pos1 = ccp(self.winSize.width / 2, self.winSize.height - 80)
	end

	local sp1 = CCLoadSprite:call("createSprite", "UI-tishikuang.png")
	self:addChild(sp1)

	local sp2 = CCLoadSprite:call("createSprite", "UI-tishikuang.png")
	self:addChild(sp2)

	local sp3 = CCLoadSprite:call("createSprite", "UI-tishikuang.png")
	self:addChild(sp3)

	local sp4 = CCLoadSprite:call("createSprite", "UI-tishikuang.png")
	self:addChild(sp4)

	sp1:setPosition(pos1)
	sp1:setFlipY(true)
	sp1:setFlipX(true)
	sp1:setAnchorPoint(ccp(1, 0))

	sp2:setPosition(pos1)
	sp2:setFlipY(true)
	sp2:setAnchorPoint(ccp(0, 0))

	sp3:setPosition(pos1)
	sp3:setFlipX(true)
	sp3:setAnchorPoint(ccp(1, 1))

	sp4:setPosition(pos1)
	sp4:setAnchorPoint(ccp(0, 1))

	local title = cc.Label:create()
	title:setPosition(pos1)
	title:setSystemFontSize(24)
	title:setColor(cc.c3b(220, 180, 90))
	title:setString(string.format("%s:%s", _lang("52045343"), string.upper(self.curGroup)))
	self:addChild(title)

	if self.ipadLike then
		title:setSystemFontSize(48)
	else
		sp1:setScale(0.45)
		sp2:setScale(0.45)
		sp3:setScale(0.45)
		sp4:setScale(0.45)
	end
end

function SeaWarMiniMapView:initSeaWarKingMap()
    local arrPos = {ccp(0, 0), ccp(0, 259), ccp(0, -259), ccp(-442, 0), ccp(442, 0)}
    local arrAnchor = {ccp(0.5, 0.5), ccp(0.5, 0), ccp(0.5, 1), ccp(1, 0.5), ccp(0, 0.5)}
    local mapPos = {ccp(0, 0),ccp(0, 960),ccp(960,480),ccp(1920, 0),ccp(-960,480),ccp(960, -480),ccp(-1920, 0),ccp(-960,-480),ccp(0, -960)}

    for k = #mapPos, 1, -1 do
        if k == 1 then
            local sprBg = CCLoadSprite:createSprite("minimap_Cover.png")
            sprBg:setPosition(self.viewCenterPoint)
            sprBg:setScale(60)
            sprBg:setOpacity(102)
            self.m_mapBatchNode:addChild(sprBg)
        end

        for i=1, 5 do
            local node = cc.Node:create()
            local picStr = ""
            picStr = k==1 and string.format( "national_minimap_%d.png", i) or string.format( "NewWorldMiniMap_%d.png", i)
            local spr = CCLoadSprite:createSprite(picStr)
            spr:setAnchorPoint(arrAnchor[i])
            spr:setPosition(arrPos[i])
            node:addChild(spr)
            node:setPosition(ccp(self.viewCenterPoint.x+mapPos[k].x, self.viewCenterPoint.y+mapPos[k].y))
            self.m_mapBatchNode:addChild(node)
        end
    end
    self:addKingBuilds()
end

function SeaWarMiniMapView:initSeaWarMap()
    local sprBg = CCLoadSprite:createSprite("SeaWar_minimap_bg.png")
    sprBg:setPosition(self.viewCenterPoint)
    sprBg:setScale(2.0)
    self.m_mapBatchNode:addChild(sprBg)

    local arrPos = {ccp(0, 0), ccp(0, 259), ccp(0, -259), ccp(-442, 0), ccp(442, 0)}
    local arrAnchor = {ccp(0.5, 0.5), ccp(0.5, 0), ccp(0.5, 1), ccp(1, 0.5), ccp(0, 0.5)}
    for i=1, 5 do
        local picStr = ""
        picStr = string.format( "SeaWar_minimap_%d.png", i)
        local spr = CCLoadSprite:createSprite(picStr)
        spr:setAnchorPoint(arrAnchor[i])
        spr:setPosition(ccp(self.viewCenterPoint.x+arrPos[i].x, self.viewCenterPoint.y+arrPos[i].y))
        self.m_mapBatchNode:addChild(spr)
    end

    -- local sp = CCLoadSprite:createSprite("dark_screen.png")
    -- sp:setScaleX(7.7)
    -- sp:setScaleY(11.20)
    -- sp:setPosition(self.viewCenterPoint)
    -- self.m_mapBatchNode:addChild(sp)
end

function SeaWarMiniMapView:addFunctionBtns()
    self.m_returnBtn = CCLoadSprite:createSprite("bnt_02.png")
    self:addChild(self.m_returnBtn)

    local btnSize = self.m_returnBtn:getContentSize()
    if self.ipadLike then
        self.m_returnBtn:setScale(2)
        self.m_returnBtn:setPosition(btnSize.width, 240)
    else
        self.m_returnBtn:setPosition(btnSize.width / 2, 120)
    end

    local btnSp1 = CCLoadSprite:createSprite("fanhui.png")
    if self.ipadLike then btnSp1:setScale(2) end
    btnSp1:setPosition(self.m_returnBtn:getPosition())
    self:addChild(btnSp1)

    self.m_allMapBtn = CCLoadSprite:createSprite("bnt_02.png")
    self:addChild(self.m_allMapBtn)

    local btnSize = self.m_allMapBtn:getContentSize()
    if self.ipadLike then
        self.m_allMapBtn:setScale(2)
        self.m_allMapBtn:setPosition(btnSize.width, 480)
    else
        self.m_allMapBtn:setPosition(btnSize.width / 2, 240)
    end

    local btnSp2 = CCLoadSprite:createSprite("diqiu.png")
    if self.ipadLike then btnSp2:setScale(2) end
    btnSp2:setPosition(self.m_allMapBtn:getPosition())
    self:addChild(btnSp2)

    self.m_kingBtn = CCLoadSprite:createSprite("bnt_02.png")
    self:addChild(self.m_kingBtn)

    local btnSize = self.m_kingBtn:getContentSize()
    if self.ipadLike then
        self.m_kingBtn:setScale(2)
        self.m_kingBtn:setPosition(btnSize.width, 720)
    else
        self.m_kingBtn:setPosition(btnSize.width / 2, 360)
    end

    local btnSp3 = CCLoadSprite:createSprite("ek_war_crown.png")
    if self.ipadLike then btnSp3:setScale(2) end
    btnSp3:setPosition(self.m_kingBtn:getPosition())
    self:addChild(btnSp3)
end

function SeaWarMiniMapView:updateAll()
    self.allGroup = self.swCtrl.allGroup
    self.curGroup = self.swCtrl.curGroup
    local curGroupInfo = self.allGroup[self.curGroup]
    for k, v in pairs(curGroupInfo) do
        for _, value in ipairs(v) do
            if atoi(value.sid) == utils.getSelfServerId() then
                self:updateKingdom(v)
                break
            end
        end
    end
    self:addOtherBuilds()
    self:addHeadInfo()
end

function SeaWarMiniMapView:addSelfCasle()
    local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    local pointStr = string.format("%d;%d", selfPoint.x, selfPoint.y)
    self:addBuild(pointStr, "position_city.png", nil, 0.5)
end

function SeaWarMiniMapView:updateKingdom(data)
    local bornPoints = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", "k9")
    -- bornPoints = "40;40|600;40|1100;40|40;600|1100;600|40;1100|600;1100|1100;1100"
    local bornTbl = string.split(bornPoints, "|")
    for k, v in ipairs(data) do
        -- v.lpos = k
        local pointStr = bornTbl[atoi(v.lpos)+1] or "40;40" 
        local icon = atoi(v.sid) == utils.getSelfServerId() and "SeaWar2_26.png" or "SeaWar2_25.png"
        self:addBuild(pointStr, icon, v.sid, 1)
    end
end

function SeaWarMiniMapView:addKingBuilds()
    local campConfig = self.swCtrl.camConfig
    for k, v in ipairs(campConfig) do
        local posStr = string.format("%s;%s", v.x, v.y)
        local icon = string.format("SeaWar_D_%s.png", v.tag)
        self:addBuild(posStr, icon, nil, 0.5)
    end

    self:addSelfCasle()
end

function SeaWarMiniMapView:addOtherBuilds()
    local bossPoints = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", "k10")
    -- bossPoints = "420;580|600;400|590;750|740;560"
    local bossTbl = string.split(bossPoints, "|")
    for k, v in ipairs(bossTbl) do
        local icon = "SeaWar2_24.png"
        self:addBuild(v, icon, nil, 0.5)
    end

    local k20 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", "k20")
    local iconSanTouLong = "icon_santoulong.png"
    self:addBuild(k20, iconSanTouLong, nil, 0.75)

    self:addBuild("600;600", "SeaWar2_27.png", nil, 1)

    self:addSelfCasle()
end

function SeaWarMiniMapView:addBuild(pointStr, icon, sid, scale, sprColor, extNode)
    local pointTbl = string.split(pointStr, ";")
    local point = ccp(atoi(pointTbl[1]), atoi(pointTbl[2]))
    local pointId = WorldController:call("getIndexByPoint", point)
    local buildSp = CCLoadSprite:createSprite(icon)
    if sid then
        local des = cc.Label:create()
        des:setPosition(ccp(25, -10))
        des:setSystemFontSize(20)
        des:setColor(cc.c3b(255, 255, 255))
        des:setString(string.format("#%s", sid))
        buildSp:addChild(des)
    end
    buildSp:setScale(scale)
    if sprColor then
        buildSp:setColor(sprColor)
    end
    if extNode then
        local width = buildSp:getContentSize().width
        extNode:setPosition(ccp(width/2, 0))
        extNode:setScale(0.2/scale)
        buildSp:addChild(extNode)
    end
    self:addThing2Map(self.m_buildBatchNode, pointId, buildSp)
end

function SeaWarMiniMapView:addThing2Map(batchNode, pointId, icon)
    pointId = atoi(pointId)
    if pointId > 0 then
        local mapPos = self:getMapPosByPointId(pointId)
        mapPos.y = mapPos.y + margin
        icon:setTag(pointId)
        icon:setPosition(mapPos.x, mapPos.y)
        batchNode:setZOrder(pointId)
        batchNode:addChild(icon)
    end
end

function SeaWarMiniMapView:getMapPosByPointId(pointId)
    local pt = WorldController:call("getPointByIndex", pointId)
    local disPoint = ccp(0, 0)
    disPoint.x = pt.x - self._current_tile_count_x / 2
    disPoint.y = pt.y - self._current_tile_count_y / 2

    local worldPt = ccp(0, 0)
    worldPt.x = self._current_map_width / 2 + (disPoint.x - disPoint.y) * _tile_width / 2 
    worldPt.y = self._current_map_height / 2 - (disPoint.x + disPoint.y) * _tile_height / 2
    local mapPos = self:getPointByWorldPoint2(worldPt)
    return mapPos
end

function SeaWarMiniMapView:refreshFightKingView(data)
    local xmlData = CCCommonUtilsForLua:getGroupByKey("sa_king_building")
    if xmlData then
        for k,v in pairs(xmlData) do
            local sprColor = nil
            local extNode = nil
            for _, value in pairs(data.buildArr) do
                if value.buildId == v.id then
                    if not string.isNilOrEmpty(value.campId) then
                        local fightRelation = self.swCtrl:getFightRelation(value.campId, value.unionId)
                        local config = self.swCtrl:getFightRelationConfig(fightRelation)
                        sprColor = config.color
                        extNode = cc.Node:create()
                        local op1 = CCLoadSprite:createSprite("blank.png")
                        local op2 = CCLoadSprite:createSprite("blank.png")
                        extNode:addChild(op1)
                        extNode:addChild(op2)
                        self.swCtrl:updateCampOccupyNode(value.campId, value.unionId, op1, op2, nil)
                    end
                    break
                end
            end
            if v.building_icon then
                local posStr = string.format("%s;%s", v.x, v.y)
                local sprTmp = CCLoadSprite:createSprite(v.building_icon)
                local scale = 50 / sprTmp:getContentSize().height
                self:addBuild(posStr, v.building_icon, nil, scale, sprColor, extNode)
            end
        end
    end

    if not table.isNilOrEmpty(data.sameCampUser) then
        for k, v in ipairs(data.sameCampUser) do
            local point =  WorldController:call("getPointByIndex", atoi(v))
            local posStr = string.format("%s;%s", point.x, point.y)
            local sprTmp = CCLoadSprite:createSprite("position_alli.png")
            local scale = 25 / sprTmp:getContentSize().height
            self:addBuild(posStr, "position_alli.png", nil, scale)
        end

    end
end

function SeaWarMiniMapView:onEnterFrame()
   
end

function SeaWarMiniMapView:onEnter()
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

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", true)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
    end
    registerScriptObserver(self, self.updateAll, "MsgUpdateSW_MainView")

    self:onEnterFrame()
    self.entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)

    gNotifierCenter:listen("MsgUpdateFightKingMapOccupyInfo", self.refreshFightKingView, self)
end

function SeaWarMiniMapView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entryId)
    unregisterScriptObserver(self, "MsgUpdateSW_MainView")

    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()

    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", false)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", false)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

    gNotifierCenter:ignoreScope(self)
end

function SeaWarMiniMapView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)

    return true
end

function SeaWarMiniMapView:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

function SeaWarMiniMapView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    if self.m_openBtns then return end

    SoundController:call("playEffects", Music_Sfx_click_button)

    if isTouchInsideVis(self.m_allMapBtn, x, y) then
        self:doClickAllMapBtn()
    elseif isTouchInsideVis(self.m_kingBtn, x, y) then
        self:doClickKingBtn()
    elseif isTouchInsideVis(self.m_returnBtn, x, y) then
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

        local pt = ccp(0, 0)
        local nodeSpace = self.m_container:convertToNodeSpace(ccp(x, y))
        if touchIndex ~= - 1 then
            pt = WorldController:call("getPointByIndex", touchIndex)
        else
            pt = self:getWorldPointByPoint(nodeSpace)
        end

        if WorldController:call("isInMap", pt.x, pt.y) then
            local instance = WorldMapView:call("instance")
            if instance then
                instance:call("removeCover")
                instance:call("gotoTilePoint", pt, self.currentServerId)

                local function callback() self:moveBack() end
                local func = cc.CallFunc:create(callback)
                local dst = ccp(-nodeSpace.x + self.winSize.width / 2, -nodeSpace.y + self.winSize.height / 2)

                self.m_viewPort:call("scrollTo", dst, func, true)
            end
        end     
    end
end

function SeaWarMiniMapView:getWorldPointByPoint(pt)
    local rp = self:getRealPosByPoint(self.viewCenterPoint)
    local miniPtSub = ccp(pt.x - rp.x, pt.y - rp.y)
    local scale = self.ipadLike and MINIMAP_HD_SCALE or MINIMAP_SCALE
    
    miniPtSub.x = miniPtSub.x * self._current_map_width / 1920 * scale
    miniPtSub.y = miniPtSub.y * self._current_map_width / 1920 * scale
    
    miniPtSub.x = miniPtSub.x + self._current_map_width / 2
    miniPtSub.y = miniPtSub.y + self._current_map_height / 2
    local fp = self:getTileMapPointByViewPoint(miniPtSub)
    return fp
end

function SeaWarMiniMapView:getPointByWorldPoint2(pt)
    local rp = ccp(0, 0)
    rp.x = pt.x - self._current_map_width / 2
    rp.y = pt.y - self._current_map_height / 2
    
    local miniPtSub = ccp(0, 0)
    local scale = self.ipadLike and MINIMAP_HD_SCALE or MINIMAP_SCALE
    
    miniPtSub.x = rp.x * 1920 * scale / self._current_map_width 
    miniPtSub.y = rp.y * 1920 * scale / self._current_map_width  
    
    local minPt = ccp(0, 0)
    local rpp = self:getRealPosByPoint(self.viewCenterPoint)
    minPt.x = miniPtSub.x + rpp.x
    minPt.y = miniPtSub.y + rpp.y

    return minPt
end

function SeaWarMiniMapView:getRealPosByPoint(pt)
    local disPoint = ccp(0, 0)
    disPoint.x = pt.x - self.viewCenterPoint.x
    disPoint.y = pt.y - self.viewCenterPoint.y

    local rp = ccp(0, 0)
    rp.x = self.viewCenterPoint.x + (disPoint.x - disPoint.y) * _tile_width / 2
    rp.y = self.viewCenterPoint.y + (disPoint.x + disPoint.y) * _tile_height / 2
    return rp
end

function SeaWarMiniMapView:getTileMapPointByViewPoint(viewPoint)
    local disPoint = ccp(0, 0)
    disPoint.x = viewPoint.x - self._current_map_width / 2
    disPoint.y = viewPoint.y - self._current_map_height / 2
    local x = disPoint.x / _tile_width * 2
    local y = disPoint.y / _tile_height * 2
    local a = x - y
    local b = -x - y

    if a > 0 then
        a = (a + 1) / 2
    elseif a < 0 then
        a = (a - 1) / 2
    end

    if b > 0 then
        b = (b + 1) / 2
    elseif b < 0 then
        b = (b - 1) / 2
    end

    a = math.floor(a)
    b = math.floor(b)
    return ccp(math.floor(self._current_tile_count_x / 2) + a, math.floor(self._current_tile_count_y / 2) + b)
end

function SeaWarMiniMapView:moveBack()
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

function SeaWarMiniMapView:doClickAllMapBtn()

end

function SeaWarMiniMapView:doClickKingBtn()
    if self.isSeaWarKingMap then
        local detailsView = Drequire("game.seaWar.king.SeaWarKingInfoView"):create()
        PopupViewController:addPopupInView(detailsView)
    else
        local detailsView = Drequire("game.NationalWar.NationalWarHonorView"):create()
        PopupViewController:addPopupInView(detailsView)
    end
end

function SeaWarMiniMapView:doClickBackBtn()
    -- self:call("closeSelf")
    PopupViewController:call("removeLastPopupView")
end
                        
return SeaWarMiniMapView