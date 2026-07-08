
 local CivilizationCelebrationBuffCell = class("CivilizationCelebrationBuffCell",
	function() 
		return cc.Layer:create()
	end
)

function CivilizationCelebrationBuffCell:create(idx)
	local view = CivilizationCelebrationBuffCell.new()
	Drequire("game.civilization.Carnival.CivilizationCelebrationBuffCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function CivilizationCelebrationBuffCell:initView()
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	self.ccCtrl = require("game.civilization.Carnival.CivilizationCarnivalController").getInstance()
    
	self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	return true
end

function CivilizationCelebrationBuffCell:onEnter( )

end

function CivilizationCelebrationBuffCell:onExit( )
	
end

function CivilizationCelebrationBuffCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_layerTouch, x, y) then
		self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function CivilizationCelebrationBuffCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
end

function CivilizationCelebrationBuffCell:refreshCell(info, idx)
	self.ui.m_btnPay:setVisible(true)
	self.m_info = info
	if self.ccCtrl.ccActStatus == self.ccCtrl.ccActStatusEnum.open 
	or self.ccCtrl.ccActStatus == self.ccCtrl.ccActStatusEnum.wait then
		self.ui.m_btnPay:setEnabled(self.m_info.canBuy == 1 and not isCrossServerNow())
	else
		self.ui.m_btnPay:setEnabled(false)
	end
	self.ui.m_btnPay:setVisible(self.m_info.act == 0)
	self.ui.m_lblActive:setVisible(self.m_info.act == 1 and self.ccCtrl.ccActStatus == self.ccCtrl.ccActStatusEnum.open)
	self.ui.m_lblIsBuy:setVisible(self.m_info.act == 1 and self.ccCtrl.ccActStatus == self.ccCtrl.ccActStatusEnum.wait)
	self.ui.m_lblTitle:setString(getLang(self.m_info.title))
	local disY = 30
	local baseY = (#self.m_info.buff -1 ) / 2 * 30 
	self.ui.m_nodeBuff:removeAllChildren()
	for i=1, #self.m_info.buff do
		local label = cc.Label:createWithSystemFont(getLang(self.m_info.buff[i]), "Helvetica", 16, cc.size(300,0))
		label:setColor(cc.c3b(184, 172, 132))
		self.ui.m_nodeBuff:addChild(label)
		label:setPosition(0, baseY)
		baseY = baseY - disY
	end

	local goldList = LiBaoController.getInstance():getGoldExchangeList()
	if goldList[self.m_info.pId] then
		self.m_itemData = goldList[self.m_info.pId]
		local newPrice = LuaController:call("getDollarString", self.m_itemData.dollar, self.m_itemData.product_id)  -- 支付价格
	--	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnPay, newPrice)
		self.ui.m_pLabelPrice:setString(newPrice)

		if  self.payButton then 
			local  bullionPrice = math.ceil(tonumber(self.m_itemData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 

	else
		self.ui.m_btnPay:setVisible(false)
	end

end

function CivilizationCelebrationBuffCell:onBtnInfo()

end

function CivilizationCelebrationBuffCell:onClickPay()
	self.ui.m_btnPay:setEnabled(false)
	LiBaoController.getInstance():callPayment(self.m_info.pId)
end

return CivilizationCelebrationBuffCell