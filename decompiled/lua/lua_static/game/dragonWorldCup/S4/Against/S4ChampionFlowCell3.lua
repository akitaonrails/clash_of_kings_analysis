-- 世界杯S4 败者组cell
local S4ChampionFlowCell3 = class("S4ChampionFlowCell3",
	function()
		return cc.Layer:create()
	end
)

function S4ChampionFlowCell3:create(data, idx)
	local cell = S4ChampionFlowCell3.new()
	Drequire("game.dragonWorldCup.S4.Against.S4ChampionFlowCell3_ui"):create(cell)
	cell:refreshCell(data, idx)
	return cell
end

function S4ChampionFlowCell3:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	self.ui.m_sprBg2:setVisible(atoi(data.fromWin) == 1)
	self.ui.m_lbl:setString(string.format( "(%s)#%s",data.abbr or "0", data.serverId or "" ))
	self.ui.m_sprVs:setVisible(data.isVs and not data.isLast)
	self.ui.m_sprWin:setVisible(data.isWin)
end

function S4ChampionFlowCell3:onEnter( ... )

end

function S4ChampionFlowCell3:onExit( ... )

end

return S4ChampionFlowCell3