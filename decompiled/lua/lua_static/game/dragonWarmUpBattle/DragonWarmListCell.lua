local DragonWarmListCell = class("DragonWarmListCell",
	function()
        return cc.Layer:create()
    end
)

function DragonWarmListCell:create(param)
    local view = DragonWarmListCell.new()
    Drequire("game.dragonWarmUpBattle.DragonWarmListCell_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function DragonWarmListCell:initView()  
    return true
end



function DragonWarmListCell:refreshCell(info,idx)
    if info == nil then
        return
    end
    
end

return DragonWarmListCell