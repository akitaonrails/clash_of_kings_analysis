local MIN_NAME_CHAR = 3
local MAX_NAME_CHAR = 16

local INPUTFIELD_CLOSE_EVENT = "InputFieldMultiLine.close"
local MSG_CHANGE_NAME_BACK = "changeNameBack"

local OneKeyBuffRename = class("OneKeyBuffRename",
	function()
		return PopupBaseView:create()
	end
)
OneKeyBuffRename.__index = OneKeyBuffRename

function OneKeyBuffRename:create(groupIndex)
	local view = OneKeyBuffRename.new()
	Drequire("game.OneKeyBuff.OneKeyBuffRename_ui"):create(view, 0)
	view:initView(groupIndex)
	return view
end

function OneKeyBuffRename:initView(groupIndex)
	self.v_groupIndex = groupIndex
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("350034"))		-- 350034=更改
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_noBtn, getLang("108532"))		-- 108532=取消

	local editSize = self.ui.m_nameNode:getContentSize()
	self.m_editBox = InputFieldMultiLine:call("create", editSize, "01_24.png", 30)
	self.nameMaxLen = MAX_NAME_CHAR
	self.m_editBox:call("setAddH", 5)
	self.m_editBox:call("setMaxChars", self.nameMaxLen)
	self.m_editBox:call("setLineNumber", 1)
	self.m_editBox:call("setFontColor", ccBLACK)	
	self.m_editBox:call("setSwallowsTouches", true)
	self.m_editBox:call("setMoveFlag", true)
	self.m_editBox:call("setcalCharLen", true)
	self.m_editBox:call("setOnlySingleLine", true)
	self.m_editBox:call("setPlaceHolder", getLang("350033"))	-- 350033=请输入组合名称
	tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
	tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
	self.ui.m_nameNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))

	self.ui.m_nameLabel:setString(getLang("350032"))	-- 350032=增益组合
	self.ui.m_msgLabel:setString(getLang("173132"))		-- 173132=预设名称必须由字符、空格或者数字组成。
	self.ui.m_okBtn:setEnabled(false)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

end

function OneKeyBuffRename:onEnter()
	local function callback1(param) self:onInputFieldCloseEvent(param) end
	local function callback2(param) self:resetBtnState(param) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	local handler2 = t:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, INPUTFIELD_CLOSE_EVENT)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_CHANGE_NAME_BACK)
end

function OneKeyBuffRename:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, INPUTFIELD_CLOSE_EVENT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CHANGE_NAME_BACK)
end

function OneKeyBuffRename:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function OneKeyBuffRename:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end

function OneKeyBuffRename:resetBtnState(pObj)
	self.m_okBtn:setEnabled(true)
end

function OneKeyBuffRename:onInputFieldCloseEvent(params)
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	
	local str = self.m_editBox:call("getText")
	local length = string.len(str)

	local isOk = true
	if (str ~= "" and string.sub(str, 1, 1) == "(") then
		isOk = false
		self.ui.m_msgLabel:setString(getLang("113995"))		--113995=名称中第一个字符不能是"("，请修改
	elseif (length < MIN_NAME_CHAR) then
		isOk = false
		self.ui.m_msgLabel:setString(getLang("105223"))		--105223=此名称太短，至少需要3个字符，请修改

		if (str == "") then
			self.m_editBox:call("setPlaceHolder", getLang("105214"))	--105214=在此输入昵称
		end
	elseif (length > self.nameMaxLen) then
		isOk = false
		self.ui.m_msgLabel:setString(getLang("113988"))		--113988=此名称过长，超过了15个字符，请修改
	elseif (self.m_isExist) then
		isOk = false
		self.ui.m_msgLabel:setString(getLang("105251"))		--105251=此名称已存在，或含有非法字符。
	end

	self.ui.m_okBtn:setEnabled(isOk)
	self.ui.m_nameOkNode:setVisible(true)
	self.ui.m_nameOkNode:getChildByTag(0):setVisible(not isOk)
	self.ui.m_nameOkNode:getChildByTag(1):setVisible(isOk)

	if (isOk) then
		self.ui.m_msgLabel:setString(getLang("173132"))		--173132=预设名称必须由字符、空格或者数字组成。
		-- self.ui.m_msgLabel:setColor(cc.c3b(96, 49, 0))
	else 
		-- self.ui.m_msgLabel:setColor(cc.c3b(255, 0, 0))
	end

	if (length == 0) then
		self.ui.m_msgLabel:setString(getLang("173132"))		--173132=预设名称必须由字符、空格或者数字组成。
		-- self.ui.m_msgLabel:setColor(cc.c3b(96, 49, 0))
		self.ui.m_nameOkNode:setVisible(false)
	end
end

function OneKeyBuffRename:onNoBtnClick( pSender, event )
	Dprint('OneKeyBuffRename:onOkBtnClick')
	PopupViewController:call("removePopupView", self)
end

function OneKeyBuffRename:onOkBtnClick(pSender, event)
	Dprint('OneKeyBuffRename:onOkBtnClick')
	self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
	
	local _newName = self.m_editBox:call("getText")
	if string.find(_newName, "\\") ~= nil then
		CCCommonUtilsForLua:call("flyText", getLang("105251"))		--105251=此名称已存在，或含有非法字符。
		return
	end

	if (string.len(_newName) < 3) then
		CCCommonUtilsForLua:call("flyText", getLang("105223"))		--105223=此名称太短，至少需要3个字符，请修改
	end
	self.m_editBox:call("closeIME")

	-- QuickEquipmentController.getInstance():reqRenameGroup(self.v_groupIndex, _newName)
	Dprint("self.v_groupIndex ", self.v_groupIndex, _newName)
	OneKeyBuffManager.renameCmd( self.v_groupIndex, _newName )
	PopupViewController:call('removePopupView', self)
end

return OneKeyBuffRename