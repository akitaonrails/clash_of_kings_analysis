

local SkyCityShopItemCell = class("SkyCityShopItemCell", cc.Layer)

function SkyCityShopItemCell:create()
    local view = SkyCityShopItemCell.new()
	Drequire("game.SkyCity.Shop.SkyCityShopItemCell_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityShopItemCell:initView()
    
    return true
end


function SkyCityShopItemCell:refreshCell(data, idx)
	self.data = data

	self.ui.m_icon:removeAllChildren()
	if data.shopType == "1" then 
		data.goodsItemData = {}
		data.goodsItemData.uidata = {}
		data.goodsItemData.uidata.selected = false
		data.goodsItemData.itemId = data.buyItemId

		local goodsItemView = Drequire("game.SkyCity.Bag.SkyCityGoodItem"):create()
		goodsItemView:updateData(data.goodsItemData)
		self.ui.m_icon:addChild(goodsItemView)

		if goodsItemView.config ~= nil then 
			self.ui.m_name:setString( getLang(goodsItemView.config.name) )
		end
	end

	if data.shopType == "2" then 
		data.goodsItemData = {}
		data.goodsItemData.uidata = {}
		data.goodsItemData.uidata.selected = false
		data.goodsItemData.count = data.buyLimit .. "/" .. data.configBuyLimit
		data.goodsItemData.itemId = data.buyItemId

		local goodsItemView = Drequire("game.SkyCity.Bag.SkyCityGoodItem"):create()
		goodsItemView:updateData(data.goodsItemData)
		self.ui.m_icon:addChild(goodsItemView)

		if goodsItemView.config ~= nil then 
			self.ui.m_name:setString( getLang(goodsItemView.config.name) )
		end
	end

	if data.shopType == "3" then 
		data.goodsItemData = {}
		data.goodsItemData.uidata = {}
		data.goodsItemData.uidata.selected = false
		data.goodsItemData.count = data.buyLimit .. "/" .. data.configBuyLimit
		data.goodsItemData.itemId = data.buyItemId

		local ornamentView = Drequire("game.SkyCity.Ornament.SkyCityOrnamentItem"):create()
		ornamentView:updateData(data.goodsItemData)
		self.ui.m_icon:addChild(ornamentView)

		if ornamentView.config ~= nil then 
			self.ui.m_name:setString( getLang(ornamentView.config.name) )
		end
	end

	if tonumber(data.buyLimit) >= tonumber(data.configBuyLimit) then 
		self.ui.m_buyBtn:setEnabled( false )
		CCCommonUtilsForLua:setButtonTitle( self.ui.m_buyBtn, getLang("672503"))
	else
		self.ui.m_buyBtn:setEnabled( true )
		CCCommonUtilsForLua:setButtonTitle( self.ui.m_buyBtn, data.applyItemNum)

		--设置购买按钮的icon
		--self.ui.m_buyIcon
	end
	
end

function SkyCityShopItemCell:onBuyClick()
	local view = Drequire("game.SkyCity.Shop.SkyCityShopBuyView"):create(self.data)
    PopupViewController:addPopupView(view)
end

return SkyCityShopItemCell