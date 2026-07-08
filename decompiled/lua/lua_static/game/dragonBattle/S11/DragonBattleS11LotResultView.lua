-- 抽签确认页
local DragonBattleS11LotResultView = class("DragonBattleS11LotResultView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS11LotResultView:create(param)
	local view = DragonBattleS11LotResultView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11LotResultView_ui"):create(view, 1)
	if view:initView(param) then
		return view
	end
end

function DragonBattleS11LotResultView:initView(param)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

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

	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.ui.m_numLabel:setString(param)
	return true
end

function DragonBattleS11LotResultView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS11LotResultView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function DragonBattleS11LotResultView:onCloseButtonClick()
	self:call("closeSelf")
end

return DragonBattleS11LotResultView