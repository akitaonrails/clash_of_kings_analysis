-- @Author: yanwei
-- @Date:   2020-01-08 21:09:21
-- @Last Modified by:   jiaweiwei
-- @Last Modified time: 2020-02-05 16:22:14
--阵法更换、传承列表的Item
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local ItemBase = Drequire('game.formationTrain.main.FTListItem')
local FTChangeItem = class('FTChangeItem', ItemBase)

function FTChangeItem:create(  )
	local node = FTChangeItem.new()
	CCBLoadFile('FTListItem', node)
	node.ClickEvent = Events.FTChangeItemSelect
	node:initView()
	return node
end
function FTChangeItem:setState( clickPos )
	clickPos = clickPos or self.control.clickChangeItemPos
	local isSelect = false
	if clickPos and self.dataPos then
		isSelect = (clickPos.x == self.dataPos.x and clickPos.y == self.dataPos.y)
	end
	self.m_light_bg:setVisible(isSelect)
end

return FTChangeItem