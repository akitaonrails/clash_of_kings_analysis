--历史战绩
--界面已完结，本期没数据
local DragonWarmListView = class("DragonWarmListView",
	function()
		return PopupBaseView:create()
	end
)
DragonWarmListView.__index = DragonWarmListView

function DragonWarmListView:create()
    local view = DragonWarmListView.new()    
	Drequire("game.dragonWarmUpBattle.DragonWarmListView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function DragonWarmListView:initView()
    return true
end

return DragonWarmListView