-- 巨龙s8 败者组cell
local DragonBattleS8ChampionFlowCell3 = class("DragonBattleS8ChampionFlowCell3",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS8ChampionFlowCell3:create(data, idx)
	local cell = DragonBattleS8ChampionFlowCell3.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionFlowCell3_ui"):create(cell)
	cell:refreshCell(data, idx)
	return cell
end

function DragonBattleS8ChampionFlowCell3:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	-- self.ui.m_sprBg2:setVisible(atoi(data.fromWin) == 1)
	-- self.ui.m_lbl:setString(string.format( "(%s)#%s",data.abbr or "0", data.serverId or "" ))
	self.ui.m_lbl:setString(data.abbr or "0")
	self.ui.m_serverId:setString(string.format("#%s", data.serverId or ""))
	self.ui.m_sprVs:setVisible(data.isVs and not data.isLast)
	self.ui.m_sprVs2:setVisible(data.isVs and not data.isLast)
	-- self.ui.m_sprWin:setVisible(data.isWin)
	self.ui.m_sign:setString(data.sign)

	if not data.isWin then
		self.ui.m_sprBg3:setVisible(true)
		self.ui.m_sprBg1:setVisible(false)
		self.ui.m_lbl:setColor(cc.c3b(119, 119, 119))
		self.ui.m_serverId:setColor(cc.c3b(119, 119, 119))
	end

	-- local selfAllianceId = ""
	-- local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	-- if playerInfo and playerInfo:call("isInAlliance") then
    --     selfAllianceId = playerInfo:call("getAllianceId")
    -- end
end

function DragonBattleS8ChampionFlowCell3:onEnter( ... )

end

function DragonBattleS8ChampionFlowCell3:onExit( ... )

end

return DragonBattleS8ChampionFlowCell3