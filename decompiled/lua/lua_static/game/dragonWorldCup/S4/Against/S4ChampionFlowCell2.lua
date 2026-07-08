-- 世界杯S4 胜者组cell
local S4ChampionFlowCell2 = class("S4ChampionFlowCell2",
	function()
		return cc.Layer:create()
	end
)


function S4ChampionFlowCell2:create(idx)
	local cell = S4ChampionFlowCell2.new()
	Drequire("game.dragonWorldCup.S4.Against.S4ChampionFlowCell2_ui"):create(cell)
	return cell
end

function S4ChampionFlowCell2:refreshCell(data, idx)
	self.data = data
	self.idx = idx
end

function S4ChampionFlowCell2:onEnter( ... )

end

function S4ChampionFlowCell2:onExit( ... )

end

return S4ChampionFlowCell2