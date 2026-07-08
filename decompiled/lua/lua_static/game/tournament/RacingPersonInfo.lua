local TournamentControllerInst = TournamentControllerInst
local RacingPersonInfo = class("RacingPersonInfo", cc.Layer)

function RacingPersonInfo:ctor()
end
   

function RacingPersonInfo:create(data, parSize, ctr)
	dump(size,"RacingPersonInfo:create")
    local view = RacingPersonInfo.new()
    Drequire("game.tournament.RacingPersonInfo_ui"):create(view, 0, parSize)
    if view:initView(data, ctr) then return view end
end

function RacingPersonInfo:onEnter()
	-- self:setScale(0.2)
	-- TournamentControllerInst:getSkillGotEvent():add(self.refreshGotSkill,self)
	-- TournamentControllerInst:getLadderDailyGetRewardEvent():add(self.onDailyRewardGet,self)
	-- if self.m_waitTime then
	-- 	self.m_waitTime:onEnter()
	-- end
	self:updateInfo()
	self:refreshGotSkill()
	registerScriptObserver(self, self.updateInfo, "ladder_data_change")
	TournamentControllerInst:getSkillGotEvent():add(self.refreshGotSkill,self)
	TournamentControllerInst:getLadderDailyGetRewardEvent():add(self.onDailyRewardGet,self)
end

function RacingPersonInfo:onExit()

 --  	TournamentControllerInst:getSkillGotEvent():remove(self.refreshGotSkill,self)
	-- TournamentControllerInst:getLadderDailyGetRewardEvent():remove(self.onDailyRewardGet,self)
	-- self.m_text5Ex:clean()
	-- if self.m_waitTime then
	-- 	self.m_waitTime:onExit()
	-- end
	unregisterScriptObserver(self, "ladder_data_change")
	TournamentControllerInst:getSkillGotEvent():remove(self.refreshGotSkill,self)
	TournamentControllerInst:getLadderDailyGetRewardEvent():remove(self.onDailyRewardGet,self)
end

function RacingPersonInfo:onCleanup(  )
	if not self.m_cleanUse then
		self.m_cleanUse = true
		self.m_text5Ex:clean()
	end
end

function RacingPersonInfo:onRewardResp( params )
	self:refresh_coins()
end

function RacingPersonInfo:refresh_coins(  )
	local curCoin = TournamentControllerInst:getMyCoins()
	self.m_text5Ex:setString(curCoin)
end

function RacingPersonInfo:refreshGotSkill2(  )
	dump("refreshGotSkill2 ".. debug.traceback())
	self.ui:setTableViewDataSource("m_contentTable",{{},{},{},{}})
end

function RacingPersonInfo:initView(data, ctr)
	TournamentControllerInst = ctr
	self.ui.m_contentTable._ctr = TournamentControllerInst
	self.m_text5Ex = utils.attachSlowIncForLabel(self.ui.m_text5,self)

	local stringTbl = TournamentControllerInst:getStringTbl()
	local staticTextArr = {
		-- {self.ui.m_text1,stringTbl.HuangJinSanJie},
		-- {self.ui.m_text2,stringTbl.JingJiPaiMing,},
		-- {self.ui.m_text2,stringTbl.JingJiPaiMing,"abc"},
		{self.ui.m_text3,stringTbl.JingJiBi,data.curCoin},
		{self.ui.m_text6,stringTbl.PaiMingJiangLiXiangQing},
		{self.ui.m_text7,stringTbl.JunXianJiNeng},
		{self.ui.m_noskillTxt,stringTbl.NoRaceSkill},
	}

	local dynTextArr = {
		-- {self.ui.m_text4,string.readbleStr(data.curRank,{"-1"},{getLang("default")})},
		{self.m_text5Ex,utils.splitNum(data.curCoin)},
	}

	local buttonTextArr = {
		{self.ui.m_reward,stringTbl.JiangLi},
		-- {self.ui.m_dailyRank,stringTbl.MeiRiPaiMingLingJiang},
		{self.ui.m_seasonReward,stringTbl.SaiJiJiangLi},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3]))
	end

	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	for _,v in ipairs(dynTextArr) do
		v[1]:setString(v[2])
	end

	--self.m_waitTime = TournamentControllerInst:setRank(self.ui.m_text4,data.curRank)
	
	data.curRank = atoi(data.curRank) > 0 and data.curRank or "——"
	self.ui.m_text2:setString(getLang("620044", data.curRank))
	self.ui.m_contentTable:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)

	local tableView = self.ui.m_contentTable
	local nodeFlag = self.ui.m_topFlag
	-- cclog("before height is %s",tableView:getViewSize().height)
	-- local dh = nodeFlag:getPositionY() - tableView:getPositionY()
	-- cclog("resize height %s",nodeFlag:getPositionY() - tableView:getPositionY())
	-- tableView:setContentSize(cc.size(tableView:getContentSize().width,nodeFlag:getPositionY() - tableView:getPositionY()))
	-- tableView:reloadData()
	-- self.ui:setTableViewDataSource("m_contentTable", {{},{},{},{}})
	-- tableView:setViewSize(cc.size(100,dh))
	
	-- utils.adaptTableSize(self.ui.m_contentTable,self.ui.m_topFlag)

	TournamentControllerInst:makeHead({},self.ui.m_headBg,86)


	--listen event

	-- local hyperText = getLang(stringTbl.PaiMingJiangLiXiangQing)
 --    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(450,0),true)
 --    dateLabel:setAnchorPoint(cc.p(0.5,0.5))

 --    local tp = self.ui.m_text6:getParent()
 --    local px,py = self.ui.m_text6:getPosition()
 --    tp:addChild(dateLabel)
 --    dateLabel:setPosition(cc.p(px,py))
    -- dateLabel:setFontColor(cc.c3b(255, 0, 0))
    -- self.ui.m_text6:setString("")
    -- self.ui.m_text6:addChild(dateLabel)

	-- tableView:reloadData()
	-- assert(false)

	-- self:runAction( utils.getDelayAction(1,function (  )
	-- 	-- tableView:setContentSize(cc.size(tableView:getContentSize().width,1000))	
	-- 	-- tableView:setViewSize(cc.size(tableView:getViewSize().width,dh))	
	-- 	-- tableView:reloadData()
	-- 	-- assert(false)
	-- 	utils.adaptTableSize(self.ui.m_contentTable,self.ui.m_topFlag)
	-- 	tableView:reloadData()

	-- end))
	
	TournamentControllerInst:requestSkill()

	-- local t_inc = utils.attachSlowIncForLabel(self.ui.m_text5,self)
	-- t_inc:setString("1000")
	-- self:runAction(utils.getDelayAction(2,function (  )
	-- 	t_inc:setString("1024")
	-- end))

	-- local rInfo = TournamentControllerInst:getLadderWrSkillById("5886701")
	-- dump(rInfo,"rInfo.....")
	self:checkDailyReward()
    return true
end

function RacingPersonInfo:checkDailyReward()
	local myRankReward = TournamentControllerInst:getMyRankRewardYesterday()
	local hasYesterdayrwd = TournamentControllerInst:hasRankRewardYesterday()
	local can_reward = myRankReward > 0 and hasYesterdayrwd
	Dprint("can_reward", can_reward)
	self.ui.m_rewardTip:setVisible(can_reward)
end

function RacingPersonInfo:onDailyRewardGet()
	self.ui.m_rewardTip:setVisible(false)
end

function RacingPersonInfo:updateInfo()
	local curCup = TournamentControllerInst:getCurrentRaceData("curCup")
	local curGrade = TournamentControllerInst:getCurrentRaceData("curGrade")
	local curCoin = TournamentControllerInst:getCurrentRaceData("curCoin")
	self.ui.m_text1:setString(TournamentControllerInst:getTitle(curGrade))
	self.ui.m_text8:setString(CC_CMDITOA(curCup))
	self.ui.m_text5:setString(CC_CMDITOA(curCoin))
end

function RacingPersonInfo:refreshGotSkill(  )
	-- skillGot = {
	-- 	["5886701"] = 1,
	-- 	["5886711"] = 2,
	-- 	["5886721"] = 3,
	-- }
	local skillGot = TournamentControllerInst:getGotSkill()
	dump(skillGot,"RacingPersonInfo:refreshGotSkill( skillGot )")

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
 	end

 	self:refresh_coins()
end

function RacingPersonInfo:playClickEffect()
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
end

function RacingPersonInfo:onRewardButtonClick(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:showDailyRankReward(1)
end

function RacingPersonInfo:onRankDetail(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:showRankRewardPreview(1)
end

-- function RacingPersonInfo:onDailyRankClick(pSender, event)
-- 	TournamentControllerInst:showRankRewardPreview(1)
-- end

function RacingPersonInfo:onSeasonClick(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:showRankRewardPreview(2)
end

return RacingPersonInfo