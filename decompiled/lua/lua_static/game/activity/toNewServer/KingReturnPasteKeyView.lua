
local KingReturnPasteKeyView = class("KingReturnPasteKeyView", function ()
    return PopupBaseView:call("create")
end)

KingReturnPasteKeyView.__index = KingReturnPasteKeyView


function KingReturnPasteKeyView:create ()
	MyPrint("KingReturnPasteKeyView:create")
	local ret = KingReturnPasteKeyView.new()
    Drequire("game.activity.toNewServer.KingReturnPasteKeyView_ui"):create(ret,1)
    if false == ret:initView() then
        return nil
    end
    return ret
end

function KingReturnPasteKeyView:initView ()
    self.ctl = ToNewServerController.getInstance()

    self.ui.m_titleLabel:setString(_lang('176220'))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_pasteBtn, _lang('176221'))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, _lang("101274"))
	self.ui.m_descLabel:setString(_lang('176222'))

    self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()

    local editSize = self.ui.m_nameNode:getContentSize()
    self.m_editBox = InputFieldMultiLine:call("create", editSize, "01_24.png", 30)
    self.m_editBox:call("setAddH", 5)
    self.m_editBox:call("setMaxChars", 16)
    self.m_editBox:call("setLineNumber", 1)
    self.m_editBox:call("setFontColor", ccBLACK)    
    self.m_editBox:call("setSwallowsTouches", true)
    self.m_editBox:call("setMoveFlag", true)
    self.m_editBox:call("setcalCharLen", true)
    self.m_editBox:call("setOnlySingleLine", true)
    self.m_editBox:call("setPlaceHolder", '')
    tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
    tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
    self.ui.m_nameNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))

    local key = cc.UserDefault:getInstance():getStringForKey('king_return_token', '')
    MyPrint('king_return_token', key)
    self.m_editBox = tolua.cast(self.m_editBox, 'InputFieldMultiLine')
    self.m_editBox:call('setText', key)

    self:registerTouchFuncs()
end

function KingReturnPasteKeyView:onClickCloseBtn ()
	MyPrint("KingReturnPasteKeyView:onClickCloseBtn")
	PopupViewController:call("removePopupView", self)
end

function KingReturnPasteKeyView:onPasteBtnClick ()
	MyPrint("KingReturnPasteKeyView:onPasteBtnClick")

    -- CCDeviceForLua:call("clipboardSetText", 'test_key')
    local key = CCDeviceForLua:call("clipboardGetText")
    self.m_editBox = tolua.cast(self.m_editBox, 'InputFieldMultiLine')
    local key = self.m_editBox:call('setText', key)
end

function KingReturnPasteKeyView:onOkBtnClick ()
	MyPrint("KingReturnPasteKeyView:onOkBtnClick")
    self.ui.m_okBtn:setEnabled(false)

    self.m_editBox = tolua.cast(self.m_editBox, 'InputFieldMultiLine')
    local key = self.m_editBox:call('getText')

    self.ctl:activate(key)
end

function KingReturnPasteKeyView:onTouchBegan (x, y)
    MyPrint("KingReturnPasteKeyView:onTouchBegan")
	
end

function KingReturnPasteKeyView:onTouchEnded (x, y)
    MyPrint("KingReturnPasteKeyView:onTouchEnded")
    -- PopupViewController:call('removePopupView', self)
    PopupViewController:comFunc("removeLastPopupView", 0)
end

function KingReturnPasteKeyView:onEnter ()
    CCCommonUtilsForLua:call("setHardExitEnabled" , false)
    self:onEnterFrame(0)
    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
    
    local function onActivateRet ()
        -- 王者归来 激活后引导到活动中心
        local currentSceneId = SceneController:call("getCurrentSceneId")
        local scene = ImperialScene:call("getInstance")
        if currentSceneId == SCENE_ID_MAIN and scene then
            scene:call("onMoveToSpeBuildAndPlay", 9990002)
            PopupViewController:call("removeAllPopupView")
        else
            self:call('closeSelf')
        end
    end
    local handler = self:registerHandler(onActivateRet)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, 'KingReturnPasteKeyView:onActivateRet')
end

function KingReturnPasteKeyView:onExit ()
    -- CCCommonUtilsForLua:call("setHardExitEnabled", true)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function KingReturnPasteKeyView:onEnterFrame (dt)
    if nil == dt then
        return
    end
end

return KingReturnPasteKeyView


