--点信息
local TitleHeight = 66


local rBtnHeight1 = -70
local rBtnHeight = -39.400001525879

local BullionPaymentTitle = class("BullionPaymentTitle",cc.Layer)
function BullionPaymentTitle:create(rootNode,pos,changeFunc)

	if  not GlobalDataCtr.isOpenCokPayment() then 
		return nil 
    end 
    local view = BullionPaymentTitle.new()
     Drequire("game.LiBao.BullionPayment.BullionPaymentTitle_ui"):create(view, 0)
	if view:initView(rootNode,pos,changeFunc) == false then
		return nil
	end
  	return view
end

function BullionPaymentTitle:ctor()
	
end

function BullionPaymentTitle:initView(rootNode,pos,changeFunc)
	self:updateData()
    self.changeFunc = changeFunc
	rootNode:addChild(self)
	self:setPosition(pos)
	return true
end 


function BullionPaymentTitle:getOffestY()
	return TitleHeight
end 
function BullionPaymentTitle:onButtonChange()
	local isBullionPayment = GlobalData:call("shared"):getProperty("isBullionPayment")
    isBullionPayment = not isBullionPayment
	GlobalData:call("shared"):setProperty("isBullionPayment",isBullionPayment)
	
	gNotifierCenter:trigger("BullionPaymentTitle_Change")
	
	self.ui.m_pSpriteGold:setVisible(isBullionPayment)
	self.ui.m_pSpritebullIon:setVisible(not isBullionPayment)
	
end 

function BullionPaymentTitle:updateData()
	
	local num = GlobalDataCtr.getPlayerQiziGold()
	self.ui.m_pLabelGold:setString(CC_CMDITOA(num))

end 
 
function BullionPaymentTitle:onButtonBuy()
	
	LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel",39)
	if self.changeFunc then
		self.changeFunc()
	end 
end 

function BullionPaymentTitle:onEnter()
    
	gNotifierCenter:listen("qizi_gold_update", self.updateData, self)
end 

function BullionPaymentTitle:onExit()
	gNotifierCenter:ignore("qizi_gold_update", self.updateData, self)
	
end 


return BullionPaymentTitle