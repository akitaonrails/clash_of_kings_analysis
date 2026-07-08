-- @Author: tangwen
-- @Desc:   丰收礼金 物品
-- @Note:   None
local WindmillLeaf = class("WindmillLeaf", cc.Node)

function WindmillLeaf:ctor(data)
	self.m_discountRate = 0

	utils.loadCCB( self, "ccbi/WindmillLeaf" )
	self:refreshData(data)
end

function WindmillLeaf:tryCleanIcon(  )
	if self.m_curIcon then
		self.m_curIcon:removeFromParentAndCleanup( true )
		self.m_curIcon = nil
	end
end

function WindmillLeaf:refreshData( data )
	self:tryCleanIcon()
	local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil,data.goodsType)
	local goods_type = item_cp:getRewardType()
	local goods_icon = utils.makeGoodsIcon(data.goodsId,data.goodsNum,goods_type,{"blankFrame.png",
        94,1,{cc.c3b(255, 255, 255),20} })
	self.m_curIcon = goods_icon
	goods_icon.m_icong_bg:setVisible( false )
	local tb = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
	if tb then
		tb:setVisible( false )
	end
	self.m_iconRoot:addChild(goods_icon)
end

function WindmillLeaf:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.activity.Windmill.WindmillMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function WindmillLeaf:setRotationFunc( degree )
	self:setRotation(degree)
	if self.m_curIcon then
		self.m_curIcon:setRotation(- degree)
	end
end

return WindmillLeaf