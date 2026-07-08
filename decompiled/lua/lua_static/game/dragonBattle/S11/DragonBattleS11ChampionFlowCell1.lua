-- 巨龙s11 对阵图cell
local DragonBattleS11ChampionFlowCell1 = class("DragonBattleS11ChampionFlowCell1",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS11ChampionFlowCell1:create(data, idx)
	local cell = DragonBattleS11ChampionFlowCell1.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11ChampionFlowCell1_ui"):create(cell)
	return cell
end

function DragonBattleS11ChampionFlowCell1:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function DragonBattleS11ChampionFlowCell1:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	local selfAllianceId = ""
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo and playerInfo:call("isInAlliance") then
        selfAllianceId = playerInfo:call("getAllianceId")
    end
	for index = 1, 4 do
		local idxNum = self.idx * 4 + index
		if not table.isNilOrEmpty(self.data[index]) then 
			local isSign = atoi(self.data[index].sign) > 0
			local sign = isSign and self.data[index].sign or "-"
			local abbr = self.data[index].abbr or ""
			local serverId = self.data[index].serverId or ""
			self.ui["m_signIdx"..index]:setString(idxNum)
			self.ui["m_abbr"..index]:setString(string.format( "#%s",serverId))
			self.ui["m_serverId"..index]:setString(abbr)
			self.ui["m_abbr"..index]:setVisible(isSign)
			self.ui["m_serverId"..index]:setVisible(isSign)
			self.ui["m_noSign"..index]:setVisible(not isSign)
			if not isSign then
				self.ui["m_noSign"..index]:setString("-")
			end
			local isWinGroup = self.data[index].isWinGroup 
			local txtColor = isWinGroup==false and cc.c3b(119, 119, 119) or cc.c3b(193, 215, 226)
			local cellBgName = isWinGroup==false and "DBS11_taotai_duizhentu_bg_01hui.png" or "DBS11_taotai_duizhentu_bg_01.png" 
			if isSign and selfAllianceId == self.data[index].allianceId then
				cellBgName = "DBS11_taotai_duizhentu_bg_02.png"
				txtColor = cc.c3b(231, 215, 193)
			end
			local frame = utils.getSafeSpriteFrame(cellBgName, "DBS11_taotai_duizhentu_bg_01.png") 
			if frame then
				self.ui["m_bg"..index]:setSpriteFrame(frame)
			end
			self.ui["m_abbr"..index]:setColor(txtColor)
			self.ui["m_serverId"..index]:setColor(txtColor)
			
			self.ui["m_winSpr"..index]:setVisible(isWinGroup==true)
		end
	end
end

function DragonBattleS11ChampionFlowCell1:onClickInfo(pSender, event)
    local tag = pSender:getTag()
	if table.isNilOrEmpty(self.data[tag]) then return end
    local teamData = self.data[tag]
	local isSign = atoi(teamData.sign) > 0
	if not isSign then return end

    local params = {infoType=2,allianceInfo=teamData}
    local view = Drequire("game.dragonBattle.S11.DragonBattleS11AgainstInfoView"):create(params)
	if view then 
		PopupViewController:addPopupView(view)
	end
end

return DragonBattleS11ChampionFlowCell1