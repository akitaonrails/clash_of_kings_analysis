--点信息

--这个是个静态的，值会被初始化一次
local TitleHeight = 66


local rBtnHeight1 = -70
local rBtnHeight = -39.400001525879
local count = 0
local BullionPaymentTitleStatic = class("BullionPaymentTitleStatic",cc.Layer)
function BullionPaymentTitleStatic:create(parmas)
   
	if  not GlobalDataCtr.isOpenCokPayment() then 
		return nil 
    end 
    local view = BullionPaymentTitleStatic.new()
     Drequire("game.LiBao.BullionPayment.BullionPaymentTitle_ui"):create(view, 0)
	if view:initView(parmas) == false then
		return nil
	end
  	return view
end

function BullionPaymentTitleStatic:ctor()
	
end


function BullionPaymentTitleStatic:setIsJump(isjump)
	self.m_isJump = isjump
end 

function BullionPaymentTitleStatic:AddCond()
	count  = count + 1
end 

function BullionPaymentTitleStatic:show(ishow,isgold)
	
	if ishow then
		count  = count + 1
		self.m_uiTitle:setPositionY(rBtnHeight1)
		self.m_pNodeBullionNode:setVisible(ishow)
	else
		count  = count - 1 
		if count < 0  then
			-- body
			count = 0
		end
		if count < 1 then
			self.m_uiTitle:setPositionY(0)
			self.m_pNodeBullionNode:setVisible(ishow)
		end 
	end 
    Dprint("@@@@@@@@count = ",count)
	

	isgold = isgold or false
	
	--self.m_goldNewNode:setVisible(isgold)
--	self.m_goldNewNode1:setVisible(not isgold)
end

function BullionPaymentTitleStatic:initView(parmas)
	-- self.changeDelegate = parmas.changeDelegate
	 self.m_uiTitle =  UIComponent:call("getInstance"):getProperty("m_uiTitle")
	 self.m_pNodeBullionNode = UIComponent:call("getInstance"):getProperty("m_pNodeBullionNode")
	 self.m_goldNewNode = UIComponent:call("getInstance"):getProperty("m_goldNewNode")
	 self.m_goldNewNode1 = UIComponent:call("getInstance"):getProperty("m_goldNewNode1")
	 self.m_goldNewNode1:setVisible(false)
	 self.m_pNodeBullionNode:setVisible(false)
	 self.m_isJump = true
	 self:updateData()
	return true
end 


function BullionPaymentTitleStatic:getOffestY()
	return TitleHeight
end 
function BullionPaymentTitleStatic:onButtonChange()
	local isBullionPayment = GlobalData:call("shared"):getProperty("isBullionPayment")
    isBullionPayment = not isBullionPayment
	GlobalData:call("shared"):setProperty("isBullionPayment",isBullionPayment)
	
	gNotifierCenter:trigger("BullionPaymentTitle_Change")
	
	self.ui.m_pSpriteGold:setVisible(isBullionPayment)
	self.ui.m_pSpritebullIon:setVisible(not isBullionPayment)
	
end 

function BullionPaymentTitleStatic:updateData()
	

	local num = GlobalDataCtr.getPlayerQiziGold()
	self.ui.m_pLabelGold:setString(CC_CMDITOA(num))

end 
 
function BullionPaymentTitleStatic:onButtonBuy()
	if not self.m_isJump then
		return
	end 
	LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel",39)
end 

function BullionPaymentTitleStatic:onEnter()
    
	gNotifierCenter:listen("qizi_gold_update", self.updateData, self)
end 

function BullionPaymentTitleStatic:onExit()
	gNotifierCenter:ignore("qizi_gold_update", self.updateData, self)
end 

function BullionPaymentTitleStatic:onCleanup()
end
return BullionPaymentTitleStatic