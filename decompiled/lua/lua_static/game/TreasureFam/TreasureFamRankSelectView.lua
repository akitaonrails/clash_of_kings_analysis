local TreasureFamRankSelectView = class("TreasureFamRankSelectView", function() return PopupBaseView:call("create") end)
TreasureFamRankSelectView.__index = TreasureFamRankSelectView


function TreasureFamRankSelectView:create(info)
	local view = TreasureFamRankSelectView.new()
	Drequire("game.TreasureFam.TreasureFamRankSelectView_ui"):create(view)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function TreasureFamRankSelectView:initView( info )
	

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

function TreasureFamRankSelectView:refreshView()

end

function TreasureFamRankSelectView:onRank1ButtonClick(  )
	local view = Drequire("game.rank.PlayerRankListView"):create(11)
	PopupViewController:addPopupInView(view)
	self:call("closeSelf")
	
end

function TreasureFamRankSelectView:onRank2ButtonClick(  )
	local view = Drequire("game.rank.PlayerRankListView"):create(12)
	PopupViewController:addPopupInView(view)
	self:call("closeSelf")
end

function TreasureFamRankSelectView:onCloseButtonClick(  )
	self:call("closeSelf")
end

function TreasureFamRankSelectView:onTouchBegan( x,y )
	return true
end

function TreasureFamRankSelectView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then 
		self:call("closeSelf")
	end
end


function TreasureFamRankSelectView:onEnter(  )

end

function TreasureFamRankSelectView:onExit(  )
end

return TreasureFamRankSelectView
