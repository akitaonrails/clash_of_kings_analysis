-- @Author: yanwei
-- @Date:   2020-01-08 21:09:06
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-09 10:30:17
-- 阵法更换、传承列表的Cell
local CellBase = Drequire('game.formationTrain.main.FTListCell')
local FTChangeCell = class('FTChangeCell', CellBase)
function FTChangeCell:create( ... )
	-- body
	local view = FTChangeCell.new()
	CCBLoadFile('FTListCell', view)
	local FTListItem = Drequire('game.formationTrain.main.FTChangeItem')
	view.FTListItem = FTListItem
	if view:initView() then
		return view
	end
end

return FTChangeCell
