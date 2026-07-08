-- 巨龙s8 淘汰赛分组cell信息
local DragonBattleS8ChampionWinLoseGroupCell = class("DragonBattleS8ChampionWinLoseGroupCell",
	function()
		return cc.Layer:create()
	end
)


function DragonBattleS8ChampionWinLoseGroupCell:create(idx)
	local cell = DragonBattleS8ChampionWinLoseGroupCell.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionWinLoseGroupCell_ui"):create(cell)
	return cell
end

function DragonBattleS8ChampionWinLoseGroupCell:refreshCell(data, idx)
	self.ui.m_desLabel1:setString("")
	self.ui.m_desLabel2:setString("")
	for k, v in ipairs(data) do
		if self.ui["m_desLabel"..k] then
			local temp = string.format( "%s (%s) #%s", v.sign, v.abbr, v.serverId)
			self.ui["m_desLabel"..k]:setString(temp)
		end
	end
end

function DragonBattleS8ChampionWinLoseGroupCell:onEnter( ... )

end

function DragonBattleS8ChampionWinLoseGroupCell:onExit( ... )

end

return DragonBattleS8ChampionWinLoseGroupCell