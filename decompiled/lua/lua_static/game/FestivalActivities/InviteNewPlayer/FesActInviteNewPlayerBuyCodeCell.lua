local FesActInviteNewPlayerBuyCodeCell = class("FesActInviteNewPlayerBuyCodeCell",
	function()
		return cc.Node:create()
	end
)

function FesActInviteNewPlayerBuyCodeCell:create( info )
	local node = FesActInviteNewPlayerBuyCodeCell.new()
	Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerBuyCodeCell_ui"):create(node, 0)
	if node:initNode(info) then 
		return node
	end
end

function FesActInviteNewPlayerBuyCodeCell:initNode( info )
	self:setData(info)
	return true
end

function FesActInviteNewPlayerBuyCodeCell:setData( info )
	self.m_info = info
	self.m_activityId = info.activityId
	if self.m_info.useCode == nil or self.m_info.useCode == "" then 
		local editSize = self.ui.m_inputNode:getContentSize()
		local editpic = CCLoadSprite:call("createScale9Sprite", "blankFrame.png")
		editpic:setContentSize(editSize)
		editpic:setInsetBottom(1)
		editpic:setInsetTop(1)
		editpic:setInsetRight(1)
		editpic:setInsetLeft(1)
		self.m_editBox = CCEditBox:create(editSize, editpic) -- 输入框尺寸，背景图片
		self.m_editBox:setPosition(cc.p(editSize.width / 2, editSize.height / 2))
		self.m_editBox:setAnchorPoint(cc.p(0.5, 0.5))
		self.m_editBox:setFontColor(cc.c3b(132, 233, 170))
		self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) -- 输入键盘返回类型，done，send，go等
		self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) -- 输入模型，如整数类型，URL，电话号码等，会检测是否符合
		self.m_editBox:setMaxLength(16)
		local function editBoxHandler(strEventName, pSender)
			if tostring(pSender) == "began" then
				-- 光标进入，选中全部内容
			elseif tostring(pSender) == "ended" then
				-- 当编辑框失去焦点并且键盘消失的时候被调用
			elseif tostring(pSender) == "return" then
				-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
				self:editBoxReturn()
			elseif tostring(pSender) == "changed" then
				-- 输入内容改变时调用
			end
		end
		self.m_editBox:registerScriptEditBoxHandler(editBoxHandler)
		self.ui.m_inputNode:addChild(self.m_editBox)
		self.ui.m_leftLabel:setString(getLang("9700324"))
		self.ui.m_bindBtn:setVisible(true)
	else
		self.ui.m_bindBtn:setVisible(false)
		self.ui.m_leftLabel:setString(getLang("9700443"))
		self.ui.m_rightLabel:setString(info.useCode)
	end
end

function FesActInviteNewPlayerBuyCodeCell:onClickBindBtn(  )
	self.m_code = self.m_editBox:getText()
	if string.len(self.m_code) ~= 16 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249897")) -- 4249897=输入的激活码无效请重新输入
		return
	end
	local inviteNewPlayerCtl = require("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerController").getInstance()
	inviteNewPlayerCtl:reqBind(self.m_activityId, self.m_code)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")	
end

function FesActInviteNewPlayerBuyCodeCell:editBoxReturn()
	self.m_code = self.m_editBox:getText()
end

function FesActInviteNewPlayerBuyCodeCell:onClickBuyBtn(  )
	-- self:call("closeSelf")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")	
	local view = Drequire("game.LiBao.LibaoTabGroupView_New").create()
	PopupViewController:addPopupInView(view)
end

return FesActInviteNewPlayerBuyCodeCell