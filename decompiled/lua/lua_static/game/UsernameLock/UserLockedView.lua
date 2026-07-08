local UserLockedView = class("UserLockedView", cc.Layer)
UserLockedView.__index = UserLockedView

local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 16

function UserLockedView:create()
	local ret = UserLockedView.new()
    Drequire("game.UsernameLock.UserLockedView_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function UserLockedView:initView(  )
	registerTouchHandler(self)
    self:setTouchEnabled(true)
	self.m_remainTime = 0

	local editSize = self.ui.m_nameNode:getContentSize()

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
	self.m_isExist = false
	self.m_lastName = ""

	self.ui.m_nameLabel:setString(getLang("301012"))
	self.ui.m_msgLabel:setString(getLang("301014"))
	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("113232"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_protectBtn, getLang("104042"))

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)
end

function UserLockedView:setRemainTime(remainTime)
	if remainTime then
		self.m_remainTime = remainTime / 1000 - getTimeStamp()
	end
end

function UserLockedView:onOkBtnClick()
	local function laFunc( dictTable, dict )
		MyPrint("UserLockedView:onOkBtnClick passwordError expireTime", dictTable.passwordError, dictTable.expireTime)
		if dictTable.passwordError then
			if tonumber(dictTable.passwordError) == 0 then
				CCCommonUtilsForLua:call("setHardExitEnabled" , true)
				self:closeSelf()
			elseif tonumber(dictTable.passwordError) == 1 then
				if dictTable.expireTime then
					self.m_remainTime = dictTable.expireTime / 1000 - getTimeStamp()
					local view = Drequire("game.UsernameLock.PasswordErrorView"):create(self.m_remainTime)
					PopupViewController:addPopupView(view)
					self:setCallBackShow(view)
				end
			end
		end
	end
	local dict = CCDictionary:create()
	local password = self.m_editBox1:getText()
	dict:setObject(CCString:create(password),"password")
	local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.unlock", dict, laFunc)
	cmd:sendAndRelease()
end

function UserLockedView:onGmBtnClick()
	LuaController:call("showFAQ")
end

function UserLockedView:onProtectBtnClick()
	local function laFunc(  )
		ToolController:call("useTool", 200410, 1, true, true)
	end
	local function laFunc2(  )
		ToolController:call("buyTool", 200410, 1, self:BuySuccess(), 0, false, false, "", false, true)
	end
	local toolInfo = ToolController:call("getToolInfoByIdForLua", 200410)
	local name = toolInfo:call("getName")
	local dialog
	if toolInfo:call("getCNT") == 0 then
		dialog = YesNoDialog:call("show", getLang("9440020",tostring(500) .. getLang("151412"), name), cc.CallFunc:create(laFunc2))
	else
		dialog = YesNoDialog:call("show", getLang("104955", name), cc.CallFunc:create(laFunc))
	end
	self:setCallBackShow(dialog)
end

function UserLockedView:onAccountBtnClick()
	local view = SetAccountNextView:call("create", 2)
	self:setCallBackShow(view)
	PopupViewController:call("addPopupInView", view)
end

function UserLockedView:BuySuccess( ref )
	
end

function UserLockedView:onTouchBegan(x, y)
	return true
end

function UserLockedView:onEnter()
	CCCommonUtilsForLua:call("setHardExitEnabled" , false)
	self:onEnterFrame(0)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))
	registerScriptObserver(self, self.closeSelf, "AccountLockModifyPassword")
end

function UserLockedView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, "AccountLockModifyPassword")
end

function UserLockedView:onCleanup()
end

function UserLockedView:onEnterFrame(dt)
	if nil == dt then 
		return
	end
	self.m_remainTime = self.m_remainTime - 1
	if self.m_remainTime > 0 then 
		self.ui.m_okBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, format_time(self.m_remainTime))
	else
		self.ui.m_okBtn:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("114049"))
	end
end

function UserLockedView:closeSelf()
    self:removeFromParent()
end

function UserLockedView:setCallBackShow(view)
	self:setVisible(false)
	self:setTouchEnabled(false)
	local node = tolua.cast(view, 'cc.Node')
	local old_fun = node.onCleanup
	if old_fun then
		local new_fun = function ( nodeIns, ... )
			old_fun(nodeIns, ...)
			self:setVisible(true)
			self:setTouchEnabled(true)
		end
		node.onCleanup = new_fun
	else
		local function onNodeEvent( event )
			if event == "cleanup" then
				self:setVisible(true)
				self:setTouchEnabled(true)
			end
		end
		node:registerScriptHandler(onNodeEvent)
	end
end

return UserLockedView
