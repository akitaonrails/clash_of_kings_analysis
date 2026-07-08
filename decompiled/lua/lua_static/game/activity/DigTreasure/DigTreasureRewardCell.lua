----------------------------
-- Author: Elex
-- Date: 2023-11-02 Thursday
-- Description: 奖励-item
----------------------------
local DigTreasureRewardCell = class("DigTreasureRewardCell", cc.TableViewCell)
function DigTreasureRewardCell:create()
	local view = DigTreasureRewardCell.new()
	Drequire("game.activity.DigTreasure.DigTreasureRewardCell_ui"):create(view, 0)
	--view.orgPosy = view.ui.m_rwdNode:getPositionY()
	--view.orgScale = view:getScale()
	return view
end

function DigTreasureRewardCell:ctor()
    self.ctrl = require("game.activity.DigTreasure.DigTreasureController").getInstance()
end

function DigTreasureRewardCell:refreshCell(info, idx)
	self.ui.m_iconNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
	self.ui.m_percentSpr:setColor(cc.c3b(255,255,255))
	self.ui.m_percentSpr:setFlipX(true)
	if info then 
		local itemData = {}
		itemData.type = 0
		itemData.itemId = info.rewardItemId
		itemData.desScale = 1
		itemData.num = info.rewardItemNum
		LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 86, nil, nil, nil, true)
		--self.ui.m_numSpr:setVisible(false)
		if info.rewardItemId == self.ctrl.m_bigRewardItemId then
			--self.ui.m_numSpr:setVisible(true)
			self.ui.m_iconNumLabel:setString(info.rewardItemNumLowerLimit.."-"..(info.rewardItemNumUpperLimit))
		else
			self.ui.m_iconNumLabel:setString(info.rewardItemNum)
	    end
	else
		--self:setScale(info.scale or self.orgScale)
		--self.ui.m_rwdNode:setPositionY(info.posy or self.orgPosy)
		LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconNode, 76, nil, self.ui.m_iconNumLabel, nil, true)
	end
	-- 中奖概率
	if info.rewardProb then
		local percent  = info.rewardProb / 100
		self.ui.m_iconDoubleLabel:setVisible(true)
		self.ui.m_iconDoubleLabel:setString(percent.."%")
	else
		self.ui.m_iconDoubleLabel:setVisible(false)
	end
	if info.extraTxt then
		local touchLayer = self.ui.m_iconNode:getChildByName('touchLayer')
		if touchLayer then
			touchLayer.extraTxt = info.extraTxt
		end
	end
	-- 剩余数量
	self.ui.m_numRemainLabel:setString(getLang("105546")..info.rewardRemainNum)
	self.ui.m_iconDoubleLabel:setColor(cc.c3b(0,0,0))
	self.ui.m_numRemainLabel:setColor(cc.c3b(251,235,187))
end

return DigTreasureRewardCell