-- @Author: yanwei
-- @Date: 2020-11-30 11:30:51
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-30 11:30:51
--合成界面选择item
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local ItemBase = Drequire('game.formationTrain.new.FTListItemBase')
local FTNewMergeSelectItem = class('FTNewMergeSelectItem', ItemBase)

function FTNewMergeSelectItem:create(  )
	local node = FTNewMergeSelectItem.new()
	CCBLoadFile('FTListItemBase', node)
	node.ClickEvent = Events.FTChangeItemSelect
	node:initView()
	return node
end
function FTNewMergeSelectItem:setState( clickPos )
	clickPos = clickPos or self.control.clickChangeItemPos
	local isSelect = false
	if clickPos and self.dataPos then
		isSelect = (clickPos.x == self.dataPos.x and clickPos.y == self.dataPos.y)
	end
	self.m_light_bg:setVisible(isSelect)
end

return FTNewMergeSelectItem