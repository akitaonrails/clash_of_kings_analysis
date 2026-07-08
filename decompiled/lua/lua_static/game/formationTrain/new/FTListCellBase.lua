-- @Author: yanwei
-- @Date:   2020-01-07 19:15:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-26 11:12:23
-- 阵法列表中每一个cell-包含多个Item
local FTListCellBase = class('FTListCellBase', CCTableViewCell)
function FTListCellBase:create( ... )
	-- body
	local view = FTListCellBase.new()
	CCBLoadFile('FTListCellBase', view)
	local FTListItem = Drequire('game.formationTrain.new.FTListItemBase')
	view.FTListItem = FTListItem
	if view:initView() then
		return view
	end
end

function FTListCellBase:initView( ... )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
	self:initItems()
	return true
end

function FTListCellBase:initItems(  )
	-- 创建4个item
	self.items = {}
	for i = 1, 4 do
		local item = self.FTListItem:create()
		self['m_node'..i]:addChild(item)
		self.items[#self.items + 1] = item
	end
end

function FTListCellBase:refreshCell(info , idx)
	for i = 1, 4 do
		local itemInfo = info[i]
		self.items[i]:refreshItem({x = idx+1, y = i}, itemInfo)
	end
end

function FTListCellBase:onEnter(  )
	
end

function FTListCellBase:onExit(  )
	
end

return FTListCellBase