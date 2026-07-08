-- @Author: yanwei
-- @Date: 2021-01-06 10:34:28
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-06 10:34:28
-- 印记cell
local MedalListCell = class('MedalListCell', CCTableViewCell)
function MedalListCell:create( ... )
	-- body
	local view = MedalListCell.new()
	CCBLoadFile('Honor_MedalListCell', view)
	if view:initView() then
		return view
	end
end

function MedalListCell:initView()
    self.m_items = {}
    for i = 1, 3 do
        local parent = self['m_node'..i]
        local item = Drequire('game.role.newHonor.MedalListItem'):create()
        parent:addChild(item)
        self.m_items[i] = item
    end
    return true
end

function MedalListCell:refreshCell(info, idx)
    -- body
    for i = 1, 3 do
        local medalId = info[i]
        if medalId then
            self.m_items[i]:setVisible(true)
            self.m_items[i]:refreshItem(medalId, idx)
        else
            self.m_items[i]:setVisible(false)
        end
    end
end

return MedalListCell