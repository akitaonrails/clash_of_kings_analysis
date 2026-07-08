-- s11巨龙战场界面
local DragonBattleJoinViewLua = class("DragonBattleJoinViewLua",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleJoinViewLua.__index = DragonBattleJoinViewLua

local DragonBattleScheduleState = {
    warmUp 			= 1,-- 预热
    dragon_rank 	= 2,-- 巨龙榜
    champion_group 	= 3,-- 冠军组小组赛
	champion_area 	= 4,-- 冠军组淘汰赛
	champion_final 	= 5,-- 冠军组决赛
    data_rank		= 6,-- 数据榜
}

function DragonBattleJoinViewLua:create()
	local view = DragonBattleJoinViewLua.new()
	Drequire("game.dragonBattle.S11.DragonBattleJoinViewLua_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleJoinViewLua:initView()
	self:setIsHDPanel(true)
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face")
    CCLoadSprite:doResourceByCommonIndex(512, true)
    CCLoadSprite:doResourceByCommonIndex(8, true)
    CCLoadSprite:doResourceByCommonIndex(500, true)
    CCLoadSprite:doResourceByCommonIndex(506, true)
    CCLoadSprite:doResourceByCommonIndex(516, true)
    CCLoadSprite:doResourceByCommonIndex(11, true)
    CCLoadSprite:doResourceByCommonIndex(306, true)
	CCLoadSprite:doResourceByCommonIndex(205, true)
	CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType_GOODS)
	
	self.ui.m_btnRecord:setVisible(false)
	self.descPanel = nil

	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
    self:initData()
	self.ui.m_btnTips:setVisible(self.battleListOpen)
	-- self.ui.m_battleListBtnNode:setVisible(self.battleListOpen) -- 观战屏蔽
	local winSize = cc.Director:getInstance():getIFWinSize()
	local vsScale =  winSize.height <= 1139 and 0.85 or 1
	self.vsScale = vsScale
	if vsScale < 1 then
		self.ui.m_pNodeBtns:setPositionY(180)
		self.ui.m_fightNode:setPositionY(-700)
		self.ui.m_fightNode:setScale(0.75)
		self.ui.m_vsTimeDescNode:setScale(0.8)
		self.ui.m_vsTimeDescNode:setPositionY(-840)
	end
	
	self.bottomBtnPos = {}
	local childTable = self.ui.m_bottomNode:getChildren()
    for i = 1,#childTable do
		local cname = childTable[i]:getEditorName()
		self.bottomBtnPos[cname] = childTable[i]:getPositionX()
	end 

	self:addScheduleNode()
	self:getViewRewardPre()
	self.dbs11Ctrl:reqGetDragonBattleInfo()
	ActivityController:call("getInstance"):call("setIsMoveToDragonBuild", false)
	return true
end

function DragonBattleJoinViewLua:initData()
	self.m_champion = 0
	self.m_rankListEndTime = 0
	self.m_isS8Apply = 0
	self.m_isS8DrawNum = 0
	self.m_resetCount = 0
	self.m_s8Rank = -1
	self.refreshFlag = -1
	self.keepWaitEnter = false
	self.endTime = 0
	self.seasonVersion = 0
	self.m_scrollView = nil
	self.seasonPrizeArr = {}
	self.seasonPrizeReceviced = true
	self.mySeasonRage = 0
	self.m_autoApply = 0
	self.m_nextAutoApplyTime = 0
	self.m_championSeason = ""
	self.m_s8JoinNum = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k2")) or 0
	self.battleListOpen = CCCommonUtilsForLua:isFunOpenByKey("dragon_battle_warinfo")

	self.countEndTime = 0 
	self.battleInfo = nil
	self.uiShowParams = {}
	self.curStateKey = ""
	self.preStateKey = ""
	self.historyInfoData = nil 
	self.scheduleSelectedIdx = -1 
	self.nextEndScheduleIdx = -1 
	self.scheduleStateIdx = -1 
	self.qiziFlag = false
	self.ruleInfoDId = "10200543"
	self.prizeList = {}
	self.curRType = -1
	self.fightType = "-1" 
end

function DragonBattleJoinViewLua:onEnter()
	self.ui.m_titleTxt:setString(getLang("52665968"))
	self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTouchEnabled(true)
    -- self:updateState(0)
	UIComponent:call("getInstance"):call("showPopupView", 1)

	registerScriptObserver(self, self.updateData, "UpdateMsgDragonBattleInfo")
	registerScriptObserver(self, self.getData, "MsgDragonBattleInfoBack")
    registerScriptObserver(self, self.getS8ApplyCallBack, "MsgDragonBattle8Apply")
	registerScriptObserver(self, self.getS8SignCallBack, "MsgDragonBattleS8LotResult")
	registerScriptObserver(self, self.getHistoryInfoBack, "MsgDragonBattleHistoryInfoBack")
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:updateState(dt)
		self:updateTime()
	end, 1, false))
end

function DragonBattleJoinViewLua:onExit()
	unregisterScriptObserver(self, "UpdateMsgDragonBattleInfo")
	unregisterScriptObserver(self, "MsgDragonBattleInfoBack")
    unregisterScriptObserver(self, "MsgDragonBattle8Apply")
	unregisterScriptObserver(self, "MsgDragonBattleS8LotResult")
	unregisterScriptObserver(self, "MsgDragonBattleHistoryInfoBack")
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

function DragonBattleJoinViewLua:onTouchBegan(x, y)
    if self.descPanel then
        self.descPanel:removeFromParentAndCleanup()
        self.descPanel=nil
    end
    self.startPoint = cc.p(x, y)
    return true
end

function DragonBattleJoinViewLua:onTouchEnded(x, y)
    if not isTouchTriggered(x, y, self.startPoint) then
        return
    end
    local size = table.nums(self.prizeList)
    for i = 0, size - 1, 1 do
        local node = self.prizeList[i + 1]
        if (node:getParent()~=nil) then
            local nodePoint = node:getParent():convertToNodeSpace(cc.p(x, y))
            if cc.rectContainsPoint(node:getBoundingBox(), nodePoint) then
                self:addItemDesc(tostring(node:getTag()), node:getParent():convertToWorldSpace(cc.p(node:getPosition())), node:getContentSize().width*node:getScale())
                break
            end
        end
    end
end

function DragonBattleJoinViewLua:addItemDesc(itemId, worldPoint, nodeSize) --void|str,vec2,float
    if (self.descPanel) then
        self.descPanel:removeFromParent()
    end
    
    local designScale = 1
    if CCCommonUtils:isIosAndroidPad() then
		designScale = 2.4
	end

    local ItemDescPanel = Drequire("game.MilitaryRank.ItemDescPanel")
    self.descPanel = ItemDescPanel:create(itemId)
    self:addChild(self.descPanel)
    self.descPanel:setScale(designScale)
    local itemSize = nodeSize
    local panelPoint = cc.p(cc.Director:getInstance():getIFWinSize().width/2 - self.descPanel:getContentSize().width*designScale/2, worldPoint.y+(itemSize+15)*designScale)
    self.descPanel:setPosition(self:convertToNodeSpace(panelPoint))
    self.descPanel:addArrow(cc.p(itemSize*designScale/2+worldPoint.x,worldPoint.y+(itemSize+5)*designScale))
end

function DragonBattleJoinViewLua:getData(dict)
	local tbl = dictToLuaTable(dict)
	-- dump(tbl, "DragonBattleJoinViewLua:getData")
	if table.isNilOrEmpty(tbl) then return end
	self.battleInfo = tbl

	if dict:objectForKey("endTime") then
		local endTime = dict:valueForKey("endTime"):doubleValue()
		endTime = endTime/1000
		self.endTime = GlobalData:call("changeTime", endTime)
	end
	if dict:objectForKey("seasonVersion") then
		self.seasonVersion = dict:valueForKey("seasonVersion"):intValue()
	end
	if tbl.awards then
		self.seasonPrizeArr = tbl.awards
	end
	if dict:objectForKey("rewardFlag") then
		self.seasonPrizeReceviced = dict:valueForKey("rewardFlag"):boolValue()
	end
	if dict:objectForKey("myRate") then
		self.mySeasonRage = dict:valueForKey("myRate"):intValue()
	end
	if dict:objectForKey("autoApply") then
		self.m_autoApply = dict:valueForKey("autoApply"):intValue()
	end
	if dict:objectForKey("nextAutoApplyTime") then
		local m_nextAutoApplyTime = dict:valueForKey("nextAutoApplyTime"):doubleValue()
		m_nextAutoApplyTime = m_nextAutoApplyTime/1000
		self.m_nextAutoApplyTime = m_nextAutoApplyTime
	end
	-- ActivityController.getInstance():call("parssDragonData", dict)
	local m_resetCount = 0
	if dict:objectForKey("restCount") then
		m_resetCount = dict:valueForKey("restCount"):intValue()
	end
	self.m_resetCount = m_resetCount

	if dict:objectForKey("champion") then
		self.m_champion = dict:valueForKey("champion"):intValue()
	end
	if dict:objectForKey("championSeason") then
		self.m_championSeason = dict:valueForKey("championSeason"):getCString()
	end
	local employeeCanJoin = AllianceManager:call("getInstance"):call("getEmployeeCanJoin")
	local userEmployeeData = dict:objectForKey("userEmployeeData")
	if userEmployeeData then
		self.userEmployeeData = dictToLuaTable(userEmployeeData)
	end
	local showEmploy = not table.isNilOrEmpty(self.userEmployeeData)
	self.ui.m_btnEmployEnterNode:setVisible(showEmploy)
	local employEnterRedCount = self.dbs11Ctrl:getRedPointCount("db_userEmployee")
	self.ui.m_employEnterRedPotSpr:setVisible(employEnterRedCount>0)
	if tbl.index then --普通场报名阶段,选的时间段 
		self.dbs11Ctrl:setApplyTimeIdx(atoi(tbl.index))
	end 
	if tbl.fightType then 
		self.fightType = tbl.fightType
	end 
	if tbl.groupTurn then
		self.groupTurn = atoi(tbl.groupTurn)
	end

	self.m_rankListEndTime = dict:valueForKey("rankListEndTime"):doubleValue()/1000
	self.m_isS8Apply = dict:valueForKey("rankApplyState"):intValue()
	self.m_isS8DrawNum = dict:valueForKey("sign"):intValue()
	self.m_s8Rank = dict:valueForKey("rank"):intValue()
	
	self:initScheduleIdx()
	self:updateState(0)
	self:updateTime()
end

function DragonBattleJoinViewLua:updateData() 
	self.dbs11Ctrl:reqGetDragonBattleInfo()
end

function DragonBattleJoinViewLua:resetUI() 
    self.ui.m_infoBtn:setVisible(false)
	self.ui.m_joinBtn:setVisible(false)
	self.ui.m_signBtn:setVisible(false)
    self.ui.m_nodeS8:setVisible(false)
	self.ui.m_btnSelectTime:setVisible(false)
    self.ui.m_nodeAutoSign:setVisible(false)
	self.ui.m_btnGetPrize:setVisible(false)
	self.ui.m_redPotSprdzt:setVisible(false)
	self.ui.m_pVSNode:setVisible(false)
	self.ui.m_championNodept:setVisible(false)
	self.ui.m_nodeTime:setVisible(false)

	-- bottombtns
	local childTable = self.ui.m_bottomNode:getChildren()
    for i = 1,#childTable do
		childTable[i]:setVisible(false)
	end
end

function DragonBattleJoinViewLua:updateState(_time) 
	if self.curUIShowParams or self.ui.m_dataNode:isVisible() or self.ui.m_warmNode:isVisible()  then
		return
	end
    self:resetUI()

	local serverType = GlobalData:call("shared"):getProperty("serverType")
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	local dragonTeamApplyState = ActivityController.getInstance():getProperty("dragonTeamApplyState")
	local left = 0
	local uiShowParams = {}
	local bottomShowBtnNames = {}
	self.dragonBattleState = dragonBattleState
	self.dragonTeamApplyState = dragonBattleState
	self.uiShowParams = uiShowParams
	self.curStateKey = string.format("%d_%d", dragonBattleState, dragonTeamApplyState)
	local myAllianceStr = self:getMyAllianceStr()
	self.battleInfo = self.dbs11Ctrl:getBattleInfo()

	local redPotKeyStr = "m_s11RedPotSpr_"..dragonBattleState
	local redPotCount = self.dbs11Ctrl:getRedPointCount(redPotKeyStr)
	local wa_switch_k4 = ActivityController.getInstance():getProperty("wa_switch_k4")
	if not ActivityController:call("getInstance"):call("checkServerInOpenList", wa_switch_k4) then
		uiShowParams.s11Tip = getLang("140193")--140193=活动即将开启，敬请期待！
		self:refreshUI(uiShowParams)
		return
	end
    if (ActivityController.getInstance():getProperty("bye") == 1 
        and dragonBattleState >= DragonBattleState.prepare
        and not self:isS8State()
        and dragonTeamApplyState == 1) then
		uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_manageBtnNode","m_historyBtnNode","m_championNodept"}
		uiShowParams.preRewardLayerShow = true
		uiShowParams.grayBtnTitle = getLang("52525596")-- 140137=本次比赛轮空，恭喜您的联盟可直接获胜，下一轮请继续加油
		uiShowParams.descStr1 = myAllianceStr
		if self.scheduleStateIdx >= DragonBattleScheduleState.champion_area then
			table.append(uiShowParams.bottomShowBtnNames, {"m_shopNode", "m_guessNode"}) 
		end
		self:refreshUI(uiShowParams)
        return 
	end
	if (dragonBattleState>=DragonBattleState.prepare
		and dragonBattleState<DragonBattleState.season_over
		and dragonTeamApplyState==0) then
		uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_manageBtnNode","m_historyBtnNode","m_championNodept"}
		-- uiShowParams.m_nodeTime = ActivityController.getInstance():getProperty("nextApplyBeginTime") --140144={0}后下一轮报名开始
		uiShowParams.preRewardLayerShow = true
		uiShowParams.grayBtnTitle = getLang("52525595")-- 140138=本轮报名已经结束\n您的联盟尚未报名，错过了本次机会，下次请及时报名，角逐最强联盟
		uiShowParams.descStr1 = myAllianceStr
		if self.scheduleStateIdx >= DragonBattleScheduleState.champion_area then
			table.append(uiShowParams.bottomShowBtnNames, {"m_shopNode", "m_guessNode"}) 
		end
		self:refreshUI(uiShowParams)
		return
    end

	if (dragonBattleState==DragonBattleState.apply ) then --dragonTeamApplyState:报名0/匹配1
		self.ui.m_signBtn:setVisible(true)
		local signRedCount = self.dbs11Ctrl:getRedPointCount(redPotKeyStr)
		self.ui.m_signRedPotSpr:setVisible(signRedCount>0)
		local signBtnTitle = (self.dbs11Ctrl:getApplyTimeIdx() >= 0) and getLang("52525585") or getLang("52525584")
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_signBtn, signBtnTitle)
		uiShowParams.descStr1 = myAllianceStr
		uiShowParams.descStr2 = getLang("52525582")-- 52525582=报名截止倒计时
		
		-- 立即报名/ 对战/管理/排名/冠军场
		uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_manageBtnNode","m_historyBtnNode","m_championNodept"}
		uiShowParams.preRewardLayerShow = true
		if dragonTeamApplyState==0 then--报名
			local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
			if CCCommonUtilsForLua:isFunOpenByKey("wa_auto_sign") and cross == -1 then
				self.ui.m_nodeAutoSign:setVisible(true)
				self.ui.m_lblAutoSignDes:setString(getLang("9201102"))
				local left = self.m_nextAutoApplyTime - getTimeStamp()
				self.ui.m_lblAutoSignCd:setVisible(left > 0)
				if left > 0 then
					self.ui.m_lblAutoSignCd:setString(getLang("105459",CC_SECTOA(left)))
				end
				self.ui.m_sprAutoSignYes:setVisible(self.m_autoApply == 1)
			end			
		end
	elseif (dragonBattleState==DragonBattleState.prepare and dragonTeamApplyState==1) then --战场开启倒计时
		if self:isEliminationOrPromotion() then
			self:showAwardType(uiShowParams)
		else
			if self.m_champion == 0 then
				uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_manageBtnNode","m_historyBtnNode","m_championNodept"}
			else -- 小组赛不显示普通场排名
				uiShowParams.bottomShowBtnNames = {"m_championFenzuNode","m_fightListNode","m_manageBtnNode","m_groupStageRankNode","m_recordBtnNode"}
			end
			if self.battleInfo then
				local params = {ownTeam=self.battleInfo.team, enemyTeam=self.battleInfo.enemy}
				if self.m_champion == 1 then
					local groupStr = self:getGroupStr(self.battleInfo.group, true)
					params.vsRichDesc = groupStr
				end
				self:setVsNode(params)
			end
		end
	elseif (dragonBattleState==DragonBattleState.fight and dragonTeamApplyState==1) then -- 战场剩余时间 进入战场
		self.ui.m_joinBtn:setVisible(true)
		if self.m_champion == 0 then
			uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_manageBtnNode","m_historyBtnNode","m_championNodept"}
		else -- 小组赛不显示普通场排名
			uiShowParams.bottomShowBtnNames = {"m_championFenzuNode","m_fightListNode","m_manageBtnNode","m_groupStageRankNode","m_recordBtnNode"}
		end
		if self.battleInfo then
			local params = {ownTeam=self.battleInfo.team, enemyTeam=self.battleInfo.enemy}
			if self.m_champion == 1 then
				local groupStr = self:getGroupStr(self.battleInfo.group, true)
				params.vsRichDesc = groupStr
			end
			self:setVsNode(params)
		end
		if serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_joinBtn, getLang("140061"))
		else
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_joinBtn, getLang("140013"))
		end
		-- local dbFightEndTime = GlobalData:call("shared"):getProperty("dbFightEndTime")
		-- left = dbFightEndTime - getWorldTime()
		-- if left>0 then
			-- self.ui.m_vsTimeDescNode:setVisible(true)
			-- self.ui.m_vsTime:setString(CC_SECTOA(left))--getLang("140060",CC_SECTOA(left)
			-- self.ui.m_vsTimeDesc:setString()--战场剩余时间
		-- end
	elseif (dragonBattleState==DragonBattleState.season_over) then--140225 本赛季已结束 
		uiShowParams.descStr1 = self.myAllianceStr
		uiShowParams.descStr2 =  getLang("52525656")
		uiShowParams.m_nodeTime = self.endTime --140228
		uiShowParams.preRewardLayerShow = true
		if self.m_champion == 0 then
			uiShowParams.bottomShowBtnNames = {"m_ruleNode"}
		else
			uiShowParams.bottomShowBtnNames = {"m_ruleNode", "m_playerRankNode"}
		end
		self.ruleInfoDId = "52525655"
    elseif (dragonBattleState==DragonBattleState.season_award) then -- 140232=常规赛奖励
		uiShowParams.descStr1 = self.myAllianceStr
		uiShowParams.preRewardLayerShow = true
		uiShowParams.rType = 2
		if self.m_champion == 0 then
			uiShowParams.bottomShowBtnNames = {"m_ruleNode"}
		else
			uiShowParams.bottomShowBtnNames = {"m_ruleNode", "m_playerRankNode"}
		end
		self.ruleInfoDId = "52525655"
		uiShowParams.m_btnGetPrize = true
		if #self.seasonPrizeArr > 0 then
			-- self.ui.m_btnRecord:setVisible(true)
            self.ui.m_btnGetPrize:setEnabled(not self.seasonPrizeReceviced)
            if self.seasonPrizeReceviced then
				CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetPrize, getLang("140238"))
			else
				CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetPrize, getLang("140234"))
                local left = self.endTime - getWorldTime()
                if left>0 then
					uiShowParams.descStr2 =  getLang("52525657")
					uiShowParams.m_nodeTime = self.endTime 
				else
					uiShowParams.descStr2 =  getLang("140250")
					self.ui.m_btnGetPrize:setEnabled(false)
                end
            end
            -- local strParticipation = tostring(self.mySeasonRage).."%"
            -- self.ui.m_spParticipation:setString(getLang("140235", strParticipation))
        end
    elseif (dragonBattleState==DragonBattleState.season_sleep) then --新赛季即将开启
		uiShowParams.descStr1 = self.myAllianceStr
		if self.endTime == 0 then
			uiShowParams.descStr2 =  getLang("52525659")
		else
			uiShowParams.descStr2 =  getLang("52525658")
			uiShowParams.m_nodeTime = self.endTime --140228
		end
		uiShowParams.preRewardLayerShow = true
		uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_manageBtnNode","m_historyBtnNode","m_championNodept"}
		self.ruleInfoDId = "52525655"
    elseif (dragonBattleState==DragonBattleState.rank_apply or dragonBattleState==DragonBattleState.rank_cal) then
		if self.m_champion == 0 then
			uiShowParams.bottomShowBtnNames = {"m_ruleNode"}
		else
			uiShowParams.bottomShowBtnNames = {"m_ruleNode", "m_playerRankNode"}
		end
		self.ruleInfoDId = "10200543"
		uiShowParams.preRewardLayerShow = true
		-- 52525537=巨龙榜第{0}名
		uiShowParams.descStr1 = myAllianceStr
		local apply = (dragonBattleState==DragonBattleState.rank_apply and self.m_isS8Apply == 0)
		local rankRedCount = self.dbs11Ctrl:getRedPointCount("m_s11RedPotSpr_dbRank")
		local s8Str = (apply and self.dbs8Ctrl:operationAuthority()) and getLang("52525530") or getLang("52525531")
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnS8Fun, s8Str)
		local showS8Btn = self.scheduleSelectedIdx == DragonBattleScheduleState.dragon_rank
		self.ui.m_nodeS8:setVisible(showS8Btn)
		self.ui.m_s8RedPotSpr:setVisible(rankRedCount>0)
        left = self.m_rankListEndTime - getWorldTime()
        if left>0 then
			local rankDesc = self.m_champion == 0 and getLang("52665946") or getLang("52525666")
			uiShowParams.descStr2 = (dragonBattleState==DragonBattleState.rank_apply) and getLang("52525529") or rankDesc
		end
		uiShowParams.m_nodeTime = self.m_rankListEndTime
    elseif dragonBattleState==DragonBattleState.champion_choose_group  then
		uiShowParams.bottomShowBtnNames = {}
		uiShowParams.preRewardLayerShow = true
		local groupNum = atoi(self.battleInfo.group)
		local s8BtnStr = groupNum==0 and getLang("52525546") or getLang("52525547") -- 52525546=选择分组  52525547=查看分组
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnS8Fun, s8BtnStr)	
		self.ui.m_nodeS8:setVisible(true)
		self.ui.m_s8RedPotSpr:setVisible(groupNum==0 and redPotCount>0)
		uiShowParams.richStr = self:getGroupStr(self.battleInfo.group,true)
		uiShowParams.m_nodeTime = self.m_rankListEndTime 
		if self.m_rankListEndTime - getWorldTime() >0 then
			uiShowParams.descStr2 = getLang("52525544")-- 52525544=选择分组截止倒计时
		end
		-- left = self.m_rankListEndTime - getWorldTime()
		-- if left>0 then
			-- 10200397={0}强小组分组选择倒计时:{1} -- champion_choose_group
			-- 10200398={0}强小组赛分组 self.m_s8JoinNum

            -- 10200538={0}强小组赛结束倒计时：{1} -- champion_group_end
			-- 10200408={0}后晋级联盟开始抽签
		-- end
	elseif dragonBattleState==DragonBattleState.champion_group_end then
		uiShowParams.preRewardLayerShow = true
		uiShowParams.descStr2 = getLang("52525629")
		if self.m_champion == 0 then
			uiShowParams.descStr1 = self.myAllianceStr
			uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_manageBtnNode","m_historyBtnNode","m_championNodept"}
		else -- 小组赛不显示普通场排名
			uiShowParams.richStr = self:getGroupStr(self.battleInfo.group, true)
			uiShowParams.bottomShowBtnNames = {"m_championFenzuNode","m_fightListNode","m_manageBtnNode","m_groupStageRankNode"}
		end
    elseif (dragonBattleState==DragonBattleState.champion_draw) then --抽签阶段
		if self.m_champion == 0 then
			uiShowParams.bottomShowBtnNames = {"m_fightListNode", "m_championNodedzt"}
		else
			uiShowParams.bottomShowBtnNames = {"m_fightListNode", "m_playerRankNode", "m_championNodedzt"}
			if table.isNilOrEmpty(self.userEmployeeData) then
				table.append(uiShowParams.bottomShowBtnNames, {"m_recordBtnNode"}) 
			end
		end
		uiShowParams.descStr2 = getLang("52525601")
        if self.m_isS8DrawNum > 0 then --已抽签
			uiShowParams.richStr = self:getDrawStr(self.m_isS8DrawNum, true)
			uiShowParams.m_nodeTime = self.m_rankListEndTime -- 抽签结束时间
		else --未抽签
            if self.m_s8Rank > 0 then--被淘汰
				uiShowParams.descStr1 = getLang("52525640")
				uiShowParams.descStr2 = self:getRankStr("52525641", CC_ITOA(self.m_s8Rank))
			else
				uiShowParams.richStr = self:getDrawStr(self.m_isS8DrawNum, true)
				uiShowParams.m_nodeTime = self.m_rankListEndTime -- 抽签结束时间
				self.ui.m_nodeS8:setVisible(true)
				self.ui.m_s8RedPotSpr:setVisible(redPotCount>0)
				CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnS8Fun, getLang("10200406"))
				self.ui.m_redPotSprdzt:setVisible(redPotCount>0)
            end
        end
		uiShowParams.preRewardLayerShow = true
    elseif (dragonBattleState==DragonBattleState.champion_area or dragonBattleState==DragonBattleState.champion_final) then
		uiShowParams.bottomShowBtnNames = {"m_fightListNode", "m_manageBtnNode", "m_championNodedzt"}
        local str = ""
        if self.m_s8Rank > 2 then --被淘汰 
			if self.m_champion == 0 then
				uiShowParams.bottomShowBtnNames = {"m_fightListNode", "m_championNodedzt;460"}
			else
				uiShowParams.bottomShowBtnNames = {"m_fightListNode", "m_playerRankNode", "m_championNodedzt"}
			end
			uiShowParams.descStr1 = getLang("52525640")
			uiShowParams.descStr2 = self:getRankStr("52525641", CC_ITOA(self.m_s8Rank))
			uiShowParams.preRewardLayerShow = true
        else -- 10200385=对决序号：{0}
			local richStr = self:getDrawStr(self.m_isS8DrawNum, true) 
			if self.battleInfo then
				local innerState = atoi(self.battleInfo.innerstate)
				-- local alive = atoi(self.battleInfo.alive)
				local isFinalFinish = self.battleInfo.finalFinish == "1"--self.m_s8Rank ~= 0 --finalFinish:int 1结束 0未结束
				local battleTime = (dragonBattleState==DragonBattleState.champion_final) and self.battleInfo.finalFightTime or self.battleInfo.battleTime
				battleTime = atoi(battleTime)+2 or 0 
				local timeLeft = 0
				local now = WorldController:call("getInstance"):call("getTime")
				local ownTeam = self.battleInfo.team
				local enemyTeam = self.battleInfo.enemy
				local params = {ownTeam=ownTeam, enemyTeam=enemyTeam, winTeamId=self.battleInfo.winTeamId,winCampId=self.battleInfo.winCampId, vsRichDesc = richStr}
				if self.m_champion == 1 and dragonBattleState==DragonBattleState.champion_final and self.battleInfo.team then
					local ownTeamIdx = self.dbs11Ctrl:getOwnTeamIdx(self.battleInfo)
					local eIdx = ownTeamIdx == 1 and 2 or 1
					ownTeam = self.battleInfo.team[ownTeamIdx]
					enemyTeam = self.battleInfo.team[eIdx]
					
                 	params = {ownTeam=ownTeam, enemyTeam=enemyTeam, winTeamId=self.battleInfo.winTeamId,winCampId=self.battleInfo.winCampId, vsRichDesc = richStr, isChampionFinal=true, isFinalFinish=isFinalFinish}
				end
				if innerState == 8 then
					if dragonBattleState==DragonBattleState.champion_area then
						--非决赛 可选时间截止
						local chooseTime = self.battleInfo.chooseTime or ""
						local selectTimeBtnTitle = string.isNilOrEmpty(chooseTime) and getLang("52525610") or getLang("52525611")
						CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSelectTime, selectTimeBtnTitle)
						local selectTimeRedCount = self.dbs11Ctrl:getRedPointCountByState(dragonBattleState, innerState)
						self.ui.m_selectTimeRedPotSpr:setVisible(selectTimeRedCount>0)
						self.ui.m_btnSelectTime:setVisible(true)
						local selectEndTime = tonumber(self.battleInfo.endTime) or 0
						
						local timeLeft = selectEndTime - now > 0 and selectEndTime - now or 0
						self.ui.m_vsTimeDescNode:setVisible(timeLeft > 0)
						if timeLeft > 0 then
							self.ui.m_vsTime:setString(CC_SECTOA(timeLeft/1000))
							self.ui.m_vsTimeDesc:setString(getLang("52525609"))-- 52525609=选择时间截止倒计时
						end
					else
						timeLeft = battleTime - now > 0 and battleTime - now or 0 
						self.ui.m_vsTimeDescNode:setVisible(timeLeft > 0)
					end
				elseif innerState == 9 then
					timeLeft = battleTime - now > 0 and battleTime - now or 0 
					self.ui.m_vsTimeDescNode:setVisible(timeLeft > 0)
					if (timeLeft==0) then
						if self.refreshFlag ~= dragonBattleState then
							self.dbs11Ctrl:reqGetDragonBattleInfo()
						end
						self.refreshFlag = dragonBattleState
					end
				elseif innerState == 10 then
					CCCommonUtilsForLua:setButtonTitle(self.ui.m_joinBtn, getLang("140013"))--140013=进入战场
					local teamCanJoin = self.dbs11Ctrl:getOwnTeamIdx(self.battleInfo) ~= -1
					local showJoin = (dragonBattleState==DragonBattleState.champion_final) and teamCanJoin or true
					self.ui.m_joinBtn:setVisible(showJoin)
					local joinRedCount = self.dbs11Ctrl:getRedPointCountByState(dragonBattleState, innerState)
					self.ui.m_joinRedPotSpr:setVisible(joinRedCount>0)
				elseif innerState >= 11 and innerState <= 14 and (table.isNilOrEmpty(ownTeam) == false and table.isNilOrEmpty(enemyTeam) == false) then
					uiShowParams.grayBtnTitle = isFinalFinish and getLang("52525346") or getLang("52525448")
				end

				if timeLeft > 0 then
					local timeStr = CC_SECTOA(timeLeft/1000)
					local timeDescStr = getLang("52525561")--进场倒计时
					local waitEndTime = tonumber(self.battleInfo.waitEndTime) or 0
					if dragonBattleState==DragonBattleState.champion_final and waitEndTime > 0 then
						waitEndTime = waitEndTime - now > 0 and waitEndTime - now or 0 
						if waitEndTime > 0 then
							timeStr = CC_SECTOA(waitEndTime/1000)
							timeDescStr = getLang("52525670")--选时间截止倒计时
						end
					end
					self.ui.m_vsTime:setString(timeStr)
					self.ui.m_vsTimeDesc:setString(timeDescStr)
				end	

				self:setVsNode(params)
			end
		end
		if self.m_champion == 1 and table.isNilOrEmpty(self.userEmployeeData) then
			table.append(uiShowParams.bottomShowBtnNames, {"m_recordBtnNode"}) 
		end
    elseif dragonBattleState==DragonBattleState.hour_apply then  -- 小组赛选时间
		if self:isEliminationOrPromotion() then
			self:showAwardType(uiShowParams)
		else
			if self.m_champion == 0 then
				uiShowParams.bottomShowBtnNames = {"m_fightListNode", "m_championFenzuNode"}
			else
				uiShowParams.bottomShowBtnNames = {"m_championFenzuNode","m_fightListNode", "m_playerRankNode","m_groupStageRankNode","m_recordBtnNode"}
			end
			local str = ""
			if self.m_s8Rank > 2 then --被淘汰 
				if self.m_champion == 0 then
					uiShowParams.bottomShowBtnNames = {"m_fightListNode", "m_championNodedzt"}
				else
					uiShowParams.bottomShowBtnNames = {"m_fightListNode", "m_playerRankNode", "m_championNodedzt"}
				end
				uiShowParams.descStr1 = getLang("52525640")
				uiShowParams.descStr2 = self:getRankStr("52525641", CC_ITOA(self.m_s8Rank))
				uiShowParams.preRewardLayerShow = true
			else
				local richStr = self:getGroupStr(self.battleInfo.group, true)
				if self.battleInfo then
					local innerState = atoi(self.battleInfo.innerstate)
					local isFinalFinish = self.battleInfo.finalFinish == "1"--self.m_s8Rank ~= 0 --finalFinish:int 1结束 0未结束
					local battleTime = (dragonBattleState==DragonBattleState.champion_final) and self.battleInfo.finalFightTime or self.battleInfo.battleTime
					battleTime = atoi(battleTime)+2 or 0 
					local timeLeft = 0
					local now = WorldController:call("getInstance"):call("getTime")
					local ownTeam = self.battleInfo.team
					local enemyTeam = self.battleInfo.enemy
					local params = {ownTeam=ownTeam, enemyTeam=enemyTeam, winTeamId=self.battleInfo.winTeamId,winCampId=self.battleInfo.winCampId, vsRichDesc = richStr}
					if self.m_champion == 1 and dragonBattleState==DragonBattleState.champion_final and self.battleInfo.team then
						local ownTeamIdx = self.dbs11Ctrl:getOwnTeamIdx(self.battleInfo)
						local eIdx = ownTeamIdx == 1 and 2 or 1
						ownTeam = self.battleInfo.team[ownTeamIdx]
						enemyTeam = self.battleInfo.team[eIdx]
						
						 params = {ownTeam=ownTeam, enemyTeam=enemyTeam, winTeamId=self.battleInfo.winTeamId,winCampId=self.battleInfo.winCampId, vsRichDesc = richStr, isChampionFinal=true, isFinalFinish=isFinalFinish}
					end
					
					--非决赛 可选时间截止
					local chooseTime = self.battleInfo.chooseTime or ""
					local selectTimeBtnTitle = string.isNilOrEmpty(chooseTime) and getLang("52525610") or getLang("52525611")
					CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSelectTime, selectTimeBtnTitle)
					local selectTimeRedCount = self.dbs11Ctrl:getRedPointCount(redPotKeyStr)
					self.ui.m_selectTimeRedPotSpr:setVisible(selectTimeRedCount>0)
					self.ui.m_btnSelectTime:setVisible(true)
					local selectEndTime = tonumber(self.battleInfo.endTime) or 0
					
					local timeLeft = selectEndTime - now > 0 and selectEndTime - now or 0
					self.ui.m_vsTimeDescNode:setVisible(timeLeft > 0)
					if timeLeft > 0 then
						self.ui.m_vsTime:setString(CC_SECTOA(timeLeft/1000))
						self.ui.m_vsTimeDesc:setString(getLang("52525609"))-- 52525609=选择时间截止倒计时
					end
					self:setVsNode(params)
				end
			end
		end
	elseif dragonBattleState==DragonBattleState.award then -- 小组赛空闲
		self:showAwardType(uiShowParams)
	else
        if (dragonBattleState>=DragonBattleState.updateRank and not self:isS8State()) then
			if self:isEliminationOrPromotion() then
				self:showAwardType(uiShowParams)
			else
				uiShowParams.grayBtnTitle = getLang("52525448")--52525448=本轮已结束--140143=本轮战役已结束，本场奖励将通过邮件次日发放。
				if self.m_champion == 0 then
					uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_manageBtnNode","m_historyBtnNode","m_championNodept"}
				else -- 小组赛不显示普通场排名
					uiShowParams.bottomShowBtnNames = {"m_championFenzuNode","m_fightListNode","m_manageBtnNode","m_groupStageRankNode", "m_recordBtnNode"}
				end
				if self.battleInfo then
					local params = {ownTeam=self.battleInfo.team, enemyTeam=self.battleInfo.enemy, winTeamId=self.battleInfo.winTeamId,winCampId=self.battleInfo.winCampId}
					if self.m_champion == 1 then
						local groupStr = self:getGroupStr(self.battleInfo.group, true)
						params.vsRichDesc = groupStr
					end
					self:setVsNode(params)
				end
				-- left = ActivityController.getInstance():getProperty("nextApplyBeginTime") - getWorldTime()
				-- if left>0 then
				-- 	uiShowParams.descStr2 = getLang("140144",CC_SECTOA(left))-- 140144={0}后下一轮报名开始
				-- end
				-- self.countEndTime = ActivityController.getInstance():getProperty("nextApplyBeginTime")
			end
		elseif self:isEliminationOrPromotion() then
			self:showAwardType(uiShowParams)
        end
	end

	--如果没有踢出去，可以主动出去
    if (dragonBattleState>DragonBattleState.fight
      and not self:isS8State()
      and dragonTeamApplyState==1
      and (serverType==ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR)) then
       self.ui.m_joinBtn:setVisible(true)
	   CCCommonUtilsForLua:setButtonTitle(self.ui.m_joinBtn, getLang("140061"))--140061=离开战场
	end

	local fightBeginTime = ActivityController.getInstance():getProperty("fightBeginTime") + 2
	left = fightBeginTime - getWorldTime()
    if fightBeginTime >= 0 and not self:isS8State() and dragonBattleState ~= DragonBattleState.hour_apply then
		self.ui.m_vsTimeDescNode:setVisible(left>0)
		if left>=0 then
			self.ui.m_vsTime:setString(CC_SECTOA(left))--_lang_1("140003",CC_SECTOA(left))--{0}后战场开启
			self.ui.m_vsTimeDesc:setString(getLang("52525561"))--进场倒计时

			if (left==0) then
				if self.refreshFlag ~= dragonBattleState then
					self.dbs11Ctrl:reqGetDragonBattleInfo()
				end
				self.refreshFlag = dragonBattleState
				self.keepWaitEnter = true
			end
		end
		if dragonBattleState==DragonBattleState.prepare and dragonTeamApplyState==1 then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_joinBtn, getLang("140013"))--140013=进入战场
			self.ui.m_joinBtn:setVisible(left<=0)
		end
    end

	if (dragonBattleState==DragonBattleState.prepare or dragonBattleState==DragonBattleState.fight) and dragonTeamApplyState==1 then 
		local joinRedCount = self.dbs11Ctrl:getRedPointCount("m_s11RedPotSpr_dbJoin")
		self.ui.m_joinRedPotSpr:setVisible(joinRedCount>0)
	end
	
    left = ActivityController.getInstance():getProperty("applyEndTime") - getWorldTime()
    if (left>=0
        and ActivityController.getInstance():getProperty("applyEndTime") >0
        and dragonBattleState==DragonBattleState.apply) then
		uiShowParams.m_nodeTime = ActivityController.getInstance():getProperty("applyEndTime") -- 140004={0}后报名截止
	end

    -- left = ActivityController.getInstance():getProperty("enterFightCdEndTime") - getWorldTime()
    -- if(left>0 and dragonBattleState==DragonBattleState.fight and dragonTeamApplyState==1 and (serverType ~= ServerType.SERVER_DRAGON_BATTLE or serverType ~= ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR)) then
    --     self.ui.m_endTime:setString(_lang_1("140173",CC_SECTOA(left)))--140173=再次进入剩余时间：{0}
    --     self.ui.m_endTime:setVisible(true)
    --     self.ui.m_endTime:setColor(cc.c3b(255, 0, 0))
	-- end
	if (self.scheduleStateIdx == DragonBattleScheduleState.champion_area or self.scheduleStateIdx == DragonBattleScheduleState.champion_final) and (dragonBattleState~=DragonBattleState.season_sleep or dragonBattleState~=DragonBattleState.season_over) then
		if dragonBattleState==DragonBattleState.champion_draw and (self.m_isS8DrawNum <= 0 and self.m_s8Rank > 0) then--被淘汰
			table.append(uiShowParams.bottomShowBtnNames, {"m_shopNode;360", "m_guessNode;260"}) 
		elseif (dragonBattleState==DragonBattleState.champion_area or dragonBattleState==DragonBattleState.champion_final) and self.m_s8Rank > 0 then
			table.append(uiShowParams.bottomShowBtnNames, {"m_shopNode;360", "m_guessNode;260"}) 
		else
			table.append(uiShowParams.bottomShowBtnNames, {"m_shopNode", "m_guessNode"}) 
		end
	end
	self:refreshUI(uiShowParams)
end

function DragonBattleJoinViewLua:isEliminationOrPromotion()
	if self.battleInfo and (self.battleInfo.isBePromoted == "1" or self.battleInfo.isGroupLose == "1") then
		return true
	end
	return false
end

function DragonBattleJoinViewLua:showAwardType(uiShowParams)
	if self.m_champion == 0 then
		uiShowParams.bottomShowBtnNames = {"m_fightListNode", "m_championFenzuNode"}
	else
		uiShowParams.bottomShowBtnNames = {"m_championFenzuNode","m_fightListNode","m_playerRankNode","m_groupStageRankNode","m_recordBtnNode"}
	end
	if self.battleInfo and self.battleInfo.dragonBattleRank then
		uiShowParams.descStr2 = self:getRankStr("52525537", self.battleInfo.dragonBattleRank)
	end

	if self.battleInfo and self.battleInfo.isAdditional then
		if self.battleInfo.isAdditional == "1" then
			uiShowParams.descStr1 = getLang("52665916")
		else
			uiShowParams.descStr1 = getLang("52665915")
		end

		if self.battleInfo.isBePromoted == "1" then
			uiShowParams.descStr1 = getLang("52665950")
		end
		if self.battleInfo.isGroupLose == "1" then
			uiShowParams.descStr1 = getLang("52525640")
		end

		if self.battleInfo.groupRank then
			uiShowParams.descStr2 = getLang("52665953", self.battleInfo.groupRank)
		end
	end

	if self.m_champion == 0 then
		uiShowParams.descStr1 = self:getMyAllianceStr()
	end

	uiShowParams.preRewardLayerShow = true
end

-- 报名
function DragonBattleJoinViewLua:onClickSign(pSender, event)
	local checkCanEnter,minDays = self.dbs8Ctrl:checkEnterMinDays()
	if not checkCanEnter then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52139115", minDays))
		return
	end
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	local dragonTeamApplyState = ActivityController.getInstance():getProperty("dragonTeamApplyState")
	
	if (dragonBattleState == DragonBattleState.apply) then --报名0/匹配1
		self:updateRedPoint(self.ui.m_signRedPotSpr,"m_s11RedPotSpr_"..dragonBattleState, 0, 1)

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		if playerInfo:call("isInAlliance") then
			local allianceInfo = playerInfo:getProperty("allianceInfo")
			local rank = allianceInfo:getProperty("rank")
			if rank < 4 and self.dbs11Ctrl:getApplyTimeIdx() < 0 then
				YesNoDialogExp(nil, getLang("140106"), nil, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
				return
			else
				-- local dict = CCDictionary:create()
				-- dict:setObject(CCString:create("DragonBattleWarListView"), "name") 
				-- LuaController:call("openPopViewInLua", dict)
				local view = Drequire("game.dragonBattle.DragonBattleWarListView"):create(false, 0)
				PopupViewController:addPopupInView(view)
			end
		else
			YesNoDialogExp(nil, getLang("52525650"), nil, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
			return
		end
	end
end

function DragonBattleJoinViewLua:onClickJoin(pSender, event)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	local dragonTeamApplyState = ActivityController.getInstance():getProperty("dragonTeamApplyState")
	local redPotKeyStr = "m_s11RedPotSpr_"..dragonBattleState

    if (dragonBattleState >= DragonBattleState.prepare
       and not self:isS8State()
       and dragonTeamApplyState == 1
       and (serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR)) then
		self:updateRedPoint(self.ui.m_joinRedPotSpr, "m_s11RedPotSpr_dbJoin", 0, 1)
        if dragonBattleState == DragonBattleState.fight then
			local function fun(  )
				self:leavelDragon()
			end
			YesNoDialogExp(nil, getLang("140157"), fun, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
		else
            self:leavelDragon()
        end
        return 
    elseif (dragonBattleState >= DragonBattleState.prepare and not self:isS8State() and dragonTeamApplyState == 1) then
		self:updateRedPoint(self.ui.m_joinRedPotSpr, "m_s11RedPotSpr_dbJoin", 0, 1)

		if ActivityController.getInstance():getProperty("canFight")==1 or self.keepWaitEnter then
			local totalDead = ArmyController:call("getTotalDead")
			local queueNum = QueueController:call("getQueueNumByType", QueueType.TYPE_HOSPITAL) 
            if ((serverType ~= ServerType.SERVER_DRAGON_BATTLE or serverType ~= ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR) and (totalDead > 0 or queueNum > 0)) then --恢复伤兵提示
				local function callback() self:healSoldier() end
				YesNoDialogExp(nil, getLang("140146"), callback, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true, okBtnName=getLang("138113")})
                return
			end
            local left = ActivityController.getInstance():getProperty("enterFightCdEndTime") - getWorldTime()
            if left > 0 then
                local minute = left/60 
                minute = math.max(minute, 1) 
				local str = getLang("140169",  math.ceil(CC_ITOA(minute)))
				YesNoDialogExp(nil, str, nil, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
                return
            end
            local resName = "dragon_map"
            if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
                resName = "territorialwar_face"--DynamicResource_DragonTerritorialWar--marktodo
			end
			
            if DynamicResourceController2:call("checkDynamicResource", resName) == true then
				self.dbs11Ctrl:reqDragonBattleEnter()
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("140218"))
            end
        else
			--您暂未获得进入资格，盟主和R4可在出战管理中设定资格
			YesNoDialogExp(nil, getLang("140121"), nil, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
		end
	elseif (dragonBattleState==DragonBattleState.champion_area or dragonBattleState==DragonBattleState.champion_final) then
		local innerState = atoi(self.battleInfo.innerstate)
		self:updateRedPoint(self.ui.m_joinRedPotSpr, nil, 0, 1, dragonBattleState, innerState)

		if ActivityController.getInstance():getProperty("canFight") == 0 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("5200032"))
			return
		end
	
		--伤兵
		local totalDead = ArmyController:call("getTotalDead")
		local queueNum = QueueController:call("getQueueNumByType", QueueType.TYPE_HOSPITAL) 
		if ((serverType ~= ServerType.SERVER_DRAGON_BATTLE or serverType ~= ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR) and (totalDead > 0 or queueNum > 0)) then --恢复伤兵提示
			local function callback() self:healSoldier() end
			local callfunc = cc.CallFunc:create(callback)
			YesNoDialogExp(nil, getLang("140146"), callback, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true, okBtnName=getLang("138113")})
			return
		end
		self.dbs8Ctrl:enterDragonBattle(nil, false)
	end
end

function DragonBattleJoinViewLua:leavelDragon()
	self.dbs11Ctrl:reqDragonBattleLeave()
end

--必须修复伤兵才能进
function DragonBattleJoinViewLua:healSoldier( )
	local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HOSPITAL)
	if buildId <= 0 then return end

	if QueueController:call("getQueueNumByType", QueueType.TYPE_HOSPITAL) > 0 then
		local buildType = math.floor(buildId / 1000)
		local qid = 0
		local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", buildType)
		if qType ~= -1 then
			qid = QueueController:call("getMinTimeQidByType", qType)
		end

		local qInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
		local qInfo = qInfos[qid]
		if qInfo then
			local lastTime = qInfo:getProperty("finishTime") - qInfo:getProperty("startTime")
			local costGold = CCCommonUtilsForLua:call("getGoldByTime", lastTime)

			if PopupViewController:call("getCanPopPushView") then
				local function callback() self:onCostGoldBack(qid, costGold) end
				YesNoDialogExp(nil, getLang("140147"), callback, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
			else
				if costGold > 0 then
					local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
					local gold = playerInfo:getProperty("gold")
					if gold < costGold then
						YesNoDialog:call("gotoPayTips")
						return
					end
				end
				
				QueueController:call("startCCDQueue", qid, "", false, costGold "", 1)
			end

			return
		end
	else
		local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
		PopupViewController:call("removeAllPopupView")
		
		local dict = CCDictionary:create()
		dict:setObject(buildInfo, "buildInfo")
		dict:setObject(CCString:create("BuildingHospitalPopUpView"), "name")
		LuaController:call("openPopViewInLua", dict) 
	end	
end

function DragonBattleJoinViewLua:onCostGoldBack(qid, costGold)
    if costGold > 0 then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local gold = playerInfo:getProperty("gold")
		if gold < costGold then
			YesNoDialog:call("gotoPayTips")
			return
		end
    end
	QueueController:call("startCCDQueue", qid, "", false, costGold, "", 1)
end

-- 对战信息/联盟信息
function DragonBattleJoinViewLua:onClickInfo(pSender, event)
	local view = nil
	local tag = pSender:getTag()
	if tag and tag > 0 then
		local teamData = tag == 1 and self.vsOwnTeam or self.vsEnemyTeam
		if table.isNilOrEmpty(teamData) then 
			return 
		end
		local params = {infoType=2,champion=self.m_champion,allianceInfo=teamData}
		view = Drequire("game.dragonBattle.S11.DragonBattleS11AgainstInfoView"):create(params)
	else
		view = Drequire("game.dragonBattle.S8.AgainstInfoLuaView"):create()-- 对战信息
	end
	if view then 
		PopupViewController:addPopupView(view)
	end
end

-- 普通场排名
function DragonBattleJoinViewLua:onWarRankClick(pSender, event) 
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8GloryRankView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function DragonBattleJoinViewLua:onTipBtnClick()
	FaqHelper:call("showSingleFAQ", "45216")
end

-- 观战-不展示
function DragonBattleJoinViewLua:onBattleListClick(pSender, event)
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
    if dragonBattleState == DragonBattleState.apply then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("132493"))
	else
		onFireEvent("open_DragonBattleListView", {})
    end
end

-- 出战管理
function DragonBattleJoinViewLua:onManageClick(pSender, event)
	local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525650"),3,0,true)
        return
    end
	if CCCommonUtilsForLua:isFunOpenByKey("dc_new_battlemanage") then
		local view = Drequire("game.dragonBattle.S10.command.DragonManageViewLua"):create({isPlayoff=false, champion=self.m_champion})
		PopupViewController:addPopupView(view)
	else
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("DragonManageView"), "name")
		LuaController:call("openPopViewInLua", dict)
	end
end

function DragonBattleJoinViewLua:onGetPrizeClick(pSender, event)
	local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525665"),3,0,true)
        return
    end
	
	self.dbs11Ctrl:reqGetSeasonReward(function(dict)
		self:getSeasonPrizeCallBack(dict)
	end)
end

function DragonBattleJoinViewLua:onBattleRecordClick(pSender, event)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("DragonBattleRecordView"), "name")
	LuaController:call("openPopViewInLua", dict) 
end

function DragonBattleJoinViewLua:getSeasonPrizeCallBack(info)
	-- local tbl = dictToLuaTable(info)
	-- dump(tbl, "getSeasonPrizeCallBack tbl")
    if (info:objectForKey("done") and info:valueForKey("done"):boolValue()==true) then
		local reward = info:objectForKey("reward")
        if reward then
			GCMRewardController:call("getInstance"):call("retReward2", reward, true)
		end
        self.seasonPrizeReceviced = true
        self.ui.m_btnGetPrize:setEnabled(not self.seasonPrizeReceviced)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetPrize, getLang("140238"))
    end
end

function DragonBattleJoinViewLua:onClickAutoSign(pSender, event)
	local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525650"),3,0,true)
        return
    end
	self.dbs11Ctrl:reqAutoApply(1- self.m_autoApply, function(dict)
		self:getAutoSignCallBack(dict)
	end)
end

function DragonBattleJoinViewLua:getAutoSignCallBack(params)
	local tbl = dictToLuaTable(params)
	if table.isNilOrEmpty(tbl) then return end

	if tbl.autoApply then
		self.m_autoApply = params:valueForKey("autoApply"):intValue()
	end
	if tbl.nextAutoApplyTime then
		self.m_nextAutoApplyTime = params:valueForKey("nextAutoApplyTime"):doubleValue()/1000
	end 
	local left = self.m_nextAutoApplyTime - GlobalData:call("getTimeStamp")
	if left > 0 then
		self.ui.m_lblAutoSignCd:setVisible(true)
		self.ui.m_lblAutoSignCd:setString(getLang("105459",CC_SECTOA(left)))
	else
		self.ui.m_lblAutoSignCd:setVisible(false)
	end
    self.ui.m_sprAutoSignYes:setVisible(self.m_autoApply == 1)
end

function DragonBattleJoinViewLua:getS8SignCallBack(dict)
	local tbl = dictToLuaTable(dict)
	if table.isNilOrEmpty(tbl) then 
		return
	end
	self.m_isS8DrawNum = tonumber(tbl.sign)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnS8Fun, getLang("10200407")) 
end

function DragonBattleJoinViewLua:getS8ApplyCallBack(obj)
    self.m_isS8Apply = 1
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnS8Fun, getLang("52525531")) 
end

function DragonBattleJoinViewLua:onClickAutoSignInfo(pSender, event)
	self.dbs11Ctrl:openDragonBattleCommonInfoView("9201054", "9201103")
end

function DragonBattleJoinViewLua:onClickRuleDes(pSender, event)
	onFireEvent("openDragonBattleUpdateView")
end

function DragonBattleJoinViewLua:onChampionClick(pSender, event)
	local tag = pSender:getTag()
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	if dragonBattleState == DragonBattleState.rank_apply
       or dragonBattleState == DragonBattleState.rank_cal then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200507"))
    else 
		local showChampionLb = false
		if tag == 2 and self.scheduleSelectedIdx == DragonBattleScheduleState.champion_group and  self.scheduleSelectedIdx ~= self.scheduleStateIdx and self.m_champion == 0 then
			showChampionLb = true
		end
		local cType = tag >= 3 and nil or tag 
		if self.m_champion == 0 and tag == 3 and self.scheduleStateIdx >= DragonBattleScheduleState.champion_area  then
			cType = 1
		end
		-- 对阵图1/分组2/冠军场3  cType:1 32强数据 2 小组赛分组
        self:openS8ChampionView(1, cType, showChampionLb)
	end
end

function DragonBattleJoinViewLua:onClickS8Fun(pSender, event)
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	local redPotKeyStr = "m_s11RedPotSpr_"..dragonBattleState	
	
	local isLookBack = self.scheduleStateIdx ~= self.scheduleSelectedIdx
    if dragonBattleState == DragonBattleState.rank_apply or dragonBattleState == DragonBattleState.rank_cal or isLookBack then
        self:updateRedPoint(self.ui.m_s8RedPotSpr, "m_s11RedPotSpr_dbRank", 0, 2)
		local apply = (dragonBattleState==DragonBattleState.rank_apply and self.m_isS8Apply == 0)
		if self.m_isS8Apply == 1 or (isLookBack or not apply or not self.dbs8Ctrl:operationAuthority()) then --已报名
			local view = Drequire("game.dragonBattle.S8.DragonBattleS8RankView"):create()
			if view then 
				PopupViewController:addPopupInView(view) 
			end
		else
			local checkCanEnter,minDays = self.dbs8Ctrl:checkEnterMinDays()
			if not checkCanEnter then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("52139115", minDays))
				return
			end
			if dragonBattleState == DragonBattleState.rank_apply then 
				local function confirmFunc ()
					utils.requestServer( 'dragonBattle8.apply', nil, nil, function ( tbl )
						postNotification("MsgDragonBattle8Apply")
					end )
					CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200425"))
				end
				YesNoDialogExp(nil, getLang('10200505'), confirmFunc, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200372"))
			end
		end
    elseif dragonBattleState == DragonBattleState.champion_choose_group or dragonBattleState == DragonBattleState.champion_group_end then
		self:updateRedPoint(self.ui.m_s8RedPotSpr, redPotKeyStr, 0, 1)
		self:openS8ChampionView(1)
    elseif dragonBattleState == DragonBattleState.champion_draw then
		self:updateRedPoint(self.ui.m_s8RedPotSpr, redPotKeyStr, 0, 1)
		self:openS8ChampionView(4,1,false)
    end
end

function DragonBattleJoinViewLua:openS8ChampionView(page,cType,showChampionLb)
	require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance():requestChampionInfo(page,cType,self.m_s8Rank, showChampionLb)
end

function DragonBattleJoinViewLua:isS8State()
    return ActivityController.getInstance():getProperty("dragonBattleState") >= DragonBattleState.rank_apply
end

-- 雇佣进入
function DragonBattleJoinViewLua:onEmployEnterBtnClick()
	local function confirmFunc ()
		local view = Drequire("game.dragonBattle.S10.employ.DragonBattleEmployView"):create(self.userEmployeeData)
		if view then 
			PopupViewController:addPopupView(view) 
		end
	end
	-- 每赛季首次点雇佣提示
	local key = "DragonBattle_"..self.m_championSeason
    if not string.isNilOrEmpty(self.m_championSeason) and cc.UserDefault:getInstance():getStringForKey(key, "") ~= "1" then
        cc.UserDefault:getInstance():setStringForKey(key, "1") 
		YesNoDialogExp(nil, getLang('80000513'), confirmFunc, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
        return 
    end
	confirmFunc()
end

function DragonBattleJoinViewLua:onFightListClick(pSender, event)
	local view = Drequire("game.dragonBattle.S11.DragonBattleS11FightListView"):create()
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

-- 回看决赛
function DragonBattleJoinViewLua:onScheduleBackClick(pSender, event)
	if table.isNilOrEmpty(self.historyInfoData) then return end
	if table.isNilOrEmpty(self.historyInfoData.finalFightResult) then return end
	local view = Drequire("game.dragonBattle.S11.DragonBattleS11ScheduleBackView"):create(self.historyInfoData)
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

function DragonBattleJoinViewLua:onPlayerRankClick(pSender, event)
	local view = Drequire("game.dragonBattle.S12.DragonBattleS12TeamPlayerRankView"):create()
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

function DragonBattleJoinViewLua:onClickRankBtn()
	local view = Drequire("game.dragonBattle.S12.DragonBattleS12GroupStageRankingView"):create()
	PopupViewController:addPopupInView(view)
end

-- 观战
function DragonBattleJoinViewLua:onClickRecordBtn()
	local tab = 1
	if self.scheduleStateIdx == DragonBattleScheduleState.champion_area or self.scheduleStateIdx == DragonBattleScheduleState.champion_final then
		tab = 2
	end
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionRecordView"):create(tab)
	PopupViewController:addPopupInView(view)
end

function DragonBattleJoinViewLua:onControlClickS8Shop()
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_shop_s8") then
        local view = Drequire("game.dragonBattle.S8.shop.DragonBattleS8ShopView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function DragonBattleJoinViewLua:onControlClickS8Guess()
    if CCCommonUtilsForLua:isFunOpenByKey("gamble_dragon_battle") then
        local view = Drequire("game.CommonPopup.QuizBet.view.QuizBetMainView"):create()
        if view then
            PopupViewController:addPopupInView(view)
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function DragonBattleJoinViewLua:onRuleClick() 
	self.dbs11Ctrl:openDragonBattleCommonInfoView("140236", self.ruleInfoDId)
end

function DragonBattleJoinViewLua:onFightTypeClick()
	local contentPara = self.dbs11Ctrl:getIntroduceByType(self.fightType)
	local resName = {"DragonBattleS11_julongyure_face"}
	if self.fightType == "1" then
		table.append(resName, {"DragonBattleTerritorialwar_face","dbterritorialwar_face2"}) 
	else
		table.append(resName, {"dragon_building"}) 
	end
	local title = self.dbs11Ctrl:getFightNameByType(self.fightType, true) 
	local param = {ccbName="DragonBattleS12Introduce.ccbi",k1=contentPara, k4=title, subTitleColor=cc.c3b(255, 255, 255), hideContentBg=true, contentColor=cc.c3b(204, 240, 236), picMaxWidth=150}
	local Introduce = Drequire("game.dragonBattle.S12.DragonBattleS12Introduce")
    local view = Introduce:create(nil,resName,param)
    PopupViewController:addPopupView(view)
end

-- 巨龙奖励
function DragonBattleJoinViewLua:onBtnReward()
	self.dbs8Ctrl:openRewardView(1)
end

-- 选择时间
function DragonBattleJoinViewLua:onClickSelectTimeBtn()
	if self.battleInfo and atoi(self.battleInfo.innerstate) == 8 then
		local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
		self:updateRedPoint(self.ui.m_selectTimeRedPotSpr, nil, 0, 1, dragonBattleState, atoi(self.battleInfo.innerstate))
	end
	self.ui.m_selectTimeRedPotSpr:setVisible(false)
	-- local dict = CCDictionary:create()
	-- dict:setObject(CCString:create("DragonPlayoffFightTimeView"), "name")
	-- LuaController:call("openPopViewInLua", dict)
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	local type = 1
	if dragonBattleState==DragonBattleState.hour_apply then
		type = 2
		local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
		self:updateRedPoint(self.ui.m_selectTimeRedPotSpr, nil, 0, 1, dragonBattleState)
	end
	local view = Drequire("game.dragonBattle.DragonPlayoffFightTimeViewLua"):create(type)
	if view then 
		PopupViewController:addPopupView(view) 
	end
end

function DragonBattleJoinViewLua:onClickScheduleBtn(pSender, event)
	local tag = pSender:getTag()
	if tag ~= -1 and (self.scheduleStateIdx ~= -1 and self.scheduleStateIdx < tag) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525620"),3,0,true)
		return
	end
	if self.scheduleSelectedIdx == tag then return end
	if tag ~= -1 and (self.scheduleStateIdx == -1 and self.nextEndScheduleIdx <= tag) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525620"),3,0,true)
		
		if self.curUIShowParams then
			self:setScheduleState(-1)
			self:setScheduleSelectedIdx(tag)
		end
		return
	end 
	self:setScheduleSelectedIdx(tag)

	if self.scheduleStateIdx == tag then
		local idx = (tag == 1 or tag == 6) and tag or -1
		self:setScheduleState(idx)
		return
	end
	if not self.curUIShowParams then
		self.curUIShowParams = self.uiShowParams
	end
	self:setScheduleState(tag, tag~=-1)
end

function DragonBattleJoinViewLua:addScheduleNode()
    self.ui.m_pScheduleNode:removeAllChildren()
	local scheduleNode = Drequire("game.dragonBattle.S11.DragonBattleS11ScheduleNode"):create({showText=false, showBg=true, iconCallBack=function(pSender, event) self:onClickScheduleBtn(pSender, event) end})
	self.ui.m_pScheduleNode:addChild(scheduleNode)
	self.scheduleNode = scheduleNode

	local nowIdx = self.scheduleNode:getNowStateIdx()
	local nextEndIdx = self.scheduleNode:getNextEndStateIdx()
	self.nextEndScheduleIdx = nextEndIdx
	if nowIdx == DragonBattleScheduleState.warmUp or nowIdx == DragonBattleScheduleState.data_rank then
		self.scheduleStateIdx = nowIdx
	end
end

function DragonBattleJoinViewLua:initScheduleIdx()
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	local curScheduleIdx = -1
	if dragonBattleState>=DragonBattleState.apply and dragonBattleState<=DragonBattleState.award then
		curScheduleIdx = DragonBattleScheduleState.champion_group
	elseif dragonBattleState==DragonBattleState.rank_apply or dragonBattleState==DragonBattleState.rank_cal then
		curScheduleIdx = DragonBattleScheduleState.dragon_rank
	elseif dragonBattleState==DragonBattleState.champion_area or dragonBattleState==DragonBattleState.champion_draw then
		curScheduleIdx = DragonBattleScheduleState.champion_area
	elseif dragonBattleState==DragonBattleState.champion_final then
		curScheduleIdx = DragonBattleScheduleState.champion_final
	elseif dragonBattleState==DragonBattleState.champion_choose_group or dragonBattleState==DragonBattleState.champion_group_end then
		curScheduleIdx = DragonBattleScheduleState.champion_group
	elseif dragonBattleState==DragonBattleState.hour_apply then
		curScheduleIdx = DragonBattleScheduleState.champion_group
	end
	local nowIdx = self.scheduleNode:getNowStateIdx()
	curScheduleIdx = (curScheduleIdx >= nowIdx) and curScheduleIdx  or nowIdx
	
	self.scheduleStateIdx = curScheduleIdx
	self:setScheduleSelectedIdx(curScheduleIdx)
	self:setScheduleState(curScheduleIdx)
end

function DragonBattleJoinViewLua:getViewRewardPre()
	local actId = tostring(self.dbs11Ctrl:getWarmUpActId())
	local para3 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", actId, "para3")
	local rwdData = string.splitNSep(para3, "|;")
	self.rwdData = {}
	for k,v in ipairs(rwdData) do
        local data = {
            type = v[3] or "7",
            value = {
                id = v[1],
                num = "0"
            }
        }
        table.insert(self.rwdData,data)
    end
end

-- 奖励预览 rType:1默认奖励/2常规赛奖励预览
function DragonBattleJoinViewLua:setViewReward(rType)
	if self.curRType == rType then
		return
	end
	self.curRType = rType
	local playerInfo = GlobalData:call("getPlayerInfo")
	local rwdShowData = self.rwdData
	if rType == 2 and playerInfo:call("isInAlliance") then 
		rwdShowData = self.seasonPrizeArr
	end
	self.ui.m_btnReward:setVisible(rType == 1)
	
    self.ui.m_layerReward:removeAllChildren()
	local width = #rwdShowData * 130
	width = width > 480 and 480 or width
    local tn = utils.getMultiRewardNode(rwdShowData,{width,"icon_kuang.png",
    75,100,1,{cc.c3b(255, 255, 255),18},8})
    self.ui.m_layerReward:addChild(tn)
	local height = self.ui.m_layerReward:getContentSize().height
	self.ui.m_layerReward:setContentSize(cc.size(width,height))
	self.m_currentReward = rwdShowData
end

function DragonBattleJoinViewLua:updScheduleUI(index) 
	local sState = (index == DragonBattleScheduleState.warmUp or index == DragonBattleScheduleState.data_rank)
	self.ui.m_warmNode:setVisible(index == DragonBattleScheduleState.warmUp)
	self.ui.m_pNodeCenter:setVisible(not sState)
	self.ui.m_pNodeBtns:setVisible(not sState)
	self.ui.m_bottomNode:setVisible(index ~= DragonBattleScheduleState.warmUp)
	self.ui.m_dataNode:setVisible(index == DragonBattleScheduleState.data_rank)
end
-- 阶段回看 
function DragonBattleJoinViewLua:setScheduleState(index, isLookBack, historyInfo) 
	self:resetUI()
	self:updScheduleUI(index)
	local uiShowParams = {}
	self.scheduleNode:updateScheduleState(index, self.scheduleStateIdx, not isLookBack)
	uiShowParams.isLookBack = isLookBack
	self.myAllianceStr = self:getMyAllianceStr()

	if index == DragonBattleScheduleState.warmUp then
		local warmUpNode = self.ui.m_warmNode:getChildByTag(1001)
		if not warmUpNode then
			self.ui.m_warmNode:removeAllChildren()
			warmUpNode = Drequire("game.dragonBattle.S11.warmUp.DragonBattleS11WarmUpNode"):create({scheduleStateIdx = self.scheduleStateIdx})
			warmUpNode:setTag(1001)
			self.ui.m_warmNode:addChild(warmUpNode)
		end
	elseif index == DragonBattleScheduleState.dragon_rank and isLookBack then
		uiShowParams.descStr1 = self.myAllianceStr
		if not historyInfo then
			self.dbs11Ctrl:reqHistoryInfo(3)
		else
			uiShowParams.descStr2 = self:getRankStr("52525537", historyInfo.rank)
		end
		uiShowParams.bottomShowBtnNames = {"m_ruleNode"}
		self.ruleInfoDId = "10200543"
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnS8Fun, getLang("52525531"))
		self.ui.m_nodeS8:setVisible(true)
		self.ui.m_s8RedPotSpr:setVisible(false)
		uiShowParams.preRewardLayerShow = true

		self:refreshUI(uiShowParams)
	elseif index == DragonBattleScheduleState.champion_group and isLookBack then -- 小组赛阶段回看
		if not historyInfo then
			self.dbs11Ctrl:reqHistoryInfo(1)
		else
			uiShowParams.descStr2 = getLang("52525629")
			if self.m_champion == 0 then
				uiShowParams.descStr1 = self.myAllianceStr
				uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_historyBtnNode","m_championFenzuNode"}
			else -- 小组赛不显示普通场排名
				uiShowParams.richStr = self:getGroupStr(historyInfo.group, true)
				uiShowParams.bottomShowBtnNames = {"m_championFenzuNode","m_fightListNode","m_groupStageRankNode", "m_recordBtnNode"}
			end
			uiShowParams.preRewardLayerShow = true
			self:refreshUI(uiShowParams)
		end
	elseif index == DragonBattleScheduleState.champion_area and isLookBack then -- 淘汰赛阶段回看
		if not historyInfo then
			self.dbs11Ctrl:reqHistoryInfo(2)
		else
			uiShowParams.descStr2 = getLang("52525630")
			if self.m_champion == 0 then
				uiShowParams.descStr1 = self.myAllianceStr
				uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_historyBtnNode","m_championNodedzt"}
			else -- 不显示普通场排名
				local sign = atoi(historyInfo.sign)
				if sign > 0 then
					local drawNum = atoi(historyInfo.sign) or 0
					uiShowParams.richStr = self:getDrawStr(drawNum, true)
				else
					uiShowParams.descStr1 = self.myAllianceStr
				end
				uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_championNodedzt", "m_recordBtnNode"}
			end
			uiShowParams.preRewardLayerShow = true
			self:refreshUI(uiShowParams)
		end
	elseif index == DragonBattleScheduleState.champion_final and isLookBack then
		if not historyInfo then
			self.dbs11Ctrl:reqHistoryInfo(4)
		else
			if self.m_champion == 0 then
				uiShowParams.bottomShowBtnNames = {"m_fightListNode","m_historyBtnNode", "m_scheduleBackBtnNode"}
				uiShowParams.descStr1 = self.myAllianceStr
				uiShowParams.descStr2 = getLang("52525623")
				uiShowParams.preRewardLayerShow = true
			else
				local finalFightResult = historyInfo.finalFightResult
				local ownTeamIdx = self.dbs11Ctrl:getOwnTeamIdx(finalFightResult)
				uiShowParams.bottomShowBtnNames = ownTeamIdx ~= -1 and {"m_fightListNode"} or {"m_fightListNode","m_scheduleBackBtnNode"}
				if ownTeamIdx ~= -1 then
					local eIdx = ownTeamIdx == 1 and 2 or 1
					local ownTeam = finalFightResult.team[ownTeamIdx]
					local enemyTeam = finalFightResult.team[eIdx]
                 	local params = {ownTeam=ownTeam, enemyTeam=enemyTeam, winTeamId=finalFightResult.winTeamId, isChampionFinal=true, isFinalFinish=true, fightType=finalFightResult.fightType, hidesPreReward=true,hideTitle=true}
					self:setVsNode(params, true)
					uiShowParams.grayBtnTitle = getLang("52525346")
				else
					uiShowParams.descStr1 = self.myAllianceStr
					uiShowParams.descStr2 = getLang("52525623")
					uiShowParams.preRewardLayerShow = true
				end
			end
			self:refreshUI(uiShowParams)
		end
	elseif index == DragonBattleScheduleState.data_rank then
		-- 数据榜
		local dataNode = self.ui.m_dataNode:getChildByTag(1002)
		if not dataNode then
			self.ui.m_dataNode:removeAllChildren()
			dataNode = Drequire("game.dragonBattle.S11.DragonDataLeaderboardView"):create(self.dbs8Ctrl)
			dataNode:setTag(1002)
			self.ui.m_dataNode:addChild(dataNode)
		end
		uiShowParams.bottomShowBtnNames = {"m_ruleNode", "m_shopNode;460", "m_guessNode;360"}
		self.ruleInfoDId = "52525628"
		self:refreshUI(uiShowParams)
	else
		self:refreshUI(self.curUIShowParams)
		self.curUIShowParams = nil
		self.scheduleNode:updateScheduleState(self.scheduleStateIdx, self.scheduleStateIdx)
	end
end

function DragonBattleJoinViewLua:setSprByTime(leftTime)
	local sec = leftTime % 60
	local min = math.floor(leftTime/60) % 60
	local hour = math.floor(leftTime/(60*60)) % 24
	local day = math.floor(leftTime/(60*60*24))

	self.ui.m_sprTimeD:setVisible(day >= 0)
	self.ui.m_sprTime8:setVisible(false)
	self.ui.m_sprTime7:setVisible(day >= 0)
	self:setSprNum(sec, self.ui.m_sprTime2, self.ui.m_sprTime1)
	self:setSprNum(min, self.ui.m_sprTime4, self.ui.m_sprTime3)
	self:setSprNum(hour, self.ui.m_sprTime6, self.ui.m_sprTime5)
	self:setSprNum(day, self.ui.m_sprTime8, self.ui.m_sprTime7)
	if day>9 then 
		self:setSprNum(59, self.ui.m_sprTime2, self.ui.m_sprTime1)
		self:setSprNum(59, self.ui.m_sprTime4, self.ui.m_sprTime3)
		self:setSprNum(23, self.ui.m_sprTime6, self.ui.m_sprTime5)
		self:setSprNum(9, self.ui.m_sprTime8, self.ui.m_sprTime7)
	end
end

function DragonBattleJoinViewLua:setSprNum(num, ten, bits)
    local num1 = math.floor(num / 10)
	local num2 = num % 10
	ten:setSpriteFrame(CCLoadSprite:call("loadResource", string.format("DBS11_julong_icon_00%d.png", num1)))
	bits:setSpriteFrame(CCLoadSprite:call("loadResource", string.format("DBS11_julong_icon_00%d.png", num2)))
end

function DragonBattleJoinViewLua:updateTime()
	local now = LuaController:call("getWorldTime")
	if now < self.countEndTime then
		local leftTime = self.countEndTime - now 
		self:setSprByTime(leftTime)
	else
		self:setSprByTime(0)
	end
end

function DragonBattleJoinViewLua:getHistoryInfoBack(dict)
	local tbl = dictToLuaTable(dict)
	-- dump(tbl, "DragonBattleJoinViewLua:getHistoryInfoBack")
	self.historyInfoData = tbl 
	if tbl and tbl.infoDic then
		local historyType = atoi(tbl.infoDic.type)
		if historyType == 1 then
			self:setScheduleState(DragonBattleScheduleState.champion_group, true, tbl)
		elseif historyType == 2 then
			self:setScheduleState(DragonBattleScheduleState.champion_area, true, tbl)
		elseif historyType == 3 then
			self:setScheduleState(DragonBattleScheduleState.dragon_rank, true, tbl)
		elseif historyType == 4 then
			self:setScheduleState(DragonBattleScheduleState.champion_final, true, tbl)
		end
	end
end

function DragonBattleJoinViewLua:updateRedPoint(redSprNode,  keyStr, count, saveOpType, state, innerState)
	self.dbs11Ctrl:setRedPointCount( keyStr, count, saveOpType, state, innerState)
	redSprNode:setVisible(count ~= 0)
	CCSafeNotificationCenter:postNotification("MsgDragonBattleUpdateRed")
end

function DragonBattleJoinViewLua:refreshUI(params)
	-- dump(params, "DragonBattleJoinViewLua:refreshUI")
	self.preStateKey = self.curStateKey
	if not self.uiShowParams or not params then return end

	local preRewardLayerShow = params.preRewardLayerShow or false  -- 奖励预览
	self.ui.m_pRewardLayer:setVisible(preRewardLayerShow)
	if preRewardLayerShow then
		local rType = params.rType or 1
		self:setViewReward(rType)
		self.ui.m_pRewardLayer:setVisible(self.m_currentReward and not table_is_empty(self.m_currentReward))
	end
	local grayBtnTitle = params.grayBtnTitle or ""
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_s11GrayBtn, grayBtnTitle)
	self.ui.m_s11GrayBtn:setVisible(string.isNilOrEmpty(grayBtnTitle) == false)
	self.ui.m_btnGetPrize:setVisible(params.m_btnGetPrize)
	if params.m_btnGetPrize then
		self.ui.m_btnGetPrize:setVisible(self.m_currentReward and not table_is_empty(self.m_currentReward))
	end

	-- 更新底栏按钮
	local showEmploy = not table.isNilOrEmpty(self.userEmployeeData)
	self.ui.m_btnEmployEnterNode:setVisible(showEmploy and not params.isLookBack)
	local bottomShowBtnNames = params.bottomShowBtnNames or {}
	local x = self.bottomBtnPos.m_ruleNode
	local count = 0
	for key, value in pairs(bottomShowBtnNames) do
		local paramsTblBtn = string.split(value,";")
		local btnName = paramsTblBtn[1]
		if btnName ~= "m_championNodept" then
			local btnPosX = atoi(paramsTblBtn[2])
			if btnPosX ~= 60 then 
				btnPosX = x - count * 100
				count = count + 1
			end
			self.ui[btnName]:setPositionX(btnPosX)
			self.ui[btnName]:setVisible(true)
		else
			self.ui[btnName]:setVisible(true)
		end
	end

	local s11Tip = params.s11Tip or ""
	self.ui.m_s11Tip:setVisible(string.isNilOrEmpty(s11Tip) == false)
	self.ui.m_s11Tip:setString(s11Tip)

	local showNodeTime = params.m_nodeTime and params.m_nodeTime ~= 0
	self.ui.m_nodeTime:setVisible(showNodeTime)
	if showNodeTime then
		self.countEndTime = params.m_nodeTime
	end

	local richStr = params.richStr
	local str1 = params.descStr1 or ""
	local str2 = params.descStr2 or ""
	self.ui.m_richTxtNode:removeAllChildren()
	if string.isNilOrEmpty(richStr) == false then
		local label1 = IFHyperlinkText:call("create", table.concat(richStr), cc.size(380,0), true)
		self.ui.m_richTxtNode:addChild(label1)
	end
	self.ui.m_descLabel1:setString(str1)
	self.ui.m_descNode1:setVisible(str1~="" or string.isNilOrEmpty(richStr) == false)
	self.ui.m_descLabel2:setString(str2)
	self.ui.m_descNode2:setVisible(string.isNilOrEmpty(str2) == false)
end

--vsType 1普通/2冠军场
function DragonBattleJoinViewLua:setVsNode(params, refreshForce,vsType)
	if table.isNilOrEmpty(params.ownTeam) then return end
	self.ui.m_pVSNode:setVisible(true)
	if self.curStateKey == self.preStateKey and not refreshForce then return end

	local ownTeam = params.ownTeam or {}
	local enemyTeam = params.enemyTeam or {}
	local fightType = params.fightType or self.fightType
	local winTeamId = params.winTeamId 
	local winCampId = params.winCampId 
	local group = params.group
	local vsDesc = params.vsDesc
	local vsRichDesc = params.vsRichDesc
	self.vsOwnTeam = ownTeam
	self.vsEnemyTeam = enemyTeam
	local isChampionFinal = params.isChampionFinal or false
	local isFinalFinish = params.isFinalFinish or false
	local showVsPreReward = not (params.hidesPreReward or false)
	local showVsTitle = not (params.hideTitle or false)
	if vsType == nil then
		vsType = self.m_champion == 0 and 1 or 2
	end
	
	local aniName = "ani1"--默认左蓝右红vs旗帜
	for index = 1, 2 do
        local teamData = index == 1 and ownTeam or enemyTeam
		local callback = function(pSender, event)
			self:onClickInfo(pSender, event)
		end
		local teamIconStr = teamData.icon or ""
        self.dbs8Ctrl:setAllianceFlag(teamIconStr, self.ui["m_flagNode"..index], 120, {index=index, cbfun=callback})
		if table.isNilOrEmpty(teamData) then 
			self.ui["m_kingdom"..index]:setString(getLang("52525597"))--待定
			self.ui["m_teamPropertyNode"..index]:setVisible(false)
			self.ui["m_vsWin"..index]:setVisible(false) 
			self.ui["m_vsScore"..index]:setVisible(false) 
			break 
		end

		local serverId = vsType == 1 and teamData.kingId or teamData.serverId 
		local power = vsType == 1 and teamData.fightPower or teamData.power 
		local serverIdStr = serverId or ""
		local abbr = teamData.abbr or ""
        self.ui["m_kingdom"..index]:setString(string.format("#%s %s", serverIdStr, abbr)) 
		self.ui["m_power"..index]:setString(CC_ITOA_K(atoi(power))) 
		self.ui["m_rankScore"..index]:setString(atoi(teamData.rankScore)) --积分
		self.ui["m_win"..index]:setString(atoi(teamData.score)) --10200599
		
        if string.isNilOrEmpty(winTeamId) == false then
			if winTeamId == teamData.allianceId then
				if isFinalFinish then
					self:playAniByName(self.ui["m_winAni"..index], "dbS11_vs_champion", "sk_dbS11_face_vs_champion", "win", false, 0.65)
				else
					self:playAniByName(self.ui["m_winAni"..index], "dbS11_face_win", "sk_dbS11_face_win", "win", false, 0.8)
				end
			end
        end
		local showTeamProperty = vsType ~= 1
		self.ui["m_teamPropertyNode"..index]:setVisible(showTeamProperty)
		if showTeamProperty then
			self.ui["m_teamProperty"..index]:setString(teamData.teamProperty) 
		end
		self.ui["m_vsPower"..index]:setPositionY(showTeamProperty and 10 or 60) 
		self.ui["m_vsPower"..index]:setVisible(false) -- 不展示
		self.ui["m_vsWin"..index]:setVisible(isChampionFinal) 
		if index == 1 then
			if string.isNilOrEmpty(teamData.campId) == false then
				aniName = "ani"..teamData.campId
			end
			if string.isNilOrEmpty(vsDesc) then
				local serverIdStr = serverId or ""
				local abbr = teamData.abbr or ""
				self.ui.m_vsDescLb:setString(getLang("52525528", string.format("#%s %s", serverIdStr, abbr)))
			end
		end
    end
	self.ui["m_fightNode"]:setVisible(false)
	if fightType ~= "-1" then
		local jsonName = fightType == "1" and "dbS11_face_uimache" or "dbS11_face_uishuijingjidi"
        self:playAniByName(self.ui.m_fightAni, jsonName, "sk_"..jsonName, "animation", true)
		local fightTypeStr = self.dbs11Ctrl:getFightNameByType(fightType)
		self.ui.m_fightDesc:setString(fightTypeStr)
		self.ui["m_fightNode"]:setVisible(true)
	end
	if not self.qiziFlag then
		self:playAniByName(self.ui.m_vsqiziAni, "dbS11_face_vsqi", "sk_dbS11_face_vsqi", aniName, false)
	else
		aniName = aniName.."_loop"
		self:playAniByName(self.ui.m_vsqiziAni, "dbS11_face_vsqi", "sk_dbS11_face_vsqi", aniName, true)
	end

	self.ui.m_preReward:setVisible(showVsPreReward)
	self.ui.m_vsTitleNode:setVisible(showVsTitle)
	if not string.isNilOrEmpty(vsDesc) then
		self.ui.m_vsDescLb:setString(vsDesc)
	end
	if not string.isNilOrEmpty(vsRichDesc) then
		local label1 = IFHyperlinkText:call("create", table.concat(vsRichDesc), cc.size(380,0), true)
		self.ui.m_vsDescRichNode:removeAllChildren()
		self.ui.m_vsDescRichNode:addChild(label1)
		self.ui.m_vsDescLb:setString("")
	end 
	if not string.isNilOrEmpty(groupStr) then 
		self.ui.m_vsDescLb:setString(groupStr)
	end
end

-- 获取签号内容
function DragonBattleJoinViewLua:getDrawStr(drawNum, isRichStr)
	isRichStr = isRichStr or false
	local drawStr = drawNum == 0 and  getLang("52525599")  or drawNum
	if isRichStr then
		local color = drawNum == 0 and ' <s 28><c FFFFFFFF>' or ' <s 28><c f3000fff>'
		local richStr = {
			'<s 28><c FFFFFFFF>',
			getLang("52525600"),
			color,
			drawStr,
		}
		return richStr 
	else
		local str = string.format("%s %s", getLang('52525600'),  drawStr)
		drawStr = str
	end
	
	return drawStr
end

-- 获取组别描述
function DragonBattleJoinViewLua:getGroupStr(groupNum, isRichStr)
	local group = groupNum or ""
	local groupStr = self.dbs8Ctrl:getGroupStrByIndex(group)

	isRichStr = isRichStr or false
	local groupNumStr = ""
	if isRichStr then
		local richStr = ""
		if groupStr == "" then
			richStr = {'<s 28><c FFFFFFFF>',getLang("52525542"),}
		else
			richStr = {'<s 28><c FFFFFFFF>',getLang("52525543"),' <s 28><c 1fb1e9ff>',groupStr}
		end
		return richStr 
	else
		local str = string.format("%s %s", getLang('52525543'),  groupStr)
		groupNumStr = groupStr == "" and getLang('52525542') or str
	end
	
	return groupNumStr
end

-- 获取排名描述
function DragonBattleJoinViewLua:getRankStr(did,rank)
	local rankNum  = atoi(rank) or -1
	local rankStr = rankNum <=0 and getLang(did, "10000+") or getLang(did, rankNum)
	return rankStr
end

-- 获取联盟描述
function DragonBattleJoinViewLua:getMyAllianceStr()
	if self.myAllianceStr then 
		return self.myAllianceStr 
	end
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local isInAlliance = playerInfo:call("isInAlliance")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local allianceShortName = allianceInfo and allianceInfo:getProperty("shortName")
	local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
	self.allianceShortName = allianceShortName or ""
	self.selfServerId = selfServerId

	local myAllianceStr = getLang("52525528", string.format("#%s %s", self.selfServerId, self.allianceShortName))-- 52525528=我的联盟：{0}
	if not isInAlliance then
		myAllianceStr = getLang("52525528", getLang('52525649'))
	end
	self.myAllianceStr = myAllianceStr
	return myAllianceStr
end

function DragonBattleJoinViewLua:playAniByName(pNode, jsonName, atlasName, aniName, loopState, scaleNum)
	pNode:removeAllChildren()
	local atlasfile    = atlasName..".atlas"
    local jsonfile     = jsonName..".json"
    local animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    if animationObj then
		pNode:addChild(animationObj)
        animationObj:setAnimation(0, aniName, loopState)
		if scaleNum then
			animationObj:setScale(scaleNum)
		end
		if jsonName == "dbS11_face_vsqi" then
			if aniName~="ani0_loop" or aniName~="ani1_loop" then
				local function CallBack(event)
					animationObj:setAnimation(0, aniName.."_loop", true)
				end
				animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
				local function showVsInfo ()
					self.ui.m_pVsInfo:setVisible(true)
				end
				runTimeDelayFunc(self, showVsInfo, 0.3)
			else
				self.ui.m_pVsInfo:setVisible(true)
			end 
		end
	end
end

function DragonBattleJoinViewLua:setScheduleSelectedIdx(idx)
	self.scheduleSelectedIdx = idx
	self.dbs11Ctrl:setScheduleSelectedIdx(idx)
end

return DragonBattleJoinViewLua
