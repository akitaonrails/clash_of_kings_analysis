-- 巨龙s8冠军场分组cell
local DragonBattleS8ChampionGroupCell = class("DragonBattleS8ChampionGroupCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS8ChampionGroupCell:create()
	local cell = DragonBattleS8ChampionGroupCell.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionGroupCell_ui"):create(cell)
	return cell
end

function DragonBattleS8ChampionGroupCell:refreshCell(data, idx)
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	table.sort( data, function (a, b)
		if table.isNilOrEmpty(a.alliance) then
			return false
		elseif table.isNilOrEmpty(b.alliance) then
			return true
		else
			if atoi(a.alliance.winTimes) == atoi(b.alliance.winTimes) then
				if atoi(a.alliance.winScore) == atoi(b.alliance.winScore) then
					if atoi(a.alliance.totalScore) == atoi(b.alliance.totalScore) then
						return atoi(a.alliance.index) < atoi(b.alliance.index)
					else
						return atoi(a.alliance.totalScore) > atoi(b.alliance.totalScore)
					end
				else
					return atoi(a.alliance.winScore) > atoi(b.alliance.winScore)
				end
			else
				return atoi(a.alliance.winTimes) > atoi(b.alliance.winTimes)
			end
		end
		
	end )
	self.data = data
	self.showData = data[1]
	local group = self.showData.group
	self.ui.m_desLabel:setString(getLang("10200417", self.dbs8Ctrl:getGroupStrByIndex(group), self.dbs8Ctrl:getMatchTimeStr(group)))
	if self.showData and atoi(group) ~=0 then
		self.ui.m_nodeGroup1:setVisible(atoi(group) == atoi(self.showData.selfGroup))
		self.ui.m_nodeGroup2:setVisible(atoi(group) ~= atoi(self.showData.selfGroup))
	else
		self.ui.m_nodeGroup2:setVisible(true)
	end

	local matchFin = false
	if self.showData and self.showData.alliance then
		matchFin = atoi(self.showData.alliance.winTimes) > 0
	end
	
	self.idx = idx
	local groupMemNum = self.dbs8Ctrl.allPlayerNum / self.dbs8Ctrl.groupNum
	for k=1, groupMemNum do
		local node = self.ui.m_nodeAlliance:getChildByTag(2000+k)
		self.data[k].matchFin = matchFin
		if node == nil then
			node = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionAllianceCell"):create(self.data[k], k)
			node:setPosition(ccp(((k-1)%4)*150 + 20, 195 - (math.floor((k-1)/4))*175))
			node:setTag(2000 + k)
			self.ui.m_nodeAlliance:addChild(node)
		else
			node:refreshCell(self.data[k], k)
		end
	end
end

function DragonBattleS8ChampionGroupCell:onEnter( ... )

end

function DragonBattleS8ChampionGroupCell:onExit( ... )

end

return DragonBattleS8ChampionGroupCell