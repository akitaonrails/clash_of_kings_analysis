local ArmedItemsShopEnterView = class("ArmedItemsShopEnterView", function (  )
	return PopupBaseView:call("create")
end)

function ArmedItemsShopEnterView:ctor(  )
	
end

function ArmedItemsShopEnterView.create(  )
	local ret = ArmedItemsShopEnterView.new()
	if ret:initView() ~= true then
		ret = nil
	end
	return ret
end

function ArmedItemsShopEnterView:initView(  )
	self:init(true, 0)
	self:setHDPanelFlag(true)

	CCLoadSprite:doResourceByCommonIndex(513, true)
    CCLoadSprite:doResourceByCommonIndex(4, true)
    CCLoadSprite:doResourceByCommonIndex(518, true)

	local winsize = getWinSize()

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ArmedItemsShopEnterView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    self:setContentSize(node:getContentSize())

    -- local add = winsize.height - 852
    -- if CCCommonUtilsForLua:call("isIosAndroidPad") then
    -- 	add = winsize.height - 2048
    -- 	add = add / 2.4
    -- end

    -- 171176=军衔道具
    CCCommonUtilsForLua:call("setButtonTitle", self.m_leftBtn, getLang("171176"))
    -- 171026=军衔技能
    CCCommonUtilsForLua:call("setButtonTitle", self.m_rightBtn, getLang("171026"))

    registerNodeEventHandler(self)
	
	-- local iconSize = 95
	-- local temp = CCNode:create()
	-- self.m_spIcon:addChild(temp)
	-- self:setNodeTouch(self.m_spIcon, temp, iconSize, "1222", "222222")
	return true
end

function ArmedItemsShopEnterView:onEnter(  )
	MyPrint("ArmedItemsShopEnterView:onEnter")

	-- 171049=军衔兑换
	self:call("setTitleName", getLang("171049"))

	local function onGetMsgRefreshPts( ref )
		self:refreshPts()
	end
	local handler1 = self:registerHandler(onGetMsgRefreshPts)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_refresh_armed_pts")

	self.m_view1 = nil
	self.m_view2 = nil

	self.m_leftBtn:setEnabled(false)
	self.m_rightBtn:setEnabled(true)



	self.m_view2 = myRequire("game.MilitaryRank.ArmedSkillShopView"):create()
	MyPrint("self.m_view2", self.m_view2)
	MyPrint("self.m_view2", tostring(self.m_view2))
	self.m_view2:retain()

	self.m_listNode:addChild(self.m_view2)
	self.m_view2:removeFromParent()
	

	self.m_view1 = myRequire("game.MilitaryRank.ArmedItemShopView"):create()
	MyPrint("self.m_view1", self.m_view1)
	MyPrint("self.m_view1", tostring(self.m_view1))
	self.m_view1:retain()
	self.m_listNode:addChild(self.m_view1)
	self.m_view1:removeFromParent()

	self.m_listNode:addChild(self.m_view1)

	self:refreshPts()
end

function ArmedItemsShopEnterView:onExit(  )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_refresh_armed_pts")

	if nil ~= self.m_view1 then
		self.m_view1:release()
		self.m_view1 = nil
	end

	if nil ~= self.m_view2 then
		self.m_view2:release()
		self.m_view2 = nil
	end

end

function ArmedItemsShopEnterView:refreshPts(  )
	local arc = ArmedRankController:call("getInstance")
	self.m_armedPoint:setString( CC_CMDITOA(arc:call("getArmedRankInfo"):call("getArmedHonor")) )
end

function ArmedItemsShopEnterView:onClickLeftBtn(  )
	self.m_leftBtn:setEnabled(false)
	self.m_rightBtn:setEnabled(true)

	if nil ~= self.m_view2 then
		self.m_view2:removeFromParent()
	end

	if nil ~= self.m_view1 then
		self.m_listNode:addChild(self.m_view1)
	end
end

function ArmedItemsShopEnterView:onClickRightBtn(  )
	self.m_leftBtn:setEnabled(true)
	self.m_rightBtn:setEnabled(false)

	if nil ~= self.m_view1 then
		self.m_view1:removeFromParent()
	end

	if nil ~= self.m_view2 then
		self.m_listNode:addChild(self.m_view2)
	end
end

function ArmedItemsShopEnterView:setNodeTouch(parentNode, iconNode, iconSize, name, content)
	local touchLayer = cc.Layer:create()
	parentNode:addChild(touchLayer)
	touchLayer:setName('touchLayer')
	touchLayer:setContentSize(cc.size(iconSize, iconSize))
	-- touchLayer:setPosition(cc.p(-iconSize*0.5, -iconSize*0.5))
	local touchIcon = touchLayer


	local descNode = nil
	local touchBeginFlag = false
	local touchHandle = nil
	local touchPoint = nil

	touchHandle = function( eventType, x, y, user_data, fromAction )
		if eventType == "began" then
			if iconNode:isVisible() and touchInside(touchIcon, x, y) then
				if iconNode.__touch_ev then
					touchPoint = ccp(x, y)
				end
				touchLayer.x = x
				touchLayer.y = y
				-- local pos = iconNode:convertToNodeSpace(cc.p(x, y))
				local curView = PopupViewController:call("getCurrentPopupView")
				if curView then
					local newPos = curView:convertToNodeSpace(cc.p(x, y)) 
					local setColor
					if descNode then
						descNode:removeFromParent()
						descNode=nil 
					end
					descNode = CommonItemDescNode:call("create", name, content, false)
					curView:addChild(descNode)
					descNode:setName('pop_descNode')
					local size = descNode:getContentSize()
					local winSize = curView:getContentSize()
					-- local x = newPos.x
					-- local y = newPos.y
					if newPos.x < size.width *0.5+10 then
						newPos.x = size.width *0.5+10
					elseif newPos.x > winSize.width - size.width *0.5-10 then
						newPos.x = winSize.width - size.width *0.5-10
					end
					if setColor then
						descNode:call("setContentColor", setColor)
					end
					newPos.y = newPos.y + size.height * 0.5
					if newPos.y > winSize.height - size.height *0.5-90 then
						newPos.y = winSize.height - size.height *0.5-90
					end
					descNode:setPosition(newPos)
					-- touchLayer.descNode = descNode
					if touchLayer.extraTxt then
						descNode:call('setExtraText', touchLayer.extraTxt)
					end
					return true
				end
			end
		elseif eventType == "moved" then
			if descNode and cc.pGetDistance(cc.p(touchLayer.x, touchLayer.y), cc.p(x,y)) > 20 then
				descNode:removeFromParent()
				descNode=nil 
			end
		else
			if descNode then
				descNode:removeFromParent()
				descNode=nil 
			end
			if iconNode.__touch_ev and touchPoint and ccpDistance(touchPoint, ccp(x, y)) < 10 then
				touchPoint = nil
				iconNode.__touch_ev:emit(iconNode)
			end
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end

return ArmedItemsShopEnterView

