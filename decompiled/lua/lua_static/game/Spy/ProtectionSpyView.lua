ProtectionSpyView = class("ProtectionSpyView", function() return PopupBaseView:call("create") end)
ProtectionSpyView.__index = ProtectionSpyView

function ProtectionSpyView:create( Tbl )
	local ret = ProtectionSpyView.new()
    Drequire("game.Spy.ProtectionSpyView_ui"):create(ret, 1)
    if ret:initView(Tbl) == false then
        return nil
    end
    return ret
end

function ProtectionSpyView:initView( Tbl )
	if nil == Tbl then
		return
	end
	self.m_info = Tbl
	-- dump(self.m_info,"ProtectionSpyView:initView m_info")
	self.ui.m_nameLabel:setString(getLang("9440153"))--9440153=侦查成功
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("101274"))--101274=确定
	self.ui.m_pLabel1:setString(getLang("9440154", self.m_info.name))--9440154=领主名称：\n{0}
	local remainTime = 0
	local nowTimeStamp = GlobalData:call("getTimeStamp")
	if nil == self.m_info.time then
		return
	end
	remainTime = tonumber(self.m_info.time/1000) - nowTimeStamp
	--9440156=保护罩倒计时：\n{0}
	--9440175=该领主未使用战争守护
	if remainTime > 0 then
		self.ui.m_pLabel2:setString(getLang("9440156",format_time(remainTime))) 
	else
		self.ui.m_pLabel2:setString(getLang("9440175")) 
	end

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end

function ProtectionSpyView:onEnter(  )
	self:onEnterFrame(0)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
end

function ProtectionSpyView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function ProtectionSpyView:onTouchBegan(x, y)
	if (not isTouchInside(self.ui.m_bg, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
	return true
end

function ProtectionSpyView:onEnterFrame( dt )
	if dt == nil then
		return 
	end
	if nil == self.m_info.time then
		return
	end
	local nowTimeStamp = GlobalData:call("getTimeStamp")
	local remainTime = tonumber(self.m_info.time/1000) - nowTimeStamp
	--9440156=保护罩倒计时：\n{0}
	--9440175=该领主未使用战争守护
	if remainTime > 0 then
		self.ui.m_pLabel2:setString(getLang("9440156",format_time(remainTime))) 
	else
		self.ui.m_pLabel2:setString(getLang("9440175")) 
	end
end

function ProtectionSpyView:onOkBtnClick()
	PopupViewController:call("removePopupView", self)
end
return ProtectionSpyView