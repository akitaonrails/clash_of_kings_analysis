local RacingOpponentCell = class("RacingOpponentCell", cc.TableViewCell)
local TournamentControllerInst = TournamentControllerInst
function RacingOpponentCell:ctor()
end
   

function RacingOpponentCell:create()
    local view = RacingOpponentCell.new()
    Drequire("game.tournament.RacingOpponentCell_ui"):create(view, 0)
    if view:initView() then return view end
end

function RacingOpponentCell:onEnter()

end

function RacingOpponentCell:onExit()
  
end

function RacingOpponentCell:initView()

    return true
end

function RacingOpponentCell:playClickEffect()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function RacingOpponentCell:refreshCell( info,idx,tab )
	TournamentControllerInst = tab._ctr
	self.m_info = info
	local stringTbl = TournamentControllerInst:getStringTbl()
	-- local staticTextArr = {
	-- 	-- {self.ui.m_text2,getLang(stringTbl.PaiMing) .. " : "},
	-- 	-- {self.ui.m_text3,getLang(stringTbl.BeiShu) .. " : " },
	-- 	-- {self.ui.m_text4,getLang(stringTbl.DuiWu} .. " : ",

	-- 	{self.ui.m_text2,getLang(stringTbl.PaiMing) },
	-- 	{self.ui.m_text3,getLang(stringTbl.BeiShu) },
	-- 	{self.ui.m_text4,getLang(stringTbl.DuiWu) },
	-- }

	-- for _,v in ipairs(staticTextArr) do
	-- 	v[1]:setString(v[2])
	-- end

	self.ui.m_headBg:removeAllChildren()
	TournamentControllerInst:makeHead(info,self.ui.m_headBg)

	info.oRank = (info.oRank == "0" or info.oRank == "-1") and " —— " or info.oRank
	self.ui.m_text2:setString(getLang(stringTbl.PaiMing, info.oRank))
	self.ui.m_text3:setString(getLang(stringTbl.BeiShu, CC_CMDITOA(info.oCup)))
	self.ui.m_text4:setString(getLang(stringTbl.DuiWu, CC_CMDITOA(info.oArmy)))
	self.ui.m_text8:setString(info.mainBuildingLevel)
	self.ui.m_text1:setString(TournamentControllerInst:getNameEx(info))

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_challengeBtn, getLang( stringTbl.TiaoZhan))
end

function RacingOpponentCell:onChallengeClick(pSender, event)
	self:playClickEffect()
	if self.m_info.uiIns and self.m_info.uiIns:hasEnoughFightNum() then
		if self.m_info.uiIns and self.m_info.uiIns:accessChallengeCd() then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("620078"))
		else
			if self.m_info.uiIns then
				self.m_info.uiIns:accessChallengeCd(true)
			end
			
			TournamentControllerInst:showChallenge(self.m_info)
			-- yanweitest
			-- local view = Drequire("game.tournament.pinnacle.PinnacleBattleView"):createViewForPinnacle(-70, uid, 0) 
			-- if view ~= nil then
			-- 	PopupViewController:call("addPopupInView", view)
			-- end
		end
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("620079"))
	end
end

return RacingOpponentCell