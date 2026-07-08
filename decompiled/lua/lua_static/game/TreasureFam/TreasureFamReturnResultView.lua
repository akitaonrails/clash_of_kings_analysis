local TreasureFamReturnResultView = class("TreasureFamReturnResultView", function() return PopupBaseView:call("create") end)
TreasureFamReturnResultView.__index = TreasureFamReturnResultView


function TreasureFamReturnResultView:create(info)
	local view = TreasureFamReturnResultView.new()
	Drequire("game.TreasureFam.TreasureFamReturnResultView_ui"):create(view)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function TreasureFamReturnResultView:initView( info )
	self.m_info = info
	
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
	self:refreshView()
end

function TreasureFamReturnResultView:refreshView()
	if self.m_info.robCollection then 
		self.ui:setTableViewDataSource("m_robTableView", self.m_info.robCollection)
	end
end


function TreasureFamReturnResultView:onTouchBegan( x,y )
	return true
end

function TreasureFamReturnResultView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x ,y) then
		self:call("closeSelf")
	end

end


function TreasureFamReturnResultView:onEnter(  )
end

function TreasureFamReturnResultView:onExit(  )
end

function TreasureFamReturnResultView:onOkButtonClick(  )
	self:call("closeSelf")
end

function TreasureFamReturnResultView:onMailButtonClick(  )

	local dict = CCDictionary:create()
	dict:setObject(CCString:create("OnshowSecondChannelList"), "name")
	dict:setObject(CCString:create(7), "type")
	self:call("closeSelf")
    LuaController:call("openPopViewInLua", dict)

end

function TreasureFamReturnResultView:onCloseButtonClick(  )
	self:call("closeSelf")
end

return TreasureFamReturnResultView
