-- @Author: yanwei
-- @Date:   2020-08-27 16:04:39
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-27 17:38:30
--邮件奖励的Cell
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTAuctionMailRewardCell = class('FTAuctionMailRewardCell', cc.Node)

function FTAuctionMailRewardCell:create(  )
	local view = FTAuctionMailRewardCell.new()
	CCBLoadFile('FTAuctionMailRewardCell', view)
	view:initView()
	return view
end

function FTAuctionMailRewardCell:initView(  )
	
end

function FTAuctionMailRewardCell:refreshCell( info )
	--奖励 tpe 1白金币 2阵法球 3道具
	self.m_nodeIcon:removeAllChildren()
	local tpe = info.tpe
    if tpe == 1 or tpe == 3 then
    	--道具
    	local itemId = info.itemId
    	CCCommonUtilsForLua:createGoodsIcon(itemId, self.m_nodeIcon, cc.size(86, 86))
    	local icon = self.m_nodeIcon:getChildByTag(GOODS_ICON_TAG)
    	if icon then
    		-- icon:setColor(cc.c3b(90,85,81))
    	end
    	local name = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
    	self.m_iconName:setString(name)
    	self.m_iconNum:setString(info.num)
    elseif tpe == 2 then
    	--阵法球
    	local owner = {}
    	local proxy = cc.CCBProxy:create()
	    local nodeccb = CCBReaderLoad('FTListItem', proxy, owner)
	    nodeccb:setScale(0.8)
	    self.m_nodeIcon:addChild(nodeccb)
	    owner.m_name:setVisible(false)
	    FTIconBase:setNormalPros({
			icon = owner.m_icon, 
			bg = owner.m_kuang_bg, 
			name_pos = self.m_iconName, 
		}, info.ftObj)
		self.m_iconNum:setString(info.num)
    end
end

return FTAuctionMailRewardCell