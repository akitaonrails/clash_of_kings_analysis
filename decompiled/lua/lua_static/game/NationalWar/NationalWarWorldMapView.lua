local NationalWarWorldMapView =
	class(
	"NationalWarWorldMapView",
	function()
		return PopupBaseView:create()
	end
)

local MAP_BLOCK_WIDTH = 820 -- 地图块的宽度
local MAP_BLOCK_HEIGHT = 940 -- 地图块的高度

-- 国战整个战场状态（四个）
local NationalWarState = {
	stateRest = 1,
	stateDeclare = 2,
	stateInCombat = 3,
	stateSettlement = 4
}

local firstGroup = {
	{1, 2, 5, 6, 9, 10, 13, 14},
	{3, 4, 7, 8, 11, 12, 15, 16},
	{17, 18, 21, 22, 25, 26, 29, 30},
	{19, 20, 23, 24, 27, 28, 31, 32},
	{33, 34, 37, 38, 41, 42, 45, 46},
	{35, 36, 39, 40, 43, 44, 47, 48},
	{49, 50, 53, 54, 57, 58, 61, 62},
	{51, 52, 55, 56, 59, 60, 63, 64}
}
local secondGroup = {{1, 2, 3, 4}, {5, 6, 7, 8}, {9, 10, 11, 12}, {13, 14, 15, 16}}

function NationalWarWorldMapView:create(params)
	local view = NationalWarWorldMapView.new()
	if view:initView(params) then
		return view
	end
end

function NationalWarWorldMapView:initView(params)
	if self:init(true, 0) == false then
		return false
	end
	self.nwCtl = require("game.NationalWar.NationalWarController").getInstance()

	if self.nwCtl.isInNationalServerMap() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("140329"))
		return false
	end

	-- (暂时屏蔽)
	-- if DynamicResourceController2:call("checkDynamicResource", "NationalWar_face") == false then
	-- 	CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
	-- 	return false
	-- end

	self.m_myServerId = PlayerInfoController:getSelfServerId()
	if PlayerInfoController:getCrossFightSrcServerId() ~= -1 then
		self.m_myServerId = PlayerInfoController:getCrossFightSrcServerId()
	end

	self:setIsHDPanel(true)
	self:call("setOriginScale", true)
	self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
	self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)

	self.winSize = cc.Director:sharedDirector():getIFWinSize()
	self:setContentSize(self.winSize)

	CCLoadSprite:call("doResourceByWorldIndex", 2, true)
	CCLoadSprite:call("doResourceByCommonIndex", 10, true)
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "allianceMark_icons_face")

	self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()
	if self.ipadLike then
		MAP_BLOCK_WIDTH = 1640
		MAP_BLOCK_HEIGHT = 1880
	end

	-- 创建相关层
	-- 地块层
	self.m_layerMap = cc.Layer:create()
	self.m_layerMap:setAnchorPoint(ccp(0, 0))
	self.m_layerMap:ignoreAnchorPointForPosition(false)
	self.m_layerMap:setPosition(0, 0)
	self:addChild(self.m_layerMap)

	--地面层
	self.m_layerGround = cc.Layer:create()
	self.m_layerGround:setAnchorPoint(ccp(0, 0))
	self.m_layerGround:ignoreAnchorPointForPosition(false)
	self.m_layerGround:setPosition(0, 0)
	self.m_layerMap:addChild(self.m_layerGround)
	self.m_layerMap:reorderChild(self.m_layerGround, 1)

	-- 按钮层
	self.m_layerMapScene = cc.Layer:create()
	self.m_layerMapScene:setAnchorPoint(ccp(0.5, 0.5))
	self.m_layerMapScene:ignoreAnchorPointForPosition(false)
	self.m_layerMapScene:setPosition(self.winSize.width / 2, self.winSize.height / 2)
	self.m_layerMapScene:setContentSize(CCSize(self.winSize.width, self.winSize.height))
	self:addChild(self.m_layerMapScene)
	self:reorderChild(self.m_layerMapScene, 1)

	-- 根据一级战区数组设置宽和高
	self.isDataBack = false
	self.m_rows = #firstGroup
	self.m_columns = #firstGroup[1]
	self.ownPt = cc.p(0, 0) -- 自己王国的点
	if params.mapData ~= nil then
		self.nwCtl:setMapInfo(params.mapData)
		self:getOwnPt()
	else
		self.nwCtl:reqWorldMapInfo()
	end

	self:setMapGroundView()
	self:addHeadInfo()
	self:addLeftDownBtns()
	self:addRightDownBtns()
	self:createBlankWarZone()

	if params.mapData ~= nil then
		self:updateView(nil)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle(eventType, x, y)
		-- print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	registerNodeEventHandler(self)

	self:setTag(HFVIEWPORT_VIEW_TAG)

	return true
end

function NationalWarWorldMapView:update()
	if self.m_endTime then
		local now = getTimeStamp() * 1000
		local delayTime = 3000 -- 延迟3s发送命令
		if now > self.m_endTime + delayTime then
			self.m_endTime = now
		end

		local leftTime = self.m_endTime - now
		if leftTime <= 0 then
			self:sendCmdGetData()
		end
		self.timeInfo:setString(_lang_2("4514072", self:getStateText(), format_time((leftTime) / 1000)))
	end
end

function NationalWarWorldMapView:scheduleUpdate()
	local function updatefunc(dt)
		self:update(dt)
	end
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function NationalWarWorldMapView:unscheduleUpdate()
	if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function NationalWarWorldMapView:onEnter(...)
	UIComponent:call("showPopupView", 5)

	local function callback1(params)
		self:updateView(params)
	end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "dragonWorld.bigWorldMap")
	-- 不请求，通过getNationalWarServerList提前获取
	-- self.nwCtl:reqWorldMapInfo()

	self:scheduleUpdate()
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
end

function NationalWarWorldMapView:onExit(...)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonWorld.bigWorldMap")
	self:unscheduleUpdate()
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

function NationalWarWorldMapView:addHeadInfo()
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
	title:setString(_lang("108746"))
	self:addChild(title)

	local pos2Offset = -80
	local sp5Scalex = 3
	if self.ipadLike then
		pos2Offset = -100
		sp5Scalex = 6
	end

	local pos2 = cc.p(pos1.x, pos1.y + pos2Offset)
	-- local sp5 = CCLoadSprite:call("createSprite", "frame_02png.png")
	-- sp5:setScaleX(sp5Scalex)
	-- sp5:setScaleY(1)
	-- self:addChild(sp5)
	-- sp5:setPosition(pos2)

	-- self.timeInfo = cc.Label:create()
	-- self.timeInfo:setPosition(pos2)
	-- self.timeInfo:setSystemFontSize(20)
	-- self.timeInfo:setColor(cc.c3b(220, 180, 90))
	-- self.timeInfo:setDimensions(self.winSize.width - 100, 0)
	-- self:addChild(self.timeInfo)

	if self.ipadLike then
		title:setSystemFontSize(48)
		-- self.timeInfo:setSystemFontSize(40)
	else
		sp1:setScale(0.45)
		sp2:setScale(0.45)
		sp3:setScale(0.45)
		sp4:setScale(0.45)
	end
end

function NationalWarWorldMapView:addLeftDownBtns()
	-- 返回按钮
	self.returnBtn = CCLoadSprite:call("createSprite", "bnt_02.png")
	self.m_layerMapScene:addChild(self.returnBtn)

	local btnSize = self.returnBtn:getContentSize()
	self.returnBtn:setPosition(btnSize.width / 2, 60)

	if self.ipadLike then
		self.returnBtn:setScale(2.0)
		self.returnBtn:setPosition(btnSize.width, 105)
	end

	local btnSp1 = CCLoadSprite:call("createSprite", "fanhui.png")
	btnSp1:setPosition(self.returnBtn:getPosition())
	self.m_layerMapScene:addChild(btnSp1)

	if self.ipadLike then
		btnSp1:setScale(2.0)
	end

	-- 定位自己的按钮
	self.ownBtn = CCLoadSprite:call("createSprite", "bnt_02.png")
	self.m_layerMapScene:addChild(self.ownBtn)

	local btnSize = self.ownBtn:getContentSize()
	self.ownBtn:setPosition(btnSize.width / 2, 180)

	if self.ipadLike then
		self.ownBtn:setScale(2.0)
		self.ownBtn:setPosition(btnSize.width, 305)
	end

	local btnSp2 = CCLoadSprite:call("createSprite", "world_occupy_self.png")
	btnSp2:setPosition(self.ownBtn:getPosition())
	self.m_layerMapScene:addChild(btnSp2)

	if self.ipadLike then
		btnSp2:setScale(1.4)
	else
		btnSp2:setScale(0.7)
	end
end

function NationalWarWorldMapView:addRightDownBtns()
	-- 搜索服务器按钮
	self.searchBtn = CCLoadSprite:call("createSprite", "bnt_02.png")
	self.m_layerMapScene:addChild(self.searchBtn)

	local btnSize = self.searchBtn:getContentSize()
	self.searchBtn:setPosition(self.winSize.width - btnSize.width / 2, 60)

	if self.ipadLike then
		self.searchBtn:setScale(2.0)
		self.searchBtn:setPosition(self.winSize.width - btnSize.width, 105)
	end

	local rBtnSp1 = CCLoadSprite:call("createSprite", "search_icon.png")
	rBtnSp1:setScale(0.8)
	rBtnSp1:setPosition(self.searchBtn:getPosition())
	self.m_layerMapScene:addChild(rBtnSp1)

	if self.ipadLike then
		rBtnSp1:setScale(1.6)
	end
end

-- 设置可视区域
function NationalWarWorldMapView:setMapGroundView()
	local groundWidth = MAP_BLOCK_WIDTH * self.m_columns
	local groundHeight = MAP_BLOCK_HEIGHT * self.m_rows
	self.m_layerMap:setContentSize(CCSize(groundWidth, groundHeight))
	self.m_layerGround:setContentSize(CCSize(groundWidth, groundHeight))

	-- 设置空的地面
	self:setMapBlockBg()

	if self.m_viewPort == nil then
		self.m_viewPort = HFViewport:call("create")
		self.m_viewPort:call("setViewPortTarget", self.m_layerMap)
		self.m_viewPort:call("setWorldBound", cc.rect(0, 0, groundWidth, groundHeight))
		local maxZoomScale = 2
		local minZoomScale = 0.5
		if self.ipadLike then
			maxZoomScale = 4
			minZoomScale = 1
		end
		self.m_viewPort:call("setZoomLimitationMax", maxZoomScale)
		self.m_viewPort:call("setZoomLimitationMin", minZoomScale)
		self.m_viewPort:call("setCurZoomScale", minZoomScale)
		self.m_viewPort:call("applyZoom", minZoomScale)
		self:addChild(self.m_viewPort)
	else
		self.m_viewPort:call("setWorldBound", cc.rect(0, 0, groundWidth, groundHeight))
	end

	-- 中间点
	local centerPos = self:getMapCenterPosition()
	self.m_viewPort:call("updatePosition", centerPos, false, 1.0, true)
end

-- 设置地图背景图
function NationalWarWorldMapView:setMapBlockBg()
	self.m_layerMap:removeChildByTag(2019042315)
	local sprBgTemp = CCLoadSprite:call("createSprite", "national_war_world_map_bg.PNG")
	local scaleBg = 1
	local sizeGround = cc.size(sprBgTemp:getContentSize().width * scaleBg, sprBgTemp:getContentSize().height * scaleBg)
	local groundWidth = MAP_BLOCK_WIDTH * self.m_columns
	local groundHeight = MAP_BLOCK_HEIGHT * self.m_rows
	local widthNeedNum = groundWidth / sizeGround.width + 1 --宽度不足1块的多显示一块
	local heightNeedNum = groundHeight / sizeGround.height + 1

	for row = 0, heightNeedNum - 1 do
		for column = 0, widthNeedNum - 1 do
			local sprBg = CCLoadSprite:call("createSprite", "national_war_world_map_bg.PNG")
			sprBg:setAnchorPoint(ccp(0, 0))
			sprBg:setScale(scaleBg)
			sprBg:setTag(2019042315)
			sprBg:setPosition(ccp(column * sizeGround.width, row * sizeGround.height))
			self.m_layerMap:addChild(sprBg)
		end
	end
end

-- 获取地图的中心位置
function NationalWarWorldMapView:getMapCenterPosition()
	local groundWidth = MAP_BLOCK_WIDTH * self.m_columns
	local groundHeight = MAP_BLOCK_HEIGHT * self.m_rows
	local curZoomScale = self.m_viewPort:call("getCurZoomScale")
	local centerPos =
		ccp(
		self.winSize.width / 2 - groundWidth / 2 * self.m_layerGround:getScale() * curZoomScale,
		self.winSize.height / 2 - groundHeight / 2 * self.m_layerGround:getScale() * curZoomScale
	)
	return centerPos
end

function NationalWarWorldMapView:jumpToMapPosition(pt, isShowAni)
	local pos = self:getMapPosition(pt)
	self.m_viewPort:call("updatePosition", pos, isShowAni, 0.5, true)
	self:getLayerMapBlock(pos)
end

function NationalWarWorldMapView:getMapPosition(pt)
	local mapPos = ccp(0, 0)
	local tilePos = ccp((pt.x - 1 / 2) * MAP_BLOCK_WIDTH, (pt.y - 1 / 2) * MAP_BLOCK_HEIGHT)
	local curZoomScale = self.m_viewPort:call("getCurZoomScale")
	local mapPos =
		ccp(
		self.winSize.width / 2 - tilePos.x * self.m_layerGround:getScale() * curZoomScale,
		self.winSize.height / 2 - tilePos.y * self.m_layerGround:getScale() * curZoomScale
	)
	mapPos.x = math.min(0, mapPos.x)
	mapPos.x = math.max(self.winSize.width - MAP_BLOCK_WIDTH * self.m_columns, mapPos.x)
	mapPos.y = math.min(0, mapPos.y)
	mapPos.y = math.max(self.winSize.height - MAP_BLOCK_HEIGHT * self.m_rows, mapPos.y)
	return mapPos
end

-- 动态生成主城
function NationalWarWorldMapView:getLayerMapBlock(layerMapPos)
	local curZoomScale = self.m_viewPort:call("getCurZoomScale")
	local posInMap =
		ccp((self.winSize.width / 2 - layerMapPos.x) / curZoomScale, (self.winSize.height / 2 - layerMapPos.y) / curZoomScale)
	local posInMapLU = ccp(posInMap.x - self.winSize.width / 2, posInMap.y - self.winSize.height / 2)
	local posInMapRD = ccp(posInMap.x + self.winSize.width / 2, posInMap.y + self.winSize.height / 2)
	local minX = math.ceil(posInMapLU.x / MAP_BLOCK_WIDTH)
	local maxX = math.ceil(posInMapRD.x / MAP_BLOCK_WIDTH)
	local minY = math.ceil(posInMapLU.y / MAP_BLOCK_HEIGHT)
	local maxY = math.ceil(posInMapRD.y / MAP_BLOCK_HEIGHT)
	for x = minX, maxX do
		for y = minY, maxY do
			local nodeArea = self.m_layerGround:getChildByName("zoneArea_1_" .. x .. "_" .. y)
			if nodeArea ~= nil then
				nodeArea:createCountryTile()
			end
		end
	end
end

function NationalWarWorldMapView:onTouchBegan(x, y)
	self.touchPoint = ccp(x, y)
	return true
end

function NationalWarWorldMapView:onTouchEnded(x, y)
	self:getLayerMapBlock(ccp(self.m_layerMap:getPositionX(), self.m_layerMap:getPositionY()))

	if ccpDistance(self.touchPoint, ccp(x, y)) > 20 then
		return
	end

	if isTouchInside(self.returnBtn, x, y) then
		SoundController:call("playEffects", Music_Sfx_click_button)
		PopupViewController:call("goBackPopupView")
		return
	end

	if isTouchInside(self.ownBtn, x, y) and self.isDataBack then
		SoundController:call("playEffects", Music_Sfx_click_button)
		self:jumpToMapPosition(self.ownPt, true)
		return
	end

	if isTouchInside(self.searchBtn, x, y) and self.isDataBack then
		SoundController:call("playEffects", Music_Sfx_click_button)
		local view = Drequire("game.NationalWar.NationalWarMapSearchView"):create(self.nwCtl.serverList)
		PopupViewController:call("addPopupView", view)
		return
	end
end

function NationalWarWorldMapView:getStateText()
	local str = ""
	if self.m_state == NationalWarState.stateRest then
		str = _lang("4514073")
	elseif self.m_state == NationalWarState.stateDeclare then
		str = _lang("4514074")
	elseif self.m_state == NationalWarState.stateInCombat then
		str = _lang("4514076")
	elseif self.m_state == NationalWarState.stateSettlement then
		str = _lang("4514078")
	else
		str = _lang("4514073")
	end
	return str
end

-- 提前获取自己的点位置
function NationalWarWorldMapView:getOwnPt()
	for row = 1, self.m_rows do
		for column = 1, self.m_columns do
			local curFirstGroup = firstGroup[self.m_rows - row + 1][column]
			for serverIndex = 1, #self.nwCtl.serverList do
				local serverData = self.nwCtl.serverList[serverIndex]
				-- 服务器组ID从0开始，策划从1开始
				if
					tonumber(serverData.groupId) + 1 == curFirstGroup and
						tonumber(serverData.serverId) == self.m_myServerId
				 then
					-- 取自己王国所在区域
					self.ownPt = ccp(column, row)
					break
				end
			end
		end
	end
end

-- 取一级战区服务器数据
function NationalWarWorldMapView:getFirstGroupServerData(zoneParams, curFirstGroup)
	-- 一级战区服务器数据
	for serverIndex = 1, #self.nwCtl.serverList do
		local serverData = self.nwCtl.serverList[serverIndex]
		-- 服务器组ID从0开始，策划从1开始
		if tonumber(serverData.groupId) + 1 == curFirstGroup then
			table.insert(zoneParams.serverDataArr, #zoneParams.serverDataArr + 1, serverData)
			-- 取自己王国所在区域
			if tonumber(serverData.serverId) == self.m_myServerId then
				self.ownPt = ccp(zoneParams.x, zoneParams.y)
			end
		end
	end
	return zoneParams
end

-- 获取战区中心点的信息
function NationalWarWorldMapView:getGroupCenterDataByType(type, zoneParams, curGroup)
	if type == 1 then -- 一级战区
		-- 一级战区数据
		for firstIndex = 1, #self.nwCtl.dragonWorldList do
			local firstData = self.nwCtl.dragonWorldList[firstIndex]
			-- 一级战区ID从0开始，策划从1开始
			if tonumber(firstData.groupId) + 1 == curGroup then
				zoneParams.firstGroupData = firstData
			end
		end
	elseif type == 2 then -- 二级战区
		-- 二级战区数据
		for secondIndex = 1, #self.nwCtl.overlordList do
			local secondData = self.nwCtl.overlordList[secondIndex]
			-- 二级战区ID从0开始，策划从1开始
			if tonumber(secondData.groupId) + 1 == curGroup then
				zoneParams.secondGroupData = secondData
			end
		end
	else
	end
	return zoneParams
end

-- 创建空白战区，等服务器数据回来后更新
function NationalWarWorldMapView:createBlankWarZone()
	for row = 1, self.m_rows do
		for column = 1, self.m_columns do
			local zoneParams = {
				x = column,
				y = row,
				type = 1
			}
			self:createMapNodeByType(zoneParams)

			-- 二级战区
			if row % 2 == 0 and column % 2 == 0 then
				zoneParams.type = 2
				self:createMapNodeByType(zoneParams)
			end

			-- 中间战区，定在中心点
			if row == 5 and column == 5 then
				zoneParams.type = 3
				self:createMapNodeByType(zoneParams)
			end
		end
	end
	-- 定位到自己王国的战区
	self:jumpToMapPosition(self.ownPt, false)
end

-- 服务器返回数据后更新城堡信息
function NationalWarWorldMapView:updateWarZoneData()
	for row = 1, self.m_rows do
		for column = 1, self.m_columns do
			local zoneParams = {
				x = column,
				y = row,
				type = 1,
				serverDataArr = {},
				firstGroupData = {},
				secondGroupData = {},
				centerGroupData = {}
			}

			-- 锚点在(0,0)，坐标从(0,1)开始，转换下
			local curFirstGroup = firstGroup[self.m_rows - row + 1][column]
			local curSecondGroup = secondGroup[math.ceil((self.m_rows - row + 1) / 2)][math.ceil(column / 2)]

			zoneParams = self:getFirstGroupServerData(zoneParams, curFirstGroup)
			zoneParams = self:getGroupCenterDataByType(1, zoneParams, curFirstGroup)
			local nodeZone1 = self.m_layerGround:getChildByName("zoneArea_1_" .. zoneParams.x .. "_" .. zoneParams.y)
			if nodeZone1 ~= nil then
				nodeZone1:updateData(zoneParams)
			else
				nodeZone1 = self:createMapNodeByType(zoneParams)
				nodeZone1:updateData(zoneParams)
			end

			-- 二级战区数据
			if row % 2 == 0 and column % 2 == 0 then
				zoneParams.type = 2
				zoneParams = self:getGroupCenterDataByType(2, zoneParams, curSecondGroup)
				local nodeZone2 = self.m_layerGround:getChildByName("zoneArea_2_" .. zoneParams.x .. "_" .. zoneParams.y)
				if nodeZone2 ~= nil then
					nodeZone2:updateData(zoneParams)
				else
					nodeZone2 = self:createMapNodeByType(zoneParams)
					nodeZone2:updateData(zoneParams)
				end
			end

			-- 中间战区，定在中心点
			if row == 5 and column == 5 then
				zoneParams.type = 3
				zoneParams.centerGroupData = self.nwCtl.emperor
				local nodeZone3 = self.m_layerGround:getChildByName("zoneArea_3_" .. zoneParams.x .. "_" .. zoneParams.y)
				if nodeZone3 ~= nil then
					nodeZone3:updateData(zoneParams)
				else
					nodeZone3 = self:createMapNodeByType(zoneParams)
					nodeZone3:updateData(zoneParams)
				end
			end
		end
	end

	-- 定位到自己王国的战区
	self:jumpToMapPosition(self.ownPt, false)
end

function NationalWarWorldMapView:createMapNodeByType(params)
	local zoneNode = nil
	local zonePos = ccp((params.x - 1) * MAP_BLOCK_WIDTH, (params.y - 1) * MAP_BLOCK_HEIGHT)
	if (1 == params.type) then
		zoneNode = Drequire("game.NationalWar.NationalWarZoneArea"):create(params)
		zoneNode:setAnchorPoint(ccp(0, 0))
		zoneNode:setPosition(zonePos)
		zoneNode:setName("zoneArea_" .. params.type .. "_" .. params.x .. "_" .. params.y)
		self.m_layerGround:addChild(zoneNode, 2)
	else
		zoneNode = Drequire("game.NationalWar.NationalWarZoneLinkNode"):create(params)
		zoneNode:setAnchorPoint(ccp(0.5, 0.5))
		zoneNode:setPosition(zonePos)
		zoneNode:setName("zoneArea_" .. params.type .. "_" .. params.x .. "_" .. params.y)
		self.m_layerGround:addChild(zoneNode, 1)
	end
	if self.ipadLike then
		zoneNode:setScale(2)
	end
	return zoneNode
end

function NationalWarWorldMapView:updateView(params)
	self.isDataBack = true
	self:updateWarZoneData()
	self:showOpenAni()
end

function NationalWarWorldMapView:showOpenAni()
	local delayTime1 = cc.DelayTime:create(0.2)
	local scaleTo = cc.ScaleTo:create(0.5, 1.0)
	self.m_viewPort:call("setCurZoomScale", 1)
	local pos = self:getMapPosition(self.ownPt)
	local moveTo = cc.MoveTo:create(0.5, pos)
	local spawn = cc.Spawn:create(scaleTo, moveTo)
	local seq = cc.Sequence:create(delayTime1, spawn)
	self.m_layerMap:runAction(seq)
end

return NationalWarWorldMapView
