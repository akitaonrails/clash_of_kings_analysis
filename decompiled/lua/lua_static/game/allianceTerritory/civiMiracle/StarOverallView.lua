local StarOverallView = class("StarOverallView",
	function()
		return PopupBaseView:create()
	end
)

local margin_x = 50
local margin_y = 26
local dimensionWidth = 300

function StarOverallView:create( )
	local view = StarOverallView.new()
	Drequire("game.allianceTerritory.civiMiracle.CiviStarOverallView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function StarOverallView:initView( )
	if self:init(true, 0) == false then return false end

	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	self.civiManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
	local allPoints = self.civiManager.getAllPoints(SOLO_STAR_TYPE)

	self.ui.m_reButton:setEnabled(allPoints > 0)
	self.ui.m_titleLabel:setString(getLang("250053"))
	self.ui.m_btnLabel:setString(getLang("250056"))
	self.ui.m_numLabel:setString(CC_CMDITOA(self.civiManager.resetGold or 0))
	self.ui.m_desLabel:setString(getLang("250054") .. CC_CMDITOA(allPoints))
	--self:call("setModelLayerOpacity", 0)

	local stars = self.civiManager.getStarsByType(SOLO_STAR_TYPE)
	self.propertyNode = cc.Node:create()
	self.propertyNode:setAnchorPoint(ccp(0, 1))
	self.propertyNumNode = cc.Node:create()
	self.propertyNumNode:setAnchorPoint(ccp(0, 1))

	local height = 0
	for k, v in ipairs4ScatteredT(stars) do
		if atoi(v.lv) > 0 then
			local propertyType = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "type")
			if atoi(propertyType) == 1 then
				local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "desc"))
				local propertyLabel = cc.Label:createWithSystemFont(desc, "Helvetica", 22, cc.size(dimensionWidth, 0))
				propertyLabel:setAnchorPoint(ccp(0, 1))
				propertyLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        		propertyLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
				local propertySize = propertyLabel:getContentSize()
				propertyLabel:setPosition(margin_x, height)
				
				local numStr = ""
				local value = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "value")
				local value_type = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "value_type"))
				local slots = splitString(value, ";")
				local value = 0
				if #slots > 0 then value = atoi(slots[1]) * atoi(v.lv) end
				if value_type == 0 then
					numStr = string.format("%.1f%%", value)
				elseif value_type == 1 then
					numStr = CC_CMDITOA(value)
				end

				local propertyNumLabel = cc.Label:createWithSystemFont(numStr, "Helvetica", 22, cc.size(dimensionWidth, 0))
				propertyNumLabel:setAnchorPoint(ccp(0, 1))
				propertyNumLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        		propertyNumLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
				propertyNumLabel:setPosition(margin_x + dimensionWidth, height)

				propertySize.height = propertySize.height > 0 and propertySize.height or margin_y
				height = height - propertySize.height

				self.propertyNode:addChild(propertyLabel)
				self.propertyNumNode:addChild(propertyNumLabel)
			end
		end
	end

	local size = cc.size(dimensionWidth, math.abs(height))
	local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setBounceable(true)
    scrollView:setClippingToBounds(true)
    scrollView:setContentSize(size)
    scrollView:setContentOffset(ccp(0, viewSize.height - size.height))
    local function scrollViewDidScroll()
        self:scrollViewDidScroll(scrollView)
    end
    scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
    scrollView:setDelegate()
  	self.ui.m_listNode:addChild(scrollView)

  	scrollView:addChild(self.propertyNode)
  	scrollView:addChild(self.propertyNumNode)

  	self.propertyNode:setPosition(0, math.abs(height))
  	self.propertyNumNode:setPosition(0, math.abs(height))

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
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

	return true
end

function StarOverallView:scrollViewDidScroll(view)
    local mindy = view:minContainerOffset().y 
    local maxdy = view:maxContainerOffset().y 
    local dy = view:getContentOffset().y
    if dy < mindy then
        view:setContentOffset(cc.p(0, mindy))
    end
end

function StarOverallView:onEnter( )
	local function callback1() self:call("closeSelf") end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "civiMiracle.resetStar")
end

function StarOverallView:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "civiMiracle.resetStar") 
end

function StarOverallView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function StarOverallView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function StarOverallView:onReButtonClick( )
	local function reset( ... )
		self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_reButton)
		Drequire("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper").resetStar()
	end
	YesNoDialog:show(getLang('250061'), reset) --250061=重置将100%返还全部消耗，确定要重置全部星盘加点吗？
end

function StarOverallView:onCloseButtonClick( )
	self:call("closeSelf")
end

return StarOverallView