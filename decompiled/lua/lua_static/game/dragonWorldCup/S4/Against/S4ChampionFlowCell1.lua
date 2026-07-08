-- 世界杯S4 流程图cell
local S4ChampionFlowCell1 = class("S4ChampionFlowCell1",
	function()
		return cc.Layer:create()
	end
)


function S4ChampionFlowCell1:create(data, idx)
	local cell = S4ChampionFlowCell1.new()
	Drequire("game.dragonWorldCup.S4.Against.S4ChampionFlowCell1_ui"):create(cell)
	if cell then
		cell:refreshCell(data, idx)
	end
	return cell
end

function S4ChampionFlowCell1:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	if not table.isNilOrEmpty(self.data[1]) then 
		self.ui.m_lbl1:setString(self.data[1].sign or "")
		self.ui.m_lbl3:setString(string.format( "(%s)#%s",self.data[1].abbr or "",self.data[1].serverId or ""))
	end
	
	if not table.isNilOrEmpty(self.data[2]) then 
		self.ui.m_lbl2:setString(self.data[2].sign or "")
		self.ui.m_lbl4:setString(string.format( "(%s)#%s",self.data[2].abbr or "",self.data[2].serverId or ""))
	end
end

function S4ChampionFlowCell1:onEnter( ... )

end

function S4ChampionFlowCell1:onExit( ... )

end

return S4ChampionFlowCell1