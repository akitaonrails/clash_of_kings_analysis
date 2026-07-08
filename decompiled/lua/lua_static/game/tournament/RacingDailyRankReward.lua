local TournamentControllerInst = TournamentControllerInst
local RacingDailyRankReward = class("RacingDailyRankReward", function()
    return PopupBaseView:create()
end)

function RacingDailyRankReward:ctor()
end
   

function RacingDailyRankReward:create(ctr)
	TournamentControllerInst = ctr
    local view = RacingDailyRankReward.new()
    Drequire("game.tournament.RacingDailyRankReward_ui"):create(view, 0)
    if view:initView() then return view end
end
function RacingDailyRankReward:onEnter()
	if self.m_waitTime then
		self.m_waitTime:onEnter()
	end
end

function RacingDailyRankReward:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RacingDailyRankReward:playClickEffect()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function RacingDailyRankReward:onExit()
	if self.m_waitTime then
		self.m_waitTime:onExit()
	end
end

function RacingDailyRankReward:onCleanup()
	TournamentControllerInst:getLadderDailyGetRewardEvent():remove(self.onRewardResp,self)
end

function RacingDailyRankReward:onRewardResp( res )
	dump(res,"RacingDailyRankReward:onRewardResp")
	local isSuc = not not res.curCoin
	-- utils.numberToBool(tonumber(res.success or 0))
	if isSuc then
		self:setAlreadyGet()
	end
end

function RacingDailyRankReward:initView()
	TournamentControllerInst:getLadderDailyGetRewardEvent():add(self.onRewardResp,self)
	local stringTbl = TournamentControllerInst:getStringTbl()
	local staticTextArr = {
		-- {self.ui.m_text1,stringTbl.HuangJinSanJie},
		{self.ui.m_titleTxt,stringTbl.MeiRiYuLan},
		-- {self.ui.m_text2,stringTbl.JingJiPaiMing,"abc"},
		-- {self.ui.m_text1,stringTbl.NingDeMingCi},
		{self.ui.m_text2,stringTbl.TeQuanEWai},
		{self.ui.m_text3,stringTbl.PaiMingJiangLiXiangQing},
		{self.ui.m_rewardGrayTxt,stringTbl.LingJiang},
		{self.ui.m_activateGrayTxt,stringTbl.JiHuo},
	}

	-- local dynTextArr = {
	-- 	{self.ui.m_text1},
	-- 	{self.ui.m_text8},
	-- }

	local buttonTextArr = {
		{self.ui.m_reward,stringTbl.LingJiang},
		{self.ui.m_activate,stringTbl.JiHuo},
		
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3]))
	end

	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	self.m_myRankReward = TournamentControllerInst:getMyRankRewardYesterday()
	self.ui.m_awardTxt1:setString('x'..self.m_myRankReward)
	self.ui.m_awardTxt2:setString('x0')

	self.m_buttonArr = {
		{self.ui.m_reward,self.ui.m_rewardGray,self.ui.m_rewardGrayTxt},
		{self.ui.m_activate,self.ui.m_activateGray,self.ui.m_activateGrayTxt},
	}

	local hasYesterdayrwd = TournamentControllerInst:hasRankRewardYesterday()
	local can_reward = self.m_myRankReward > 0 and hasYesterdayrwd
	local can_activate = false

	self:setRewardButton(1,can_reward)
	self:setRewardButton(2,can_activate)

	if self.m_myRankReward > 0 and not hasYesterdayrwd then
		self.ui.m_rewardGrayTxt:setString(getLang("101312"))
	end

	self.m_waitTime = TournamentControllerInst:setYesRank(self.ui.m_text1,TournamentControllerInst:getYesRank())
	self:registerTouchFuncs()
    return true
end

function RacingDailyRankReward:setAlreadyGet(  )
	self:setRewardButton(1,false)
	self.ui.m_rewardGrayTxt:setString(getLang("101312"))
end

function RacingDailyRankReward:setRewardButton( index,isEnable )
	assert(index)
	assert(not table.isNilOrEmpty(self.m_buttonArr))
	local bn = self.m_buttonArr[index]
	assert(bn)
	bn[1]:setVisible(isEnable)
	bn[2]:setVisible(not isEnable)
	bn[3]:setVisible(not isEnable)
	if not isEnable then
		CCCommonUtilsForLua:call("setSpriteGray", bn[2], true)
	end

end

function RacingDailyRankReward:onCloseClick(pSender, event)
	if pSender then
		self:playClickEffect()
	end
	self:closeSelf()
end

function RacingDailyRankReward:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function RacingDailyRankReward:onTouchMoved(x, y)

end

function RacingDailyRankReward:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function RacingDailyRankReward:onRewardButtonClick(pSender, event)
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
	if self.m_myRankReward > 0 then
		TournamentControllerInst:requestGetDailyReward()
	else
		CCCommonUtilsForLua:call("flyHint", "", "", "reward is 0")
		self:onCloseClick()
	end
end

function RacingDailyRankReward:onRankDetail(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:showRankRewardPreview(1)
end

return RacingDailyRankReward