-- 巨龙s8 胜者组cell
local DragonBattleS8ChampionFlowCell2 = class("DragonBattleS8ChampionFlowCell2",
	function()
		return cc.Layer:create()
	end
)


function DragonBattleS8ChampionFlowCell2:create(idx)
	local cell = DragonBattleS8ChampionFlowCell2.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionFlowCell2_ui"):create(cell)
	return cell
end

function DragonBattleS8ChampionFlowCell2:refreshCell(data, idx)
	self.data = data
	self.idx = idx
end

function DragonBattleS8ChampionFlowCell2:onEnter( ... )

end

function DragonBattleS8ChampionFlowCell2:onExit( ... )

end

return DragonBattleS8ChampionFlowCell2