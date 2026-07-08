local NotRacingView = class("NotRacingView", function()
    return PopupBaseView:create()
end)

local TournamentControllerInst = TournamentControllerInst

function NotRacingView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "Tournament_face")
end
   

function NotRacingView:create(tour_stage,data,ctr)
    local view = NotRacingView.new()
    Drequire("game.tournament.NotRacingView_ui"):create(view, 0)
    if view:initView(tour_stage,data,ctr) then return view end
end

function NotRacingView:onEnter()
	-- self.ui.m_notiTime:onEnterOuter()
	-- self.ui.m_notiTime:onEnter()
	self.m_cdLabel:onEnter()
	self:setTitleName(getLang(TournamentControllerInst:getStringTbl().JingJiChang))
	TournamentControllerInst:getLadderSeasonGetRewardEvent():add(self.getSeasonReward, self)
end

function NotRacingView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function NotRacingView:onExit()
	self.m_cdLabel:onExit()
	TournamentControllerInst:getLadderSeasonGetRewardEvent():remove(self.getSeasonReward, self)
end

function NotRacingView:onCleanup()
  	self.m_cdLabel:onCleanup()
  	TournamentControllerInst:getSkillGotEvent():remove(self.refreshGotSkill,self)
end

function NotRacingView:refreshGotSkill( )
	self.m_curSkillGot = TournamentControllerInst:getGotSkill()
	dump(self.m_curSkillGot,"NotRacingView:refreshGotSkill( skillGot )")

	-- local hasSkill = not table.isNilOrEmpty(skillGot)
	-- self.ui.m_noskillTxt:setVisible(not hasSkill)
	-- self.ui.m_contentTable:setVisible(hasSkill)
 -- 	if hasSkill then
 -- 		local res = {}
 -- 		local all_skill = TournamentControllerInst:getRaceStoreItems(2)

 -- 		for k,v in pairs(skillGot) do
 -- 			local t = {k,v}
 -- 			table.insertWithSort(res,t,function ( f,s )
 -- 				return tonumber(f[2]) < tonumber(s[2])
 -- 			end)
 -- 		end
 -- 		self.ui:setTableViewDataSource("m_contentTable", res)
 -- 	end
end

function NotRacingView:initView(tour_stage,data,ctr)
	TournamentControllerInst = ctr
	self.m_curStage = tour_stage
	self.m_curData = data

	TournamentControllerInst:getSkillGotEvent():add(self.refreshGotSkill,self)

	-- 适配
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeBottom, NODEPOS_X.BOTTOM)

	-- local cdLabel = Drequire("utils.cdLabel")
	-- local clll = cdLabel.create(self.ui.m_notiTime)
	self.m_cdLabel = utils.attachCDForLabel(self.ui.m_notiTime,{{func=function (  )
		local next_stage = tonumber(tour_stage_num) + 1
		if next_stage == self:getStageConfig().JingJiQi then
			self:closeSelf()
		end
		TournamentControllerInst:requestLadderInfo()
	end}})
	self:refreshViewByStage(tour_stage,data)

	TournamentControllerInst:requestSkill()
	
	-- self:runAction(utils.getDelayAction(1,function (  )
	-- 	TournamentControllerInst:requestLadderInfo()
	-- end))
    return true
end

function NotRacingView:refreshScrollView(contentNode)
	-- 说明文字的滑动
	local viewSize = self.ui.m_nodeList:getContentSize()
	if not self.scrollView then
		self.scrollView = CCScrollView:create(viewSize)
		self.scrollView:setDirection(kCCScrollViewDirectionVertical)
		self.ui.m_nodeList:addChild(self.scrollView)
	end
    
    local contentSize = contentNode:getContentSize()
    self.scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height))
    self.scrollView:setContentSize(contentSize)
end

function NotRacingView:refreshViewByStage( tour_stage,data )
	local tour_stage_num = tonumber(tour_stage)

	-- self.ui.m_mainTitle:setString(TournamentControllerInst:getTextStr(tour_stage))
	self:setContentTxt(tour_stage,data)
	self:setBox(tour_stage)

	self.m_cdLabel:reset(tonumber(data.nextTime))

	-- local cdLabel = Drequire("utils.cdLabel")
	-- local clll = cdLabel.create(self.ui.m_notiTime)

	-- local timeNow = utils.timeNow()
	-- self.ui.m_notiTime:resetCD(timeNow + 10000)
end

function NotRacingView:setContentTxt( tour_stage,data )
	dump(data,"NotRacingView:setContentTxt")
	dump(tour_stage,"NotRacingView:setContentTxt")
	local textArr = self:findTxtArr(tour_stage)
	local txtStr = TournamentControllerInst:getTextStr(tour_stage)
	-- assert(#textArr == #txtStr)
	textArr[1]:setString(txtStr[1])
	textArr[2]:setString(txtStr[2])

	local tour_stage_num = tonumber(tour_stage)
	local stringTbl = TournamentControllerInst:getStringTbl()

	--没有排名显示横杆
	data.maxRank = (data.maxRank == "0" or data.maxRank == "-1") and " —— " or data.maxRank
	data.curRank = (data.curRank == "0" or data.curRank == "-1") and " —— " or data.curRank

	if tour_stage_num == self:getStageConfig().Match then
		textArr[3]:setString(txtStr[3])
		self:refreshScrollView(textArr[3])
		textArr[3]:retain()
		textArr[3]:removeFromParent()
		self.scrollView:addChild(textArr[3])
		local size = textArr[3]:getContentSize()
		textArr[3]:setPosition(cc.p(0,0)) --size.width/2, size.height
		textArr[3]:release()
	elseif tour_stage_num == self:getStageConfig().Prepare then
		assert(not string.isNilOrEmpty(data.group))
		local t_arr = string.split(data.group,";")
		local function sort(s1, s2)
			return atoi(s1) < atoi(s2)
		end
		table.sort(t_arr, sort)
		-- for index = 1, 7 do
		-- 	for jndex = 1, 3 do
		-- 		t_arr[#t_arr + 1] = index * jndex
		-- 	end
		-- end
		for i,v in ipairs(t_arr) do
			t_arr[i] = '#'..v
		end
		self:initServerNode(t_arr)
	elseif tour_stage_num == self:getStageConfig().Calculate then
		local t_arr = {
			getLang(stringTbl.ZuiZhongChengJi) ,
			getLang(stringTbl.JieSuanDuanWei) .. TournamentControllerInst:getTitle(data.curGrade),
			getLang(stringTbl.JieSuanBeiShu) .. data.curCup ,
			getLang(stringTbl.JieSuanPaiMing) .. string.readbleStr(data.curRank,{"-1"},{getLang("default")}) ,
			"",
			"",
			getLang(stringTbl.ZuiJiaBiaoXian) ,
			getLang(stringTbl.ZuiGaoDuanWei) .. TournamentControllerInst:getTitle(data.maxGrade),
			getLang(stringTbl.ZuiGaoBeiShu) .. data.maxCup ,
			getLang(stringTbl.ZuiGaoPaiMing) .. string.readbleStr(data.maxRank,{"-1"},{getLang("default")}) ,
			data.privilege == "0" and "" or (getLang(stringTbl.TeQuanTianShu) .. data.privilege)
		}


		local str1 = table.concat(t_arr,"\n")
		textArr[3]:setString(str1)
	elseif tour_stage_num == self:getStageConfig().Blank then
		local t_arr = {
			getLang(stringTbl.ShangYiSaiji) ,
			getLang(stringTbl.ZuiGaoDuanWei) .. TournamentControllerInst:getTitle(data.maxGrade),
			getLang(stringTbl.ZuiGaoBeiShu) .. data.maxCup ,
			getLang(stringTbl.ZuiGaoPaiMing) .. string.readbleStr(data.maxRank,{"-1"},{getLang("default")}) ,
			data.privilege == "0" and "" or (getLang(stringTbl.TeQuanTianShu) .. data.privilege),
			"",
			"",
			getLang(stringTbl.XiayiSaiji) ,
			getLang(stringTbl.QiShiDuanwei) .. TournamentControllerInst:getTitle(data.nextGrade) ,
			getLang(stringTbl.QiShiBeiShu) .. data.nextCup ,
		}


		local str1 = table.concat(t_arr,"\n")
		textArr[3]:setString(str1)
	end

	--button
	local btns = {
		{self.ui.m_ruleBtn,stringTbl.GuiZeShuoming},
		{self.ui.m_seasonReward,stringTbl.SaiJiJiangLi},
		{self.ui.m_skillBtn,stringTbl.JiNeng},
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	-- for i,v in ipairs(textArr) do
	-- 	v:setString(txtStr[i])
	-- end
end

function NotRacingView:getStageConfig(  )
	if not self.m_tourStageCfg then
		self.m_tourStageCfg = TournamentControllerInst:getStageConfig()
	end
	return self.m_tourStageCfg
end

function NotRacingView:findTxtArr( tour_stage )
	local c_idx = tour_stage == self:getStageConfig().Prepare and 2 or 1
	for i=1,2 do
		self.ui["m_ctxt" .. i]:setVisible(i == c_idx)
	end
	local curContentTxt = self.ui["m_ctxt" .. c_idx]
	assert(self.ui.m_notiDesc,'no self.ui.m_notiDesc')
	assert(self.ui.m_titleTxt,'no self.ui.m_titleTxt')
	assert(curContentTxt,"m_ctxt" .. c_idx)
	return {self.ui.m_notiDesc,self.ui.m_titleTxt,curContentTxt}
end

function NotRacingView:setBox( tour_stage )
	local isVisi = tour_stage == self:getStageConfig().Calculate
	local isAnimate = TournamentControllerInst:hasSeasonReward()
	-- false
	if isVisi then

	end
	utils.setBox(self.ui.m_boxNode,isVisi,isAnimate)
	self.ui.m_boxBtn:setVisible(isAnimate)
end

function NotRacingView:playClickEffect()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NotRacingView:onClickRule(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:showRaceInterduce()
end

function NotRacingView:onClickSeasonReward(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:showRankRewardPreview(2)
end

function NotRacingView:onClickSkill(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:showRacingSkill(self.m_curSkillGot)
end

function NotRacingView:onBoxClick(pSender, event)
	if self.m_hadClickBox then return end
	self:playClickEffect()
	self.m_hadClickBox = true
	TournamentControllerInst:requestGetSeasonReward()
end

function NotRacingView:getSeasonReward()
	utils.setBox(self.ui.m_boxNode, true, false)
	self.ui.m_boxBtn:setVisible(false)
end

function NotRacingView:initServerNode(servers)
	self.ui.m_serverNode:removeAllChildren()

	local wInterval = 128
	local hInterval = 28

	for index, server in ipairs(servers) do
		local cow = math.ceil(index / 3)
		local row = index % 3
		row = (row == 0) and 3 or row
		
		local x = (row - 2) * wInterval
		local y = (1 - cow) * hInterval

		local numLabel = cc.Label:createWithSystemFont(server, "Helvetica", 18, cc.size(0.0,0))
		numLabel:setColor(cc.c3b(214, 175, 113))
		numLabel:setPosition(x, y)
		numLabel:setAnchorPoint(cc.p(0, 0.5))
		numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
		numLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
		self.ui.m_serverNode:addChild(numLabel)
	end
end

return NotRacingView