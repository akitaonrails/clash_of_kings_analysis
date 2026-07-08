-- @Author: yanwei
-- @Date:   2020-06-24 14:35:59
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-26 16:13:55
local CellBase = Drequire('game.formationTrain.main.FTListCell')
local FTAuctionPutOnCell = class('FTAuctionPutOnCell', CellBase)
function FTAuctionPutOnCell:create( ... )
	-- body
	local view = FTAuctionPutOnCell.new()
	CCBLoadFile('FTAuctionPutOnCell', view)
	local FTListItem = Drequire('game.formationTrain.auction.FTAuctionPutOnItem')
	view.FTListItem = FTListItem
	if view:initView() then
		return view
	end
end

function FTAuctionPutOnCell:refreshCell(info , idx, tpe)
	for i = 1, 4 do
		local itemInfo = info[i]
		self.items[i]:refreshItem({x = idx+1, y = i}, itemInfo, tpe)
	end
end

return FTAuctionPutOnCell