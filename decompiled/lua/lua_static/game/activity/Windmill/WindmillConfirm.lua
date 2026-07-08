-- @Author: tangwen
-- @Desc:   丰收礼金 批量选择界面
-- @Note:   None

local WindmillConfirm = class("WindmillConfirm", PopupBaseView)

function WindmillConfirm:ctor(maxNum,price,call_func)
	self.m_call_func = call_func
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"WindmillConfirm.ccbi",0,viewSize,true,{"onCloseButtonClick","onUseClick"})
    self:initView(maxNum,price)
end

function WindmillConfirm:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function WindmillConfirm:onCleanup(  )
	self.m_inputNumber:getNumberChangeEvent():remove(self.onNumberChange,self)
end

function WindmillConfirm:initView(maxNum,price)
	self.m_price = price

	local staticTextArr = {
		{self.ui.m_lblTitle,getLang( "9461309" ) },
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	local btns = {
		{self.ui.m_useBtn,tostring( price ) },
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end

	local inputNumber = utils.getExtendClass( 'inputNumber',true ):create({0,maxNum})
	self.ui.m_barRoot:addChild(inputNumber)
	self.m_inputNumber = inputNumber
	inputNumber:moveEditToSubBtnPos()
	self.m_inputNumber:getNumberChangeEvent():add(self.onNumberChange,self)

	self:registerTouchFuncs()
    return true
end

function WindmillConfirm:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function WindmillConfirm:onTouchMoved(x, y)

end

function WindmillConfirm:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function WindmillConfirm:onCloseButtonClick( pSender )
	self:closeSelf()
end

function WindmillConfirm:onUseClick( pSender )
	local tFunc = self.m_call_func
	local tNumber = self.m_inputNumber:getNumber()
	if tFunc then
		tFunc(tNumber)
	end
	self:closeSelf()
end

function WindmillConfirm:onNumberChange(  )
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, tostring( self.m_inputNumber:getNumber() * self.m_price))
end

return WindmillConfirm