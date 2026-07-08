local TournamentControllerInst = TournamentControllerInst
local RacingOpponent = class("RacingOpponent", cc.Layer)

function RacingOpponent:ctor()
	self.mailUid = ""
	self.m_info = ''
end
   

function RacingOpponent:create(data, parSize, ctr)
	TournamentControllerInst = ctr
    local view = RacingOpponent.new()
    Drequire("game.tournament.RacingOpponent_ui"):create(view, 0, parSize)
    if view:initView(data) then return view end
end

function RacingOpponent:onEnter()
	self.m_uid = utils.getSelfUid()
	
	self:onEnterFrame()
	self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
	self:refreshEffect()
	TournamentControllerInst:getLadderFightEvent():add(self.onFightResp,self)
	TournamentControllerInst:getLadderRefreshEvent():add(self.onRefreshResp,self)
	TournamentControllerInst:getAddFightNumEvent():add(self.onAddFightNumResp,self)
	TournamentControllerInst:getBattleLogEvent():add(self.openBattleReport,self)

	registerScriptObserver(self, self.marchForArena, 'RacingOpponent:marchForArena')
end

function RacingOpponent:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RacingOpponent:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)

	TournamentControllerInst:getLadderFightEvent():remove(self.onFightResp,self)
	TournamentControllerInst:getLadderRefreshEvent():remove(self.onRefreshResp,self)
	TournamentControllerInst:getAddFightNumEvent():remove(self.onAddFightNumResp,self)
	TournamentControllerInst:getBattleLogEvent():remove(self.openBattleReport,self)

	unregisterScriptObserver(self, 'RacingOpponent:marchForArena')
end

function RacingOpponent:onCleanup()
  	
end

function RacingOpponent:initView(data)
	self.m_serverData = data
	self.ui.m_contentTable._ctr = TournamentControllerInst
	local stringTbl = TournamentControllerInst:getStringTbl()
	local staticTextArr = {
		-- {self.ui.m_text1,stringTbl.HouGuanBi},
		{self.ui.m_text3,stringTbl.ShuaXingCD},
		{self.ui.m_text5,stringTbl.TiaoZhanShuoMing},
		{self.ui.m_text6,stringTbl.TiaoZhanCiShu},
		{self.ui.m_text8,stringTbl.TiaoZhanCD},
	}

	local dynTextArr = {
		-- {self.ui.m_text2},
		-- {self.ui.m_text4},
		{self.ui.m_text7},
		{self.ui.m_text9},
	}

	local buttonTextArr = {
		{self.ui.m_refreshBtn,stringTbl.ShuaXing},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3],v[4]))
	end

	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	for _,v in ipairs(dynTextArr) do
		v[1]:setString(tostring(100))
	end

	self.ui.m_contentTable:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_addBtn:setVisible(true)
	
	self:refreshByData(data)

	-- utils.adaptTableSize(self.ui.m_contentTable,self.ui.m_topFlag)

	-- m_text4
	-- self.m_inRefreshCd = true
	-- self.m_inChallengeCd = true
	-- local leftTime = math.max(0,tonumber(data.nextFlush) / 1000 - utils.timeNow())
	-- utils.attachCDForLabel(self.ui.m_text4,leftTime,{{func = function (  )
	-- 	cclog("m_inRefreshCd end")
	-- 	self.m_inRefreshCd = nil
	-- end}})

	-- local leftTime = math.max(0,tonumber(data.nextFight) / 1000 - utils.timeNow())
	-- dump(leftTime,"leftTime...")
	-- self.ui.m_text9.m_log = true
	-- utils.attachCDForLabel(self.ui.m_text9,leftTime,{{func = function (  )
	-- 	cclog("m_inChallengeCd end")
	-- 	self.m_inChallengeCd = nil
	-- end}})
	self.ui.m_text4:setString("00:00")
	self.ui.m_text9:setString("00:00")
	self.ui.m_fightTimeDesc:setString(getLang("620116"))

	self.m_curFightNum = {tonumber(data.myFight),tonumber(data.maxFight)}
	self:refreshFightNum()
	-- self:registerTouchFuncs()
	-- assert(false)
	self:runAction(utils.getDelayAction(2,function (  )

		local name = TroopsController:call("getInstance"):call("getFormatStrByIndex", 20)
	end))
    return true
end

function RacingOpponent:onEnterFrame( )
	local nextFlush = atoi(TournamentControllerInst:getCurrentRaceData("nextFlush")) / 1000
	local nextFight = atoi(TournamentControllerInst:getCurrentRaceData("nextFight")) / 1000

	local now = utils.timeNow()
	local remain1 = math.floor(nextFlush - now)
	local remain2 = math.floor(nextFight - now)

	if remain1 >= 0 then 
		self.m_inRefreshCd = true
		self.ui.m_text4:setString(format_time(remain1))
		self.ui.m_text4:setColor(cc.c3b(255, 35, 35)) 
	else
		self.m_inRefreshCd = false
		self.ui.m_text4:setColor(cc.c3b(121, 206, 154))
		self.ui.m_text4:setString(format_time(0)) 
	end

	if remain2 >= 0 then 
		self.m_inChallengeCd = true
		self.ui.m_text9:setString(format_time(remain2))
		self.ui.m_text9:setColor(cc.c3b(255, 35, 35))
	else 
		self.m_inChallengeCd = false
		self.ui.m_text9:setColor(cc.c3b(121, 206, 154))
		self.ui.m_text9:setString(format_time(0)) 
	end
end

function RacingOpponent:refreshFightNum(  )
	if not table.isNilOrEmpty(self.m_curFightNum) then
		self.ui.m_text7:setString(string.format("%s/%s",self.m_curFightNum[2] - self.m_curFightNum[1],self.m_curFightNum[2]))
	end
end

function RacingOpponent:hasEnoughFightNum(  )
	if self.m_curFightNum then
		return self.m_curFightNum[1] < self.m_curFightNum[2]
	end
	return false
end

function RacingOpponent:refreshByData( data )
	local opponentData = TournamentControllerInst:getOpponentData(data)
	self:attachSelfIns(opponentData)
	self.ui:setTableViewDataSource("m_contentTable", opponentData)
end

function RacingOpponent:accessChallengeCd( var )
	if var ~= nil then
		self.m_inChallengeCd = var
	end
	return self.m_inChallengeCd
end

function RacingOpponent:attachSelfIns( opponentData )
	for _,v in ipairs(opponentData or {}) do
		v.uiIns = self
	end
end

function RacingOpponent:playClickEffect()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function RacingOpponent:onFightResp( res )
	dump(res,"RacingOpponent:onFightResp( res )")
	local isWin = res.winUid == self.m_uid

	TournamentControllerInst:showBattleResultTip(isWin)

	-- local leftTime = math.max(0,tonumber(res.nextFight) / 1000 - utils.timeNow())
	-- self.ui.m_text9:reset(leftTime)

	if not table.isNilOrEmpty(self.m_curFightNum) then
		self.m_curFightNum[1] = math.numInRange(self.m_curFightNum[1] + 1,0,self.m_curFightNum[2])
		self:refreshFightNum()
	end

	self.mailUid = ""
	if res.mailUid then self.mailUid = res.mailUid end
	self.m_info = res

	if isWin then
		self:refreshByData(res)
	end

	self:refreshEffect()
end

function RacingOpponent:onRefreshResp( res )
	dump(res,"RacingOpponent:onRefreshResp")
	self:refreshByData(res)

	-- local leftTime = math.max(0,tonumber(res.nextFight) / 1000 - utils.timeNow())
	-- self.ui.m_text9:reset(leftTime)

	-- local isWin = res.winUid == self.m_uid
	-- local msg = isWin and "you win" or "you loss"
	-- CCCommonUtilsForLua:call("flyHint", "", "", msg)
end


function RacingOpponent:onRefreshClick(pSender, event)
	self:playClickEffect()
	-- if self.m_inRefreshCd then
	-- 	CCCommonUtilsForLua:call("flyHint", "", "", "refresh cd...")
	-- 	return
	-- end

	if self.m_inRefreshCd then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("620080"))
	else
		TournamentControllerInst:requestRefresh()
	end
end

function RacingOpponent:onAddClick(pSender, event)
	self:playClickEffect()
	if self.m_curFightNum and self.m_curFightNum[1] == 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("620114"))
	else
		if TournamentControllerInst:canBuyFightNum() then
			TournamentControllerInst:requestAddFightNum()
		else
			TournamentControllerInst:showItemGetMethodView()
		end
	end
end

function RacingOpponent:onAddFightNumResp( res )
	dump(res,"RacingOpponent:onAddFightNumResp")
	self.m_curFightNum = {tonumber(res.myFight),tonumber(res.maxFight)}
	self:refreshFightNum()
end

function RacingOpponent:openBattleReport(param)
	dump("RacingOpponent:openBattleReport", param, self.mailUid)
	if param then
		self.mailUid = ""
		local result = param:objectForKey("result")
		result = tolua.cast(result, "CCArray")
		if result then
			local count = result:count()
			if count > 0 then
				local info = result:objectAtIndex(0)
				MailController:call("getInstance"):call("openMailByData", info, false)
			end
		end
	else
		if type(self.mailUid) == 'table' then
			local view = Drequire('game.tournament.pinnacle.PinnacleBattleLog'):create(self.m_info, TournamentControllerInst)
			PopupViewController:addPopupView(view)
		elseif self.mailUid ~= "" and self.mailUid ~= "emptymail" then
			TournamentControllerInst:requestMail(self.mailUid)
		end
	end
end

function RacingOpponent:marchForArena(param)
	if param then
		local requestData = {}
		requestData.matcher = param:valueForKey("matcher"):getCString()
		requestData.petDragonUid = param:valueForKey("petDragonUid"):getCString()
		requestData.generalId = param:valueForKey("generalId"):getCString()
		requestData.aormationId = param:valueForKey("aormationId"):getCString()
        requestData.battleBookUuid = param:valueForKey("battleBookUuid"):getCString()
		requestData.soldiers = param:objectForKey("soldiers")
		requestData.formatMode = param:valueForKey("formatMode"):getCString()
		requestData.isOpenAllDeployed = param:valueForKey("isOpenAllDeployed"):getCString()
		TournamentControllerInst:requestFight(requestData)
		if not string.isNilOrEmpty(requestData.aormationId) and isFunOpenByKey('formation_train_close_1') then
            return -- 阵法关闭
        end
		TournamentControllerInst:showRaceBattle()
	end
end

function RacingOpponent:refreshEffect()
	self.ui.m_effectNode:setVisible(TournamentControllerInst:showExtEffect())
	if not self.ui.m_effectNode:isVisible() then
		return
	end
	local effectId = TournamentControllerInst:getCurrentRaceData("effectId") 
	local attackNum = TournamentControllerInst:getCurrentRaceData("aNum") or ""
	local validTimes = CCCommonUtilsForLua:call("getPropByIdGroup", "ladder_attack", effectId, "valid_times") 
	local prefix = "<s 18><c ecdcaaff>"
	local ignoreColor = false
	--随机属性次数用完了
	if atoi(attackNum) >= atoi(validTimes) then 
		attackNum = validTimes
		prefix = "<s 18><c 939393ff>"
		ignoreColor = true
	end
	local effectStr = TournamentControllerInst:getEffectStr(effectId, ignoreColor)
	local final = prefix .. "(" .. attackNum .. "/" .. validTimes .. ")	" ..  effectStr

	local x, y = self.ui.m_effectDecTxt:getPosition()
    local parent = self.ui.m_effectDecTxt:getParent()
    local anchor = self.ui.m_effectDecTxt:getAnchorPoint()
    local dimensions = self.ui.m_effectDecTxt:getDimensions()
	
    local richText = IFHyperlinkText:call("create", final, cc.size(590, 40), true, false)
    richText:setAnchorPoint(anchor)
    richText:setPosition(x, y)
	richText:ignoreAnchorPointForPosition(false)
	richText:setTag(6868)
	parent:removeChildByTag(6868)
    parent:addChild(richText)

end

-- function RacingOpponent:onTouchBegan( x,y )
-- 	if not isTouchInside(self.ui.m_bg,x,y) then
-- 		return true
-- 	end
-- 	return false
-- end

-- function RacingOpponent:onTouchMoved(x, y)

-- end

-- function RacingOpponent:onTouchEnded( x,y )
-- 	if not isTouchInside(self.ui.m_bg,x,y) then
-- 		self:closeSelf()
-- 	end
-- end

function RacingOpponent:onClickEffectDes()
	self:playClickEffect()
	local stringTbl = TournamentControllerInst:getStringTbl()
	local desc = getLang(stringTbl.SuiJiShuXingShuoMing)
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(desc)
	PopupViewController:addPopupView(view)
end

return RacingOpponent
