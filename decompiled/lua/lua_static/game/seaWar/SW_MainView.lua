--[[ 
	神秘海域主界面
    @author: Awen
 ]]
local SW_MainView = class( "SW_MainView", function() return PopupBaseView:create() end)

function SW_MainView.create(tabIndex)
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWarMiniMap_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "bank_new")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	local view = SW_MainView.new()
	Drequire("game.seaWar.SW_MainView_ui"):create(view, 1)
	view:initView(tabIndex)
	return view
end

function SW_MainView:initView(tabIndex)
	CCLoadSprite:doResourceByCommonIndex(5, true)
	CCLoadSprite:doResourceByCommonIndex(11, true)
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	if self.swCtrl:isInSeaWarServerMap() == true 
	or self.swCtrl:isInSeaWarKingServerMap() == true then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnEnterBattle, _lang("9200802"))
	else
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnEnterBattle, _lang("3200041"))
	end
	self.originTeamTableSize = self.ui.m_tvTeamRank:getViewSize()
	self:refreshView(tabIndex)
end

function SW_MainView:updateView(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.tabIndex then
		if atoi(tbl.tabIndex) == 1 then
			self:addScrollViewContent()
			self.ui.m_nodeTaskBox:removeAllChildren()
			self.ui.m_nodeBuffBox:removeAllChildren()
			local _view1 = Drequire("game.CommonPopup.CommonProgressView").create(self.swCtrl.personalTaskData, 600)
			if _view1 then
				_view1:setBoxSpecialScale({len=5, baseScale=0.5, specialScale=0.65})
				self.ui.m_nodeTaskBox:addChild(_view1)
			end  
			local kingTaskData = clone(self.swCtrl.kingTaskData)
			for k, v in ipairs(kingTaskData) do
				v.parent = self.ui.m_nodeTab2
			end
			table.insert(kingTaskData, {type=1})
			self.ui:setTableViewDataSource("m_tvKingBuff", kingTaskData)
			self.ui.m_tvKingBuff:reloadData()
			self:createSubPhaseTableView()
		elseif atoi(tbl.tabIndex) == 2 then
			self.ui.m_lblPhaseDes:setString(getLang(self.swCtrl:getStateDes(self.swCtrl.curSub1)))
			self.ui.m_nodeGroup:setVisible(not self:isMatchState())
			self.ui.m_lblGroupDes:setString(string.format("%s:%s", _lang("52045343"), string.upper(self.swCtrl.curGroup)))

			self.ui.m_nodeTeam:removeAllChildren()
			local params = {
				type = 1,
				parent = self.ui.m_nodeTeam
			}
			local teamNode = Drequire("game.seaWar.SW_TeamView"):create(params)
			self.ui.m_nodeTeam:addChild(teamNode)
		end
	end
	if self.swCtrl:isInSpecialState("pve_boss_1") then
		local str = self.swCtrl:isInSpecialState("ksvsks_prepare") and "80000238" or "80000133"
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab4, getLang(str))
		self.ui.m_labelAllDes:setString(getLang("80000132"))
	end
end

function SW_MainView:addScrollViewContent()
	self.scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeList2:getContentSize()
	local viewHight = 560
	self.scrollView:setViewSize(viewSize)
    self.scrollView:setContentSize(cc.size(viewSize.width, viewHight))
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.ui.m_nodeList2:addChild(self.scrollView)
	self.ui.m_layerStage:removeFromParent()
    self.scrollView:addChild(self.ui.m_layerStage)
    self.ui.m_nodeBuff:removeFromParent()
    self.scrollView:addChild(self.ui.m_nodeBuff)
    self.ui.m_nodeTask:removeFromParent()
	self.scrollView:addChild(self.ui.m_nodeTask)

	local addHeight = 0
	if viewSize.height > viewHight then
		addHeight = viewHight - viewSize.height
	end
	
	self.ui.m_layerStage:setPositionY(100 + addHeight)
	self.ui.m_nodeBuff:setPositionY(250 + addHeight/2)
	self.ui.m_nodeTask:setPositionY(460 + addHeight/4)
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - viewHight))
	self.ui.m_layerStage:setVisible(true)
	self.ui.m_nodeBuff:setVisible(true)
	self.ui.m_nodeTask:setVisible(true)
end

function SW_MainView:refreshView(tabIndex)
	if self.tabIndex and self.tabIndex == tabIndex then
		return
	end
	self.tabIndex = tonumber(tabIndex) or 1

	self.ui.m_btnTab1:setEnabled(self.tabIndex ~= 1)
	self.ui.m_btnTab2:setEnabled(self.tabIndex ~= 2)
	self.ui.m_btnTab3:setEnabled(self.tabIndex ~= 3)
	self.ui.m_btnTab4:setEnabled(self.tabIndex ~= 4)

	self.ui.m_nodeTab1:setVisible(self.tabIndex == 1)
	self.ui.m_nodeTab2:setVisible(self.tabIndex == 2)
	self.ui.m_nodeTab3:setVisible(self.tabIndex == 3)
	self.ui.m_nodeTab4:setVisible(self.tabIndex == 4)
	self.ui.m_nodeBottom:setVisible(true)
	self.ui.m_nodeTime:setVisible(self.tabIndex == 2)
	self.ui.m_nodePhase:setVisible(self.tabIndex == 2)
	self.ui.m_btnAllTeam:setVisible(self.tabIndex == 2)
	self.ui.m_btnEnterBattle:setVisible(self.tabIndex ~= 2)
	self.ui.m_nodeGroup:setVisible(false)
	self.ui.m_nodeKvkReward:setVisible(false)
	if GlobalDataCtr.checkIsGreenServer() then
		self.ui.m_btnAllTeam:setVisible(false)
	end
	if self.tabIndex == 1 then
		self.swCtrl:reqBattleFieldView(self.tabIndex)
	elseif self.tabIndex == 2 then
		self.swCtrl:reqBattleInfomation(self.tabIndex)
	elseif self.tabIndex == 3 then
		if self:isMatchState() then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("681056"))
		else
			self:addPersonalRankNode()
		end
	elseif self.tabIndex == 4 then
		if self:isMatchState() then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("681056"))
		elseif self:isKsVsKsState() then
			self.swCtrl:reqFightKingCampInfo()
		else
			self.swCtrl:reqKingdomRankInfo()
		end
	end
end

function SW_MainView:isMatchState()
	local isMatch = self.swCtrl.curSub1 == "match" or self.swCtrl.curSub2 == "match"
	return isMatch
end

function SW_MainView:isKsVsKsState()
	return self.swCtrl:isInSpecialState("ksvsks_prepare")
end

function SW_MainView:addPersonalRankNode()
	local data = self.swCtrl:getSWSubPhaseRankData(self.ui.m_nodeTab3)
	self.ui:setTableViewDataSource("m_tvPersonalRank", data)
	self.ui.m_tvPersonalRank:reloadData()
end

function SW_MainView:addKingdomRankNode()
	local data = self.swCtrl.kingdomRankData
	for k, v in ipairs(data) do
		v.parent = self.ui.m_nodeTab4
		v.rankId = "35366062"
		if atoi(v.server) == utils.getSelfServerId() then
			v.canAward = atoi(self.swCtrl.canAward)
		else
			v.canAward = -1
		end
	end
	self.ui:setTableViewDataSource("m_tvKingdomRank", data)
	self.ui.m_tvKingdomRank:reloadData()
end

function SW_MainView:addCampRankNode()
	self.ui.m_tvKingdomRank:setVisible(false)
	self.ui.m_nodeTeamHead:setVisible(true)
	self.ui.m_tvTeamRank:setVisible(true)
	self.ui.m_nodeKvkReward:setVisible(true)
	local data = self.swCtrl.campRankInfo

	for k, v in ipairs(data) do
		v.parent = self.ui.m_nodeTab4
	end
	self.ui.m_tvTeamRank:setViewSize(cc.size(self.originTeamTableSize.width, self.originTeamTableSize.height - 70))
	self.ui:setTableViewDataSource("m_tvTeamRank", data)
	self.ui.m_tvTeamRank:reloadData()
end

function SW_MainView:onEnterFrame(t)
	local now = WorldController:call("getInstance"):call("getTime") / 1000
	if self.tabIndex == 2 and self.swCtrl.curSubEndTime1 > 0 then
		local leftTime = math.max(self.swCtrl.curSubEndTime1/1000 - now, 0)
		self.ui.m_lblTimeDes:setString(getLang("105805", CC_SECTOA(leftTime)))
	elseif self.tabIndex == 1 then
		if self.swCtrl.curSubEndTime2 > 0 then
			local leftTime = math.max(self.swCtrl.curSubEndTime2/1000 - now, 0)
			local str1 = getLang(self.swCtrl:getStateDes(self.swCtrl.curSub2))
			self.ui.m_labelPhaseDes2:setString(string.format("%s %s", str1, getLang("105805", CC_SECTOA(leftTime))))
		end

		if self.swCtrl.nextEvent > 0 then
			local leftTime = math.max(self.swCtrl.nextEvent - now, 0)
			local des = self.swCtrl:getNextMainStateDes(self.swCtrl.curMain)
			if string.isNilOrEmpty(des) then
				self.ui.m_lblKingBuffDes:setString(getLang("9200845"))
			else
				self.ui.m_lblKingBuffDes:setString(string.format("%s %s", getLang(des), getLang("105804", CC_SECTOA(leftTime))))
			end			
		end
		
		if not table.isNilOrEmpty(self.swCtrl.surplusSubFSM) then
			local st = atoi(self.swCtrl.surplusSubFSM.startTime)
			local leftTime = math.max(st/1000 - now, 0)
			local str1 = getLang(self.swCtrl:getStateDes(self.swCtrl.surplusSubFSM.surplusSub))
			self.ui.m_labelPhaseDes3:setString(string.format("%s %s", str1, getLang("105804", CC_SECTOA(leftTime))))
		end
	end
end

function SW_MainView:onEnter()
	local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
    registerScriptObserver(self, self.updateView, "MsgUpdateSW_MainView")
	registerScriptObserver(self, self.addKingdomRankNode, "MsgUpdateSW_KingdomRankNode")
	registerScriptObserver(self, self.addCampRankNode, "MsgUpdateSW_CampRankNode")
end

function SW_MainView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
	unregisterScriptObserver(self, "MsgUpdateSW_MainView")
	unregisterScriptObserver(self, "MsgUpdateSW_KingdomRankNode")
	unregisterScriptObserver(self, "MsgUpdateSW_CampRankNode")
end

function SW_MainView:onClickBtnTip()
	LuaController:call("showFAQ", "45303")
end

function SW_MainView:onClickBtnTab(pSender)
	local tag = pSender:getTag()
	self:refreshView(tag)
end

function SW_MainView:onClickBtnDonate()
	if self.swCtrl.curSub2 ~= "match" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000222"))
        return
    end
	local view = Drequire("game.seaWar.donate.SeaWarDonateView"):create()
    PopupViewController:addPopupInView(view)
end

function SW_MainView:onClickBtnEnterBattle()
	if self.swCtrl:isInSeaWarServerMap() == true 
	or self.swCtrl:isInSeaWarKingServerMap() == true then
		self.swCtrl:outSeaWarServerMap()
	else
		self.swCtrl:gotoSeaWarServerMap()
	end
end

function SW_MainView:onClickBtnTaskInfo()
	local params = {}
    params.title = getLang("102271")
    params.info = getLang("80000211") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SW_MainView:onClickBtnBuffInfo()
	local params = self.swCtrl.kingTaskData
    local view = Drequire("game.seaWar.SW_MainInfoDetailView"):create(params)
    PopupViewController:addPopupView(view)
end

function SW_MainView:onKvkRewardButtonClick()
	local params = {
		type = 2
	}
	local view = Drequire("game.seaWar.team.SeaWarTeamRewardView"):create(params)
	PopupViewController:addPopupView(view)
end

function SW_MainView:createSubPhaseTableView()
	local data = self.swCtrl:getSWAllState()
	self.ui:setTableViewDataSource("m_tvSubPhase", data)
	local index = self.swCtrl:getStateIndex(self.swCtrl.curSub2)
	self.ui.m_tvSubPhase:reloadData()
	local viewSize = self.ui.m_tvSubPhase:getViewSize()
	if index * 150 > viewSize.width / 2 then
		self.ui.m_tvSubPhase:setContentOffset(ccp(viewSize.width/2 - 150*(index-0.5), 0))
	end
end

return SW_MainView