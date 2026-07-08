local AllianceDuelGarrisonView = class("AllianceDuelGarrisonView",
	function()
		return PopupBaseView:create()
	end
)

function AllianceDuelGarrisonView:create(params)
	local view = AllianceDuelGarrisonView.new()
	Drequire("game.AllianceDuel.AllianceDuelGarrisonView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function AllianceDuelGarrisonView:initView(params)
	self.ui.m_desLabel:setString(getLang("9200785"))
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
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

function AllianceDuelGarrisonView:onEnter( )

end

function AllianceDuelGarrisonView:onExit( )
	
end

function AllianceDuelGarrisonView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AllianceDuelGarrisonView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function AllianceDuelGarrisonView:onCloseButtonClick()
	self:call("closeSelf")
end

function AllianceDuelGarrisonView:onClickGarrison()
	self:call("closeSelf")

	if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_pve_lua") then
        local view = Drequire("game.CommonPopup.BattleView"):createViewForPve(0, 0, PveTrainingType.PveHeroTraining, 1) -- PveHeroTraining = -1
        if view ~= nil then
            PopupViewController:call("addPopupInView", view)
        end
    else
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(1), "levelIndex")
		dict:setObject(CCString:create("OpenBattleMarchViewForPve"), "name")
		LuaController:call("openPopViewInLua", dict)
	end
end

return AllianceDuelGarrisonView