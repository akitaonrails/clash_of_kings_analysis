local DeviceAccountImportView = class("DeviceAccountImportView",
	function()
		return PopupBaseView:create() 
	end
)
DeviceAccountImportView.__index = DeviceAccountImportView

local manager = require("game.deviceAccount.DeviceAccountManager")

function DeviceAccountImportView:create(callback)
	local view = DeviceAccountImportView.new()
	if view:initView(callback) then
		return view
	end
end

function DeviceAccountImportView:initView(callback)
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)

		self.callback = callback

		local proxy = cc.CCBProxy:create()
		local ccbUri = "DeviceAccountSwitch.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)

		self:addChild(node)

		if CCCommonUtilsForLua:isIosAndroidPad() then 
			node:setScale(2.4)
			node:setPositionY(node:getPositionY() - 500)
		end

		local editSize = self.m_editNode:getContentSize()
		self.m_editBox = InputFieldMultiLine:call("create", editSize, "01_24.png", 30)
		self.m_editBox:call("setAddH", 5)
		self.m_editBox:call("setMaxChars", 32) 
		self.m_editBox:call("setLineNumber", 1)
		self.m_editBox:call("setFontColor", ccBLACK)	
		self.m_editBox:call("setSwallowsTouches", true)
		self.m_editBox:call("setMoveFlag", true)
		self.m_editBox:call("setcalCharLen", true)
		self.m_editBox:call("setOnlySingleLine", true)
		tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
		tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
		self.m_editNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))

		self.m_nameLabel:setString(getLang("149502"))
		self.m_msgLabel:setString(getLang("149508"))

		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("114049"))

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

	return false
end

function DeviceAccountImportView:onOkBtnClick( )
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	local code = self.m_editBox:call("getText")
	if code == "" then
		--错误的角色代码，请重新输入
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("149511"))
		return
	end

	--请求导入
	local cmd = require("game.command.DeviceAccountImportCmd").create(code, self.callback)
	cmd:send()

	PopupViewController:call("removePopupView", self)
end

function DeviceAccountImportView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function DeviceAccountImportView:onTouchEnded(x, y)
	if ccpDistance(self.m_touchPoint, ccp(x, y)) > 20 then return end

	if (not isTouchInside(self.m_bg, x, y)) then 
		PopupViewController:call("removePopupView", self)
	end
end

return DeviceAccountImportView