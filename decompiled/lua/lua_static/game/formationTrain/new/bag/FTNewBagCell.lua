-- @Author: haoyanwei
-- @Date:   2020-02-11 15:20:55
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-02-11 15:56:48
-- 背包阵法的cell
local CellBase = Drequire('game.formationTrain.new.FTListCellBase')
local FTBagCell = class('FTBagCell', CellBase)
function FTBagCell:create( ... )
	-- body
	local view = FTBagCell.new()
	CCBLoadFile('FTListCellBase', view)
	local FTBagItem = Drequire('game.formationTrain.new.bag.FTNewBagItem')
	view.FTListItem = FTBagItem
	if view:initView() then
		return view
	end
end

return FTBagCell