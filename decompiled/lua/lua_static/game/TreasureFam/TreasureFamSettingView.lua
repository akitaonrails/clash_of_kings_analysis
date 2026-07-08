local TreasureFamSettingView = class("TreasureFamSettingView", function() return PopupBaseView:call("create") end)
TreasureFamSettingView.__index = TreasureFamSettingView


function TreasureFamSettingView:create(resettable)
	local view = TreasureFamSettingView.new()
	Drequire("game.TreasureFam.TreasureFamSettingView_ui"):create(view)
	if view:initView(resettable) == false then
		return nil
	end
	return view
end

function TreasureFamSettingView:initView( resettable )
	

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
	if eventType == "began" then
		return self:onTouchBegan(x, y)
	-- elseif eventType == "moved" then  
	-- 	return self:onTouchMoved(x, y)  
	else  
		return self:onTouchEnded(x, y)  
	end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	if resettable == nil or resettable == true then
		self.ui.m_resetButton:setEnabled(true)
	else
		self.ui.m_resetButton:setEnabled(false)
	end

	self:refreshView()
end

function TreasureFamSettingView:refreshView()

end

function TreasureFamSettingView:onResetButtonClick(  )
	local view = Drequire("game.TreasureFam.TreasureFamBuyRobTimesView"):create(0,1)
	PopupViewController:addPopupView(view)
end

function TreasureFamSettingView:onLeaveButtonClick(  )
	PopupViewController:call("removeAllPopupView")
end

function TreasureFamSettingView:onCloseButtonClick(  )
	self:call("closeSelf")
end

function TreasureFamSettingView:onTouchBegan( x,y )
	return true
end

function TreasureFamSettingView:onTouchEnded( x,y )
	-- if not isTouchInside(self.ui.m_touchNode, x, y) then 
	-- 	self:call("closeSelf")
	-- end
end

function TreasureFamSettingView:getCallback( params )
	local tbl = dictToLuaTable(params)
	PopupViewController:call("removeAllPopupView")
	TreasureFamManager:setCurResetTimes(tonumber(tbl.resetTimes))
	local view = Drequire("game.TreasureFam.TreasureFamMainView"):create()
	PopupViewController:addPopupInView(view)
end

function TreasureFamSettingView:onEnter(  )
	registerScriptObserver(self, self.getCallback, "reset_treasure_fam_complete")

end

function TreasureFamSettingView:onExit(  )
	unregisterScriptObserver(self, "reset_treasure_fam_complete")
end

return TreasureFamSettingView
