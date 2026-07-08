-- @Author: yanwei
-- @Date:   2020-06-24 14:36:17
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-31 18:10:16
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local AuctionType = FormationTrainCtr.AuctionType
local ItemBase = Drequire('game.formationTrain.main.FTListItem')
local FTAuctionPutOnItem = class('FTAuctionPutOnItem', ItemBase)

function FTAuctionPutOnItem:create(  )
	local node = FTAuctionPutOnItem.new()
	CCBLoadFile('FTAuctionPutOnItem', node)
	node.ClickEvent = Events.FTAuctionPutOnItemSelect
	node:initView()
	return node
end
function FTAuctionPutOnItem:setState( clickPos )
	clickPos = clickPos or self.control.clickAuctionPutOnItemPos
	local isSelect = false
	if clickPos and self.dataPos then
		isSelect = (clickPos.x == self.dataPos.x and clickPos.y == self.dataPos.y)
	end
	self.m_light_bg:setVisible(isSelect)
	self.m_selectItem:setVisible(isSelect)
end

function FTAuctionPutOnItem:refreshItem( dataPos , data, tpe)
	self.m_ftNode:setVisible(false)
	self.m_itemNode:setVisible(false)
	if tpe == AuctionType.AuctionFTObj then
		self.m_ftNode:setVisible(true)
		ItemBase.refreshItem(self, dataPos, data)
		self.m_nodeState:setVisible(false)
	elseif tpe == AuctionType.AuctionItem then
		self.dataPos = dataPos
		self:setVisible(data~=nil)
		if not data then
			return
		end
		self:setState()
		self.m_itemNode:setVisible(true)
		local itemId = data
		CCCommonUtilsForLua:createGoodsIcon(itemId, self.m_picNode1, cc.size(94, 94))
		local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(itemId))
		local itemNum = tonumber(toolInfo:call('getCNT'))
		self.m_itemName:setString(toolInfo:call('getName'))
		self.m_numLabel1:setString(CC_CMDITOA(itemNum))
	end
end

return FTAuctionPutOnItem