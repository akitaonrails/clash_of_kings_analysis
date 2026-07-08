-- @Author: haoyanwei
-- @Date:   2020-02-11 15:20:55
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-02-11 15:56:48
-- 背包阵法的cell
local CellBase = Drequire('game.formationTrain.main.FTListCell')
local FTBagCell = class('FTBagCell', CellBase)
function FTBagCell:create( ... )
	-- body
	local view = FTBagCell.new()
	CCBLoadFile('FTListCell', view)
	local FTBagItem = Drequire('game.formationTrain.bag.FTBagItem')
	view.FTListItem = FTBagItem
	if view:initView() then
		return view
	end
end

return FTBagCell