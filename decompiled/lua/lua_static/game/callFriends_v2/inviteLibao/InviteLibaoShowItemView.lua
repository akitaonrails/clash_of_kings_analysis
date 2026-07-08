-- @Author:fenghaibin 
-- @Date: 2020-06-30
-- @Description: 新召回礼包内容预览

local InviteLibaoShowItemView = class("InviteLibaoShowItemView", PopupBaseView)
InviteLibaoShowItemView.__index = InviteLibaoShowItemView

function InviteLibaoShowItemView:create( param )
	local view = InviteLibaoShowItemView.new()
	Drequire("game.callFriends_v2.inviteLibao.InviteLibaoShowItemView_ui"):create(view, 0)
	if view:initView(param) then
		return view
	end
end

function InviteLibaoShowItemView:initView( param )
    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    self.exchangeData = param
    self.gold = param.gold_doller
	--有动态资源，替换高清图

    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePrice ,hideNodeName = "m_pNodePrice",parent = self.ui})

	if DynamicResourceController2:call("checkDynamicResource", "king_return_face") == true then	
		CCLoadSprite:call("loadDynamicResourceByName", "king_return_face")	
		local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_item_new.png")
		if frame and not self.gold then
			self.ui.m_sprGoldTitle:setSpriteFrame(frame)
			self.ui.m_sprGoldTitle:setFlipX(false)
		end
    end
    self.ui.m_dollarSign:setVisible(false)
    local oldPrice = LuaController:call("getDollarString", param.oldprice, "")
    self.ui.m_oldDownPriceLabel:setString(oldPrice)
    local newPrice = LuaController:call("getDollarString", param.dollar, param.product_id)
    self.ui.m_newDownPriceLabel:setPositionX(350)
    self.ui.m_newDownPriceLabel:setString(newPrice)
    if self.gold then
		self.ui.m_getGoldNumText:setString(CC_CMDITOA(tostring(self.gold)))
    end

    if self.payButton  then
        self.payButton:setString( math.ceil(tonumber(param.dollar or 0)))
    end

    if not string.isNilOrEmpty(param.name) then
        self.ui.m_ListTitle:setString(getLang(param.name))
    end

    local rewardTbl = {}
    if not string.isNilOrEmpty(param.item) then
        local p_arr = string.split( param.item, "|" )
        for k,v in pairs(p_arr) do
            local rewardItem = {}
            local temp= string.split( v, ";" )
            rewardItem.id = temp[1]
            rewardItem.count = temp[2] or "0"
            rewardItem.type = temp[3] or "7"
            rewardItem.showType = "xml"
            table.insert(rewardTbl, 1, rewardItem)
        end
    end

    if not string.isNilOrEmpty(param.equipment) then
        local p_arr = string.split( param.equipment, "|" )
        for k,v in pairs(p_arr) do
            local rewardItem = {}
            local temp= string.split( v, ";" )
            rewardItem.id = temp[1]
            rewardItem.count = temp[2] or "0"
            rewardItem.type = temp[3] or "14"
            rewardItem.showType = "xml"
            table.insert(rewardTbl, 1, rewardItem)
        end
    end

    self.ui:setTableViewDataSource("m_tableView",rewardTbl)

	return true
end

function InviteLibaoShowItemView:onClickCommonCostBtn( )
	if self.exchangeData then
		self.ui.m_costBtn:setEnabled(false)
		LiBaoController.getInstance():callPayment(self.exchangeData.id)
	end
end

function InviteLibaoShowItemView:onEnter()
	registerScriptObserver(self, self.closeSelf, PAYMENT_COMMAND_RETURN)
end

function InviteLibaoShowItemView:onExit()
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function InviteLibaoShowItemView:closeSelf()
	PopupViewController:call("removePopupView", self)
end

function InviteLibaoShowItemView:onClickBack( )
    self:closeSelf()
end

return InviteLibaoShowItemView