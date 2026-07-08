local VoidBattlefieldWorldMapView = class("VoidBattlefieldWorldMapView",
	function()
		return PopupBaseView:create()
	end
)

local MAP_BLOCK_WIDTH = 300 -- 地图块的宽度
local MAP_BLOCK_HEIGHT = 300 -- 地图块的高度

-- 虚空战场整个战场状态（四个）
local VoidBattleWarState = {
    stateRest = 1,
    stateDeclare = 2,
	stateInCombat = 3,
	stateSettlement = 4,
}

function VoidBattlefieldWorldMapView:create(params)
	local view = VoidBattlefieldWorldMapView.new()
	if view:initView(params) then
		return view
	end
end

function VoidBattlefieldWorldMapView:initView(params)
	if self:init(true, 0) == false then
		return false
	end

	if DynamicResourceController2:call("checkDynamicResource", "VoidBattleField_face") == false then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		return false
	end

	-- 打开类型，1:大地图tile进入，2:宣战进入，3：虚空之门进入
	self.openType = params

	self:setIsHDPanel(true)
	self:call("setOriginScale", true)
	self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
	self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)

	local winSize = cc.Director:sharedDirector():getIFWinSize()
	self:setContentSize(winSize)

	CCLoadSprite:call("doResourceByWorldIndex", 2, true)
	CCLoadSprite:call("doResourceByCommonIndex", 10 , true)
	CCLoadSprite:call("loadDynamicResourceByName", "VoidBattleField_face")
	CCLoadSprite:call("loadDynamicResourceByName", "allianceMark_icons_face")

	self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()
	if self.ipadLike then
		MAP_BLOCK_WIDTH = 600
		MAP_BLOCK_HEIGHT = 600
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
	self.m_layerMapScene:setPosition(winSize.width / 2, winSize.height / 2)
	self.m_layerMapScene:setContentSize(CCSize(winSize.width, winSize.height))
	self:addChild(self.m_layerMapScene)
	self:reorderChild(self.m_layerMapScene, 1)

	self.isDataBack = false
	-- 预设一个宽和高
	self.m_rows = 15
	self.m_columns = 15
	self.ownPt = cc.p(0,0) -- 自己王国的点
	self:setMapGroundView()
	self:addHeadInfo()
	self:addLeftDownBtns()
	self:sendCmdGetData()

	-- --HFViewPort setZoomLimitationMin和setZoomLimitationMax一样的时候缩放有问题,因为有个弹性缩放
	-- if self.ipadLike then
	-- 	self.viewPort:call("setAllowZoom", false)
	-- 	self.m_layerMap:setScale(0.5)
	-- else
	-- 	local scaleTo = cc.ScaleTo:create(0.2, 0.5)
	-- 	self.m_layerMap:runAction(scaleTo)
	-- end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(true)

	registerNodeEventHandler(self)

	self:setTag(HFVIEWPORT_VIEW_TAG)

	return true
end

function VoidBattlefieldWorldMapView:sendCmdGetData()
	GameController:call("getInstance"):call("showWaitInterface")
    local cmd = Drequire("game.command.VoidBattlefieldMapInfoCmd"):create(
    function (tbl) -- success
        self:getDataSuccess(tbl)
    end,
    function() -- fail
        self:getDataFail()
    end )
    cmd:sendAndRelease()
end

function VoidBattlefieldWorldMapView:getDataSuccess(tbl)
	GameController:call("getInstance"):call("removeWaitInterface")
	dump(tbl, "VoidBattlefieldMapInfoCmdSuccess", 10)
	self:updateMapCountryInfo(tbl)
	self.isDataBack = true
end

function VoidBattlefieldWorldMapView:getDataFail()
	GameController:call("getInstance"):call("removeWaitInterface")
	dump(tbl, "VoidBattlefieldMapInfoCmdFail", 10)
end

function VoidBattlefieldWorldMapView:update()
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
		self.timeInfo:setString(_lang_2("4514072", self:getStateText(), format_time((leftTime)/1000)))
	end
end

function VoidBattlefieldWorldMapView:scheduleUpdate()
    local function updatefunc(dt) self:update(dt) end 
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function VoidBattlefieldWorldMapView:unscheduleUpdate()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function VoidBattlefieldWorldMapView:onEnter( ... )
	UIComponent:call("showPopupView", 5)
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

function VoidBattlefieldWorldMapView:onExit( ... )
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

function VoidBattlefieldWorldMapView:onTouchBegan(x, y)
	self.touchPoint = ccp(x, y)

	if isTouchInside(self.returnBtn, x, y) then
		return true
	end

	if isTouchInside(self.ownBtn, x, y) then
		return true
	end

	return false
end

function VoidBattlefieldWorldMapView:onTouchEnded(x, y)
	if ccpDistance(self.touchPoint, ccp(x, y)) > 20 then return end

	if isTouchInside(self.returnBtn, x, y) then
		SoundController:call("playEffects", Music_Sfx_click_button)
		PopupViewController:call("goBackPopupView")
		-- 宣战进入时，返回退出到宣战列表
		if self.openType == 2 then
			local view = Drequire("game.VoidBattlefield.VoidBattlefieldDeclareWarView"):create()
			PopupViewController:call("addPopupInView", view)
		elseif self.openType == 3 then
			local view = Drequire("game.VoidBattlefield.VoidBattlefieldMainView"):create()
			PopupViewController:call("addPopupInView", view)
		else 
		end
		return
	end

	if isTouchInside(self.ownBtn, x, y) and self.isDataBack then
		SoundController:call("playEffects", Music_Sfx_click_button)
		self:jumpToMapPosition(self.ownPt)
		return
	end
end

function VoidBattlefieldWorldMapView:addHeadInfo()
	local winSize = cc.Director:sharedDirector():getIFWinSize()
	local pos1 = ccp(winSize.width / 2, winSize.height - 40)
	if self.ipadLike then
		pos1 = ccp(winSize.width / 2, winSize.height - 80)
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
	title:setString(_lang("4514002"))
	self:addChild(title)

	local pos2Offset = -80
	local sp5Scalex = 4
	if self.ipadLike then
		pos2Offset = -100
		sp5Scalex = 8
	end

	local pos2 = cc.p(pos1.x, pos1.y + pos2Offset)
	local sp5 = CCLoadSprite:call("createSprite", "frame_02png.png")
	sp5:setScaleX(sp5Scalex)
	sp5:setScaleY(1.6)
	self:addChild(sp5)
	sp5:setPosition(pos2)
	
	self.timeInfo = cc.Label:create()
	self.timeInfo:setPosition(pos2)
	self.timeInfo:setSystemFontSize(20)
	-- self.timeInfo:setColor(cc.c3b(220, 180, 90))
	self.timeInfo:setDimensions(winSize.width -100, 0)
	self:addChild(self.timeInfo)

	if self.ipadLike then
		title:setSystemFontSize(48)
		self.timeInfo:setSystemFontSize(40)
	else
		sp1:setScale(0.45)
		sp2:setScale(0.45)
		sp3:setScale(0.45)
		sp4:setScale(0.45)
	end
end

function VoidBattlefieldWorldMapView:addLeftDownBtns()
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

	local btnSp2 = CCLoadSprite:call("createSprite", "xkmap_self.png")
	btnSp2:setPosition(self.ownBtn:getPosition())
	self.m_layerMapScene:addChild(btnSp2)

	if self.ipadLike then
		btnSp2:setScale(2.0)
	end
end

-- 设置可视区域
function VoidBattlefieldWorldMapView:setMapGroundView()
	local groundWidth = MAP_BLOCK_WIDTH * self.m_columns 
    local groundHeight = MAP_BLOCK_WIDTH * self.m_rows 
    self.m_layerMap:setContentSize(CCSize(groundWidth, groundHeight))
	self.m_layerGround:setContentSize(CCSize(groundWidth, groundHeight))

    -- 设置空的地面
    self:setMapBlockBg()
	
	-- 中间点
	local centerPos = self:getMapCenterPosition()
	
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
		self:addChild(self.m_viewPort)
	else 
		self.m_viewPort:call("setWorldBound", cc.rect(0, 0, groundWidth, groundHeight))
	end
	
    self.m_viewPort:call("updatePosition", centerPos, false, 1.0, true)
end

-- 设置地图背景图
function VoidBattlefieldWorldMapView:setMapBlockBg()
	self.m_layerMap:removeChildByTag(20190114)
	local sprBgTemp = CCLoadSprite:call("createSprite", "void_map_bg.jpg")
    local scaleBg = 1
    local sizeGround = cc.size(sprBgTemp:getContentSize().width*scaleBg, sprBgTemp:getContentSize().height*scaleBg)
    local groundWidth = MAP_BLOCK_WIDTH * self.m_columns
    local groundHeight = MAP_BLOCK_WIDTH * self.m_rows
    local widthNeedNum = groundWidth/sizeGround.width + 1 --宽度不足1块的多显示一块
	local heightNeedNum = groundHeight/sizeGround.height + 1
	
	for row = 0, heightNeedNum-1 do 
		for column = 0, widthNeedNum-1 do
			local sprBg = CCLoadSprite:call("createSprite", "void_map_bg.jpg")
            sprBg:setAnchorPoint(ccp(0,0))
			sprBg:setScale(scaleBg)
			sprBg:setTag(20190114)
            sprBg:setPosition(ccp(column*sizeGround.width, row*sizeGround.height))
            self.m_layerMap:addChild(sprBg)
		end
	end
end

-- 获取地图的中心点
function VoidBattlefieldWorldMapView:getMapCenterPosition()
    local groundWidth = MAP_BLOCK_WIDTH * self.m_columns
	local groundHeight = MAP_BLOCK_WIDTH * self.m_rows
	local winSize = cc.Director:sharedDirector():getIFWinSize()
    local centerPos = ccp(winSize.width/2-groundWidth/2*self.m_layerGround:getScale(), winSize.height/2-groundHeight/2*self.m_layerGround:getScale())
    return centerPos
end

function VoidBattlefieldWorldMapView:jumpToMapPosition(pt)
	local ccpOffser = cc.p(0,0)
	if self.m_allCountryInfo then
		for idx = 1 , #self.m_allCountryInfo do 
			local tblCountryInfo = self.m_allCountryInfo[idx]
			local x = tonumber(tblCountryInfo.x)
			local y = tonumber(tblCountryInfo.y)
			if pt.x == x and pt.y == y then
				ccpOffset = self:getCountryOffset(idx) -- 获取偏移量
			end
		end
	end
	
	local winSize = cc.Director:sharedDirector():getIFWinSize()
    -- 锚点在左下角
    local tilePos = ccp((pt.x + (self.m_columns-1)/2) * MAP_BLOCK_WIDTH, (pt.y + (self.m_rows-1)/2) * MAP_BLOCK_HEIGHT)
	tilePos = ccpAdd(tilePos, ccpOffset)
	local curZoomScale = self.m_viewPort:call("getCurZoomScale")
	local pos = ccp(winSize.width/2 - tilePos.x * self.m_layerGround:getScale() * curZoomScale, winSize.height/2 - tilePos.y * self.m_layerGround:getScale() * curZoomScale)
	self.m_viewPort:call("updatePosition", pos, true, 0.5, true)
end

function VoidBattlefieldWorldMapView:getStateText() 
	local str = ""
    if self.m_state == VoidBattleWarState.stateRest then
        str = _lang("4514073") 
    elseif self.m_state == VoidBattleWarState.stateDeclare then
        str = _lang("4514074") 
    elseif self.m_state == VoidBattleWarState.stateInCombat then  
        str = _lang("4514076") 
	elseif self.m_state == VoidBattleWarState.stateSettlement then  
        str = _lang("4514078") 
    else
        str = _lang("4514073") 
    end 
	return str
end

-- 创建国家节点及国家间的路线
function VoidBattlefieldWorldMapView:updateMapCountryInfo(tbl)

	dump(tbl, "tblccccccc", 10)
	if tbl.state and tbl.state.state and tbl.state.endTime then
		self.m_state = tonumber(tbl.state.state)
		self.m_endTime = tonumber(tbl.state.endTime)
		self:update(0)
	end
	
	local group = tbl.group
	local data = group[1]
	self.m_layerGround:removeAllChildren(true)
	
	-- 重设地图块大小
	local grid = tonumber(data.grid) 
	if grid~=nil and grid >0 then
		self.m_columns = (grid + 2) * 2
		self.m_rows = (grid + 2) * 2
		self:setMapGroundView()
	end

	self.m_allCountryInfo = data.map
	for idx = 1 , #self.m_allCountryInfo do 
		local tblCountryInfo = self.m_allCountryInfo[idx]
		local x = tonumber(tblCountryInfo.x)
		local y = tonumber(tblCountryInfo.y)
		self:getCurCountryMarchRouteInfo(tblCountryInfo)
		-- dump(tblCountryInfo, "tblCountryInfo", 10)

		if tonumber(tblCountryInfo.kingdomid) == GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId") then
			self.ownPt.x = x
			self.ownPt.y = y
		end

		for row = 1-self.m_rows, self.m_rows - 1 do
			for column = 1-self.m_columns, self.m_columns - 1 do
				if y == row + 1 and x == column + 1 then -- 下发的数值是有正有负
					local tilePos = ccp((column + math.ceil(self.m_columns/2)) *MAP_BLOCK_WIDTH, (row + math.ceil(self.m_rows/2))*MAP_BLOCK_HEIGHT)
					local params = {
						countryInfo = tblCountryInfo,
						countryStatus = 0,
						countryGrid = grid,
						warState = self.m_state
					}
					local tile = Drequire("game.VoidBattlefield.VoidBattlefieldCountryTile"):create(params)
					tile:setAnchorPoint(ccp(0, 0))
					local scaleX = MAP_BLOCK_WIDTH*1.0/tile:getContentSize().width
					local scaleY = MAP_BLOCK_HEIGHT*1.0/tile:getContentSize().height
					-- 注意再城池tile增加到地图之前调用，用以提前生成路线
					self:setMarchRoute(tblCountryInfo, tilePos, idx - 1, scaleX, scaleY)
					tile:setScaleX(scaleX)
					tile:setScaleY(scaleY)
					tile:setPosition(tilePos)
					self.m_layerGround:addChild(tile, 1)
					self:setCountryOffset(tile, idx - 1)
				end
			end
		end
	end
	-- 默认跳转到自己王国的点
	self:jumpToMapPosition(self.ownPt)
end

function VoidBattlefieldWorldMapView:getCurCountryMarchRouteInfo(tblCurCountryInfo)
	if self.m_allCountryInfo == nil or tblCurCountryInfo == nil then
		return
	end
    
    local curPosX = tonumber(tblCurCountryInfo.x)
    local curPosY = tonumber(tblCurCountryInfo.y)
    local curSid = tblCurCountryInfo.server_id
	local curBelongSid = tblCurCountryInfo.belong
	tblCurCountryInfo["up_idx"] = -1
	tblCurCountryInfo["right_idx"] = -1

	for idx = 0, #self.m_allCountryInfo - 1 do
		local tblTemp = self.m_allCountryInfo[idx +1]
		local tempPosX = tonumber(tblTemp.x)
        local tempPosY = tonumber(tblTemp.y)
        local tempSid = tblTemp.server_id
		local tempBelongSid = tblTemp.belong
		if curPosX == tempPosX and curPosY == tempPosY then -- 自己不和自己作比较
            -- continue
		else 
			local isExistRoad = false
			if curPosX == tempPosX then
				if curPosY+1 == tempPosY then --上方存在相邻城池，保存在链表中的索引，用以显示上侧线路计算上方城池的偏移
					tblCurCountryInfo["up_idx"] = idx
					isExistRoad = true
				end
			elseif curPosY == tempPosY then
				if curPosX+1 == tempPosX then--右方存在相邻城池，保存在链表中的索引，用以显示右侧线路计算右方城池的偏移
					tblCurCountryInfo["right_idx"] = idx
					isExistRoad = true
				end
			else 

			end
		end
	end   
end

function VoidBattlefieldWorldMapView:setMarchRoute(tblCountryInfo, tilePos, curCountryIdx, tileScaleX, tileScaleY)
	if tblCountryInfo == nil then
		return
	end
    
    -- 上面城池信息在链表中的位置索引
    local upCountryIdx = tblCountryInfo.up_idx
    -- 右面城池信息在链表中的位置索引
    local rightCountryIdx = tblCountryInfo.right_idx
    
    local curCountryPosOffset = self:getCountryOffset(curCountryIdx)
    
    -- 上方路线
    if upCountryIdx >= 0 then
        local upCountryPosOffset = self:getCountryOffset(upCountryIdx)
        
        -- 当地城池中间的位置
        local pos = ccp(tilePos.x+MAP_BLOCK_WIDTH/2+curCountryPosOffset.x*tileScaleX, tilePos.y+MAP_BLOCK_HEIGHT*0.5+curCountryPosOffset.y*tileScaleY)
        
        -- 上方城市中间的的位置
        local upCountryPos = ccpAdd(ccp(tilePos.x+MAP_BLOCK_WIDTH*0.5, tilePos.y+MAP_BLOCK_HEIGHT*(1+0.5)), ccp(upCountryPosOffset.x*tileScaleX,upCountryPosOffset.y*tileScaleY))
        
        self:createMarchRoute(pos, upCountryPos, 0.0, curCountryIdx)
	end
    
    -- 右侧路线
    if rightCountryIdx >= 0 then
		local rightCountryPosOffset = self:getCountryOffset(rightCountryIdx)
		
        -- 当地城池中间的位置
        local pos = ccp(tilePos.x+MAP_BLOCK_WIDTH/2+curCountryPosOffset.x*tileScaleX, tilePos.y+MAP_BLOCK_HEIGHT*0.5+curCountryPosOffset.y*tileScaleY)
        
        -- 右方城市中间的位置
        local rightCountryPos = ccpAdd(ccp(tilePos.x+MAP_BLOCK_WIDTH*(1+0.5), tilePos.y+MAP_BLOCK_HEIGHT*0.5), ccp(rightCountryPosOffset.x*tileScaleX,rightCountryPosOffset.y*tileScaleY))
        
        self:createMarchRoute(pos, rightCountryPos, 90.0, curCountryIdx)
	end
end

function VoidBattlefieldWorldMapView:createMarchRoute(startPos, endPos, rotation, curCountryIdx)
    local marchRouteIdx = (curCountryIdx%9)+1 + 9 -- 共9种路线，索引10~18
	local marchRouteName = string.format( "pathNew_%d.png", marchRouteIdx)
	local spr9MarchRoute = CCLoadSprite:call("createScale9Sprite", marchRouteName)
    spr9MarchRoute:ignoreAnchorPointForPosition(false)
    spr9MarchRoute:setAnchorPoint(ccp(0.5,0))
    spr9MarchRoute:setScale(0.5)
    spr9MarchRoute:setRotation(rotation)
    spr9MarchRoute:setPosition(startPos)
    
    local distance = ccpDistance(startPos, endPos)
    -- 长度拉长时通过设置尺寸处理，缩短时通过缩放处理，防止变形
    if distance < spr9MarchRoute:getPreferredSize().height then
        spr9MarchRoute:setScaleY(distance/spr9MarchRoute:getPreferredSize().height)
    else
        local marchRouteHeight = distance/spr9MarchRoute:getScale()
        spr9MarchRoute:setPreferredSize(CCSize(spr9MarchRoute:getPreferredSize().width, marchRouteHeight))
	end
    self.m_layerGround:addChild(spr9MarchRoute)
    
    local vectorX = endPos.x - startPos.x
    local vectorY = endPos.y - startPos.y
    local angle = self:caculateRotation(vectorX, vectorY)
    spr9MarchRoute:setRotation(angle)
end

-- 计算向量(x, y)与(0, 1)之间的夹角，返回值的范围[0, 360)
function VoidBattlefieldWorldMapView:caculateRotation(x, y)
    local EPSINON = 0.000001
    local angle = 0.0
    if x >= -EPSINON and x <= EPSINON and y >= -EPSINON and y <= EPSINON then --同一坐标
        angle = 0.0
    elseif x >= -EPSINON and x <= EPSINON and y >= 0.0 then --正上
        angle = 0.0
    elseif x >= -EPSINON and x <= EPSINON and y < 0.0 then --正下
        angle = 180
    elseif x > 0.0 and y >= -EPSINON and y <= EPSINON then --正右
        angle = 90
    elseif x < 0.0 and y >= -EPSINON and y <= EPSINON then --正左
		angle = 270
    elseif x > 0.0 then --右侧夹角
        angle = (math.acos(y / math.sqrt((math.pow(x, 2) + math.pow(y, 2)))) / math.pi) * 180
    else --左侧夹角
        angle = 360 - (math.acos(y / math.sqrt((math.pow(x, 2) + math.pow(y, 2)))) / math.pi) * 180
	end
    return angle
end

--设置城市在板块内的偏移（根据不同的索引做不同的偏移，以保证城池位置的相对随机性）
function VoidBattlefieldWorldMapView:setCountryOffset(tile, idx)
	if tile ~= nil then 
		local ccpOffset = self:getCountryOffset(idx)
		tile:setCountryOffset(ccpOffset)
	end
end

function VoidBattlefieldWorldMapView:getCountryOffset(posIdx)
	local posOffset = CCPointZero
	local numOffset = 15
    
    if 0 == posIdx%10 then
        -- 左上移动
        posOffset = ccp(-numOffset, numOffset)
    elseif 0 == posIdx%9 then
        -- 左侧移动
        posOffset = ccp(-numOffset, 0)
    elseif 0 == posIdx%8 then
        -- 左下移动
        posOffset = ccp(-numOffset, -numOffset)
    elseif 0 == posIdx%7 then
        -- 右上移动
        posOffset = ccp(numOffset, numOffset)
    elseif 0 == posIdx%6 then
        -- 向上移动
        posOffset = ccp(0, numOffset)
    elseif 0 == posIdx%5 then
        -- 右侧移动
        posOffset = ccp(numOffset, 0)
    elseif 0 == posIdx%4 then
        -- 右下移动
        posOffset = ccp(numOffset, -numOffset)
    elseif 0 == posIdx%3 then
        -- 向下移动
        posOffset = ccp(0, -numOffset)
	else 
		-- 默认值
		posOffset = ccp(0, 0)
	end
    return posOffset
end

return VoidBattlefieldWorldMapView