local TreasureFamPortalView = class("TreasureFamPortalView", 
    function()
        return PopupBaseView:create()            
    end
)


function TreasureFamPortalView:create(level)
    local view = TreasureFamPortalView.new()
    Drequire("game.TreasureFam.TreasureFamPortalView_ui"):create(view, 0)
	if view:initView(level) == false then
		return nil
	end
  	return view
end

function TreasureFamPortalView:initView( level )
	MyPrint("TreasureFamPortalView:initView", level)
	local listData = {}
	local curLevel = tonumber(level)
	local nextLevel = curLevel + 1
	local openLevel = TreasureFamManager:getTreasureOpenLevel()
	for i = 1, curLevel do
		if i <= openLevel then
			listData[#listData + 1] = 1
		end
	end
	if nextLevel <= openLevel then
		local nextLevelId = TreasureFamManager:getLevelIdByLevel(nextLevel)
		if nextLevelId ~= "" then
			listData[#listData + 1] = 0
		end
	end
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	self.ui:setTableViewDataSource("m_listView", listData)
	self:refreshView()
end

function TreasureFamPortalView:refreshView(  )
	self:setTitleName(getLang("4512056")) 
end

function TreasureFamPortalView:getCallback(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "TreasureFamPortalView:getCallback11")
	local view = Drequire("game.TreasureFam.TreasureFamLevelView"):create(tbl)
	PopupViewController:addPopupInView(view)
	self:call("closeSelf")
end

function TreasureFamPortalView:onEnter(  )
	self:refreshView()
	self:onMailListChange()
	registerScriptObserver(self, self.getCallback, "treasure_level_selected_callback")
	registerScriptObserver(self, self.onMailListChange, "mailListChange")
end

function TreasureFamPortalView:onExit(  )
	unregisterScriptObserver(self, "treasure_level_selected_callback")
	unregisterScriptObserver(self, "mailListChange")
end

function TreasureFamPortalView:onMailListChange()
	local mailUnreadCount = MailController:call("getInstance"):call("getMailUnreadCountByChannelType", 16)
	if mailUnreadCount > 0 then
		if not self.m_mailUnreadNode then
			self.m_mailUnreadNode = cc.Node:create()
			self.m_mailUnreadNode:setPosition(cc.p(30, 30))
			if self.ui.m_battleReportButton and self.ui.m_battleReportButton:getParent() then
				self.ui.m_battleReportButton:getParent():addChild(self.m_mailUnreadNode)

				local unreadBGSpr = CCLoadSprite:call("createSprite", "info_green.png")
				self.m_mailUnreadNode:addChild(unreadBGSpr)

				self.m_unreadLabel = cc.Label:create()
				self.m_unreadLabel:setSystemFontSize(22)
				self.m_mailUnreadNode:addChild(self.m_unreadLabel)
			else
				self.m_mailUnreadNode = nil
			end
		end
		if self.m_mailUnreadNode then
			self.m_mailUnreadNode:setVisible(true)
		end
		if self.m_unreadLabel then
			local mailUnreadStr = tostring(mailUnreadCount)
			if mailUnreadCount > 99 then
				mailUnreadStr = "99+"
			end
			self.m_unreadLabel:setString(mailUnreadStr)
		end
	else
		if self.m_mailUnreadNode then
			self.m_mailUnreadNode:setVisible(false)
		end
	end
end

function TreasureFamPortalView:onTouchBegan( x,y )
	return true	
end

function TreasureFamPortalView:onTouchMoved( x,y )
	
end

function TreasureFamPortalView:onTouchEnded( x,y )
	
end

function TreasureFamPortalView:onShopButtonClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamShopView"):create()
	PopupViewController:addPopupInView(view)
end

function TreasureFamPortalView:onBattleReportButtonClick(  )
	-- MailController:call("getInstance"):call("showSecondChannelList", 4)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("OnshowSecondChannelList"), "name")
	dict:setObject(CCString:create(17), "type")
    LuaController:call("openPopViewInLua", dict)
end

function TreasureFamPortalView:onGainButtonClick(  )
	local text = getLang("E100008") 
	YesNoDialog:show(text)
end

function TreasureFamPortalView:onSettingButtonClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamSettingView"):create(false)
	PopupViewController:addPopupView(view)
end

return TreasureFamPortalView