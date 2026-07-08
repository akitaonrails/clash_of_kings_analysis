-- @Author: haoyanwei
-- @Date:   2020-02-11 15:22:32
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-02-11 15:40:59
local ItemBase = Drequire('game.formationTrain.main.FTListItem')
local FTBagItem = class('FTBagItem', ItemBase)

function FTBagItem:create(  )
	local node = FTBagItem.new()
	CCBLoadFile('FTListItem', node)
	node.ClickEvent = Events.FTBagItemSelect
	node:initView()
	return node
end

return FTBagItem