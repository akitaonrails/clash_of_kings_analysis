-- @Author: tangwen
-- @Date:   2019-06-18 13:32:46
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-19 16:31:56

local InRacingView = class("InRacingView", PopupBaseView)
local TournamentControllerInst  = TournamentControllerInst

function InRacingView:ctor()
end
   

function InRacingView:create(switchIdx,data,ctr)
	TournamentControllerInst = ctr
    local view = InRacingView.new()
    Drequire("game.tournament.InRacingView_ui"):create(view, 1)
    assert(data)
    if view:initView(switchIdx,data) then return view end
end

function InRacingView:onEnter()
	Dprint("InRacingView:onEnter", self.m_onCleanCalled)
	-- self.m_timeLabel:onEnter()
	if self.m_rankAvalibleDesc then
		self.m_rankAvalibleDesc:onEnter()
	end

	dump("onReportResp add")
	TournamentControllerInst:getLadderReportEvent():add(self.onReportResp,self)

	self:onEnterFrame()
	self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
	UIComponent:call("showPopupView", 1)
	if self.m_firstEnter then
		TournamentControllerInst:showLocalRankTip()
	end
	self.m_firstEnter = false
end

function InRacingView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function InRacingView:playClickEffect()
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
end

function InRacingView:onExit()
	Dprint("InRacingView:onExit", self.m_onCleanCalled)
	-- self.m_timeLabel:onExit()
	if self.m_rankAvalibleDesc then
		self.m_rankAvalibleDesc:onExit()
	end

	dump("onReportResp remove")
	TournamentControllerInst:getLadderReportEvent():remove(self.onReportResp,self)

	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function InRacingView:onCleanup(  )
	Dprint("InRacingView:onCleanup", self.m_onCleanCalled)
	if not self.m_onCleanCalled then
		self.m_onCleanCalled = true
		TournamentControllerInst:setInracingView(nil)

		if self.m_rankAvalibleDesc then
			self.m_rankAvalibleDesc:onCleanup()
		end
	end
end

function InRacingView:initView(switchIdx,data)
	switchIdx = switchIdx or 1
	TournamentControllerInst:setInracingView(self)
	self.m_serverData = data
	self.m_firstEnter = true

	local ClassPath = TournamentControllerInst:getClassPath()
	self.m_contentRootNames = {
		ClassPath.RacingPersonInfo,
		ClassPath.RacingOpponent,
		ClassPath.CommonRankView
	}
	self.m_contentRoots = {}

	-- 适配
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeBottom, NODEPOS_X.BOTTOM)

	--content root
	local contentNodes = {}
	local content_key = "m_content"
	for i=1,3 do
		table.insert(contentNodes,self.ui[content_key .. i])
		CCCommonUtilsForLua:call("adaptIphoneX", self.ui[content_key .. i], NODEPOS_X.CENTER)
	end
	self.m_contentRootParent = contentNodes

	local siwthUis = {}
	local names_spr = {"m_grey","m_highspr"}
	for i=1,3 do
		assert(self.ui[names_spr[1] .. i])
		assert(self.ui[names_spr[2] .. i])
		table.insert(siwthUis,{self.ui[names_spr[1] .. i],self.ui[names_spr[2] .. i]})
	end
	
	local touchClass = Drequire("utils.switchGroup")
	self.m_touchGroup = touchClass.create(siwthUis,handler(self,self.toggleIdx),switchIdx)



	--switch title
	local title_str_arr = TournamentControllerInst:getRacingTabTitle()
	assert(#title_str_arr == 3)
	local titleKey = "m_sTitle"
	for i=1,3 do
		self.ui[titleKey .. i]:setString(getLang(title_str_arr[i]))
	end

	assert(data.nextTime)
	--time label
	-- self.m_timeLabel = utils.attachCDForLabel(self.ui.m_timeLabel,tonumber(data.nextTime))


	local stringTbl = TournamentControllerInst:getStringTbl()
	--button
	local btns = {
		{self.ui.m_bottomBtn1,stringTbl.JingJiShangDian},
		{self.ui.m_bottomBtn2,stringTbl.RiZhi},
		{self.ui.m_bottomBtn3,stringTbl.BuZhiFangShou},
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	local staticTextArr = {
		{self.ui.m_titleTxt,stringTbl.JingJiChang},
		{self.ui.m_timeDesc,stringTbl.JingJiQi},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end

	-- cclog("top flag pos %s,%s,%s",self.ui.m_topFlag:getPositionY(),
	-- 	self.ui.m_contentTable:getPositionY(), self.ui.m_topFlag:getPositionY() - self.ui.m_contentTable:getPositionY())
	
	-- utils.adaptTableSize(self.ui.m_contentTable,self.ui.m_topFlag)

	self:registerTouchFuncs()

	TournamentControllerInst:requestArmyPreview()
    return true
end

function InRacingView:toggleIdx( switchIdx )
	-- switchIdx = 1
	for i,v in ipairs(self.m_contentRootParent) do
		v:setVisible(switchIdx == i)
	end

	assert(self.m_serverData)


	if switchIdx == 3 then
		local avalible,leftTime = TournamentControllerInst:isRankTimeAvalible()
		self.ui.m_rankAvalibleDesc:setVisible(not avalible)
		if not avalible then
			if self.m_rankAvalibleDesc then
				self.m_rankAvalibleDesc:onCleanup()
			end

			self.m_rankAvalibleDesc = utils.attachCDForLabel(self.ui.m_rankAvalibleDesc,leftTime,{{func=function (  )
				self:toggleIdx(3)
			end}},nil,' '.. getLang(TournamentControllerInst:getStringTbl().Hou_Kaiqi))
			
			return
		end
	else
		self.ui.m_rankAvalibleDesc:setVisible(false)
	end

	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		if switchIdx == 3 then
			-- local winSize = self.m_contentRootParent[switchIdx]:getContentSize()
			local params = self:getRandkParams()
			local winSize = params.viewSize
			-- {
			-- 	type = "ladder",
			-- 	viewType = 2,-- 全服
			-- 	viewSize = winSize,
			-- 	pageSize = 20,
			-- 	selfId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
			-- }
			content_node = TournamentControllerInst:createRankNode(params)
			content_node:setPosition(cc.p(0, winSize.height - content_node:getContentSize().height))
		else
			local parSize = self.m_contentRootParent[switchIdx]:getContentSize()
			content_node = Drequire(self.m_contentRootNames[switchIdx]):create(self.m_serverData, parSize, TournamentControllerInst)
		end
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentRootParent[switchIdx]:addChild(content_node)
	end
end

function InRacingView:onEnterFrame( )
	local nextTime = atoi(TournamentControllerInst:getCurrentRaceData("nextTime"))
	local now = utils.timeNow()
	local remain = math.floor(nextTime - now)
	if remain >= 0 then 
		self.ui.m_timeLabel:setString(format_time(remain)) 
	end
end

function InRacingView:getRandkParams(  )
	local winSize = self.m_contentRootParent[3]:getContentSize()
	local params = {
		type = "ladder",
		viewType = 2,-- 全服
		viewSize = winSize,
		pageSize = 20,
		selfId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	}
	return params
end

function InRacingView:createRankListUnVisible(  )
	local switchIdx = 3
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		local params = self:getRandkParams()
		local winSize = params.viewSize

		content_node = TournamentControllerInst:createRankNode(params)
		content_node:setPosition(cc.p(0, winSize.height - content_node:getContentSize().height))
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)

		self.m_contentRootParent[switchIdx]:setVisible(false)
		self.m_contentRootParent[switchIdx]:addChild(content_node)
	end
	return content_node
end


--[[
	i don't want use this but daily rank reward is couple with rank list
]]
function InRacingView:showDailyRankReward(  )
	local rank_view = self:createRankListUnVisible()
	local curRank = atoi(TournamentControllerInst:getCurrentRaceData("curRank"))
	local rank = curRank > 0 and curRank or 1
	rank_view:onRewardButtonClick(rank)
end

function InRacingView:onTouchBegan( x, y )
	return self.m_touchGroup:onTouchBegan(x,y)
end

function InRacingView:onTouchMoved( x, y )
end


function InRacingView:onTouchEnded( x, y )
	local curIdx = self.m_touchGroup and self.m_touchGroup.m_curHightIdx
	if self.m_touchGroup and self.m_touchGroup.m_startPoint and ccpDistance(self.m_touchGroup.m_startPoint, cc.p(x, y)) <= 10 then
		for i, v in ipairs(self.m_touchGroup.m_spriteArr) do
			if isTouchInside(v[1], x, y) and curIdx ~= i then
				self:playClickEffect()
				break
			end
		end
	end
	self.m_touchGroup:onTouchEnded(x,y)
end

function InRacingView:onBottomBtn1(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:showRacingExchange(1)
end

function InRacingView:onBottomBtn2(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:requestReport()
end

function InRacingView:onBottomBtn3(pSender, event)
	self:playClickEffect()
	TournamentControllerInst:showRacingChangeSoldier()
end

function InRacingView:onReportResp( res )
	dump(res,"InRacingView:onReportResp")
	TournamentControllerInst:showRacingBattleLog(1, res)
end

return InRacingView