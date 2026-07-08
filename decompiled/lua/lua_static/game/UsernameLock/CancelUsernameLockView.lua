local CancelUsernameLockView = class("CancelUsernameLockView", function() return PopupBaseView:call("create") end)
CancelUsernameLockView.__index = CancelUsernameLockView

local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 16

function CancelUsernameLockView:create(item)
	local ret = CancelUsernameLockView.new()
    Drequire("game.UsernameLock.CancelUsernameLockView_ui"):create(ret, 1)
    if ret:initView(item) == false then
        return nil
    end
    return ret
end

function CancelUsernameLockView:initView( item )
	self.m_item = item
	self.m_remainTime = 0

	local editSize = self.ui.m_nameNode:getContentSize()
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
    self.ui.m_nameNode:addChild(self.m_editBox1)
    self.m_editBox1:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox1:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox1:setMaxLength(6)
   self.m_editBox1:setInputFlag(0)

	self.ui.m_nameLabel:setString(getLang("301013"))
	self.ui.m_msgLabel:setString(getLang("301014"))
	
	-- self.ui.m_nameNode:addChild(tolua.cast(self.m_editBox1, "cc.Node"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("114049"))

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



	local function laFunc( dictTable, dict )
		if dictTable.expireTime then
			self.m_remainTime = dictTable.expireTime/1000 - getTimeStamp()
		end
	end
	local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.getCloseLockView", dict, laFunc)
	cmd:sendAndRelease()
end

function CancelUsernameLockView:onOkBtnClick()
	local dict = CCDictionary:create()
	local password = self.m_editBox1:getText()
	
	-- dict:setObject(CCString:create("setPassword"),"M__REQUEST_ID__H")

	-- MyPrint("CancelUsernameLockView:onOkBtnClick", dictTable.passwordError, dictTable.expireTime)
	local function laFunc( dictTable, dict )
		MyPrint("CancelUsernameLockView:onOkBtnClick dictTable.passwordError", dictTable.passwordError)
		if tonumber(dictTable.passwordError) == 0 then
			
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			MyPrint("CancelUsernameLockView:onOkBtnClick LOCK  closed!!!", playerInfo:getProperty("usernameLockOn"))
			playerInfo:setProperty("usernameLockOn", 0)
			MyPrint("CancelUsernameLockView:onOkBtnClick LOCK  closed!!!", playerInfo:getProperty("usernameLockOn"))
			PopupViewController:call("removeAllPopupView")
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("301022"))
		elseif tonumber(dictTable.passwordError) == 1 then 
			if dictTable.expireTime then 
				self.m_remainTime = dictTable.expireTime/1000 - getTimeStamp()
				local view = Drequire("game.UsernameLock.PasswordErrorView"):create(self.m_remainTime, "CancelUsernameLockView")
				PopupViewController:addPopupView(view)
				PopupViewController:call("removePopupView", self)
				
			end
		end
	end

	dict:setObject(CCString:create(password),"password")

	local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.closeLock", dict, laFunc)
	cmd:sendAndRelease()
end

function CancelUsernameLockView:onClickCloseBtn()
	PopupViewController:call("removePopupView",self)
end



function CancelUsernameLockView:getDataBack( ref )
	
end


function CancelUsernameLockView:onTouchBegan(x, y)
	-- if (not isTouchInside(self.ui.m_bg, x, y)) then
	-- 	PopupViewController:call("removePopupView", self)
	-- end
	return true
end

function CancelUsernameLockView:onEnter()
	self:onEnterFrame(0)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
end


function CancelUsernameLockView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function CancelUsernameLockView:onEnterFrame(dt)
	if nil == dt then
		return
	end
	
	if tonumber(self.m_remainTime) > 0 then 
		self.m_remainTime = self.m_remainTime - 1
		self.ui.m_okBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, format_time(self.m_remainTime))
	else
		self.ui.m_okBtn:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("114049"))
	end
end
return CancelUsernameLockView
