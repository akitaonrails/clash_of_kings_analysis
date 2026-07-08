local superClass = Drequire("game.TradeCaravan.TradeCaravanTroopNode3")

local TradeCaravanTroopNode2 = class("TradeCaravanTroopNode2", superClass)

function TradeCaravanTroopNode2:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
	local view = TradeCaravanTroopNode2.new()
    Drequire("game.TradeCaravan.TradeCaravanTroopNode2_ui"):create(view)
    view:initView(data)
	return view
end

return TradeCaravanTroopNode2