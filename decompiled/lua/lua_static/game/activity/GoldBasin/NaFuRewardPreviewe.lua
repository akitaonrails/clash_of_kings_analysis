-- @Author: tangwen
-- @Date:   2019-06-06 16:52:56
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-22 16:37:24

local NaFuRewardPreviewe = class("NaFuRewardPreviewe", cc.Layer)

function NaFuRewardPreviewe:ctor()
end
   

function NaFuRewardPreviewe:create(data)
    local view = NaFuRewardPreviewe.new()
    Drequire("game.activity.GoldBasin.NaFuRewardPreviewe_ui"):create(view, 0)
    if view:initView(data) then return view end
end

function NaFuRewardPreviewe:onEnter()

end

function NaFuRewardPreviewe:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function NaFuRewardPreviewe:onExit()
  
end

function NaFuRewardPreviewe:initView(data)
	local maxInRow = 4
	local interval = cc.p(140,140)

	local rootNode = self.ui.m_startPos
	for i,v in ipairs(data) do
		local tx,ty = (i - 1) % maxInRow , math.floor( (i - 1) / maxInRow )
		local goods_type = v.goodsType == "1" and RewardTypeConfig.R_GOODS or
					itemInfo.goodsType == "2" and RewardTypeConfig.R_EQUIP or 
					RewardTypeConfig.R_DRAGON_SKILL_ID
		local tn = utils.makeGoodsIcon(v.goodsId,v.goodsNum,goods_type)
		tn:setPosition(cc.p(tx * interval.x, - ty * interval.y))
		rootNode:addChild(tn)
	end

    return true
end

return NaFuRewardPreviewe