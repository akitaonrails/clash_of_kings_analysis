local TournamentControllerInst = TournamentControllerInst
local RacingSkillView = class("RacingSkillView", function()
    return PopupBaseView:create()
end)

function RacingSkillView:ctor()
end
   

function RacingSkillView:create(skillGot,ctr)
	TournamentControllerInst = ctr
    local view = RacingSkillView.new()
    Drequire("game.tournament.RacingSkillView_ui"):create(view, 0)
    if view:initView(skillGot) then return view end
end
function RacingSkillView:onEnter()
	TournamentControllerInst:getSkillGotEvent():add(self.refreshGotSkill,self)
end

function RacingSkillView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RacingSkillView:playClickEffect()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function RacingSkillView:onExit()
  	TournamentControllerInst:getSkillGotEvent():remove(self.refreshGotSkill,self)
end

function RacingSkillView:refreshGotSkill(  )
	local skillGot = TournamentControllerInst:getGotSkill()
	local hasSkill = not table.isNilOrEmpty(skillGot)
	self.ui.m_noskillTxt:setVisible(not hasSkill)
	self.ui.m_contentTable:setVisible(hasSkill)
 	if hasSkill then
 		local res = {}
 		local all_skill = TournamentControllerInst:getRaceStoreItems(2)

 		for k,v in pairs(skillGot) do
 			local t = {k,v}
 			table.insertWithSort(res,t,function ( f,s )
 				return tonumber(f[2]) < tonumber(s[2])
 			end)
 		end
 		self.ui:setTableViewDataSource("m_contentTable", res)
 	else
 		self.ui.m_noskillTxt:setString(getLang(TournamentControllerInst:getStringTbl().NoRaceSkill))
 	end
end

function RacingSkillView:initView(skillGot)
	self.ui.m_contentTable._ctr = TournamentControllerInst
	CCLoadSprite:call("loadDynamicResourceByName", "science")
	
	local stringTbl = TournamentControllerInst:getStringTbl()
	self.ui.m_titleTxt:setString(getLang(stringTbl.JunXianJiNeng))

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_jjStroeBtn, getLang(stringTbl.JingJiShangDian))

	local os_ = self.ui.m_bg:getContentSize()
	-- self.ui.m_bg:setContentSize(cc.size(os_.width,os_.height+200))

	self:refreshGotSkill(skillGot)

	self:registerTouchFuncs()
    return true
end

function RacingSkillView:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function RacingSkillView:onTouchMoved(x, y)

end

function RacingSkillView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function RacingSkillView:onStoreClick(pSender, event)
	self:playClickEffect()
	self:closeSelf()
	TournamentControllerInst:showRacingExchange(2)
end

return RacingSkillView