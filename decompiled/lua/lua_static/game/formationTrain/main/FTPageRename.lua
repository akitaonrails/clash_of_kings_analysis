-- @Author: haoyanwei
-- @Date:   2020-02-10 10:54:15
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-06-11 17:52:20
--阵法页重命名界面
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTPageRename = class('FTPageRename', function()
	return PopupBaseView:create()
end)


function FTPageRename:create(pageIdx, content, callBack)
	local view = FTPageRename.new()
	Drequire("game.formationTrain.main.FTPageRename_ui"):create(view, 0)
	if view:initView(pageIdx,content,callBack) then
		return view
	end
end

function FTPageRename:initView(pageIdx, content, callBack)
	self:registerTouchFuncs()
	self.m_pageIdx = pageIdx
	self.m_content = content
	self.m_callback = callBack
	self.control = FormationTrainCtr:getInstance()

	self.ui.m_confirmButton:setEnabled(false)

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
	self.m_editBox:setText(content)
	return true
end

function FTPageRename:editBoxTextChanged(text)
	self.ui.m_confirmButton:setEnabled(text ~= "")
end

function FTPageRename:onConfirmButtonClick(pSender, event)
	local content = self.m_editBox:getText()
	if content ~= '' then
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainChangeName(self.m_pageIdx, content)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang('9711864'))
	end
end

function FTPageRename:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function FTPageRename:onTouchMoved( ... )
	-- body
end

function FTPageRename:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_sprBg, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end

function FTPageRename:changeName( tbl )
	-- 改名成功
	if self.m_callback then
		self.m_callback(self.m_pageIdx)
	end
	self:call("closeSelf")
end

function FTPageRename:onEnter(  )
	gNotifierCenter:listen(Events.FormationTrainChangeName, self.changeName, self)
end

function FTPageRename:onExit(  )
	gNotifierCenter:ignore(Events.FormationTrainChangeName, self.changeName, self)
end

return FTPageRename