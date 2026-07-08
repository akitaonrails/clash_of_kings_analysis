
local DragonBattleS12GroupStageRankingVSCell = class("DragonBattleS12GroupStageRankingVSCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS12GroupStageRankingVSCell:create(data, idx)
	local cell = DragonBattleS12GroupStageRankingVSCell.new()
	Drequire("game.dragonBattle.S12.DragonBattleS12GroupStageRankingVSCell_ui"):create(cell)
	return cell
end

function DragonBattleS12GroupStageRankingVSCell:refreshCell(data, allianceId, idx)
	self.ui.m_spWinLine:setVisible(false)
	table.sort(data, function(a, b)
		return tonumber(a.groupRank) > tonumber(b.groupRank)
	end)
	local isWin = false
	for index, value in ipairs(data) do
		if value.win == "1" then
			isWin = true
			break
		end
	end
	local color = cc.c3b(204, 240, 236)
	local isSelf = false
	for index, value in ipairs(data) do
		self.ui["m_lbRanking"..index]:setString(value.groupRank)
		self.ui["m_lbAlliance"..index]:setString("#" .. value.serverId .. " " .. value.abbr)
		self.ui["m_lbWin"..index]:setString(value.winTimes)
		self.ui["m_lbScore"..index]:setString(value.winScore)
		self.ui["m_lbTotalScore"..index]:setString(value.totalScore)
		self.ui["m_spWin"..index]:setVisible(value.win ~= "0")
		if allianceId == value.allianceId then
			self.ui["m_bg"..index]:setSpriteFrame(CCLoadSprite:call("loadResource", "DBS12_julong12_bg_09.png"))
			self.ui["m_bg"..index]:setPreferredSize(cc.size(618, 39))
			self.ui["m_lbAlliance"..index]:setColor(cc.c3b(190, 137, 90))
			self.ui["m_lbWin"..index]:setColor(cc.c3b(190, 137, 90))
			self.ui["m_lbScore"..index]:setColor(cc.c3b(190, 137, 90))
			self.ui["m_lbTotalScore"..index]:setColor(cc.c3b(190, 137, 90))
		elseif value.win == "1" then
			self.ui["m_bg"..index]:setSpriteFrame(CCLoadSprite:call("loadResource", "DBS12_julong12_bg_08.png"))
			self.ui["m_bg"..index]:setPreferredSize(cc.size(618, 39))
			-- self.ui["m_lbAlliance"..index]:setColor(cc.c3b(181, 231, 223))
			-- self.ui["m_lbWin"..index]:setColor(cc.c3b(181, 231, 223))
			-- self.ui["m_lbScore"..index]:setColor(cc.c3b(181, 231, 223))
			-- self.ui["m_lbTotalScore"..index]:setColor(cc.c3b(181, 231, 223))
			self.ui["m_lbAlliance"..index]:setColor(color)
			self.ui["m_lbWin"..index]:setColor(color)
			self.ui["m_lbScore"..index]:setColor(color)
			self.ui["m_lbTotalScore"..index]:setColor(color)
		else
			self.ui["m_bg"..index]:setSpriteFrame(CCLoadSprite:call("loadResource", "DBS11_julong_tanchuang_bg_04.png"))
			self.ui["m_bg"..index]:setPreferredSize(cc.size(618, 39))
			-- self.ui["m_lbAlliance"..index]:setColor(cc.c3b(129, 129, 129))
			-- self.ui["m_lbWin"..index]:setColor(cc.c3b(129, 129, 129))
			-- self.ui["m_lbScore"..index]:setColor(cc.c3b(129, 129, 129))
			-- self.ui["m_lbTotalScore"..index]:setColor(cc.c3b(129, 129, 129))
			self.ui["m_lbAlliance"..index]:setColor(color)
			self.ui["m_lbWin"..index]:setColor(color)
			self.ui["m_lbScore"..index]:setColor(color)
			self.ui["m_lbTotalScore"..index]:setColor(color)
		end
		if value.win == "1" then
			self.ui.m_spWinLine:setVisible(true)
			if index == 1 then
				self.ui.m_spWinLine:setPositionX(88)
				self.ui.m_spWinLine:setScale(1)
			else
				self.ui.m_spWinLine:setPositionX(-86)
				self.ui.m_spWinLine:setScale(-1)
			end
		end
		if not isWin then
			self.ui["m_lbRankingBg"..index]:setPositionX(-256)
			self.ui["m_lbRanking"..index]:setPositionX(-256)
		else
			self.ui["m_lbRankingBg"..index]:setPositionX(-236)
			self.ui["m_lbRanking"..index]:setPositionX(-236)
		end
	end
end

return DragonBattleS12GroupStageRankingVSCell