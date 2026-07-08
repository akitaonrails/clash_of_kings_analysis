local TreasureFamMonsterResultView = class("TreasureFamMonsterResultView", function() return PopupBaseView:call("create") end)
TreasureFamMonsterResultView.__index = TreasureFamMonsterResultView


function TreasureFamMonsterResultView:create(info)
	local view = TreasureFamMonsterResultView.new()
	Drequire("game.TreasureFam.TreasureFamMonsterResultView_ui"):create(view)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function TreasureFamMonsterResultView:initView( info )
	self.m_info = info
	self.m_level = info.attackLevel
	self.m_result = tonumber(info.result)
	TreasureFamManager:setMaxLevel(tonumber(self.m_level))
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

function TreasureFamMonsterResultView:refreshView()
	if self.m_result ~= 0 then
		local lastSpeed = 0
		local curSpeed = 0
		local lastLevelId = TreasureFamManager:getLevelIdByLevel(tonumber(self.m_level) - 1)
		if lastLevelId ~= "" then
			lastSpeed = CCCommonUtilsForLua:getPropById(lastLevelId, "yield_speed")
		end
		local curLevelId = TreasureFamManager:getLevelIdByLevel(tonumber(self.m_level))
		if curLevelId ~= "" then
			curSpeed = CCCommonUtilsForLua:getPropById(curLevelId, "yield_speed")
		end
		self.ui.m_desLabel:setString(getLang("5000221", self.m_level) .. "\n" .. getLang("5000222", lastSpeed, curSpeed))
		self.ui.m_winNode:setVisible(true)
		self.ui.m_lostNode:setVisible(false)
	else
		self.ui.m_desLabel:setString(getLang("4512098"))
		self.ui.m_winNode:setVisible(false)
		self.ui.m_lostNode:setVisible(true)
	end
end



function TreasureFamMonsterResultView:onTouchBegan( x,y )
	return true
end

function TreasureFamMonsterResultView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x ,y) then
		self:call("closeSelf")
	end

end


function TreasureFamMonsterResultView:onEnter(  )
end

function TreasureFamMonsterResultView:onExit(  )
end

function TreasureFamMonsterResultView:onOkButtonClick(  )
	-- if tonumber(self.m_level) < 1 then
	-- 	self:call("closeSelf")
	-- elseif tonumber(self.m_level) >= 1 then
	-- 	local view = Drequire("game.TreasureFam.TreasureFamPortalView"):create(self.m_level)
	-- 	self:call("closeSelf")
	-- end
	self:call("closeSelf")
end

return TreasureFamMonsterResultView
