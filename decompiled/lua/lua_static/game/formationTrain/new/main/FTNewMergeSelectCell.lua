-- @Author: yanwei
-- @Date: 2020-11-30 11:28:58
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-30 11:28:58
-- 合成选择的cell
local CellBase = Drequire('game.formationTrain.new.FTListCellBase')
local FTNewMergeSelectCell = class('FTNewMergeSelectCell', CellBase)
function FTNewMergeSelectCell:create( ... )
	-- body
	local view = FTNewMergeSelectCell.new()
	CCBLoadFile('FTListCellBase', view)
	local FTListItem = Drequire('game.formationTrain.new.main.FTNewMergeSelectItem')
	view.FTListItem = FTListItem
	if view:initView() then
		return view
	end
end

return FTNewMergeSelectCell