local WorldMineRankPointView = class("WorldMineRankPointView",
    function()
        return cc.Layer:create()
    end
)
WorldMineRankPointView.__index = WorldMineRankPointView

function WorldMineRankPointView:create(info)
	local view = WorldMineRankPointView.new()
	Drequire("game.city.WorldMineRankPointView_ui"):create(view, 0)
	if view:initView(info) == false then
		return nil
	end
  	return view
end

function WorldMineRankPointView:initView(info)
    self.ui:setTableViewDataSource("m_stepList", info)
    return true
end

function WorldMineRankPointView:onEnter()
end

function WorldMineRankPointView:onExit()
end

return WorldMineRankPointView

