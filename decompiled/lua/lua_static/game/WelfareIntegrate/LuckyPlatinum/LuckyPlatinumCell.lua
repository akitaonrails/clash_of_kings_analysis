-- @Author: yanwei
-- @Date: 2021-01-14 16:21:53
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-14 16:21:53
-- 白金币转盘cell
local LuckyPlatinumCell = class('LuckyPlatinumCell', cc.Node)

function LuckyPlatinumCell:create()
    local cell = LuckyPlatinumCell.new()
    CCBLoadFile('LuckyPlatinumCell', cell)
    cell:initCell()
    return cell
end

function LuckyPlatinumCell:initCell()
	local control = require('game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumController'):getInstance()
	local icon = control:getBigLuckIcon()
	self.m_bigLuckIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
end

function LuckyPlatinumCell:refreshCell(info, idx)
    -- 刷新cell
    local goodsId = info.item
    local goodsType = info.goodType
	local goodsNum = info.num

	self.m_iconRoot:removeAllChildren()
	self.m_nodeSuper:setVisible(false)
    if idx == 1 then
		--超级大奖
		self.m_nodeSuper:setVisible(true)
		self.m_curIcon = self.m_nodeSuper
	else
		local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil,goodsType)
		local goods_type = item_cp:getRewardType()
		local goods_icon = utils.makeGoodsIcon(goodsId,goodsNum,goods_type,{"blankFrame.png",
			94,1,{cc.c3b(255, 255, 255),20} })
		self.m_curIcon = goods_icon
		goods_icon.m_icong_bg:setVisible( false )
		local tb = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
		if tb then
			tb:setVisible( false )
		end
		
		self.m_iconRoot:addChild(goods_icon)
    end
end

function LuckyPlatinumCell:setRotationFunc( degree )
	self:setRotation(degree)
	if self.m_curIcon then
		self.m_curIcon:setRotation(- degree)
	end
end

function LuckyPlatinumCell:setRotationIcon( degree )
	if self.m_curIcon then
		self.m_curIcon:setRotation(degree)
		self.m_iconDegree = degree
	end
end

function LuckyPlatinumCell:resetIconDegree()
	if self.m_iconDegree then
		self.m_curIcon:setRotation(self.m_iconDegree)
	end
end

function LuckyPlatinumCell:setAnimShow( isShow )
	self.m_sprLight:stopAllActions()
	self.m_sprLight:setVisible(isShow)
	if isShow then
		self.m_sprLight:runAction(cc.Blink:create(1.5, 3))
	end
end

return LuckyPlatinumCell