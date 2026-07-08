local CiviMiracleFunctionView = class("CiviMiracleFunctionView",
	function()
		return PopupBaseView:create()
	end
)

SACRIFICE_SHOW = 1
ALLIANCE_STAR_SHOW = 2
SOLO_STAR_SHOW = 3
STAR_SKILL_SHOW = 4

local ORIGIN_SCALE = 1.0
local MAX_SCALE = 1.1

local BgMoveUnit = 2
local StMoveUnit = 10
local BgStFactor = StMoveUnit / BgMoveUnit
local BgMoveLimit = 64

function CiviMiracleFunctionView:create(index)
	local view = CiviMiracleFunctionView.new()
	if view:initView(index) then
		return view
	end
end

function CiviMiracleFunctionView:initView(index)
	if not self:init(true, 0) then return false end	

	self:setIsHDPanel(true)
	
	if CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracleStar_face") == false then
		-- E100091=领主大人，资源下载中，请稍后尝试操作。
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		return false
	end

	local isPad = CCCommonUtilsForLua:isIosAndroidPad()

	local proxy = cc.CCBProxy:create()
	local ccbiURL = "CiviMiracleFunctionView.ccbi"
	if isPad then
		self.nodeccb = CCBReaderLoad(ccbiURL, proxy, self, nil, cc.size(640, 852))
	else
		self.nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
	end
	self:addChild(self.nodeccb)

	local size = self.nodeccb:getContentSize()
	self:setContentSize(size)

	if isPad then self:setScale(2.4) end

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self.nodeccb:registerScriptHandler(onNodeEvent)

	self.civiManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
	--总布局
	self.m_titleTxt:setString(getLang("250000"))
	self.m_sacrificeBtnTxt:setString(getLang("250024"))
	self.m_alliAstronomyBtnTxt:setString(getLang("250051"))
	self.m_soloAstronomyBtnTxt:setString(getLang("250050"))
	self.m_skillBtnTxt:setString(getLang("250052"))
	-- local btnSize = self.m_listNode:getContentSize()
	-- local swallowBtn = cc.ControlButton:create("", "Helvetica", 22)
	-- swallowBtn:setPreferredSize(btnSize)
	-- swallowBtn:setAnchorPoint(ccp(0, 0))
	-- swallowBtn:setPosition(0, 0)
	-- self.m_listNode:addChild(swallowBtn)

	index = index or ALLIANCE_STAR_SHOW
	if index == SACRIFICE_SHOW then
		self:setSacrificeNode()
	elseif index == ALLIANCE_STAR_SHOW then
		self:setStarNode(ALLIANCE_STAR_TYPE)
	elseif index == SOLO_STAR_SHOW then
		self:setStarNode(SOLO_STAR_TYPE)
	else
		self:setSkillNode()
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self:setTag(HFVIEWPORT_VIEW_TAG)
	
	self:call("setSwallowsTouches", true)
	self:call("setViewSwallowTouch", false)
	self:setTouchEnabled(true)
	
	return true
end

function CiviMiracleFunctionView:setSacrificeNode()
	if self.civiManager.isSacrificeLock() then
		if self.starNode and self.starNode:isVisible() then self.starNode:showHand() end
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("250075"), 3, -888)
		return
	end

	--献祭
	if self.starNode then
		self.starNode:getBottomNode():setQijishiNodeState(true)
	end

	self:hideAllNode()
	self:showSelectSp(self.m_sacrificeBtn)
	self.m_bgNode:removeAllChildren()
	self.m_infoBtn:setVisible(false)
	if CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracleStar_face") then
		local bg = CCLoadSprite:createSprite("CiviMiracleSacrificeBg.png")
		local bgSize = self.m_bgNode:getContentSize()
		bg:setAnchorPoint(ccp(0.5, 1))
		self.m_bgNode:addChild(bg)
		local isPad = CCCommonUtilsForLua:isIosAndroidPad()
		if isPad then 
			bg:setPosition(bgSize.width / 2, bgSize.height + 168)
		else
			bg:setPosition(bgSize.width / 2, bgSize.height)
		end
	end

	if self.sacrificeNode then
		self.sacrificeNode:setVisible(true)
		self.sacrificeNode:refreshBase()
	else
		local viewSize = self:getContentSize()
		self.sacrificeNode = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleSacrificeNode"):create(viewSize)
		self.m_listNode:addChild(self.sacrificeNode)
	end
	self:call("setModelLayerDisplay", true)
end

function CiviMiracleFunctionView:setStarNode(starType)
	if CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracleStar_face") == false then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		return
	end

	if starType == SOLO_STAR_TYPE then
		if self.civiManager.isSoloStarMapLock() then
			if self.starNode and self.starNode:isVisible() then self.starNode:showHand() end
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("250076"), 3, -888)
			return
		end
	end

	self:hideAllNode()
	self.m_bgNode:removeAllChildren()

	if starType == ALLIANCE_STAR_TYPE then
		self.m_infoBtn:setVisible(true)
		self:showSelectSp(self.m_alliAstronomyBtn)
	else
		self.m_infoBtn:setVisible(false)
		self:showSelectSp(self.m_soloAstronomyBtn)
	end

	if CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracleStar_face") then
		self.starBg = CCLoadSprite:createSprite("BG_star_wallpaper.png")
		local bgSize = self.m_bgNode:getContentSize()
		local winSize = cc.Director:getInstance():getIFWinSize()
		local sBgSize = self.starBg:getContentSize()
		local sx = winSize.width / sBgSize.width
		local sy = winSize.height / sBgSize.height
		local scale = sx > sy and sx or sy
		if getIsLowView() then
			scale = scale * DESIGN_VIEW_MIN_HEIGHT / winSize.height
		end
		self.starBg:setScale(scale)
		self.starBg:setPosition(bgSize.width / 2, bgSize.height / 2)
		self.m_bgNode:addChild(self.starBg)
		self.moveCountX = 0
		self.moveCountY = 0
	end

	if self.starNode then
		self.starNode:setVisible(true)
		self.starNode:setType(starType)
		self.viewPort:call("setMovable", true)
	else
		self.starNode = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleStarNode"):create(starType)
		self.m_listNode:addChild(self.starNode)

		local bottomNode = Drequire("game.allianceTerritory.civiMiracle.StarBelowNode"):create(self.starType)
		self.starNode:setBottomNode(bottomNode)
		self.m_listNode:addChild(bottomNode)

		self.viewPort = HFViewport:call("create")
		self.viewPort:call("setViewPortTarget", self.starNode)
		self.m_listNode:addChild(self.viewPort)

		if CCCommonUtilsForLua:isIosAndroidPad() then
			local size = self.starNode:getContentSize()
			self.starNode:setContentSize(cc.size(size.width * 2.4, size.height * 2.4))
			self.viewPort:call("setAllowZoom", false)
		end
	end

	-- 联盟+个人星盘
	if self.starNode then
		self.starNode:getBottomNode():setQijishiNodeState(true)
	end

	self:relocateStar()
	self.starNode:showSelect()
	self.starNode:setMiracleNodeVisible(true)
	self:call("setModelLayerDisplay", false)
end

function CiviMiracleFunctionView:relocateStar( )
	local viewSize = self.m_listNode:getContentSize()
	local size = self.starNode:getContentSize()
	local scalex = viewSize.width / size.width
	local scaley = viewSize.height / size.height

	local minScale = scalex > scaley and scaley or scalex 
	
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.starNode:setScale(minScale + 0.5)
	else
		self.starNode:setScale(ORIGIN_SCALE)
	end

	self.viewPort:call("setZoomLimitationMin", minScale)
	self.viewPort:call("setZoomLimitationMax", MAX_SCALE)


	local reverse = minScale > 0 and (1 / minScale) or minScale
	self.viewPort:call("setWorldBound", cc.rect(-size.width / 2 * reverse, -size.height / 2 * reverse, size.width * reverse, size.height * reverse))
	self.starNode:setPosition(viewSize.width / 2, viewSize.height / 2)
end

function CiviMiracleFunctionView:setSkillNode()
	if self.civiManager.isMiracleSkillLock() then
		if self.starNode and self.starNode:isVisible() then self.starNode:showHand() end
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("250077"), 3, -888)
		return
	end

	--奇迹技能
	if self.starNode then
		self.starNode:getBottomNode():setQijishiNodeState(false)
	end
	
	self:hideAllNode()
	self:showSelectSp(self.m_skillBtn)
	self.m_bgNode:removeAllChildren()
	self.m_infoBtn:setVisible(false)

	if self.skillScroll then
		self.skillScroll:setVisible(true)
		self.skillNode:reqDataFromServer()
		self.skillNode:refreshSkills()
	else
		self.skillNode = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleSkillNode"):create()

		local size = self.skillNode:getContentSize()
		self.skillScroll = cc.ScrollView:create()
		local viewSize = self.m_listNode:getContentSize()
	    self.skillScroll:setViewSize(viewSize)
	    self.skillScroll:ignoreAnchorPointForPosition(true)
	    self.skillScroll:setDirection(1)
	    self.skillScroll:setBounceable(true)
	    self.skillScroll:setClippingToBounds(true)
	    self.skillScroll:setContentSize(size)
	    self.skillScroll:setContentOffset(ccp(0, viewSize.height - size.height))
	    self.skillScroll:setDelegate()
	  	self.skillScroll:addChild(self.skillNode)

	  	if viewSize.height > size.height then
	  		self.skillScroll:setTouchEnabled(false)
	  	end

		self.m_listNode:addChild(self.skillScroll)
	end
	self:call("setModelLayerDisplay", true)
end

function CiviMiracleFunctionView:hideAllNode()
	if self.sacrificeNode then
		self.sacrificeNode:setVisible(false)
	end

	if self.starNode then
		self.starNode:setVisible(false)
		self.starNode:hideLineAndBottom()
		self.viewPort:call("setMovable", false)
	end

	if self.skillScroll then
		self.skillScroll:setVisible(false)
	end
end

function CiviMiracleFunctionView:showStarMap(param)
	if param then
		local starId = param:valueForKey("starId"):getCString()
		local starType = param:valueForKey("starType"):intValue()
		self:setStarNode(starType)
		self.starNode:popupStar(starId)
	end
end

--陀螺仪回调
function CiviMiracleFunctionView:accelerometer(event, x, y, z, timestamp)
	local ISetting_Gyroscope = cc.UserDefault:getInstance():getBoolForKey("ISetting_Gyroscope", false)
	if ISetting_Gyroscope == false then return end

	if self.starNode and self.starBg and self.starNode:isVisible() then
		local bgdx = x * BgMoveUnit
		local bgdy = y * BgMoveUnit
		local stdx = x * StMoveUnit
		local stdy = y * StMoveUnit

		Dprint("self.moveCountX, self.moveCountY", self.moveCountX, self.moveCountY)

		if self.moveCountX + bgdx > BgMoveLimit then
			bgdx = BgMoveLimit - self.moveCountX
			stdx = bgdx * BgStFactor
		end

		if self.moveCountX + bgdx < -BgMoveLimit then
			bgdx = -BgMoveLimit - self.moveCountX
			stdx = bgdx * BgStFactor
		end

		self.moveCountX = self.moveCountX + bgdx

		local x = self.starBg:getPositionX()
		self.starBg:setPositionX(x + bgdx)

		local x = self.starNode:getPositionX()
		self.starNode:setPositionX(x + stdx)

		if self.moveCountY + bgdy > BgMoveLimit then
			bgdy = BgMoveLimit - self.moveCountY
			stdy = bgdy * BgStFactor
		end

		if self.moveCountY + bgdy < -BgMoveLimit then
			bgdy = -BgMoveLimit - self.moveCountY
			stdy = bgdy * BgStFactor
		end
		
		self.moveCountY = self.moveCountY + bgdy

		local y = self.starBg:getPositionY()
		self.starBg:setPositionY(y + bgdy)

		local y = self.starNode:getPositionY()
		self.starNode:setPositionY(y + stdy)
	end
end

function CiviMiracleFunctionView:onEnter( ... )
	UIComponent:call("showPopupView", 1)
	local function callback1(param) self:showStarMap(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "civiMiracle.showStarMap")
	local function callback2() self:setSacrificeNode() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "civiMiracle.showSacrifice")
	
	local function accelerometerListener(event, x, y, z, timestamp)
        Dprint("accelerometer=", event, x, y, z, timeStamp)
        self:accelerometer(event, x, y, z, timeStamp)
	end

	self.m_listerner  = cc.EventListenerAcceleration:create(accelerometerListener)

	cc.Director:getInstance():getEventDispatcher():addEventListenerWithSceneGraphPriority(self.m_listerner, self)
	cc.Device:setAccelerometerEnabled(true)

    -- local function updatefunc (dt) self:accelerometer(nil, 2, 2) end
    -- self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
end

function CiviMiracleFunctionView:onExit( ... )
	--self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	cc.Director:getInstance():getEventDispatcher():removeEventListener(self.m_listerner)
	cc.Device:setAccelerometerEnabled(false)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.showStarMap") 
	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.showSacrifice") 
end

function CiviMiracleFunctionView:onTouchBegan(x, y)
	return true
end

function CiviMiracleFunctionView:onTouchMoved(x, y)
	if self.starNode and self.viewPort then
		local scale = self.starNode:getScale()
		local size = self.starNode:getContentSize()
		local reverse = scale > 0 and (1 / scale) or scale
		self.viewPort:call("setWorldBound", cc.rect(-size.width / 2 * reverse, -size.height / 2 * reverse, size.width * reverse, size.height * reverse))
	end
end

function CiviMiracleFunctionView:onTouchEnded(x, y)

end

function CiviMiracleFunctionView:onBtnSacrificeClick( ... )
	self:setSacrificeNode()
end

function CiviMiracleFunctionView:onBtnAlliAstronomyClick( ... )
	self:setStarNode(ALLIANCE_STAR_TYPE)
end

function CiviMiracleFunctionView:onBtnSoloAstronomyClick( ... )
	self:setStarNode(SOLO_STAR_TYPE)
end

function CiviMiracleFunctionView:onBtnSkillClick( ... )
	if CCCommonUtilsForLua:isFunOpenByKey("civilazation_wonders_skill") then 
		self:setSkillNode()
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
	end
end

function CiviMiracleFunctionView:showSelectSp(selectBtn)
	if selectBtn then 
		local x, y = selectBtn:getPosition()
		self.m_btnSprite:setPosition(x, y)
	end
end

function CiviMiracleFunctionView:onTipBtnClick( ... )
	FaqHelper:call("showSingleFAQ", "45297")
end

function CiviMiracleFunctionView:onInfoBtnClick( ... )
	YesNoDialog:show(getLang("250078"))
end

return CiviMiracleFunctionView
