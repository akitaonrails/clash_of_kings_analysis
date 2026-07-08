local TreasureFamBuyRobTimesView = class("TreasureFamBuyRobTimesView", function() return PopupBaseView:call("create") end)
TreasureFamBuyRobTimesView.__index = TreasureFamBuyRobTimesView


function TreasureFamBuyRobTimesView:create(buyRobTimes, type)
	local view = TreasureFamBuyRobTimesView.new()
	Drequire("game.TreasureFam.TreasureFamBuyRobTimesView_ui"):create(view)
	if view:initView(buyRobTimes, type) == false then
		return nil
	end
	return view
end

function TreasureFamBuyRobTimesView:initView( buyRobTimes, type )
	self.m_buyRobTimes = tonumber(buyRobTimes)
	self.m_type = type -- 0:购买掠夺次数，1:购买重置次数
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

function TreasureFamBuyRobTimesView:refreshView()
	local needGold = 0
	if self.m_type == 0 then
		self.ui.m_titalLabel:setString(getLang("4512122"))
		local tmpVec = string.split(TreasureFamManager.m_buyRobTimeNeedStr, "|")
		dump(tmpVec, "TreasureFamBuyRobTimesView:refreshView11111")
		if #tmpVec < tonumber(self.m_buyRobTimes)+1 then
			needGold = tonumber(tmpVec[#tmpVec])
		else 
			needGold = tmpVec[tonumber(self.m_buyRobTimes)+1]
		end
		self.ui.m_desLabel:setString(getLang("4512123", self.m_buyRobTimes+1, needGold))
	elseif self.m_type == 1 then
		self.ui.m_titalLabel:setString(getLang("4512050"))
		if TreasureFamManager.m_freeResetTimes <= TreasureFamManager.m_curResetTimes then
			self.ui.m_desLabel:setString(getLang("4512126", TreasureFamManager.m_buyResetTimesNeedGold))
		else
			self.ui.m_desLabel:setString(getLang("4512126", '0'))
		end
	end
	-- self.ui.m_desLabel:setString(tostring(self.m_buyRobTimes+1).."  "..needGold)
end

function TreasureFamBuyRobTimesView:onOkButtonClick(  )
	if self.m_type == 0 then
		TreasureFamManager:buyRobTimes()
	elseif self.m_type == 1 then
		TreasureFamManager:resetTreasureFam( )
	end
	self:call("closeSelf")
end

function TreasureFamBuyRobTimesView:onCloseButtonClick(  )
	self:call("closeSelf")
end

function TreasureFamBuyRobTimesView:onTouchBegan( x,y )
	return true
end

function TreasureFamBuyRobTimesView:onTouchEnded( x,y )

end

function TreasureFamBuyRobTimesView:getCallback(  )
	PopupViewController:call("removeAllPopupView")
end

function TreasureFamBuyRobTimesView:onEnter(  )

end

function TreasureFamBuyRobTimesView:onExit(  )
end

return TreasureFamBuyRobTimesView
