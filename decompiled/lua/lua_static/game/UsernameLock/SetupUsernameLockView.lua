local SetupUsernameLockView = class("SetupUsernameLockView", function() return PopupBaseView:call("create") end)
SetupUsernameLockView.__index = SetupUsernameLockView


local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 6

function SetupUsernameLockView:create( sendRemainTime )
	MyPrint("SetupUsernameLockView:create")
	local ret = SetupUsernameLockView.new()
    Drequire("game.UsernameLock.SetupUsernameLockView_ui"):create(ret,1)
    if ret:initView(sendRemainTime) == false then
        return nil
    end
    return ret
end

function SetupUsernameLockView:initView(sendRemainTime)
	CCLoadSprite:call("loadDynamicResourceByName", "manual")
	local sendRemainTime = sendRemainTime or 0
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
    self.m_editBox3:setMaxLength(100)

	local editpic4 = CCLoadSprite:call("createScale9Sprite", "UI_Alliance_TextBox.png")
    editpic4:setContentSize(editSize)
    editpic4:setInsetBottom(1)
    editpic4:setInsetTop(1)
    editpic4:setInsetRight(1)
    editpic4:setInsetLeft(1)
	self.m_editBox4 = CCEditBox:create(editSize, editpic4)  --输入框尺寸，背景图片
    self.m_editBox4:setPosition(cc.p(editSize.width/2, editSize.height/2))
    self.m_editBox4:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox4:setFontColor(cc.c3b(0, 0, 0))
    self.ui.m_nameNode4:addChild(self.m_editBox4)
    self.m_editBox4:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox4:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox4:setMaxLength(4)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("114049"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_sendBtn, getLang("301010"))
	self.ui.m_infoLabel:setString(getLang("301005"))
	self.ui.m_textLabel1:setString(getLang("301006"))
    self.ui.m_textLabel2:setString(getLang("301007"))
	self.ui.m_textLabel3:setString(getLang("114050"))
	self.ui.m_textLabel4:setString(getLang("114044"))
	self.ui.m_textLabel5:setString(getLang("301009"))
	self.ui.m_textLabel6:setString("_______")
	self.ui.m_textLabel7:setString(getLang("301016"))
	self.ui.m_textLabel8:setString(getLang("301031"))
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

    local function editCB1 (strEventName,pSender)
    	if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            --self:editBoxReturn(self.m_serverEditBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged1(self.m_editBox1:getText())     
        end
    end
    local function editCB2 (strEventName,pSender)
       if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            --self:editBoxReturn(self.m_serverEditBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged2(self.m_editBox2:getText())     
        end
    end
    self.m_editBox1:registerScriptEditBoxHandler(editCB1) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.m_editBox2:registerScriptEditBoxHandler(editCB2)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	self.ui.m_useBtn:setEnabled(true)
	self.ui.m_onSpr:setVisible(true)

	self.m_sendRemainTime = sendRemainTime 
    local icon = CCLoadSprite:call("createSprite","daily_activity_14.png")
    icon:setScaleX(0.95)
    -- icon:setContentSize(cc.size(500,50))
    if icon then
        self.ui.m_picNode:addChild(icon)
    end

	local function laFunc( dictTable, dict )
		self:initCdtime(dictTable, dict)
	end
	local dict = CCDictionary:create()
	-- dict:setObject(CCString:create("getSetPasswordView"),"M__REQUEST_ID__H")
	local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.getSetPasswordView", dict, laFunc)
	cmd:sendAndRelease()
end

function SetupUsernameLockView:editBoxTextChanged1( text )
	local temp = ""
    for s in string.gmatch(text, "%d") do
        temp = temp .. s
    end
    self.m_editBox1:setText(temp)
end
function SetupUsernameLockView:editBoxTextChanged2( text )
	local temp = ""
    for s in string.gmatch(text, "%d") do
        temp = temp .. s
    end
    self.m_editBox2:setText(temp)
end

function SetupUsernameLockView:onClickCloseBtn()
	MyPrint("SetupUsernameLockView:onClickCloseBtn")
	PopupViewController:call("removePopupView", self)
end

function SetupUsernameLockView:onInfoClick()
	YesNoDialog:show(getLang("301025"))
end

function SetupUsernameLockView:onUseClick(  )
	MyPrint("SetupUsernameLockView:onUseClick")
	local function laFunc( dictTable, dict )
		MyPrint("SetupUsernameLockView:onUseClick laFunc")
		if dictTable.success then 
			MyPrint("SetupUsernameLockView. SETLOCK OK")
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			MyPrint("before",playerInfo:getProperty("usernameLockOn"))
			playerInfo:setProperty("usernameLockOn", 1)
			MyPrint("before",playerInfo:getProperty("usernameLockOn"))
			PopupViewController:call("removeAllPopupView")
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("101464"))
		end
	end
	local dict = CCDictionary:create()
	local password1 = self.m_editBox1:getText()
	local password2 = self.m_editBox2:getText()
	local emailAddr = self.m_editBox3:getText()
	local verifCode = self.m_editBox4:getText()
	-- dict:setObject(CCString:create("setPassword"),"M__REQUEST_ID__H")
	if password1 == password2 then
		dict:setObject(CCString:create(password1),"password1")
		dict:setObject(CCString:create(password2),"password2")
		dict:setObject(CCString:create(emailAddr),"emailAddr")
		dict:setObject(CCString:create(verifCode),"verifCode")
		local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.setPassword", dict, laFunc)
		cmd:sendAndRelease()
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("301021"))
	end
end

function SetupUsernameLockView:onSendClick(  )
	MyPrint("SetupUsernameLockView:onSendClick")
	-- self.m_sendRemainTime = 5
	-- self.ui.m_sendBtn:setEnabled(false)

	local function laFunc( dictTable, dict )
		self:refreshCdTime(dictTable, dict )
	end
	local dict = CCDictionary:create()

	
	local emailAddr = self.m_editBox3:getText()
	-- dict:setObject(CCString:create("sendVerifCode"),"M__REQUEST_ID__H")
	
	dict:setObject(CCString:create(emailAddr),"emailAddr")
	local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.sendVerifCode", dict, laFunc)
	cmd:sendAndRelease()
end


function SetupUsernameLockView:refreshCdTime( ref  )
	dump(ref, "SetupUsernameLockView:refreshCdTime~~")
	if ref and ref.expireTime then
		self.m_sendRemainTime = tonumber(ref.expireTime)  / 1000 - getTimeStamp()
		MyPrint("SetupUsernameLockView:refreshCdTime~~ self.m_sendRemainTime", self.m_sendRemainTime)
	end
end

function SetupUsernameLockView:showAgreement()
	MyPrint("SetupUsernameLockView:showAgreement")
	
	FaqHelper:call("showSingleFAQ", "45276")
end


function SetupUsernameLockView:onTouchBegan(x, y)
	MyPrint("SetupUsernameLockView:onTouchBegan")
	if isTouchInside(self.ui.m_touchNode, x, y) then
		if self.ui.m_onSpr:isVisible() == true then
			self.ui.m_onSpr:setVisible(false)
			self.ui.m_useBtn:setEnabled(false)
		else
			self.ui.m_onSpr:setVisible(true)
			self.ui.m_useBtn:setEnabled(true)
		end
	end
	if isTouchInside(self.ui.m_textLabel6, x, y) then
		self:showAgreement()
	end
	return true
end


function SetupUsernameLockView:onEnter()
	self:onEnterFrame(0)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
end


function SetupUsernameLockView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function SetupUsernameLockView:onEnterFrame(dt)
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

function SetupUsernameLockView:initCdtime(dictTable,dict)
	MyPrint("SetupUsernameLockView:initCdtime dictTable.expireTime" ,dictTable.expireTime)
	if dictTable.expireTime then
		self.m_sendRemainTime = tonumber(dictTable.expireTime) / 1000 - getTimeStamp()
	end
end

return SetupUsernameLockView