local PasswordErrorView = class("PasswordErrorView", function() return PopupBaseView:call("create") end)
PasswordErrorView.__index = PasswordErrorView

function PasswordErrorView:create(remainTime, backview)
	local ret = PasswordErrorView.new()
    Drequire("game.UsernameLock.PasswordErrorView_ui"):create(ret, 1)
    if ret:initView(remainTime, backview) == false then
        return nil
    end
    return ret
end

function PasswordErrorView:initView( remainTime, backview )
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_againBtn, getLang("105248"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_forgetBtn, getLang("301015"))

	self.m_remainTime = remainTime
	self.m_backView = backview
	self.ui.m_titleLabel:setString(getLang("301020"))
	if self.m_remainTime > 0 then
		self.ui.m_timeLabel:setString(format_time(self.m_remainTime))
	else
		self.ui.m_timeLabel:setVisible(false)
	end
end

function PasswordErrorView:onAgainBtnClick()
	if self.m_backView == "CancelUsernameLockView" then
		local view = Drequire("game.UsernameLock.CancelUsernameLockView"):create(0)
		PopupViewController:addPopupView(view)
	elseif self.m_backView == "UserLockedView" then
		DataController.UserLockedController:showUserLockView()
	end
	PopupViewController:call("removePopupView", self)
end

function PasswordErrorView:onForgetBtnClick(  )
	local view = Drequire("game.UsernameLock.ChangeUsernameLockView"):create()
	PopupViewController:addPopupView(view)
end


function PasswordErrorView:onEnter(  )
	CCCommonUtilsForLua:call("setHardExitEnabled" , false)
	self:onEnterFrame(0)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
end

function PasswordErrorView:onExit( )
	-- CCCommonUtilsForLua:call("setHardExitEnabled" , true)
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function PasswordErrorView:onCleanup()
end

function PasswordErrorView:onEnterFrame( dt )
	if nil == dt then
		return
	end
	self.m_remainTime = self.m_remainTime - 1
	if self.m_remainTime > 0 then 
		-- self.ui.m_againBtn:setEnabled(false)
		self.ui.m_timeLabel:setString(format_time(self.m_remainTime))
		
	else
		-- self.ui.m_againBtn:setEnabled(true)
		self.ui.m_timeLabel:setVisible(false)
	end

end

return PasswordErrorView