TreasureRewardView = class("TreasureRewardView",
	function()
		return PopupBaseView:create() 
	end
)
TreasureRewardView.__index = TreasureRewardView

TreasureRewardViewOwner = TreasureRewardViewOwner or {}
ccb["TreasureRewardViewOwner"] = TreasureRewardViewOwner

function TreasureRewardView:create(info)
	local view = TreasureRewardView.new()
	if (view:initView(info)) then
		return view
	end
end

function TreasureRewardView:initView(info)
	if (self:init(true, 0)) then
		self.m_rewardInfo = info
		self:setHDPanelFlag(true)
		CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_GOODS)

		local ccbUri = "BaoZangRewardView_v2.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:cleanup()
			end
		end
	  	node:registerScriptHandler(onNodeEvent)
	  	self:addChild(node)

	  	CCCommonUtilsForLua:setButtonTitle(self.m_thankBtn, getLang("107060"))
	  	self.m_rewardTitle:setString(getLang("107059"))
	  	self.m_goldNode:removeAllChildren()
	  	self.m_icon2:removeAllChildren()

	  	--test
	  	-- self.m_rewardInfo = CCDictionary:create()
	  	-- self.m_rewardInfo:setObject(CCString:create("5300000"), "itemId")
	  	-- local gold = CCDictionary:create()
	  	-- gold:setObject(CCString:create("99999999"), "add")
	  	-- self.m_rewardInfo:setObject(gold, "gold")

	  	if (self.m_rewardInfo) then
	  		if (self.m_rewardInfo:objectForKey("goods")) then
	  			local goods = self.m_rewardInfo:objectForKey("goods")
	  			local itemId = goods:valueForKey("itemId"):getCString()
	  			local add = goods:valueForKey("add"):intValue()

	  			local itemName = CCCommonUtilsForLua:call("getNameById", itemId)
	  			itemName = itemName .. "X " .. tostring(add)
	  			self.m_reward2:setString(itemName)

	  			local icon = CCCommonUtilsForLua:call("getIcon", itemId)
	  			local itemIcon = CCLoadSprite:createSprite(icon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	  			self.m_icon2:addChild(itemIcon)	
	  			CCCommonUtilsForLua:setSpriteMaxSize(itemIcon, 100, false)
	  			ToolController:call("getInstance"):call("pushAddTool", goods)
	  		end

	  		if (self.m_rewardInfo:objectForKey("gold")) then
	  			local gold = self.m_rewardInfo:objectForKey("gold")
	  			local add = gold:valueForKey("add"):getCString()
	  			local multiple = gold:valueForKey("multiple"):intValue()

	  			local png = string.format("scrifice_hint_%d.png", multiple)
	  			local spr = CCLoadSprite:createSprite(png)
	  			if (spr and multiple > 1) then
	  				spr:setScale(0.7)
	  				self.m_goldNode:addChild(spr)
	  			end
	  			self.m_reward1:setString(add)
	  			if (gold:objectForKey("gold")) then
	  				local totalGold = gold:valueForKey("gold"):intValue()
	  				GlobalData:call("shared"):getProperty("playerInfo"):setProperty("gold", totalGold)
	  			end
	  		end
	  	end

	  	self.touchLayer = cc.Layer:create()
		self:addChild(self.touchLayer)

	  	local function touchHandle( eventType, x, y )
			MyPrint("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
				self:onTouchMoved(x, y)
			else
				self:onTouchEnded(x, y)
			end
		end
		self.touchLayer:registerScriptTouchHandler(touchHandle)
		self.touchLayer:setTouchEnabled(true)
		self.touchLayer:setSwallowsTouches(false)

		return true
	end
	return false
end

function TreasureRewardView:onTouchBegan( x, y )
	return true
end

function TreasureRewardView:onTouchEnded( x, y )
	if (not isTouchInside(self.m_clickArea, x, y)) then
		self:call("closeSelf")
	end
end

function TreasureRewardView:onTouchMoved( x, y )
	
end

function TreasureRewardView:onEnter()
	local animationManager = ccb["TreasureRewardViewOwner"]["mAnimationManager"]
	animationManager:runAnimationsForSequenceNamed("FadeIn")
end

function TreasureRewardView:onExit()
	CCSafeNotificationCenter:postNotification("city_resources_update")
end

function TreasureRewardView:cleanup()
	self.m_rewardInfo:release()
end

function TreasureRewardView:onThankClick( )
	self:call("closeSelf")
end