local KingdomWarDiceGiveView = class("KingdomWarDiceGiveView", function()
	return PopupBaseView:create()
end)

function KingdomWarDiceGiveView:create(actId)
	local view = KingdomWarDiceGiveView.new()
	Drequire("game.activity.KingdomWar.KingdomWarDiceGiveView_ui"):create(view, 0)
	if view:initView(actId) then
		return view
	end
end

function KingdomWarDiceGiveView:initView(actId)
	self.actId = actId
	self.m_desc = getLang("550102")
	self.ui.m_descLabel:setString(self.m_desc)
	self.ui.m_confirmButton:setEnabled(false)
	self.diceCtl = require("game.FestivalActivities.FestivalActivitiesDiceController").getInstance()
	self.diceCtl:sendUsers(self.actId)
	self.ui.m_giveTime:setString(getLang("550106")..self.diceCtl:getData(self.actId).avaSend)

	local editSize = self.ui.m_inputNode:getContentSize()
	local editpic = CCLoadSprite:call("createScale9Sprite", "UI_Alliance_TextBox.png")
	editpic:setContentSize(editSize)
	editpic:setInsetBottom(1)
	editpic:setInsetTop(1)
	editpic:setInsetRight(1)
	editpic:setInsetLeft(1)
	-- 输入框
	self.m_editBox = CCEditBox:create(editSize, editpic) -- 输入框尺寸，背景图片
	self.m_editBox:setPosition(cc.p(editSize.width / 2, editSize.height / 2))
	self.m_editBox:setAnchorPoint(cc.p(0.5, 0.5))
	self.m_editBox:setFontColor(cc.c3b(0, 0, 0))
	self.ui.m_inputNode:addChild(self.m_editBox)
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) -- 输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) -- 输入模型，如整数类型，URL，电话号码等，会检测是否符合
	self.m_editBox:setMaxLength(8)
	local function editCB1(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- 光标进入，选中全部内容
		elseif tostring(pSender) == "ended" then
			-- 当编辑框失去焦点并且键盘消失的时候被调用
		elseif tostring(pSender) == "return" then
			-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
		elseif tostring(pSender) == "changed" then
			-- 输入内容改变时调用
			self:editBoxTextChanged(self.m_editBox:getText())
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB1)
	return true
end

function KingdomWarDiceGiveView:editBoxTextChanged(text)
	local temp = ""
	temp = text
	self.m_editBox:setText(temp)
	self.ui.m_confirmButton:setEnabled(temp ~= "" and self.diceCtl:getData(self.actId).avaSend > 0)
end

function KingdomWarDiceGiveView:onCloseButtonClick()
	self:call("closeSelf")
end

function KingdomWarDiceGiveView:onConfirmButtonClick()
	local inputNum = self.m_editBox:getText()
	if inputNum then
		self.diceCtl:sendHelp(self.actId, inputNum)
		self:call("closeSelf")
	else
		CCCommonUtilsForLua:call("flyHint", "", "", self.m_desc)
	end
end

function KingdomWarDiceGiveView:onSearchButtonClick()
	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("777"), "1")
	dic1:setObject(CCBool:create(false), "2")
	dic1:setObject(CCInteger:create(1), "3")
	LuaController:comFunc("toSelectUser", dic1)
end

function KingdomWarDiceGiveView:onEnter()
	local function callback()
		local tbl = self.diceCtl:getUsers()
		if tbl then
			local data = {}
			for k, v in pairs(tbl) do
				table.insert(data, v)
			end
			self.ui:setTableViewDataSource("m_list", data)
			if #data <= 0 then
				self.ui.m_nullLabel:setVisible(true)
			end
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_DICE_SEND_USER")

	local function callback1(ref)
		local text = tolua.cast(ref,"CCString"):getCString()
		self:editBoxTextChanged(text)
	end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg.user.choose")

	local function callback2(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.name then
			self:editBoxTextChanged(tbl.name)
		end
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_DIVE_GIVE_COPY")
    
end

function KingdomWarDiceGiveView:onExit()
	unregisterScriptObserver(self, "MSG_DICE_SEND_USER")
	unregisterScriptObserver(self, "msg.user.choose")
	unregisterScriptObserver(self, "MSG_DIVE_GIVE_COPY")
end

return KingdomWarDiceGiveView