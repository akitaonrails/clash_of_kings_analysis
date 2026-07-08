local TreasureFamBattleResultView = class("TreasureFamBattleResultView", function() return PopupBaseView:call("create") end)
TreasureFamBattleResultView.__index = TreasureFamBattleResultView


function TreasureFamBattleResultView:create(info)
	local view = TreasureFamBattleResultView.new()
	Drequire("game.TreasureFam.TreasureFamBattleResultView_ui"):create(view)
	if view:initView(info) == false then
		return nil
	end
	return view
end

function TreasureFamBattleResultView:initView( info )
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

function TreasureFamBattleResultView:refreshView()
	if tonumber(self.m_info.result) ~= 1 then
		self.ui.m_winNode:setVisible(false)
		self.ui.m_lostNode:setVisible(true)
	elseif tonumber(self.m_info.result) == 1 then
		self.ui.m_winNode:setVisible(true)
		self.ui.m_lostNode:setVisible(false)
		if self.m_info.robCollection then 
			local itemId = self.m_info.robCollection[1].itemID
			local name = CCCommonUtilsForLua:getPropById(itemId, "name")
			self.ui.m_desLabel:setString(getLang("4512057"))
			self.ui:setTableViewDataSource("m_robTableView", self.m_info.robCollection)
		end

	end
end

function TreasureFamBattleResultView:onLostButton1Click(  )--锻造装备
    local view = Drequire("game.equipment.NewEquip.NewEquipMainView"):create()
    PopupViewController:addPopupInView(view)
    self:call("closeSelf")
end


function TreasureFamBattleResultView:onLostButton2Click(  )--先祖之魂
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("ScienceRaceView"), "name")
    LuaController:call("openPopViewInLua", dict)
    self:call("closeSelf")
end

function TreasureFamBattleResultView:onLostButton3Click(  )--神器
	local view = nil 
	if require("game.crown.CrownManager").isNewCrown() then 
		view = Drequire("game.crown.CrownTopView"):create()
	else
		view = Drequire("game.crown.CrownMainView"):create(1)
	end
	PopupViewController:addPopupInView(view)
	self:call("closeSelf")
end

function TreasureFamBattleResultView:onTouchBegan( x,y )
	return true
end

function TreasureFamBattleResultView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x ,y) then
		self:call("closeSelf")
	end

end


function TreasureFamBattleResultView:onEnter(  )
end

function TreasureFamBattleResultView:onExit(  )
end

function TreasureFamBattleResultView:onOkButtonClick(  )
	self:call("closeSelf")
end

return TreasureFamBattleResultView
