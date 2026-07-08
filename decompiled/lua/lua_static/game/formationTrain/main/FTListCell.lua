-- @Author: yanwei
-- @Date:   2020-01-07 19:15:02
-- @Last Modified by:   jiaweiwei
-- @Last Modified time: 2020-02-06 16:46:03
-- 阵法列表中每一个cell-包含多个Item
local FTListCell = class('FTListCell', CCTableViewCell)
function FTListCell:create( ... )
	-- body
	local view = FTListCell.new()
	CCBLoadFile('FTListCell', view)
	local FTListItem = Drequire('game.formationTrain.main.FTListItem')
	view.FTListItem = FTListItem
	if view:initView() then
		return view
	end
end

function FTListCell:initView( ... )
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

function FTListCell:initItems(  )
	-- 创建4个item
	self.items = {}
	for i = 1, 4 do
		local item = self.FTListItem:create()
		self['m_node'..i]:addChild(item)
		self.items[#self.items + 1] = item
	end
end

function FTListCell:refreshCell(info , idx)
	for i = 1, 4 do
		local itemInfo = info[i]
		self.items[i]:refreshItem({x = idx+1, y = i}, itemInfo)
	end
end

function FTListCell:onEnter(  )
	
end

function FTListCell:onExit(  )
	
end

return FTListCell