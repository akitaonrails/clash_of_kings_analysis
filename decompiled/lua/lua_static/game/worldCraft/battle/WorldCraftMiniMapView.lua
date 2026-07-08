local WorldCraftMiniMapView = class("WorldCraftMiniMapView", PopupBaseView)

local MINIMAP_SCALE = 1
local MINIMAP_HD_SCALE = 1

local margin = 20
local centerArea = 25

function WorldCraftMiniMapView:create()
    local view = WorldCraftMiniMapView.new()
    if view:initView() then return view end
end

function WorldCraftMiniMapView:ctor()
    self.m_mapW = 0
    self.m_mapH = 0
    self.buffBuild = {}

    self.ctl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    self.currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
    self._current_map_width = WorldController:call("getInstance"):getProperty("_current_map_width")
    self._current_map_height = WorldController:call("getInstance"):getProperty("_current_map_height")
    self._current_tile_count_x = WorldController:call("getInstance"):getProperty("_current_tile_count_x")
    self._current_tile_count_y = WorldController:call("getInstance"):getProperty("_current_tile_count_y")
end

function WorldCraftMiniMapView:initView()
    if self:init(true, 0) == false then return false end

    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)

    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    CCLoadSprite:call("loadDynamicResourceByName", "craft_miniMap1")
    CCLoadSprite:call("loadDynamicResourceByName", "craft_miniMap2")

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
    self.m_edgeBatchNode = cc.Node:create()
    self.m_areaBatchNode = cc.Node:create()
    self.m_buildBatchNode = cc.Node:create()
    self.m_playerBatchNode = cc.Node:create()
    self.m_nameBatchNode = cc.Node:create()
    self.m_gatherBatchNode = cc.Node:create()
    self.m_buffBatchNode = cc.Node:create()
    self.m_buildTimeBatchNode = cc.Node:create()
    self.m_arrowBatchNode = cc.Node:create()

    self.m_container:addChild(self.m_mapBatchNode)
    self.m_container:addChild(self.m_edgeBatchNode, 1)
    self.m_container:addChild(self.m_areaBatchNode, 2)
    self.m_container:addChild(self.m_buildBatchNode, 3)
    self.m_container:addChild(self.m_playerBatchNode, 4)
    self.m_container:addChild(self.m_gatherBatchNode, 5)
    self.m_container:addChild(self.m_buffBatchNode, 6)
    self.m_container:addChild(self.m_nameBatchNode, 7)
    self.m_container:addChild(self.m_buildTimeBatchNode, 8)
    self.m_container:addChild(self.m_arrowBatchNode, 9)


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
    self.m_viewPort:call("setZoomLimitationMin", 1)
    self.m_viewPort:call("setZoomLimitationMax", 1)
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

    self:addBackBtn()
    self:addUpNode()
    self:initCraftMap()
    self:addEdge(0, 0)

    self:updateArea()
    self:updateGather()

    self:addMyLocation()
    self:addConfigBuild()
    self.ctl:reqMiniMap()

    self:setTag(HFVIEWPORT_VIEW_TAG)

    return true
end

function WorldCraftMiniMapView:initCraftMap()
    local maps = {
        {["anchor"] = ccp(1, 0), ["image"] = "craft_mini_out_tl"},
        {["anchor"] = ccp(1, 1), ["image"] = "craft_mini_out_bl"},
        {["anchor"] = ccp(1, 0), ["image"] = "craft_mini_in_tl"},
        {["anchor"] = ccp(1, 1), ["image"] = "craft_mini_in_bl"},

        {["anchor"] = ccp(0, 0), ["image"] = "craft_mini_out_tr"},
        {["anchor"] = ccp(0, 1), ["image"] = "craft_mini_out_br"},
        {["anchor"] = ccp(0, 0), ["image"] = "craft_mini_in_tr"},
        {["anchor"] = ccp(0, 1), ["image"] = "craft_mini_in_br"},
    }

    for index, data in ipairs(maps) do
        local iconPath = string.format("%s.png", data.image)
        local mapSp = CCLoadSprite:call("createSprite", iconPath)
        mapSp:setPosition(self.viewCenterPoint.x, self.viewCenterPoint.y)
        mapSp:setAnchorPoint(data.anchor)
        self.m_mapBatchNode:addChild(mapSp)        
    end
end

function WorldCraftMiniMapView:addEdge(x, y)
    local function addFrame(parent, realPt, lSide, uSide, scale)
        local aniSprite = CCLoadSprite:call("createSprite", "edge_light_0.png")
        if scale then
            if lSide and uSide then
                aniSprite:setAnchorPoint(ccp(0, 0))
                aniSprite:setSkewY(13.25)
            elseif lSide and not uSide then
                aniSprite:setAnchorPoint(ccp(0, 0))
                aniSprite:setSkewY(-13.25)
            elseif not lSide and uSide then
                aniSprite:setAnchorPoint(ccp(1, 0))
                aniSprite:setSkewY(-13.25)
            elseif not lSide and not uSide then
                aniSprite:setAnchorPoint(ccp(1, 0))
                aniSprite:setSkewY(13.25)
            end
            aniSprite:setScaleX(0.5)
        else
            if lSide and uSide then
                aniSprite:setAnchorPoint(ccp(0, 0))
                aniSprite:setSkewY(26.5)
            elseif lSide and not uSide then
                aniSprite:setAnchorPoint(ccp(0, 0))
                aniSprite:setSkewY(-26.5)
            elseif not lSide and uSide then
                aniSprite:setAnchorPoint(ccp(1, 0))
                aniSprite:setSkewY(-26.5)
            elseif not lSide and not uSide then
                aniSprite:setAnchorPoint(ccp(1, 0))
                aniSprite:setSkewY(26.5)
            end
        end

        aniSprite:setPosition(realPt)
        parent:addChild(aniSprite)

        local frameCount = 7
        local format = "edge_light_%d.png"
        local frameTbl = {}
        for i = 0, frameCount - 1 do
            local path = string.format(format, i)
            table.insert(frameTbl, CCLoadSprite:call("loadResource", path))
        end

        local frameAnimation = cc.Animation:createWithSpriteFrames(frameTbl, 1 / frameCount)
        local frameAnimate = cc.Animate:create(frameAnimation)
        local frameRepeat = cc.RepeatForever:create(frameAnimate)
        aniSprite:runAction(frameRepeat)
    end

    for i = 0, 7 do
        if i == 7 then
            local realPt = ccp(self.viewCenterPoint.x + x - 960 + i * 128, self.viewCenterPoint.y + y + i * 64)
            local lSide = true
            local uSide = true
            local scale = true
            addFrame(self.m_edgeBatchNode, realPt, lSide, uSide, scale)

            realPt = ccp(self.viewCenterPoint.x + x - 960 + i * 128, self.viewCenterPoint.y + y - i * 64)
            lSide = true
            uSide = false
            addFrame(self.m_edgeBatchNode, realPt, lSide, uSide, scale)

            realPt = ccp(self.viewCenterPoint.x + x + 960 - i * 128, self.viewCenterPoint.y + y + i * 64)
            lSide = false
            uSide = true
            addFrame(self.m_edgeBatchNode, realPt, lSide, uSide, scale)

            realPt = ccp(self.viewCenterPoint.x + x + 960 - i * 128, self.viewCenterPoint.y + y - i * 64)
            lSide = false
            uSide = false
            addFrame(self.m_edgeBatchNode, realPt, lSide, uSide, scale)
        else
            local realPt = ccp(self.viewCenterPoint.x + x - 960 + i * 128, self.viewCenterPoint.y + y + i * 64)
            local lSide = true
            local uSide = true
            local scale = false
            addFrame(self.m_edgeBatchNode, realPt, lSide, uSide, scale)

            realPt = ccp(self.viewCenterPoint.x + x - 960 + i * 128, self.viewCenterPoint.y + y - i * 64)
            lSide = true
            uSide = false
            addFrame(self.m_edgeBatchNode, realPt, lSide, uSide, scale)

            realPt = ccp(self.viewCenterPoint.x + x + 960 - i * 128, self.viewCenterPoint.y + y + i * 64)
            lSide = false
            uSide = true
            addFrame(self.m_edgeBatchNode, realPt, lSide, uSide, scale)

            realPt = ccp(self.viewCenterPoint.x + x + 960 - i * 128, self.viewCenterPoint.y + y - i * 64)
            lSide = false
            uSide = false
            addFrame(self.m_edgeBatchNode, realPt, lSide, uSide, scale)
        end
    end
end

function WorldCraftMiniMapView:updateArea()
    for _, area in pairs(self.ctl.areas) do
        local pointId = atoi(area.buildIndex)
        
        --非王座建筑中心点靠下 往上提一格
        if atoi(area.areaId) ~= centerArea then
            pointId = pointId - self._current_tile_count_x - 1
        end

        local mapPos = self:getMapPosByPointId(pointId)
        
        local areaRes = ""
        if area.born then
            areaRes = self.ctl:getBornRes(area.camp)
        else
            areaRes = self.ctl:getAreaRes(area.camp)
        end

        local areaSp = CCLoadSprite:call("createSprite", areaRes)
        areaSp:setScale(0.96)
        areaSp:setPosition(mapPos)
        areaSp:setTag(atoi(area.areaId))

        if atoi(area.camp) == 0 then areaSp:setOpacity(108) end

        self.m_areaBatchNode:addChild(areaSp)
    end
end

function WorldCraftMiniMapView:addMyLocation()
    local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    local selfIndex = WorldController:call("getIndexByPoint", selfPoint)

    local icon = CCLoadSprite:call("createSprite", "position_city.png")
    icon:setScale(0.5)
    self:addThing2Map(self.m_playerBatchNode, selfIndex, icon)

    local worldMap = WorldMapView:call('instance')
    if worldMap then
        self.arrow = Drequire("game.WorldMapView.MiniMapArrow").new()

        local tilePoint = worldMap:call("getViewCenterTilePoint")
        local tileIndex = WorldController:call("getIndexByPoint", tilePoint)
        self:addThing2Map(self.m_arrowBatchNode, tileIndex, self.arrow)

        local x, y = self.arrow:getPosition()
        local dst = ccp(-x + self.winSize.width / 2, -y + self.winSize.height / 2)
        self.m_viewPort:call("scrollTo", dst, func, true)
    end
    -- self.m_container:setPosition(dst)
    -- self.m_viewPort:call("scrollTo", dst, func, true)
end

function WorldCraftMiniMapView:addConfigBuild()
    local builds = self.ctl:getBuildConfig()
    for pointId, build in pairs(builds) do
        if build.miniShow == "1" then
            local miniIcon = CCLoadSprite:call("createSprite", build.mini .. ".png")
            miniIcon:setScale(0.8)
            self:addThing2Map(self.m_buildBatchNode, pointId, miniIcon, 35)
        end

        if build.relationArea and build.relationArea ~= "" then
            self.buffBuild[pointId] = build
        end
    end

    self:updateBuffBuild()
end

function WorldCraftMiniMapView:updateBuffBuild()
    local children = self.m_buffBatchNode:getChildren()
    for _, child in pairs(children) do
        child:setVisible(false)
    end

    for pointId, build in pairs(self.buffBuild) do
        local relationArea = splitString(build.relationArea, "|")
        local buffValue = splitString(build.buffValue, "|")

        local redAreaCnt = 0
        local blueAreaCnt=  0
        for _, areaId in ipairs(relationArea) do
            local area = self.ctl.areas[areaId]
            -- dump(area, "area")
            if area and atoi(area.camp) > 0 then
                if atoi(area.camp) == 1 then redAreaCnt = redAreaCnt + 1 end
                if atoi(area.camp) == 2 then blueAreaCnt = blueAreaCnt + 1 end
            end
        end
        
        local showCamp = 0
        local showBuff = ""
        if redAreaCnt > blueAreaCnt then
            showCamp = 1
            showBuff = buffValue[redAreaCnt - blueAreaCnt]
        elseif blueAreaCnt > redAreaCnt then
            showCamp = 2
            showBuff = buffValue[blueAreaCnt - redAreaCnt]
        end
    
        if showCamp > 0 then
            local buffNode = self.m_buffBatchNode:getChildByTag(atoi(pointId))
            if not buffNode then
                buffNode = self:getBuffNode()
                self:addThing2Map(self.m_buffBatchNode, pointId, buffNode, 28, 58)
            end

            local buffIcon = self.ctl:getBuffIcon(showCamp)
            local sf = CCLoadSprite:call("loadResource", buffIcon)
            if sf then buffNode.bg:setSpriteFrame(sf) end

            buffNode.font:setString(showBuff)
            buffNode:setVisible(true)
        end
    end
end

function WorldCraftMiniMapView:getBuffNode()
    local buffNode = cc.Node:create()

    local textBg = CCLoadSprite:createSprite("craft_pic10.png")
    textBg:setAnchorPoint(ccp(0, 0.5))
    textBg:setScaleX(0.5)
    buffNode:addChild(textBg)

    local bg = CCLoadSprite:createSprite("craft_red_buff.png")
    bg:setAnchorPoint(ccp(0, 0))
    bg:setPosition(-30, -30)
    buffNode:addChild(bg)

    local font = cc.LabelBMFont:create("", "pve_fnt_title.fnt")
    font:setScale(0.5)
    font:setAnchorPoint(ccp(0, 0.5))
    font:setPosition(18, 0)
    buffNode:addChild(font)

    buffNode.bg = bg
    buffNode.font = font

    return buffNode
end

function WorldCraftMiniMapView:areaChange(params)
    local data = dictToLuaTable(params)

    if atoi(data.camp) > 0 and data.areaId then
        local areaSp = self.m_areaBatchNode:getChildByTag(atoi(data.areaId))

        areaSp = tolua.cast(areaSp, "cc.Sprite")

        if areaSp then
            local areaRes = self.ctl:getAreaRes(data.camp)
            local sf = CCLoadSprite:call("loadResource", areaRes)
            areaSp:setSpriteFrame(sf)
            areaSp:setOpacity(255)
        end
    end

    self:updateGather()
    self:updateBuffBuild()
end

function WorldCraftMiniMapView:addThing2Map(batchNode, pointId, node, offsety, offsetx)
    pointId = atoi(pointId)

    offsetx = offsetx or 0
    offsety = offsety or 0

    if pointId > 0 then
        local mapPos = self:getMapPosByPointId(pointId)
        node:setTag(pointId)
        node:setPosition(mapPos.x + offsetx, mapPos.y + offsety)
        batchNode:addChild(node)
    end
end

function WorldCraftMiniMapView:refreshMap(params)
    local data = dictToLuaTable(params)

    if data.duel then
        for _, data in ipairs(data.duel) do
            local duelMiniNode = Drequire("game.worldCraft.duel.MiniNode").new(data.pointId, data.win)
            self:addThing2Map(self.m_nameBatchNode, data.pointId, duelMiniNode)
        end
    end

    if data.boss then
        for _, data in ipairs(data.boss) do
            local path = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", data.id, "monster")
            local icon = CCLoadSprite:call("createSprite", path .. ".png")
            self:addThing2Map(self.m_buildBatchNode, data.pointId, icon)

            local bossMiniNode = Drequire("game.worldCraft.boss.MiniNode").new(data, true, true)
            bossMiniNode.icon = icon
            self:addThing2Map(self.m_nameBatchNode, data.pointId, bossMiniNode)
        end
    end

    if data.members then
        for _, info in ipairs(data.members) do
            local icon = CCLoadSprite:call("createSprite", "position_alli.png")
            icon:setScale(0.5)
            self:addThing2Map(self.m_playerBatchNode, info.pointId, icon)
        end
    end
end

local addCntPerFrame = 3
function WorldCraftMiniMapView:updateGather()
    local cnt = 0

    local children = self.m_gatherBatchNode:getChildren()
    for _, child in pairs(children) do
        child:setVisible(false)
    end

    for areaId, area in pairs(self.ctl.areas) do
        if atoi(area.areaId) ~= centerArea and 
                not area.born and
                area.camp == self.ctl.camp then

            local gatherNode = self.m_gatherBatchNode:getChildByTag(area.buildIndex)
        
            if not gatherNode then
                gatherNode = Drequire("game.worldCraft.battle.BuildGatherNode"):create(area, true)
                self:addThing2Map(self.m_gatherBatchNode, area.buildIndex, gatherNode, -18)
                
                cnt = cnt + 1
            end

            gatherNode:setVisible(true)
            gatherNode:refreshNode(area.now, area.max)
        end

        -- if cnt >= addCntPerFrame then break end
    end
end

function WorldCraftMiniMapView:addBackBtn()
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

function WorldCraftMiniMapView:addUpNode()
    self.upNode = Drequire("game.worldCraft.battle.WorldCraftMiniUpNode"):create(self.winSize)
    self:addChild(self.upNode)
end

function WorldCraftMiniMapView:getMapPosByPointId(pointId)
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

function WorldCraftMiniMapView:onEnterFrame()
    local children = self.m_buildTimeBatchNode:getChildren()
    for _, child in pairs(children) do
        child:setVisible(false)
    end 

    local now = GlobalData:call("getTimeStamp")
    for areaId, area in pairs(self.ctl.areas) do
        if area.occupy > 0 and area.endTime > now then
            local timeNode = self.m_buildTimeBatchNode:getChildByTag(area.buildIndex)
            if not timeNode then
                timeNode = self:getTimeNode()
                self:addThing2Map(self.m_buildTimeBatchNode, area.buildIndex, timeNode, 58)
            end

            timeNode.timeFnt:call("setString", tostring(math.floor(area.endTime - now)))

            local color = self.ctl:getCampColor(area.occupy)
            timeNode.timeFnt:call("setColor", color)
            timeNode:setVisible(true)
        end
    end
end

function WorldCraftMiniMapView:getTimeNode()
    local timeNode = cc.Node:create()

    local timeBg = CCLoadSprite:call("createSprite", "building_time_bg.png")
    timeBg:setPosition(0, 0)
    timeNode:addChild(timeBg)

    local timeFnt = CCLabelIFBMFont:call("create", "number.fnt")
    timeFnt:setAnchorPoint(ccp(0.5, 0))
    timeFnt:setPosition(0, - 7)
    timeNode:addChild(timeFnt)

    timeNode.timeFnt = timeFnt

    return timeNode
end

function WorldCraftMiniMapView:onEnter()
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
    
    self:onEnterFrame()
    self.entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)

    registerScriptObserver(self, self.areaChange, "msg.craft.area")
    registerScriptObserver(self, self.refreshMap, "msg.craft.miniMapData")
end

function WorldCraftMiniMapView:onExit()
    unregisterScriptObserver(self, "msg.craft.area")
    unregisterScriptObserver(self, "msg.craft.miniMapData")

    self:getScheduler():unscheduleScriptEntry(self.entryId)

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
end

function WorldCraftMiniMapView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)

    return true
end

function WorldCraftMiniMapView:onTouchMoved(x, y)

end

function WorldCraftMiniMapView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    SoundController:call("playEffects", Music_Sfx_click_button)

    if isTouchInsideVis(self.m_returnBtn, x, y) then
        self:doClickBackBtn()
    else 
        local touchIndex = -1

        if touchIndex == -1 then
            local pChildren = self.m_playerBatchNode:getChildren()
            for i = 1, #pChildren do
                if isTouchInside(pChildren[i], x, y) then
                    touchIndex = pChildren[i]:getTag()
                    break
                end
            end

            local pChildren = self.m_buildBatchNode:getChildren()
            for i = 1, #pChildren do
                if isTouchInside(pChildren[i], x, y) then
                    touchIndex = pChildren[i]:getTag()
                    break
                end
            end
        end

        local nodeSpace = self.m_container:convertToNodeSpace(ccp(x, y))
        local pt = ccp(0, 0)

        if touchIndex == - 1 then    
            pt = self:getWorldPointByPoint(nodeSpace)

            local areaId = self.ctl:getAreaIdByPt(pt)
            touchIndex = self.ctl:getAreaBuildIndex(areaId)
        end

        pt = WorldController:call("getPointByIndex", touchIndex)

        if WorldController:call("isInMap", pt.x, pt.y) then
            local instance = WorldMapView:call("instance")
            if instance then
                instance:call("removeCover")
                instance:call("gotoTilePoint", pt, self.currentServerId)

                local function callback() self:moveBack() end
                local func = cc.CallFunc:create(callback)
                local dst = ccp(-nodeSpace.x + self.winSize.width / 2, -nodeSpace.y + self.winSize.height / 2)

                self.arrow:setPosition(nodeSpace.x, nodeSpace.y)
                self.m_viewPort:call("scrollTo", dst, func, true)
            end
        end
    end
end

function WorldCraftMiniMapView:getWorldPointByPoint(pt)
    local rp = self:getRealPosByPoint(self.viewCenterPoint)
    local miniPtSub = ccp(pt.x - rp.x, pt.y - rp.y)
    local scale = self.ipadLike and MINIMAP_HD_SCALE or MINIMAP_SCALE
    
    miniPtSub.x = miniPtSub.x * self._current_map_width / 1920 * scale
    miniPtSub.y = miniPtSub.y * self._current_map_width / 1920 * scale
    
    miniPtSub.x = miniPtSub.x + self._current_map_width / 2
    miniPtSub.y = miniPtSub.y + self._current_map_height / 2

    return self:getTileMapPointByViewPoint(miniPtSub)
end

function WorldCraftMiniMapView:getPointByWorldPoint2(pt)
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

function WorldCraftMiniMapView:getRealPosByPoint(pt)
    local disPoint = ccp(0, 0)
    disPoint.x = pt.x - self.viewCenterPoint.x
    disPoint.y = pt.y - self.viewCenterPoint.y

    local rp = ccp(0, 0)
    rp.x = self.viewCenterPoint.x + (disPoint.x - disPoint.y) * _tile_width / 2
    rp.y = self.viewCenterPoint.y + (disPoint.x + disPoint.y) * _tile_height / 2
    
    return rp
end

function WorldCraftMiniMapView:getTileMapPointByViewPoint(viewPoint)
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

function WorldCraftMiniMapView:moveBack()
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

function WorldCraftMiniMapView:doClickBackBtn()
    PopupViewController:call("removeLastPopupView")
end
                
return WorldCraftMiniMapView