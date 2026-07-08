-- @Author: yanwei
-- @Date: 2021-08-12 16:10:29
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-08-12 16:10:29
-- 宠物模型调整
local NCPetModelDebug = class('NCPetModelDebug', PopupBaseView)

function NCPetModelDebug:create(modelNode)
    local view = NCPetModelDebug.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetModelDebug.ccbi",1,nil,true,
        {'onClickBack'})
    if view:initView(modelNode) then
        return view
    end
end

function NCPetModelDebug:initView(modelNode)
    self.modelNode = modelNode
    self:call('setModelLayerOpacity', 0)

    --x,y
    local posx,posy = self.modelNode:getPosition()
    self.ui.m_name1:setString('x位置')
    self.editBox1 = self:createEditBox(1, posx)
    self.ui.m_name2:setString('y位置')
    self.editBox2 = self:createEditBox(2, posy)
    --scale
    local scale = self.modelNode:getScale()
    self.ui.m_name3:setString('缩放')
    self.editBox3 = self:createEditBox(3, scale)

    return true
end

function NCPetModelDebug:createEditBox(tpe, value)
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
		elseif tostring(pSender) == "return" then
			-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
			self:editBoxTextChanged(editBox:getText(), editBox)
		elseif tostring(pSender) == "changed" then
			-- 输入内容改变时调用
			-- self:editBoxTextChanged(editBox:getText(), editBox)
		end
	end
	editBox:registerScriptEditBoxHandler(editCB1)
	editBox:setText(value)
	return editBox
end

function NCPetModelDebug:editBoxTextChanged( text, editBox )
	-- body
    local value = tonumber(editBox:getText()) or 0
	if editBox == self.editBox1 then
		self.modelNode:setPositionX(value)
	elseif editBox == self.editBox2 then
        self.modelNode:setPositionY(value)
    elseif editBox == self.editBox3 then
        self.modelNode:setScale(value)
	end
end

function NCPetModelDebug:onClickBack()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NCPetModelDebug:onEnter()
    
end

function NCPetModelDebug:onExit()
    
end

return NCPetModelDebug