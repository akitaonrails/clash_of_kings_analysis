-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 外显返场 node

local SpringGiftFestivalSkinNode = class("SpringGiftFestivalSkinNode", cc.TableViewCell)

function SpringGiftFestivalSkinNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalSkinNode.ccbi",0,nil,true,
    {'onBtnBuy'})
    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_price ,hideNodeName = "m_price",parent = self.ui})
end

function SpringGiftFestivalSkinNode:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SpringGiftFestivalSkinNode:refreshNode( info, idx )
    local libaoId = info[1]
    local itemId = info[2]
    local freeItemId = info[3]
    local name = utils.getItemNameByItemId(itemId)
    self.ui.m_itemName:setString(name)
    self:setIcon(itemId, self.ui.m_iconNode, 135)
    self:setIcon(freeItemId, self.ui.m_freeItemNode, 60)
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(libaoId)
    local isHaveData = not table.isNilOrEmpty(itemData)
    self.ui.m_btnBuy:setEnabled(isHaveData)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_buyBg, not isHaveData)
    if isHaveData then
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self.ui.m_price:setString(newPrice)

        if self.payButton then 
            local  bullionPrice = math.ceil(itemData.dollar or 0)
            self.payButton:setString(bullionPrice)
        end 
    else
        self.ui.m_price:setString(getLang('169108')) --169108=已购买
        if self.payButton then 
            self.payButton:setString(getLang('169108'),false)
        end 
    end
    self.exchangeData = itemData
end

function SpringGiftFestivalSkinNode:setIcon( itemId, _node, icon_size )
    local goods_icon = utils.makeGoodsIcon(itemId,'1',nil,{"icon_kuang.png",
    icon_size,1,{cc.c3b(255, 255, 255),14} })
    goods_icon.m_icong_bg:setVisible( false )
	local tb = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
	if tb then
		tb:setVisible( false )
	end
    _node:removeAllChildren()
    _node:addChild(goods_icon)
end

function SpringGiftFestivalSkinNode:onBtnBuy(  pSender )
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if self.exchangeData then
        LiBaoController.getInstance():callPayment(self.exchangeData.id)
    end
end

return SpringGiftFestivalSkinNode