-- 巨龙s8 龙塔击杀记录 cell
local DragonBattleS8TowerFightRecordCell = class("DragonBattleS8TowerFightRecordCell",
	function()
		return cc.Layer:create()
	end
)

local CampType = 
{
    Red = 0,
    Blue = 1,
}

function DragonBattleS8TowerFightRecordCell:create(idx)
	local cell = DragonBattleS8TowerFightRecordCell.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8TowerFightRecordCell_ui"):create(cell)
	return cell
end

function DragonBattleS8TowerFightRecordCell:refreshCell(data, idx)
	local str = ""
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")

	local color = 1
	if data.allianceId ~= "" then
		if GlobalData:call("shared"):getProperty("obing") then
			if GlobalData:call("shared"):getProperty("obAId1") == data.allianceId then
				color = 1
			else
				color = 2
			end
		else
			if GlobalData:call("shared"):getProperty("campType") == CampType.Blue then
				if data.allianceId == allianceInfo:getProperty("uid") then
					color = 1
				else
					color = 2
				end
			else
				if data.allianceId ~= allianceInfo:getProperty("uid") then
					color = 1
				else
					color = 2
				end
			end
		end
	end

	if color == 1 then
		str = getLang("10200533", data.name or "", data.dead or 0)
	else
		str = getLang("10200429", data.name or "", data.dead or 0)
	end
	self:setColorTxt(str)
end

function DragonBattleS8TowerFightRecordCell:setColorTxt(str)
    local text = IFHyperlinkText:call("create",str,cc.size(500,0),false,false)
	text:setAnchorPoint(cc.p(0.5, 0.5))
	text:setPosition(self.ui.m_desLabel1:getPosition())
	self.ui.m_node:addChild(text)
end

function DragonBattleS8TowerFightRecordCell:onEnter( ... )

end

function DragonBattleS8TowerFightRecordCell:onExit( ... )

end

return DragonBattleS8TowerFightRecordCell