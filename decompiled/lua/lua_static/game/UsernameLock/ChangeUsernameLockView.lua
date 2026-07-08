local ChangeUsernameLockView = class("ChangeUsernameLockView", function() return PopupBaseView:call("create") end)
ChangeUsernameLockView.__index = ChangeUsernameLockView


local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 6

function ChangeUsernameLockView:create(  )
	MyPrint("ChangeUsernameLockView:create")
	local ret = ChangeUsernameLockView.new()
    Drequire("game.UsernameLock.ChangeUsernameLockView_ui"):create(ret,1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function ChangeUsernameLockView:initView()
    self.m_sendRemainTime = 0
	local editSize = self.ui.m_nameNode1:getContentSize()
    local editpic1 = CCLoadSprite:call("createScale9Sprite", "UI_Alliance_TextBox.png")
    editpic1:setContentSize(editSize)
    editpic1:setInsetBottom(1)
    editpic1:setInsetTop(1)
    editpic1:setInsetRight(1)
    editpic1:setInsetLeft(1)
    -- 输入框
    self.m_editBox1 = CCEditBox:create(editSize, editpic1)  --输入框尺寸，背景图片
    self.m_editBox1:setPosition(cc.p(editSize.width/2, editSize.height/2))
    self.m_editBox1:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox1:setFontColor(cc.c3b(0, 0, 0))
    self.ui.m_nameNode1:addChild(self.m_editBox1)
    self.m_editBox1:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox1:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox1:setInputFlag(0)
    self.m_editBox1:setMaxLength(6)
    -- self.m_editBox1:setText(getLang("301016"))
    -- self.m_editBox1:setText("0")
    local editpic2 = CCLoadSprite:call("createScale9Sprite", "UI_Alliance_TextBox.png")
    editpic2:setContentSize(editSize)
    editpic2:setInsetBottom(1)
    editpic2:setInsetTop(1)
    editpic2:setInsetRight(1)
    editpic2:setInsetLeft(1)
	self.m_editBox2 = CCEditBox:create(editSize, editpic2)  --输入框尺寸，背景图片
    self.m_editBox2:setPosition(cc.p(editSize.width/2, editSize.height/2))
    self.m_editBox2:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox2:setFontColor(cc.c3b(0, 0, 0))
    self.ui.m_nameNode2:addChild(self.m_editBox2)
    self.m_editBox2:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox2:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox2:setInputFlag(0)
    self.m_editBox2:setMaxLength(6)
    -- self.m_editBox2:setText(getLang("301016"))
	local editpic3 = CCLoadSprite:call("createScale9Sprite", "UI_Alliance_TextBox.png")
    editpic3:setContentSize(editSize)
    editpic3:setInsetBottom(1)
    editpic3:setInsetTop(1)
    editpic3:setInsetRight(1)
    editpic3:setInsetLeft(1)
	self.m_editBox3 = CCEditBox:create(editSize, editpic3)  --输入框尺寸，背景图片
    self.m_editBox3:setPosition(cc.p(editSize.width/2, editSize.height/2))
    self.m_editBox3:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox3:setFontColor(cc.c3b(0, 0, 0))
    self.ui.m_nameNode3:addChild(self.m_editBox3)
    self.m_editBox3:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox3:setInputMode(cc.EDITBOX_INPUT_MODE_EMAILADDR) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox3:setMaxLength(6)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("114049"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_sendBtn, getLang("301010"))
	self.ui.m_infoLabel:setString(getLang("301011"))
    self.ui.m_textLabel1:setString(getLang("301006"))
    self.ui.m_textLabel2:setString(getLang("301007"))
	self.ui.m_textLabel3:setString(getLang("114044"))
	self.ui.m_textLabel4:setString(getLang("301016"))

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

    self.ui.m_useBtn:setEnabled(true)


    -- self.m_sendRemainTime = sendRemainTime 


    local function laFunc( dictTable, dict )
        self:initCdtime(dictTable, dict)
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("getSetPasswordView"),"M__REQUEST_ID__H")
    local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.getSetPasswordView", dict, laFunc)
    cmd:sendAndRelease()	
end

function ChangeUsernameLockView:onClickCloseBtn()
	MyPrint("ChangeUsernameLockView:onClickCloseBtn")
	PopupViewController:call("removePopupView", self)
end

function ChangeUsernameLockView:onUseClick(  )
	MyPrint("ChangeUsernameLockView:onUseClick")
    -- self.m_sendRemainTime = 5
    -- self.ui.m_sendBtn:setEnabled(false)

    local function laFunc( dictTable, dict )
        if dictTable.success then 
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("301023"))
            CCCommonUtilsForLua:call("setHardExitEnabled" , true)
            PopupViewController:call("removeAllPopupView")
            postNotification("AccountLockModifyPassword")
        end
    end
    local dict = CCDictionary:create()

    local password1 = self.m_editBox1:getText()
    local password2 = self.m_editBox2:getText()
    local verifCode = self.m_editBox3:getText()
    if password1 == password2 then
        dict:setObject(CCString:create(password1),"password1")
        dict:setObject(CCString:create(password2),"password2")
        dict:setObject(CCString:create(verifCode),"verifCode")
        local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.modifyPassword", dict, laFunc)
        cmd:sendAndRelease()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("301021"))
    end
end

function ChangeUsernameLockView:onSendClick(  )
	MyPrint("ChangeUsernameLockView:onSendClick")
    -- self.m_sendRemainTime = 5
    -- self.ui.m_sendBtn:setEnabled(false)

    local function laFunc( dictTable, dict )
        self:refreshCdTime(dictTable, dict )
    end
    local dict = CCDictionary:create()

    local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.sendVerifCode4Modify", dict, laFunc)
    cmd:sendAndRelease()
end

function ChangeUsernameLockView:refreshCdTime( ref  )
    MyPrint("ChangeUsernameLockView:refreshCdTime ",(tonumber(ref.expireTime)/1000 - getTimeStamp()) )
    -- local dict = dictToLuaTable(ref)
    if ref.expireTime then
        self.m_sendRemainTime = (tonumber(ref.expireTime)/1000 - getTimeStamp())
    end
end

function ChangeUsernameLockView:onTouchBegan(x, y)
	
end


function ChangeUsernameLockView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled" , false)
    self:onEnterFrame(0)
    local function updatefunc(dt) self:onEnterFrame(dt) end 
    self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
end


function ChangeUsernameLockView:onExit()
    -- CCCommonUtilsForLua:call("setHardExitEnabled" , true)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function ChangeUsernameLockView:onCleanup()
end

function ChangeUsernameLockView:onEnterFrame( dt )
    MyPrint("ChangeUsernameLockView:onEnterFrame ", self.m_sendRemainTime )
    if nil == dt then
        return
    end
    self.m_sendRemainTime = self.m_sendRemainTime - 1
    if self.m_sendRemainTime > 0 then 
        self.ui.m_sendBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_sendBtn, format_time(self.m_sendRemainTime))
    else
        self.ui.m_sendBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_sendBtn, getLang("301010"))
    end
end


function ChangeUsernameLockView:initCdtime(dictTable,dict)
    if dictTable.expireTime then
        self.m_sendRemainTime = dictTable.expireTime / 1000 - getTimeStamp()
    end
end
return ChangeUsernameLockView