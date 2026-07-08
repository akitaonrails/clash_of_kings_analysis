-- @Author: tangwen
-- @Desc:   丰收礼金 批量选择界面
-- @Note:   None

local GoldenTouchRecycleConfirm = class("GoldenTouchRecycleConfirm", PopupBaseView)

-- params
--[[
    grade : 积分
    maxNum ： 最大数量
    name ： 名称
    call_func ： 回调
]]

function GoldenTouchRecycleConfirm:ctor(params)
	self.m_call_func = params.call_func
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenTouchRecycleConfirm.ccbi",0,viewSize,true,
    {"onCloseButtonClick","onUseClick","onUseAllClick"})
    self:initView(params)
end

function GoldenTouchRecycleConfirm:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function GoldenTouchRecycleConfirm:onCleanup(  )
	
end

function GoldenTouchRecycleConfirm:initView(params)
	self.m_grade = params.grade
    self.m_maxNum = params.maxNum

	local staticTextArr = {
		-- {self.ui.m_lblTitle,getLang( "52145673", params.name ) },
		{self.ui.m_desTxt,getLang( "104955", params.name ) },
		{self.ui.m_gradeTxt,getLang( '10200463', self.m_grade ) },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	local btns = {
		{self.ui.m_useAllBtn, getLang('571540', params.maxNum) },
        {self.ui.m_useBtn, getLang('105460') },     -- 105460=使用
	}
	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end

	local inputNumber = utils.getExtendClass( 'inputNumber',true ):create({1,params.maxNum})
	self.ui.m_barRoot:addChild(inputNumber)
	self.m_inputNumber = inputNumber
	inputNumber:moveEditToSubBtnPos()
	self.m_inputNumber:getNumberChangeEvent():add(self.onNumberChange,self)

	self:registerTouchFuncs()
    return true
end

function GoldenTouchRecycleConfirm:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function GoldenTouchRecycleConfirm:onTouchMoved(x, y)

end

function GoldenTouchRecycleConfirm:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function GoldenTouchRecycleConfirm:onCloseButtonClick( pSender )
	self:closeSelf()
end

function GoldenTouchRecycleConfirm:onUseClick( pSender )
	local tFunc = self.m_call_func
	local tNumber = self.m_inputNumber:getNumber()
	if tFunc then
		tFunc(tNumber)
	end
	self:closeSelf()
end

function GoldenTouchRecycleConfirm:onNumberChange(  )
    -- 10200463=获得积分：{0}
    local btnStr = getLang('10200463',self.m_inputNumber:getNumber() * self.m_grade)
    self.ui.m_gradeTxt:setString(btnStr)
end

function GoldenTouchRecycleConfirm:onUseAllClick()
    local tFunc = self.m_call_func
	local tNumber = self.m_maxNum
	if tFunc then
		tFunc(tNumber)
	end
	self:closeSelf()
end

return GoldenTouchRecycleConfirm