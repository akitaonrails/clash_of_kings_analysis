-- 分级地图缩放阈值，小于阈值时，只显示基本信息，否则显示详细信息
local scaleThreshold = 0.5

local cityScale = 1

-- 防止请求城点数据太频繁，这里做一下限制，间隔时间不能少于的毫秒数
local getWorldTimeSpan = 3000

local posAdjust = ccp(0, 0)

local lowLevelThreshold = 5 -- 等级小于这个数的城是低级城

-- 各个地图层级的阈值
local mapLevelThresholds = {
	0.4,	-- 大于0.4是第一层
	0.18,	-- 0.18到0.4之间是第二层
	0.1,	-- 0.1到0.18之间是第三层
	0.06	-- 0.06到0.1之间是第四层,小于0.06是第五层
}

-- 自动跳转到相应的地图层级时的目标缩放
local mapLevelTargetThreshold = {
	0.8,	-- 第一层
	0.39,	-- 第二层
	0.17,	-- 第三层
	0.09,	-- 第四层
	0.05	-- 地图层
}

function HolyLandMapView:init()
	if self.inited then return end
	local hfViewport = HolyLandMapView:call("instance"):call("getTouchDelegateView")
	hfViewport:call("setZoomSpeed", 0.5)
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	
	self.inited = true
	self.initNet = false
	self.isMoveEnd = false
	self.visibleCities = {}
	self.createdCity = {}

	self.centerPosInPoint = ccp(0, 0)			-- 屏幕中心坐标(cocos2d坐标)
	self.m_centerViewPoint = ccp(0, 0)			-- 屏幕中心坐标(地图坐标)
	self.mapScale = 1							-- 地图缩放

	self.lastDeltaDistance = -1
	self.lastDeltaMapScale = -1
	self.mapLevel = -1
	
	local cityRoadNode = HolyLandMapView:call("getCityBatchNode")
	self.m_roadBatchNode = cc.Node:create()
	self.m_roadBatchNode:setVisible(false)
	self.m_cityBatchNode = cc.Node:create()
	self.m_cityBatchNode:setPosition(posAdjust)
	self.m_lowLevelSmallCityBatchNode = cc.Node:create()
	self.m_highLevelSmallCityBatchNode = cc.Node:create()
	cityRoadNode:addChild(self.m_roadBatchNode)
	cityRoadNode:addChild(self.m_cityBatchNode)
	cityRoadNode:addChild(self.m_lowLevelSmallCityBatchNode)
	cityRoadNode:addChild(self.m_highLevelSmallCityBatchNode)
	self.m_lineBatchNode = HolyLandMapView:call("getLineBatchNode")
	local cityZorderIndex = 2
	local cityLayer = HolyLandMapView:call("getLayerByType",4)
	if cityLayer then
		cityZorderIndex = cityZorderIndex + 1
		local marchLineLayer = cc.Node:create()
		marchLineLayer:setPosition(posAdjust)
		cityLayer:addChild(marchLineLayer, cityZorderIndex)
		self.marchLineLayer = marchLineLayer
		
		cityZorderIndex = cityZorderIndex + 1
		self.m_widgetBatchNode = CCNode:create()
		cityLayer:addChild(self.m_widgetBatchNode,cityZorderIndex)

		-- low name label and bg layer
		cityZorderIndex = cityZorderIndex + 1
		self.m_lowLevelLabelBGBatchNode = CCNode:create()
		cityLayer:addChild(self.m_lowLevelLabelBGBatchNode,cityZorderIndex)

		cityZorderIndex = cityZorderIndex + 1
		self.m_lowLevelLabelBatchNode = CCNode:create()
		cityLayer:addChild(self.m_lowLevelLabelBatchNode,cityZorderIndex)
		-- end of low name label and bg layer

		-- high name label and bg layer
		cityZorderIndex = cityZorderIndex + 1
		self.m_highLevelLabelBGBatchNode = CCNode:create()
		cityLayer:addChild(self.m_highLevelLabelBGBatchNode,cityZorderIndex)

		cityZorderIndex = cityZorderIndex + 1
		self.m_highLevelLabelBatchNode = CCNode:create()
		cityLayer:addChild(self.m_highLevelLabelBatchNode,cityZorderIndex)
		-- end of high name label and bg layer

		-- low bubble label bg layer
		cityZorderIndex = cityZorderIndex + 1
		self.m_lowLevelBubbleBGBatchNode = CCNode:create()
		cityLayer:addChild(self.m_lowLevelBubbleBGBatchNode,cityZorderIndex)

		cityZorderIndex = cityZorderIndex + 1
		self.m_lowLevelBubbleBatchNode = CCNode:create()
		cityLayer:addChild(self.m_lowLevelBubbleBatchNode,cityZorderIndex)
		-- end of low bubble label bg layer

		-- high bubble label bg layer
		cityZorderIndex = cityZorderIndex + 1
		self.m_highLevelBubbleBGBatchNode = CCNode:create()
		cityLayer:addChild(self.m_highLevelBubbleBGBatchNode,cityZorderIndex)

		cityZorderIndex = cityZorderIndex + 1
		self.m_highLevelBubbleBatchNode = CCNode:create()
		cityLayer:addChild(self.m_highLevelBubbleBatchNode,cityZorderIndex)
		-- end of high bubble label bg layer

		-- high fire layer
		cityZorderIndex = cityZorderIndex + 1
		self.m_highLevelFireBatchNode = CCNode:create()
		cityLayer:addChild(self.m_highLevelFireBatchNode,cityZorderIndex)
		-- end of high fire layer

		-- low fire layer
		cityZorderIndex = cityZorderIndex + 1
		self.m_lowLevelFireBatchNode = CCNode:create()
		cityLayer:addChild(self.m_lowLevelFireBatchNode,cityZorderIndex)
		-- end of low fire layer

		-- large fire layer
		cityZorderIndex = cityZorderIndex + 1
		self.m_largeFireBatchNode = CCNode:create()
		cityLayer:addChild(self.m_largeFireBatchNode,cityZorderIndex)
		-- end of large fire layer

		cityZorderIndex = cityZorderIndex + 1
		self.m_battleLayer = Drequire("game.holyland.ui.HolyLandBattle"):create(marchLineLayer)
		self.m_battleLayer:setPosition(posAdjust)
        cityLayer:addChild(self.m_battleLayer, cityZorderIndex)

		cityZorderIndex = cityZorderIndex + 1
		self.m_battleBasisLayer = Drequire("game.holyland.ui.HolyLandBattleBasis"):create()
		cityLayer:addChild(self.m_battleBasisLayer, cityZorderIndex)

		self:createCityInfoNode()
	end

	self:createTouchLayer()
	self:createTilemap()
	self:createAllLines()

	self.centered_city = -1
	self.lastGetWorldDataTS = 0

	local function onNodeEvent(event)
		if event == "exit" then
			self:unregisterEvents()
            HolyLandController:getInstance():getCmdManager():closeConnection()
        end
    end

    self.m_cityBatchNode:registerScriptHandler(onNodeEvent)
	self:registerEvents()

	self:setupGLParamsForPNG("dresource/holyland_map/roadway.png")
	self:setupGLParamsForPNG("dresource/holyland_map/xingjuxian.png")
end

function HolyLandMapView:registerEvents()
	gNotifierCenter:listen("city_server_data_changed", self.onCityServerDataChanged, self)
	gNotifierCenter:listen("require_locate_to_lord_ball", self.smoothGotoLordBall, self)
	gNotifierCenter:listen("tip_id.changed", self.refreshTips, self)
	registerScriptObserver(self, self.onFindHostile, "Msg_SanBattle_Find_Hostile")
	registerScriptObserver(self, self.onStageChanged, "push.sanctuary.fight.state")
end

function HolyLandMapView:unregisterEvents()
	gNotifierCenter:ignore("city_server_data_changed", self.onCityServerDataChanged, self)
	gNotifierCenter:ignore("require_locate_to_lord_ball", self.smoothGotoLordBall, self)
	gNotifierCenter:ignore("tip_id.changed", self.refreshTips, self)
	unregisterScriptObserver(self, "push.sanctuary.fight.state")
	unregisterScriptObserver(self, "Msg_SanBattle_Find_Hostile")
end

function HolyLandMapView:onFindHostile()
	local lordData = HolyLandController.getInstance():getLordData()
	
	local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(tonumber(lordData.user.nodeId))
	if cityConfig.connections and #cityConfig.connections > 0 then
		HolyLandMapView:call("instance"):locateToCityWithWarSituation(cityConfig.connections[1])
	end
	
end

function HolyLandMapView:canShowBattleBasis()
	local visible = false
    local lordData = HolyLandController.getInstance():getLordData()
    if lordData.stateInfo.mainState == NB_BATTLE_STAGE.NB_STAGE_FIGHT then
        local visibleStage = {[NB_BATTLE_SUB_STAGE.NB_SUB_WAGEWAR_READY]=1, 
                                [NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_WAGEWAR]=1, 
                                [NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_ACTIONPERIOD]=1,
                                [NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE]=1}
        if visibleStage[lordData.stateInfo.subState] then
            visible = true
        end
    end
	return visible
end

function HolyLandMapView:onStageChanged()
    local landMapView = HolyLandMapView:call("instance")
	local scale = landMapView:call("getMapScale")
	self:updateMapInfoWithScale(scale)
end

function HolyLandMapView:smoothGotoLordBall()
    local lordData = HolyLandController:getInstance():getLordData()
	local ball = self.m_battleLayer:getLordMovingBallbyUid(lordData.user.uid)
    if ball then
        local x, y = ball:getPosition()
        local posInTile = HolyLandController:getInstance():viewPosToTilePos(ccp(x,y))
		local landMapView = HolyLandMapView:call("instance")
		landMapView:smoothGotoTilePointWithMapScale(posInTile, 0.9, 0.5)
    end
end

function HolyLandMapView:onCityServerDataChanged(data)
	if self.createdCity[data.nodeId] then
		local image, smallImage, fireAnim, level = HolyLandController:getInstance():getCitySpriteById(data.nodeId)
		self.createdCity[data.nodeId].smallCityNode:setSpriteFrame(smallImage)

		-- 设置tips和小城的图标
		if not string.isNilOrEmpty(data.tipsId) then
			local tipsData = HolyLandController.getInstance():getConfigModel():getTipsDataById(data.tipsId)
			self.createdCity[data.nodeId].cityBubbleNode:setTips(getLang(tipsData.dialogID))
		else
			self.createdCity[data.nodeId].cityBubbleNode:setTips()
		end
		self.createdCity[data.nodeId].cityLabelNode:setCamp(data.camp)

		-- 设置是否需要冒火,城被打了就需要冒火
		local cityConfigs = HolyLandController.getInstance():getConfigModel():getLandCityConfig()
		local cityConfig = cityConfigs[data.nodeId]
		local pos = HolyLandController.getInstance():tilePosToViewPos(cityConfig.coord)

		if data.cityDefCal > 0 then
			-- 需要冒火
			self.createdCity[data.nodeId].smallFireNode:setVisible(true)
			self.createdCity[data.nodeId].largeFireNode:setVisible(true)
		else
			-- 不需要冒火
			self.createdCity[data.nodeId].smallFireNode:setVisible(false)
			self.createdCity[data.nodeId].largeFireNode:setVisible(false)
		end
	end
end

function HolyLandMapView:getWidgetBatchNode()
	return self.m_widgetBatchNode
end

function HolyLandMapView:createTouchLayer()
	local terrainLayer = HolyLandMapView:call("getLayerByType", 0)
	local width = WorldController:call("getInstance"):getProperty("_current_map_width")
	local height = WorldController:call("getInstance"):getProperty("_current_map_height")
	local layer = cc.Layer:create()
	layer:setContentSize(cc.size(width, height))
	terrainLayer:addChild(layer)

	local touchedCity = nil
	local worldPos = nil
	local function touchHandle( eventType, x, y )
		if not self.initNet then
			return
		end

		local cityNodeName = nil
		if self.m_cityBatchNode:isVisible() then
			cityNodeName = "cityNode"
		elseif self.m_highLevelSmallCityBatchNode:isVisible() then
			cityNodeName = "smallCityNode"
		end
		if not cityNodeName then return end

		if eventType == "began" then
			for k,v in pairs(self.visibleCities) do
				if isTouchInside(self.createdCity[v][cityNodeName], x, y) then
					touchedCity = v
					worldPos = ccp(x, y)
					return true
				end
			end
			touchedCity = nil
			return false
		elseif eventType == "ended" then
			if not touchedCity then return end
			if self.createdCity[touchedCity][cityNodeName]:getParent():isVisible() then
				if ccpDistance(worldPos, ccp(x, y)) > 5 then return end
				if not isTouchInside(self.createdCity[touchedCity][cityNodeName], x, y) then return end

				HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(touchedCity, 0.9, 0.5)
				HolyLandMapView:call("instance"):showTroopInfo(touchedCity)
			end
			touchedCity = nil
		end
        return false
    end
    layer:registerScriptTouchHandler(touchHandle)
    layer:setTouchEnabled(true)
    layer:setSwallowsTouches(false)
end

function HolyLandMapView:isSmallCityNode()
	return self.m_highLevelSmallCityBatchNode:isVisible()
end

function HolyLandMapView:createCityInfoNode()
	self.cityInfoNode = Drequire("game.holyland.ui.HolyLandCityInfo"):create()
	self.m_widgetBatchNode:addChild(self.cityInfoNode)
	self.cityInfoNode:setVisible(false)
end

function HolyLandMapView:serverInited(params)
	self.initNet = true
	-- self.centered_city = params.user.nodeId
	local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(params.user.nodeId)
	HolyLandMapView:call("instance"):call("gotoViewPoint",HolyLandController:getInstance():tilePosToViewPos(cityConfig.coord))
	local cmd = HolyLandController:getInstance():getCmdManager()
	cmd:reqBuildingDetail(params.user.nodeId)
end

function HolyLandMapView:refreshTips(param)
	if self.createdCity[param.nodeId] then
		if string.isNilOrEmpty(param.tipsId) then
			self.createdCity[param.nodeId].cityBubbleNode:setTips()
		else
			local tipsData = HolyLandController.getInstance():getConfigModel():getTipsDataById(param.tipsId)
			self.createdCity[param.nodeId].cityBubbleNode:setTips(getLang(tipsData.dialogID))
		end
	end
end

function HolyLandMapView:getWorldData()
	local now = WorldController:call("getTime")
	if now - self.lastGetWorldDataTS < getWorldTimeSpan then
		return
	end
	print("getWorldData")
	local node_str = ""
	local count = math.min(120, #self.visibleCities)
	if count > 1 then
		node_str = tostring(self.visibleCities[1])
	else
		return
	end
	
	for i=2,count do
		node_str = string.format("%s;%d", node_str, self.visibleCities[i])
	end

	self.lastGetWorldDataTS = now
	
	HolyLandController:getInstance():getCmdManager():reqWorldGet(node_str)
end

function HolyLandMapView:createCityInLua(dict)
	-- 网络没有初始化完成不让绘制
	if not self.initNet then
		return
	end
	if not self.inited then
		return
	end

	local landMapView = HolyLandMapView:call("instance")
	local scale = landMapView:call("getMapScale")

	self.lastPosStr = dict:valueForKey("pos"):getCString()
	local posArr = string.split(self.lastPosStr, ";")
	local posInPoint = ccp(tonumber(posArr[1]), tonumber(posArr[2]))
	local posInTile = HolyLandController:getInstance():viewPosToTilePos(posInPoint)

	local deltaDistance = ccpDistance(self.centerPosInPoint, posInPoint)
	local deltaScale = math.abs(scale - self.mapScale)
	self.m_centerViewPoint = posInTile
	self.centerPosInPoint = posInPoint
	self.mapScale = scale

	if deltaScale > 0 then
		self:updateMapInfoWithScale(scale)
	end

	if deltaDistance > 0 or deltaScale > 0 then
		HolyLandController:getInstance():onScreenMoved()
	end

	if not self:isAnyCityLayerVisible() then
		return
	end

	if deltaDistance > 0 or deltaScale > 0 then
		self:updateViewport(scale)
		HolyLandController:getInstance():onScreenMoved()
	end

	local moveStopped = (self.lastDeltaDistance > 0) and (deltaDistance == 0)
	local scaleStopped = self.lastDeltaMapScale > 0 and (deltaScale == 0)

	if moveStopped or scaleStopped then
		self:getWorldData()
		local centered_city = self:checkCenterCity()
		if centered_city and centered_city ~= self.centered_city then
			if self.createdCity[self.centered_city] then
				self.createdCity[self.centered_city].cityLabelNode:setNodeVisible(true)
				self.createdCity[self.centered_city].cityBubbleNode:setNodeVisible(true)
			end
			if self.m_cityBatchNode:isVisible() then
				local cmd = HolyLandController:getInstance():getCmdManager()
				cmd:reqBuildingDetail(centered_city)
				cmd:reqMarchInfo(centered_city)

				if scale > scaleThreshold then
					local cityNode = self.createdCity[centered_city].cityNode
					local x, y = cityNode:getPosition()
					local width = cityNode:getContentSize().width
					self.cityInfoNode:setVisible(true)
					self.cityInfoNode:setPosition(x, y + width*1/3)
					self.createdCity[centered_city].cityLabelNode:setNodeVisible(false)
					self.createdCity[centered_city].cityBubbleNode:setNodeVisible(false)
				end
			else
				self.buildingDetailRequired = true
			end
			
			self.centered_city = centered_city
			self.cityInfoNode:lockToNode(self.centered_city)
			gNotifierCenter:trigger("lockToNode", self.centered_city)
		else
			if self.m_cityBatchNode:isVisible() then
				if self.buildingDetailRequired then
					self.buildingDetailRequired = false
					local cmd = HolyLandController:getInstance():getCmdManager()
					cmd:reqBuildingDetail(self.centered_city)
					cmd:reqMarchInfo(self.centered_city)
				end
			end
		end
	end
	self.lastDeltaDistance = deltaDistance
	self.lastDeltaMapScale = deltaScale
end

function HolyLandMapView:createTilemap()
	local vs = "lua_static/shaders/common.vert"
	local fs = "lua_static/shaders/tilemap.frag"
	local commonVS = cc.FileUtils:getInstance():getStringFromFile(vs)
	local tilemapFS = cc.FileUtils:getInstance():getStringFromFile(fs)
	local glProgram0 = ccb.Device:getInstance():newProgram(commonVS, tilemapFS)
	self:createGround(glProgram0)
	self:createRoads(glProgram0)

	fs = "lua_static/shaders/tilemap_double.frag"
	tilemapFS = cc.FileUtils:getInstance():getStringFromFile(fs)
	local glProgram1 = ccb.Device:getInstance():newProgram(commonVS, tilemapFS)
	self:createMountain(glProgram1)

	fs = "lua_static/shaders/tilemap_once.frag"
	tilemapFS = cc.FileUtils:getInstance():getStringFromFile(fs)
	local glProgram2 = ccb.Device:getInstance():newProgram(commonVS, tilemapFS)
	self:createTree(glProgram2)

	self:createThumbMap()

	fs = "lua_static/shaders/voronoi2.frag"
	tilemapFS = cc.FileUtils:getInstance():getStringFromFile(fs)
	local glProgram3 = ccb.Device:getInstance():newProgram(commonVS, tilemapFS)
	self:createCampColor(glProgram3)
end

function HolyLandMapView:isMapImgExist(imgName)
	return cc.FileUtils:getInstance():isFileExist(string.format("dresource/holyland_map/%s", imgName))
end

function HolyLandMapView:createGround(glProgram)
	local terrainLayer = HolyLandMapView:call("getLayerByType", 0)
	if not self:isMapImgExist("HolyLand_scape_face.png") or not self:isMapImgExist("holyland_ground_data.png") then
		print("failed to create ground layer")
		self.ground = cc.Sprite:create()
		terrainLayer:addChild(self.ground)
		return
	end
	local mapSize = HolyLandController.getInstance():getMapSize()
	local glState = ccb.ProgramState:new(glProgram)
	glState:setUniformVec2("size", ccp(501, 501))
	glState:setUniformVec2("used_uv", ccp(1, 1.0625))
	glState:setUniformVec2("image_config", ccp(8, 17))
	glState:setUniformVec2("adjust", ccp(1, 0))
	glState:setUniformFloat("adjust2", 1.0005)

	local map = cc.Director:getInstance():getTextureCache():addImage("dresource/holyland_map/holyland_ground_data.png", false)
	glState:setUniformTexture2("map", 1, map)

	local sprite = cc.Sprite:create("dresource/holyland_map/HolyLand_scape_face.png")
	local sz = sprite:getContentSize()
	sprite:setAnchorPoint(0, 0)
	sprite:setProgramState(glState)
	sprite:setScaleX(mapSize.x / sz.width)
	sprite:setScaleY(mapSize.y / sz.height)
	terrainLayer:addChild(sprite)
	self.ground = sprite
end

function HolyLandMapView:createRoads(glProgram)
	local terrainLayer = HolyLandMapView:call("getLayerByType", 0)
	if not self:isMapImgExist("HolyLand_scape_face.png") or not self:isMapImgExist("holyland_road_data.png") then
		print("failed to create road layer")
		self.road = cc.Sprite:create()
		terrainLayer:addChild(self.road)
		return
	end
	local mapSize = HolyLandController.getInstance():getMapSize()
	local glState = ccb.ProgramState:new(glProgram)
	glState:setUniformVec2("size", ccp(501, 501))
	glState:setUniformVec2("used_uv", ccp(1, 1.0625))
	glState:setUniformVec2("image_config", ccp(8, 17))
	glState:setUniformVec2("adjust", ccp(1, 0))
	glState:setUniformFloat("adjust2", 1.0005)

	local map = cc.Director:getInstance():getTextureCache():addImage("dresource/holyland_map/holyland_road_data.png", false)
	glState:setUniformTexture2("map", 1, map)

	local sprite = cc.Sprite:create("dresource/holyland_map/HolyLand_scape_face.png")
	local sz = sprite:getContentSize()
	sprite:setAnchorPoint(0, 0)
	sprite:setProgramState(glState)
	sprite:setScaleX(mapSize.x / sz.width)
	sprite:setScaleY(mapSize.y / sz.height)
	terrainLayer:addChild(sprite)
	self.road = sprite
end

function HolyLandMapView:createMountain(glProgram)
	local terrainLayer = HolyLandMapView:call("getLayerByType", 0)
	if not self:isMapImgExist("HolyLand_mountain_face.png") or not self:isMapImgExist("holyland_mountain_data.png") then
		print("failed to create mountain layer")
		self.mountain = cc.Sprite:create()
		terrainLayer:addChild(self.mountain)
		return
	end
	local mapSize = HolyLandController.getInstance():getMapSize()
	local glState = ccb.ProgramState:new(glProgram)
	glState:setUniformVec2("size", ccp(501, 501))
	glState:setUniformVec2("used_uv", ccp(1, 1.125))
	glState:setUniformVec2("image_config", ccp(4, 9))

	local map = cc.Director:getInstance():getTextureCache():addImage("dresource/holyland_map/holyland_mountain_data.png", false)
	glState:setUniformTexture2("map", 1, map)

	local sprite = cc.Sprite:create("dresource/holyland_map/HolyLand_mountain_face.png")
	local sz = sprite:getContentSize()
	sprite:setAnchorPoint(0, 0)
	sprite:setProgramState(glState)	
	sprite:setScaleX(mapSize.x / sz.width)
	sprite:setScaleY(mapSize.y / sz.height)
	terrainLayer:addChild(sprite)
	self.mountain = sprite
end

function HolyLandMapView:createTree(glProgram)
	local terrainLayer = HolyLandMapView:call("getLayerByType", 0)
	if not self:isMapImgExist("HolyLand_tree_face.png") or not self:isMapImgExist("holyland_tree_data.png") then
		print("failed to create tree layer")
		self.tree = cc.Sprite:create()
		terrainLayer:addChild(self.tree)
		return
	end
	local mapSize = HolyLandController.getInstance():getMapSize()
	local glState = ccb.ProgramState:new(glProgram)
	glState:setUniformVec2("size", ccp(501, 501))
	glState:setUniformVec2("used_uv", ccp(1, 1.0625))
	glState:setUniformVec2("image_config", ccp(8, 17))

	local map = cc.Director:getInstance():getTextureCache():addImage("dresource/holyland_map/holyland_tree_data.png", false)
	glState:setUniformTexture2("map", 1, map)

	local sprite = cc.Sprite:create("dresource/holyland_map/HolyLand_tree_face.png")
	local sz = sprite:getContentSize()
	sprite:setAnchorPoint(0, 0)
	sprite:setProgramState(glState)
	sprite:setScaleX(mapSize.x / sz.width)
	sprite:setScaleY(mapSize.y / sz.height)
	terrainLayer:addChild(sprite)
	self.tree = sprite
end

-- 创建缩略地图层
function HolyLandMapView:createThumbMap()
	local terrainLayer = HolyLandMapView:call("getLayerByType", 0)
	if not self:isMapImgExist("holyland_thumb.png") then
		print("failed to create thumb layer")
		self.thumbMap = cc.Sprite:create()
		terrainLayer:addChild(self.thumbMap)
		return
	end
	local mapSize = HolyLandController.getInstance():getMapSize()
	local sprite = cc.Sprite:create("dresource/holyland_map/holyland_thumb.png")
	local sz = sprite:getContentSize()
	sprite:setAnchorPoint(0, 0)
	sprite:setScale((mapSize.x / sz.width)+0.4)
	sprite:setAnchorPoint(0.00317, 0.25)
	terrainLayer:addChild(sprite)
	sprite:setVisible(false)
	self.thumbMap = sprite

--------------------------------------------------------------------------------------------

	local areaNameLayer = cc.Node:create()

	local names = {
		{name="M", pos=ccp(sz.width/2, sz.height/2)},
		{name="N", pos=ccp(sz.width/2, sz.height/2+350)},
		{name="S", pos=ccp(sz.width/2, sz.height/2-350)},
		{name="W", pos=ccp(sz.width/2-630, sz.height/2)},
		{name="E", pos=ccp(sz.width/2+630, sz.height/2)},
	}

	for k,v in pairs(names) do
		local label = cc.Label:createWithSystemFont(v.name, "Helvetica", 80, cc.size(0,0))  
		label:setTextColor(cc.c4b(0xf5, 0xfe, 0xff, 0xff))
		label:enableOutline(cc.c4b(0x23, 0x71, 0x9e, 0xff), 4)
		label:setPosition(v.pos)
		areaNameLayer:addChild(label)
	end

	sprite:addChild(areaNameLayer)
	self.areaNameLayer = areaNameLayer
end

function HolyLandMapView:createCampColor(glProgram)
	local terrainLayer = HolyLandMapView:call("getLayerByType", 0)
	if not self:isMapImgExist("HolyLand_tree_face.png") then
		print("failed to create camp color layer")
		self.campColorLayer = cc.Sprite:create()
		terrainLayer:addChild(self.campColorLayer)
		return
	end
	local mapSize = HolyLandController.getInstance():getMapSize()
	local glState = ccb.ProgramState:new(glProgram)

    local colors = {cc.vec4(0, 0, 0, 0),	-- 0号阵营不需要颜色
					cc.vec4(0xe4, 0x1a, 0x1c, 0xff), cc.vec4(0x00, 0x83, 0xef, 0xff), cc.vec4(0x4d, 0xaf, 0x4a, 0xff), cc.vec4(0x98, 0x4e, 0xa3, 0xff),
					cc.vec4(0xff, 0x7f, 0x00, 0xff), cc.vec4(0xff, 0xff, 0x33, 0xff), cc.vec4(0x33, 0x2d, 0x6f, 0xff), cc.vec4(0xf7, 0x81, 0xbf, 0xff),
					cc.vec4(0x44, 0x27, 0xff, 0xff), cc.vec4(0x1b, 0x9e, 0x77, 0xff), cc.vec4(0x75, 0x02, 0x00, 0xff), cc.vec4(0xb2, 0xdf, 0x8a, 0xff),
					cc.vec4(0xfb, 0x9a, 0x99, 0xff), cc.vec4(0x33, 0xcc, 0xcc, 0xff), cc.vec4(0xb1, 0x59, 0x28, 0xff), cc.vec4(0x72, 0x00, 0x52, 0xff)}
    glState:setUniformVec4v("colors", colors)
	glState:setUniformFloat("alpha", 0.35)
    glState:setUniformVec2("size", ccp(501, 501))
    glState:setUniformFloat("exp", 2)

	local sprite = cc.Sprite:create("dresource/holyland_map/HolyLand_tree_face.png")
	local sz = sprite:getContentSize()
	sprite:setAnchorPoint(0, 0)
	sprite:setProgramState(glState)
	sprite:setScaleX(mapSize.x / sz.width)
	sprite:setScaleY(mapSize.y / sz.height)
	terrainLayer:addChild(sprite)
	sprite:setVisible(false)
	self.campColorLayer = sprite
end

-- 设置texture的wrap mode,因为texture可能会被释放,为了防止被释放,这里创建一个隐藏的sprite
function HolyLandMapView:setupGLParamsForPNG(png)
	local tmpSprite = cc.Sprite:create(png)
	tmpSprite:setVisible(false)
	self.m_roadBatchNode:addChild(tmpSprite)
	local texture = tmpSprite:getSpriteFrame():getTexture()
	texture:setTexParameters(ccb.SamplerFilter.LINEAR, ccb.SamplerFilter.LINEAR, ccb.SamplerAddressMode.REPEAT, ccb.SamplerAddressMode.REPEAT)
end

function HolyLandMapView:createAllLines()
	local model = HolyLandController:getInstance():getConfigModel():getLandCityConfig()
	for id, cityData in pairs(model) do
		for _, cityId in ipairs(cityData.connections) do
			if cityId > id then
				local endCityData = model[cityId]
				local data = {startCityId=id, endCityId=cityId, startPos=cityData.coord, endPos=endCityData.coord}
				local startPos = HolyLandController.getInstance():tilePosToViewPos(data.startPos)
				local endPos = HolyLandController.getInstance():tilePosToViewPos(data.endPos)

 				local distance = ccpDistance(startPos, endPos)
				local angle = math.atan2(endPos.y-startPos.y, endPos.x-startPos.x)
				angle = angle * 180 / math.pi
				local road = self:createStraightRoad(distance)
				road:setScaleY(0.8)
				road:setRotation(-angle)
				road:setPosition(startPos)
				self.m_roadBatchNode:addChild(road)
			end
		end
	end
end

function HolyLandMapView:createStraightRoad(length)
	local road = cc.Sprite:create("dresource/holyland_map/roadway.png")
	road:setAnchorPoint(0, 0.5)
	local sz = road:getContentSize()
	road:setTextureRect(cc.rect(0,0, length, sz.height))
	return road
end

function HolyLandMapView:locateToCityWithWarSituation(nodeId)
	HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(nodeId, 0.9, 2)
	HolyLandMapView:call("instance"):showTroopInfo(nodeId)
end

function HolyLandMapView:showTroopInfo(nodeId)
	if self.currTroopInfoCity == nodeId then return end
	if HolyLandController:getInstance():canShowTroopInfo(nodeId) then
		if self.troopInfoView then
			self.troopInfoView:removeFromParent()
			self.troopInfoView = nil
		end
		local data = {
			nodeId = nodeId
		}
		self.troopInfoView = Drequire("game.holyland.ui.HolyTroopInfoView"):create(data, function()
			self.troopInfoView = nil
			self.currTroopInfoCity = nil
		end)
		self.currTroopInfoCity = nodeId
		self.m_widgetBatchNode:addChild(self.troopInfoView)
		local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(tonumber(nodeId))
		local pos = HolyLandController.getInstance():tilePosToViewPos(cityConfig.coord)
		self.troopInfoView:setPosition(cc.p(pos.x,pos.y-150))
	end
end

function HolyLandMapView:smoothGotoCityWithMapScale(nodeId, endScale, deltaTime, finishCallback)
	local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(nodeId)
	self:smoothGotoTilePointWithMapScale(cityConfig.coord, endScale, deltaTime, finishCallback)
end

function HolyLandMapView:smoothGotoQueueByUuid(queueUuid)
	local ball = self.m_battleLayer:getAttackingBallByUuid(queueUuid)
	local pos = nil
	if ball then
		local x, y = ball:getPosition()
		pos = HolyLandController:getInstance():viewPosToTilePos(cc.p(x,y))
		HolyLandMapView:call("instance"):smoothGotoTilePointWithMapScale(pos, 0.9, 0.5)
	else
		local queueData = HolyLandController:getInstance():getSelfQueueDataByUuid(queueUuid)
		if queueData.armyState == NB_BATTLE_MARCH_STATE.MARCH 
			or queueData.armyState == NB_BATTLE_MARCH_STATE.HELP 
			or queueData.armyState == NB_BATTLE_MARCH_STATE.FIGHT_WAIT
			or queueData.armyState == NB_BATTLE_MARCH_STATE.FIGHT then
			HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(queueData.targetId, 0.9, 0.5)
		elseif queueData.armyState == NB_BATTLE_MARCH_STATE.PENDING then
			local carriage = self.m_battleLayer:getCarriageById(queueData.nodeId, queueData.targetId)
			if carriage then
				local x, y = carriage:getPosition()
				pos = HolyLandController:getInstance():viewPosToTilePos(cc.p(x,y))
				HolyLandMapView:call("instance"):smoothGotoTilePointWithMapScale(pos, 0.9, 0.5)
			else
				HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(queueData.targetId, 0.9, 0.5)
			end
		else
			HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(queueData.nodeId, 0.9, 0.5)
		end
	end
end

function HolyLandMapView:smoothGotoTilePointWithMapScale(tilePoint, endScale, deltaTime, finishCallback)
	if utils.isAppVersionBigThan("11.04") then
		self:smoothGotoTilePointWithMapScaleNew(tilePoint, endScale, deltaTime, finishCallback)
	else
		self:smoothGotoTilePointWithMapScaleOld(tilePoint, endScale, deltaTime, finishCallback)
	end
end

function HolyLandMapView:smoothGotoTilePointWithMapScaleOld(tilePoint, endScale, deltaTime, finishCallback)
	local mapView = HolyLandMapView:call("instance")
	local posArr = string.split(self.lastPosStr,";")
	local startPos = cc.p(tonumber(posArr[1]),tonumber(posArr[2]))
	startPos = mapView:call("getTilePointByViewPoint", startPos)
	local startScale = mapView:call("getMapScale")
	mapView:call("blockManualMove")

	scheduleForTime(self, function(_time)
		local lerp = _time/deltaTime
		lerp = (1-math.cos(math.pi*lerp))/2

		-- setMapScale必须先于gotoTilePoint，否则最终地图的定位会不准
		if endScale then
			local scale = lerpForScalar(startScale, endScale, lerp)
			mapView:call("setMapScale", scale)
		end
		local pos = lerpForPoint(startPos, tilePoint, lerp)
		mapView:call("gotoTilePoint", pos)
	end,
	function()
		mapView:call("unblockManualMove")
		if finishCallback then
			finishCallback()
		end
	end,
	deltaTime)
end

function HolyLandMapView:smoothGotoTilePointWithMapScaleNew(tilePoint, endScale, deltaTime, finishCallback)
	local mapView = HolyLandMapView:call("instance")
	local posArr = string.split(self.lastPosStr,";")
	local startPos = cc.p(tonumber(posArr[1]),tonumber(posArr[2]))
	tilePoint = HolyLandController:getInstance():tilePosToViewPos(tilePoint)
	local startScale = mapView:call("getMapScale")
	mapView:call("blockManualMove")

	scheduleForTime(self, function(_time)
		local lerp = _time/deltaTime
		lerp = (1-math.cos(math.pi*lerp))/2

		-- setMapScale必须先于gotoTilePoint，否则最终地图的定位会不准
		if endScale then
			local scale = lerpForScalar(startScale, endScale, lerp)
			mapView:call("setMapScale", scale)
		end
		local pos = lerpForPoint(startPos, tilePoint, lerp)
		mapView:call("gotoViewPoint", pos)
	end,
	function()
		mapView:call("unblockManualMove")
		if finishCallback then
			finishCallback()
		end
	end,
	deltaTime)
end

-- 跳转到中心城市，并显示详情
function HolyLandMapView:gotoCenteredCityDetail()
	if self.centered_city then
		self:smoothGotoCityWithMapScale(self.centered_city, 0.9, 0.5)
	end
end

-- 判断是否有任意一个城的图层正在显示着
function HolyLandMapView:isAnyCityLayerVisible()
	return self.m_cityBatchNode:isVisible() or self.m_lowLevelSmallCityBatchNode:isVisible() or self.m_highLevelSmallCityBatchNode:isVisible()
end

function HolyLandMapView:updateViewport(scale)
    local col = (12 + 12/scale)/2
    local row = (26 + 26/scale)/2

	local left = self.m_centerViewPoint.x - col
	local right = self.m_centerViewPoint.x + col
	local top = self.m_centerViewPoint.y + row
	local bottom = self.m_centerViewPoint.y - row

	self.visibleCities = {}

	local model = HolyLandController:getInstance():getConfigModel()
	local colMin = math.floor(left / model.tileWidth)
	local colMax = math.floor(right / model.tileWidth)
	local rowMin = math.floor(bottom / model.tileWidth)
	local rowMax = math.floor(top / model.tileWidth)

	local adjust = 1200 * scale
	local size = cc.Director:getInstance():getVisibleSize()
	local screenRect = cc.rect(-adjust, -adjust, size.width + 2.0 * adjust, size.height + 2 * adjust)

	local points = {}
	local color_index = {}
	local maxPointCount = 150
	for row=rowMin,rowMax do
		for col=colMin,colMax do
			if model.tiledCityData[row] and model.tiledCityData[row][col] then
				local cityInTile = model.tiledCityData[row][col]
				for index, value in ipairs(cityInTile) do
					local pos = HolyLandController.getInstance():tilePosToViewPos(value.coord)
					local ws = self.m_cityBatchNode:convertToWorldSpace(pos)
					local contains = cc.rectContainsPoint(screenRect, ws)
					if contains then
						self:createOrUpdateCity(value, scale)
						if #points < maxPointCount then
							table.insert(points, value.coord)
							local data = HolyLandController.getInstance():getCitySDataById(value.node)
							if data and data.index then
								table.insert(color_index, data.index+1)
							else
								table.insert(color_index, 0)
							end
						end
					end
				end
			end
		end
	end
	-- print("visibleCity count = "..tostring(#self.visibleCities))

	if self.campColorLayer:isVisible() then 	-- 因为有些旧包无法显示势力范围,因此在这里做判断,无法显示势力范围的就不做处理
		local point_count = #points
		local glState = self.campColorLayer:getProgramState()
		glState:setUniformVec2v("points", points)
		glState:setUniformIntv("color_index", color_index)
		glState:setUniformInt("point_count", point_count)
	end
end

-- 将所有层都隐藏
function HolyLandMapView:setAllLayerInvisible()
	self.m_battleLayer:setVisible(false)
	self.marchLineLayer:setVisible(false)
	self.m_battleBasisLayer:setVisible(false)
	self.ground:setVisible(false)
	self.road:setVisible(false)
	self.mountain:setVisible(false)
	self.tree:setVisible(false)
	self.thumbMap:setVisible(false)
	self.areaNameLayer:setVisible(false)
	self.campColorLayer:setVisible(false)
	self.m_roadBatchNode:setVisible(false)
	self.m_cityBatchNode:setVisible(false)
	self.m_largeFireBatchNode:setVisible(false)
	self.m_lowLevelFireBatchNode:setVisible(false)
	self.m_highLevelFireBatchNode:setVisible(false)
	self.m_lowLevelSmallCityBatchNode:setVisible(false)
	self.m_highLevelSmallCityBatchNode:setVisible(false)
	self.m_lowLevelLabelBatchNode:setVisible(false)
	self.m_lowLevelLabelBGBatchNode:setVisible(false)
	self.m_highLevelLabelBatchNode:setVisible(false)
	self.m_highLevelLabelBGBatchNode:setVisible(false)
	self.m_lowLevelBubbleBatchNode:setVisible(false)
	self.m_lowLevelBubbleBGBatchNode:setVisible(false)
	self.m_highLevelBubbleBatchNode:setVisible(false)
	self.m_highLevelBubbleBGBatchNode:setVisible(false)
end

function HolyLandMapView:setMapToLevel1()
	self.m_cityBatchNode:setVisible(true)
	self.m_largeFireBatchNode:setVisible(true)

	self.m_lowLevelLabelBatchNode:setVisible(true)
	self.m_lowLevelLabelBGBatchNode:setVisible(true)
	self.m_highLevelLabelBatchNode:setVisible(true)
	self.m_highLevelLabelBGBatchNode:setVisible(true)
	self.m_lowLevelBubbleBatchNode:setVisible(true)
	self.m_lowLevelBubbleBGBatchNode:setVisible(true)
	self.m_highLevelBubbleBatchNode:setVisible(true)
	self.m_highLevelBubbleBGBatchNode:setVisible(true)

	self.m_battleLayer:setVisible(true)
	self.marchLineLayer:setVisible(true)
	self.mountain:setVisible(true)
	self.tree:setVisible(true)
	self.ground:setVisible(true)
	self.road:setVisible(true)

	gNotifierCenter:trigger("map_level_changed", 1)
	self.mapLevel = 1
end

function HolyLandMapView:setMapToLevel2()
	self.m_cityBatchNode:setVisible(true)
	self.m_largeFireBatchNode:setVisible(true)

	self.m_lowLevelLabelBatchNode:setVisible(true)
	self.m_lowLevelLabelBGBatchNode:setVisible(true)
	self.m_highLevelLabelBatchNode:setVisible(true)
	self.m_highLevelLabelBGBatchNode:setVisible(true)
	self.m_lowLevelBubbleBatchNode:setVisible(true)
	self.m_lowLevelBubbleBGBatchNode:setVisible(true)
	self.m_highLevelBubbleBatchNode:setVisible(true)
	self.m_highLevelBubbleBGBatchNode:setVisible(true)

	self.mountain:setVisible(true)
	self.tree:setVisible(true)
	self.ground:setVisible(true)
	self.road:setVisible(true)

	gNotifierCenter:trigger("map_level_changed", 2)
	self.mapLevel = 2
end

function HolyLandMapView:setMapToLevel3()
	self.m_lowLevelSmallCityBatchNode:setVisible(true)
	self.m_lowLevelFireBatchNode:setVisible(true)
	self.m_highLevelSmallCityBatchNode:setVisible(true)
	self.m_highLevelFireBatchNode:setVisible(true)

	self.m_lowLevelLabelBatchNode:setVisible(true)
	self.m_lowLevelLabelBGBatchNode:setVisible(true)
	self.m_highLevelLabelBatchNode:setVisible(true)
	self.m_highLevelLabelBGBatchNode:setVisible(true)
	self.m_lowLevelBubbleBatchNode:setVisible(true)
	self.m_lowLevelBubbleBGBatchNode:setVisible(true)
	self.m_highLevelBubbleBatchNode:setVisible(true)
	self.m_highLevelBubbleBGBatchNode:setVisible(true)

	self.m_roadBatchNode:setVisible(true)
	self.m_battleBasisLayer:setVisible(self:canShowBattleBasis())
	self.ground:setVisible(true)

	gNotifierCenter:trigger("map_level_changed", 3)
	self.mapLevel = 3
end

function HolyLandMapView:setMapToLevel4()
	self.m_highLevelSmallCityBatchNode:setVisible(true)
	self.m_highLevelFireBatchNode:setVisible(true)

	self.m_lowLevelSmallCityBatchNode:setVisible(true)
	self.m_lowLevelFireBatchNode:setVisible(true)
	self.thumbMap:setVisible(true)

	local mainStage = HolyLandController:getInstance():getCurMainStage()
	--准备阶段不显示势力图
	if mainStage ~= NB_BATTLE_STAGE.NB_STAGE_READY then
		self.campColorLayer:setVisible(true)
	end

	gNotifierCenter:trigger("map_level_changed", 4)
	self.mapLevel = 4
end

function HolyLandMapView:setMapToLevel5()
	self.thumbMap:setVisible(true)
	self.areaNameLayer:setVisible(true)

	gNotifierCenter:trigger("map_level_changed", 5)
	self.mapLevel = 5
end

function HolyLandMapView:updateMapInfoWithScale(scale)
	if self.createdCity[self.centered_city] then
		local cityNode = self.createdCity[self.centered_city].cityNode
		local cityLabelNode = self.createdCity[self.centered_city].cityLabelNode
		local cityBubbleNode = self.createdCity[self.centered_city].cityBubbleNode
		if scale > scaleThreshold then
			local x, y = cityNode:getPosition() 
			local width = cityNode:getContentSize().width
			self.cityInfoNode:setVisible(true)
			self.cityInfoNode:setPosition(x, y + width*1/3)
			cityLabelNode:setNodeVisible(false)
			cityBubbleNode:setNodeVisible(false)
		else
			self.cityInfoNode:setVisible(false)
			cityLabelNode:setNodeVisible(true)
			cityBubbleNode:setNodeVisible(true)
		end
	end

	self:setAllLayerInvisible()

	if scale > mapLevelThresholds[1] then
		self:setMapToLevel1()
	elseif scale > mapLevelThresholds[2] then
		self:setMapToLevel2()
	elseif scale > mapLevelThresholds[3] then
		self:setMapToLevel3()
	elseif scale > mapLevelThresholds[4] then
		self:setMapToLevel4()
	else
		self:setMapToLevel5()
	end
end

function HolyLandMapView:smoothGotoNextMapLevel()
	local nextLevel = 1
	local type = 0
	if self.mapLevel == 1 or self.mapLevel == 2 then
		nextLevel = 3
	elseif self.mapLevel == 3 then
		nextLevel = 4
	elseif self.mapLevel == 4 then
		nextLevel = 5
	elseif self.mapLevel == 5 then
		nextLevel = 1
		type = 1
	else
		print("unknown map level", self.mapLevel)
		return
	end
	local targetScale = mapLevelTargetThreshold[nextLevel]
	if type == 1 then
		self:smoothGotoTilePointWithMapScale(self.m_centerViewPoint, targetScale, 0.3)
	else
		self:smoothGotoCityWithMapScale(self.centered_city, targetScale, 0.3)
	end
end

function HolyLandMapView:createOrUpdateCity(value, scale)
	local pos = HolyLandController.getInstance():tilePosToViewPos(value.coord)
	if not self.createdCity[value.node] then
		local image, smallImage, fireAnim, cityLevel = HolyLandController:getInstance():getCitySpriteById(value.node)
		local city = CCLoadSprite:createSprite(image)
		city:setAnchorPoint(ccp(0.5, 0.5))
		city:setScale(cityScale)
		city:setPosition(pos)
		self.m_cityBatchNode:addChild(city)

		local params = {}
		params.tblParticles ={"hanshuang_tx_yan.plist", "hanshuang_tx_xiaoyan.plist", "hanshuang_tx_huo.plist"}
		params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
		params.isCreateNewParNode = true
		params.scale =1
		local largeFire = createParticlesNode(params)
		largeFire:setPosition(pos)
		largeFire:setVisible(false)
		self.m_largeFireBatchNode:addChild(largeFire)

		local smallCity = CCLoadSprite:createSprite(smallImage)
		smallCity:setPosition(pos)

		local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(value.node)

		local cityLabel, cityLabelBG = Drequire("game.holyland.ui.HolyLandCityLabel"):create()
		cityLabel:setNodePosition(cc.p(pos.x, pos.y + 230))
		cityLabel:setName(getLang(value.name))
		local cityData = HolyLandController:getInstance():getCitySDataById(value.node)
		if cityData then
			cityLabel:setCamp(cityData.camp)
		else
			cityLabel:setCamp(0)
		end

		local cityBubble, cityBubbleBG = Drequire("game.holyland.ui.HolyLandCityBubble"):create()
		cityBubble:setNodePosition(cc.p(pos.x, pos.y + 230))
		cityBubble:setNodeVisible(false)

		local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
		local json = _rootPath.."dresource/skinparticle/sk_cityFire.json"
		local atlas = _rootPath.."dresource/sk_cityFire.atlas"
		local smallFire = IFSkeletonAnimation:call("create", json, atlas)
		smallFire:setAnimation(0, animName, true)
		smallFire:setVisible(false)

		if cityLevel < lowLevelThreshold then
			self.m_lowLevelSmallCityBatchNode:addChild(smallCity)

			self.m_lowLevelLabelBGBatchNode:addChild(cityLabelBG)
			self.m_lowLevelLabelBatchNode:addChild(cityLabel)

			self.m_lowLevelBubbleBGBatchNode:addChild(cityBubbleBG)
			self.m_lowLevelBubbleBatchNode:addChild(cityBubble)

			self.m_lowLevelFireBatchNode:addChild(smallFire)
		else
			self.m_highLevelSmallCityBatchNode:addChild(smallCity)

			self.m_highLevelLabelBGBatchNode:addChild(cityLabelBG)
			self.m_highLevelLabelBatchNode:addChild(cityLabel)

			self.m_highLevelBubbleBGBatchNode:addChild(cityBubbleBG)
			self.m_highLevelBubbleBatchNode:addChild(cityBubble)

			self.m_highLevelFireBatchNode:addChild(smallFire)
		end

		local node = {
			cityNode = city,
			smallCityNode = smallCity,
			cityLabelNode = cityLabel,
			cityBubbleNode = cityBubble,
			smallFireNode = smallFire,
			largeFireNode = largeFire
		}
		self.createdCity[value.node] = node
	end
	
	if self.m_lowLevelSmallCityBatchNode:isVisible() or self.m_highLevelSmallCityBatchNode:isVisible() then
		self.createdCity[value.node].smallCityNode:setScale(0.8/scale)
		self.createdCity[value.node].smallFireNode:setScale(1/scale)
		local adjust = self.createdCity[value.node].smallCityNode:getContentSize().height * 0.5 * 0.8 / scale
		self.createdCity[value.node].smallFireNode:setPosition(pos.x, pos.y - adjust)
	end
	if self.m_lowLevelLabelBatchNode:isVisible() or self.m_highLevelLabelBatchNode:isVisible() then
		local scaleFactor = mapRangeForScalar(scale, 0.17, 0.18, 0.9, 1, true)
		self.createdCity[value.node].cityLabelNode:setNodeScale(scaleFactor/scale)
		self.createdCity[value.node].cityBubbleNode:setNodeScale(scaleFactor/scale)
	end

	table.insert(self.visibleCities, value.node)
end

function HolyLandMapView:releaseCityInLua( cityInfo )
	
end

function HolyLandMapView:getCityByNode(node)
	if self.createdCity[tonumber(node)] then
		return self.createdCity[tonumber(node)]
	end
	return nil
end

function HolyLandMapView:getViewPointByCityIdx(nodeId)
	local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(tonumber(nodeId))
	local pos = HolyLandController.getInstance():tilePosToViewPos(cityConfig.coord)
	return pos
end

function HolyLandMapView:getCityPointInScreen(nodeId)
	local pos = self:getViewPointByCityIdx(nodeId)
	pos = self.m_cityBatchNode:convertToWorldSpace(pos)
	return pos
end

function HolyLandMapView:test(index)
	-- local pos1 = ccp(index+0.3, 2)
	-- local pos2 = HolyLandMapView:call("getViewPointByTilePointNew", pos1)
	-- local pos3 = HolyLandController.getInstance():tilePosToViewPos(pos1)
	-- local pos4 = HolyLandMapView:call("getTilePointByViewPoint", pos2)
	-- local pos5 = self:viewPosToTilePos(pos2)
	-- dump({pos1=pos1, pos2=pos2, pos3=pos3, pos4=pos4, pos5=pos5})
end

function HolyLandMapView:test1()
	for i=0,3 do
		self:test(i)
	end
	self:test(500)
end

function HolyLandMapView:upCityInfo()
	if self.cityInfoNode then
		self.cityInfoNode:updateData()
	end
end

function HolyLandMapView:upCityCamp()
	if self.cityInfoNode then
		self.cityInfoNode:upCampAndCityDefValue()
	end
end

function HolyLandMapView:checkCenterCity()
	local min_distance = 100000000
	local centered_city = nil
	for key, v in pairs(self.visibleCities) do
		local city_cfg = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(v)
		local curr_distance = ccpDistance(self.m_centerViewPoint, city_cfg.coord)
		if curr_distance < min_distance then
			centered_city = v
			min_distance = curr_distance
		end
	end
	
	return centered_city
end

function HolyLandMapView:leaveWorld()
	local aa = 1
end

function HolyLandMapView:getCityNodeByNodeId(nodeId)
	if not self.createdCity[nodeId] then
		return nil
	end
	return self.createdCity[nodeId].cityNode
end
