
local KingReturnCopyKeyView = class("KingReturnCopyKeyView", function ()
    return PopupBaseView:call("create")
end)

KingReturnCopyKeyView.__index = KingReturnCopyKeyView


function KingReturnCopyKeyView:create (key)
	MyPrint("KingReturnCopyKeyView:create")
	local ret = KingReturnCopyKeyView.new()
    Drequire("game.activity.toNewServer.KingReturnCopyKeyView_ui"):create(ret,1)
    if false == ret:initView(key) then
        return nil
    end
    return ret
end

function KingReturnCopyKeyView:initView (key)
    self.key = key
    self.ui.m_titleLabel:setString(_lang('176219'))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_copyBtn, _lang('176218'))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, _lang("176219"))
	self.ui.m_descLabel:setString(_lang('176217'))
    self.ui.m_keyLabel:setString(key)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle (eventType, x, y)
		if eventType == 'began' then
			return self:onTouchBegan(x, y)
        elseif eventType == 'ended' then
            return self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end

function KingReturnCopyKeyView:onClickCloseBtn ()
	MyPrint("KingReturnCopyKeyView:onClickCloseBtn")
	PopupViewController:call("removePopupView", self)
end

function KingReturnCopyKeyView:onCopyBtnClick ()
	MyPrint('KingReturnCopyKeyView:onCopyBtnClick', self.key)
    CCDeviceForLua:call("clipboardSetText", self.key)
end

function KingReturnCopyKeyView:onOkBtnClick ()
	MyPrint("KingReturnCopyKeyView:onOkBtnClick")
    self.ui.m_okBtn:setEnabled(false)
    -- GameController:call("reloadGame")
    ToNewServerController.getInstance():startNewAccount(1)
    PopupViewController:call('removePopupView', self)
end

function KingReturnCopyKeyView:onTouchBegan (x, y)
	
end

function KingReturnCopyKeyView:onTouchEnded (x, y)
    PopupViewController:call('removePopupView', self)
end

function KingReturnCopyKeyView:onEnter ()
    CCCommonUtilsForLua:call("setHardExitEnabled" , false)
    self:onEnterFrame(0)
    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
end

function KingReturnCopyKeyView:onExit ()
    -- CCCommonUtilsForLua:call("setHardExitEnabled", true)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function KingReturnCopyKeyView:onEnterFrame (dt)
    if nil == dt then
        return
    end
end

return KingReturnCopyKeyView


