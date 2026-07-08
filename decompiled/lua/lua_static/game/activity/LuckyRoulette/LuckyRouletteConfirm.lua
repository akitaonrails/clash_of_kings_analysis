-- @Author:fenghaibin 
-- @Date: 2020-03-23
-- @Description: 幸运轮盘确认页面
local superClass = require("game.activity.Windmill.WindmillConfirm")
local LuckyRouletteConfirm = class("LuckyRouletteConfirm", superClass)

function LuckyRouletteConfirm:ctor(maxNum,price,call_func)
	self.m_call_func = call_func
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyRouletteConfirm.ccbi",0,viewSize,true,{"onCloseButtonClick","onUseClick"})
	self:initView(maxNum,price)
end

function LuckyRouletteConfirm:initView(maxNum,price)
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

	self.ui.m_desTxt:setString(getLang("9461348",price))
	local inputNumber = utils.getExtendClass( 'inputNumber',true ):create({0,maxNum})
	self.ui.m_barRoot:addChild(inputNumber)
	self.m_inputNumber = inputNumber
	inputNumber:moveEditToSubBtnPos()
	self.m_inputNumber:getNumberChangeEvent():add(self.onNumberChange,self)

	self:registerTouchFuncs()
    return true
end

return LuckyRouletteConfirm