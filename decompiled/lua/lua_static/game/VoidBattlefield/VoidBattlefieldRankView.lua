local VoidBattlefieldRankView = class("VoidBattlefieldRankView",
	function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldRankView.__index = VoidBattlefieldRankView

local CELL_WIDTH = 590
local CELL_HEIGHT = 80

function VoidBattlefieldRankView:create(param)
    local view = VoidBattlefieldRankView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldRankView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    else
    	return nil
    end
end

function VoidBattlefieldRankView:initView(param)
	self:reloadData()
    return true
end

function VoidBattlefieldRankView:onTouchBegan(x, y)
	
end

function VoidBattlefieldRankView:onTouchMoved(x, y)

end

function VoidBattlefieldRankView:onTouchEnded(x, y)

end

function VoidBattlefieldRankView:reloadData()
    self.m_data = {{title=getLang("4514079"),icon="ICON_ranking_zl.png"},
                    {title=getLang("4514080"),icon="ICON_ranking_sd.png"},
					{title=getLang("4514081"),icon="ICON_ranking_tj.png"}}
	self.ui:setTableViewDataSource("m_listTableView", self.m_data)
	local offset = nil
    if self.ui.m_listTableView then
        offset = self.ui.m_listTableView:getContentOffset()
    end
    if offset then
        self.ui.m_listTableView:setContentOffset(offset)
    end
end

function VoidBattlefieldRankView:onEnter()
	self:setTitleName(getLang("150289"))
end

function VoidBattlefieldRankView:onExit()
	
end

function VoidBattlefieldRankView:cellSizeForTable(tab, idx)
	return CELL_WIDTH,CELL_HEIGHT
end

return VoidBattlefieldRankView