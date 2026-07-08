-- 天空之境buff展示

local TheHeavensEffectView = class("TheHeavensEffectView",
	function()
		return PopupBaseView:create()
	end
)

function TheHeavensEffectView:create()
	local view = TheHeavensEffectView.new()
	Drequire("game.TheHeavens.TheHeavensEffectView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function TheHeavensEffectView:initView()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.levelData = self.thCtrl.levelData

	self.ui.m_titleLabel:setString(string.format( "%s(%s)", getLang("52027145"), getLang("52034810")))
	
	self.ui:setTableViewDataSource("m_listTableView1", self.thCtrl.addBuffData)
	
	self.ui:setTableViewDataSource("m_listTableView2", self.levelData)
	return true
end

function TheHeavensEffectView:onEnter( )
	
end

function TheHeavensEffectView:onExit( )
	
end

function TheHeavensEffectView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensEffectView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensEffectView:onCloseButtonClick()
	self:call("closeSelf")
end

return TheHeavensEffectView