local DeviceAccountExportView = class("DeviceAccountExportView",
	function()
		return PopupBaseView:create() 
	end
)
DeviceAccountExportView.__index = DeviceAccountExportView

local manager = require("game.deviceAccount.DeviceAccountManager")

function DeviceAccountExportView:create(gameUid)
	local view = DeviceAccountExportView.new()
	if view:initView(gameUid) then
		return view
	end
end

function DeviceAccountExportView:initView(gameUid)
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)

		self.m_uid = gameUid
		self.m_expireTime = 0
		self.m_code = ""

		local function callback() self:showExportCode() end

		--请求导出码
		local cmd = require("game.command.DeviceAccountExportCmd").create(gameUid, callback)
		cmd:send()

		local proxy = cc.CCBProxy:create()
		local ccbUri = "DeviceAccountSwitch.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent( event )
			if event == "enter" then
				self:onEnter()
		    elseif event == "exit" then
		    	self:onExit()
		    end
		end
		node:registerScriptHandler(onNodeEvent)

		self:addChild(node)

		if CCCommonUtilsForLua:isIosAndroidPad() then 
			node:setScale(2.4)
			node:setPositionY(node:getPositionY() - 500)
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

		return true
	end

	return false
end

function DeviceAccountExportView:showExportCode()
	if self.m_open == false then return end

	self.m_code, self.m_expireTime = manager.getCodeInfo()

	self.m_nameLabel:setString(getLang("149501"))
	self.m_msgLabel:setString(getLang("149506"))
	self.m_codeLabel:setString(self.m_code)

	self:onEnterFrame()

	CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("114049"))
end

function DeviceAccountExportView:onEnterFrame(dt)
	if self.m_expireTime == 0 then return end

	local now = LuaController:call("getTimeStamp")
	local remain = self.m_expireTime - now
	if (remain > 0) then
		self.m_timeLabel:setString(getLang("149507", format_time(remain)))
	else
		PopupViewController:call("removePopupView", self)
	end
end

function DeviceAccountExportView:scheduleUpdate()
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function DeviceAccountExportView:unscheduleUpdate()
	if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function DeviceAccountExportView:onEnter( ... )
	self.m_open = true
	self:scheduleUpdate()
end

function DeviceAccountExportView:onExit( ... )
	self.m_open = false
	self:unscheduleUpdate()
end

function DeviceAccountExportView:onOkBtnClick( )
	-- body
	PopupViewController:call("removePopupView", self)
end

function DeviceAccountExportView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function DeviceAccountExportView:onTouchEnded(x, y)
	if ccpDistance(self.m_touchPoint, ccp(x, y)) > 20 then return end

	if (not isTouchInside(self.m_bg, x, y)) then 
		PopupViewController:call("removePopupView", self)
	end
end

return DeviceAccountExportView