--小球测试跳调转到某一关

local BallGameDebugView = class('BallGameDebugView', PopupBaseView)
local BallGameCtl = require("game.BallGame.BallGameCtl").getInstance()
function BallGameDebugView:create()
    local view = BallGameDebugView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"BallGameDebugView.ccbi",0,nil,true,
        {"onClickOK","onClickCancel","onClickHideBtn"})
    if view:initView(curLevel) then
        return view
    end
end

function BallGameDebugView:initView()
    self.ui.m_name1:setString('当前关卡ID')
	self.editBox1 = self:createEditBox(1, BallGameCtl.curLevel)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, getLang("101274"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, getLang("168035"))
	self.ui.m_lb2:setString("隐藏地块坐标")

	self.isHideBtn = cc.UserDefault:getInstance():getBoolForKey("LOCAL_HIDE_POS", true)
	self.ui.m_sprHideBtn:setVisible(self.isHideBtn)
    return true
end

function BallGameDebugView:createEditBox(tpe, value)
	local editSize = self.ui['m_inputNode'..tpe]:getContentSize()
	-- 输入框
	self.ui['m_inputBg'..tpe]:removeFromParent()
	local editBox = CCEditBox:create(editSize, self.ui['m_inputBg'..tpe]) -- 输入框尺寸，背景图片
	editBox:setPosition(cc.p(editSize.width / 2, editSize.height / 2))
	editBox:setAnchorPoint(cc.p(0.5, 0.5))
	editBox:setFontColor(cc.c3b(0, 0, 0))
	self.ui['m_inputNode'..tpe]:addChild(editBox)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) -- 输入键盘返回类型，done，send，go等
	editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) -- 输入模型，如整数类型，URL，电话号码等，会检测是否符合
	editBox:setMaxLength(10)
	local function editCB1(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- 光标进入，选中全部内容
		elseif tostring(pSender) == "ended" then
			-- 当编辑框失去焦点并且键盘消失的时候被调用
            self:editBoxTextChanged(editBox:getText(), editBox)
		elseif tostring(pSender) == "return" then
			-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
			self:editBoxTextChanged(editBox:getText(), editBox)
		elseif tostring(pSender) == "changed" then
			-- 输入内容改变时调用
			--self:editBoxTextChanged(editBox:getText(), editBox)
		end
	end
	editBox:registerScriptEditBoxHandler(editCB1)
	editBox:setText(value)
	return editBox
end

function BallGameDebugView:editBoxTextChanged( text, editBox )
	-- body
    local value = editBox:getText()
	if editBox == self.editBox1 then
		 BallGameCtl.curLevel = value
	end
end

function BallGameDebugView:onClickOK()
	--清除关卡数据
	self.gameConfig = BallGameCtl:getGameConfig()
	self.gameConfig.mapConfig = {}
	self:call('closeSelf')
	local view = Drequire("game.BallGame.BallGameView"):create()
    PopupViewController:addPopupInView(view)
   
end
function BallGameDebugView:onClickCancel()
	self:call('closeSelf')
end
function  BallGameDebugView:onClickHideBtn()
	self.isHideBtn = not self.isHideBtn
	self.ui.m_sprHideBtn:setVisible(self.isHideBtn)
end
function BallGameDebugView:onEnter()
    
end

function BallGameDebugView:onExit()
    cc.UserDefault:getInstance():setBoolForKey("LOCAL_HIDE_POS", self.isHideBtn) 
end

return BallGameDebugView