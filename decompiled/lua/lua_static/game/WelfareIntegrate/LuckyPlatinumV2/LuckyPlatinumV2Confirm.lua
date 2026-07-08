-- @Author:fenghaibin 
-- @Date: 2021-07-30
-- @Description: 新白金币转盘 抽奖次数确认

local LuckyPlatinumV2Confirm = class("LuckyPlatinumV2Confirm", PopupBaseView)

function LuckyPlatinumV2Confirm:ctor(minNum,maxNum,price,call_func)
	self.m_call_func = call_func
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyPlatinumV2Confirm.ccbi",0,viewSize,true,
    {"onCloseButtonClick","onUseClick"})
	self:initView(minNum,maxNum,price)
end

function LuckyPlatinumV2Confirm:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function LuckyPlatinumV2Confirm:onCleanup(  )
	self.m_inputNumber:getNumberChangeEvent():remove(self.onNumberChange,self)
end

function LuckyPlatinumV2Confirm:initView(minNum,maxNum,price)
    self.m_price = price
	local staticTextArr = {
		{self.ui.m_lblTitle,getLang( "9461309" ) },
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	local btns = {
		{self.ui.m_useBtn,tostring( minNum * price ) },
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end

	local inputNumber = utils.getExtendClass( 'inputNumber',true ):create({minNum,maxNum})
	self.ui.m_barRoot:addChild(inputNumber)
    self.ui.m_barRoot:setPosition(ccp(0, 0))
	self.m_inputNumber = inputNumber
	inputNumber:moveEditToSubBtnPos()
	self.m_inputNumber:getNumberChangeEvent():add(self.onNumberChange,self)

	self:registerTouchFuncs()
    return true
end


function LuckyPlatinumV2Confirm:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function LuckyPlatinumV2Confirm:onTouchMoved(x, y)

end

function LuckyPlatinumV2Confirm:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function LuckyPlatinumV2Confirm:onCloseButtonClick( pSender )
	self:closeSelf()
end

function LuckyPlatinumV2Confirm:onUseClick( pSender )
	local tFunc = self.m_call_func
	local tNumber = self.m_inputNumber:getNumber()
	if tFunc then
		tFunc(tNumber)
	end
	self:closeSelf()
end

function LuckyPlatinumV2Confirm:onNumberChange(  )
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, tostring( self.m_inputNumber:getNumber() * self.m_price))
end

return LuckyPlatinumV2Confirm