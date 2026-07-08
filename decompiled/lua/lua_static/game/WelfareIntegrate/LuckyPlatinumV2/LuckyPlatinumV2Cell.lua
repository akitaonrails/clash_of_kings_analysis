-- @Author:fenghaibin 
-- @Date: 2021-07-30
-- @Description: 新白金币转盘
-- 白金币转盘cell
local LuckyPlatinumV2Cell = class('LuckyPlatinumV2Cell', cc.Node)

function LuckyPlatinumV2Cell:create()
    local cell = LuckyPlatinumV2Cell.new()
    CCBLoadFile('LuckyPlatinumCell', cell)
    return cell
end

function LuckyPlatinumV2Cell:refreshCell(info, isFirst)
    -- 刷新cell
    local goodsId = info.goodsId
    local goodsType = info.goodsType
	local goodsNum = info.goodsNum

	if isFirst and CCCommonUtilsForLua:isFunOpenByKey('new_coin_lucky_wheel_show_count') then
		self.m_lotteryNum:setString(table.concat({'x', atoi(info.lotteryNum)}))
	end

	local root_pos = isFirst and ccp(0, 10) or ccp(0, -10)
	self.m_iconRoot:setPosition(root_pos)

	self.m_iconRoot:removeAllChildren()
	self.m_nodeSuper:setVisible(false)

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

function LuckyPlatinumV2Cell:setRotationFunc( degree )
	self:setRotation(degree)
	if self.m_curIcon then
		self.m_curIcon:setRotation(- degree)
		self.m_lotteryNum:setRotation(- degree)
	end
end

function LuckyPlatinumV2Cell:setRotationIcon( degree )
	if self.m_curIcon then
		self.m_curIcon:setRotation(degree)
		self.m_lotteryNum:setRotation(degree)
		self.m_iconDegree = degree
	end
end

function LuckyPlatinumV2Cell:resetIconDegree()
	if self.m_iconDegree then
		self.m_curIcon:setRotation(self.m_iconDegree)
		self.m_lotteryNum:setRotation(self.m_iconDegree)
	end
end

function LuckyPlatinumV2Cell:setAnimShow( isShow )
	self.m_sprLight:stopAllActions()
	self.m_sprLight:setVisible(isShow)
	if isShow then
		self.m_sprLight:runAction(cc.Blink:create(1.5, 3))
	end
end

return LuckyPlatinumV2Cell