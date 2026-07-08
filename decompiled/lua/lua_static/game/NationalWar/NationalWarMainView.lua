local NationalWarMainView =
	class(
	"NationalWarMainView",
	function()
		return PopupBaseView:create()
	end
)
NationalWarMainView.__index = NationalWarMainView

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

local periodConfig = {{name = "9200798", BG_csm_name = "BG_csm_door_pvp_alive", icon = "longtan_1.png"}, 
					  {name = "9200799", BG_csm_name = "BG_csm_door_pvp_alive", icon = "longtan_1.png"}, 
					  {name = "9200800", BG_csm_name = "BG_csm_door_pvp_dead", icon = "wangzuo2.png"}, 
					  {name = "9200868", BG_csm_name = "chuansongmen_blue", icon = "ek_war_crown.png"},
					  {name = "9201141", BG_csm_name = "BG_csm_door_pvp_dead", icon = "ek_score_rank.png"},}

function NationalWarMainView:create()
	local view = NationalWarMainView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "kingdomMiracle")
	CCLoadSprite:call("loadDynamicResourceByName", "NeutralLandMinimap")
	CCLoadSprite:call("loadDynamicResourceByName", "bank_new")
	CCLoadSprite:call("loadDynamicResourceByName", "science")
	CCLoadSprite:call("doResourceByCommonIndex", 5, true)
	CCLoadSprite:call("doResourceByCommonIndex", 105, true)
	Drequire("game.NationalWar.NationalWarMainView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
	return nil
end

function NationalWarMainView:initView()
	CCLoadSprite:call("doResourceByCommonIndex", 7, true)
	self.m_state = 1
	self.m_tab = 0
	if nwCtl:isInNationalServerMap() == true then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnJoin, _lang("9200802"))
	else
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnJoin, _lang("3200041"))
	end
	
	self:onBtnFightArea()
	return true
end

function NationalWarMainView:onBtnExplore()
	self.m_tab = 1
	self.ui.m_nodeExplore:setVisible(true)
	self.ui.m_nodeKingBuff:setVisible(false)
	self.ui.m_nodeFightPeriod:setVisible(false)
	self.ui.m_nodeBottom:setVisible(true)
	self.ui.m_btnExplore:setEnabled(false)
	self.ui.m_btnKingBuff:setEnabled(true)
	self.ui.m_btnFightArea:setEnabled(true)
	self.ui:setTableViewDataSource("m_fightPeriodTableView", {})
	self:sendCmdByTab()
end

function NationalWarMainView:onBtnKingBuff()
	self.m_tab = 2
	self.ui.m_nodeExplore:setVisible(false)
	self.ui.m_nodeKingBuff:setVisible(true)
	self.ui.m_nodeFightPeriod:setVisible(false)
	self.ui.m_nodeBottom:setVisible(true)
	self.ui.m_btnExplore:setEnabled(true)
	self.ui.m_btnKingBuff:setEnabled(false)
	self.ui.m_btnFightArea:setEnabled(true)
	self.ui:setTableViewDataSource("m_fightPeriodTableView", {})
	self:sendCmdByTab()
end

function NationalWarMainView:onBtnFightArea()
	self.m_tab = 3
	self.ui.m_nodeExplore:setVisible(false)
	self.ui.m_nodeKingBuff:setVisible(false)
	self.ui.m_nodeFightPeriod:setVisible(true)
	self.ui.m_nodeBottom:setVisible(true)
	self.ui.m_btnExplore:setEnabled(true)
	self.ui.m_btnKingBuff:setEnabled(true)
	self.ui.m_btnFightArea:setEnabled(false)
	self:sendCmdByTab()
end

function NationalWarMainView:sendCmdByTab()
	-- GameController:call("getInstance"):call("showWaitInterface")
	if self.m_tab == 1 then
		nwCtl.reqPersonalTaskInfo()
	elseif self.m_tab == 2 then
		nwCtl.reqKingBuff()
	else
		nwCtl.reqCombatPhase()
	end
end

function NationalWarMainView:setViewByTab()
	if self.m_tab == 1 then
		self.ui.m_lblExploreDes:setString(getLang("9200778"))
		self.ui:setTableViewDataSource("m_exploreTaskTableView", self.m_dataSelfTask)
	elseif self.m_tab == 2 then
		self.ui:setTableViewDataSource("m_kingBuffTableView", self.m_dataKingTask)
	else
		table.sort(self.m_dataFightArea, function (a, b)
			return a.order < b.order 
		end)
		self.ui:setTableViewDataSource("m_fightPeriodTableView", self.m_dataFightArea)
	end
end

function NationalWarMainView:reloadPersonalTask(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "NationalWarMainView.reloadPersonalTask", 10)
	self.m_dataSelfTask = {}
	if tbl.tasks then
		self.m_dataSelfTask = tbl.tasks
		self:sortSelfTask()
	end
	-- GameController:call("getInstance"):call("removeWaitInterface")
	self:setViewByTab()
end

function NationalWarMainView:sortSelfTask()
	table.sort(self.m_dataSelfTask, 
		function(a, b) 
			return tonumber(a.taskId) < tonumber(b.taskId)
		end)
end

function NationalWarMainView:updatePersonalTask(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "NationalWarMainView.updatePersonalTask", 10)
	if tbl.newtask then
		for i = 1, #self.m_dataSelfTask do
			if tbl.newtask.taskId == self.m_dataSelfTask[i].taskId then
				self.m_dataSelfTask[i] = tbl.newtask
			end
		end
	end
	self:setViewByTab()
end

function NationalWarMainView:reloadKingBuff(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "NationalWarMainView.reloadKingBuff", 10)
	self.m_dataKingTask = {}
	if tbl.task then
		self.m_dataKingTask = tbl.task
	end
	-- GameController:call("getInstance"):call("removeWaitInterface")
	if #self.m_dataKingTask == 0 then
		self.ui.m_lblNoKingBuffDes:setVisible(true)
		self.ui.m_lblNoKingBuffDes:setString(getLang("140179"))
	else
		self.ui.m_lblNoKingBuffDes:setVisible(false)
	end
	self:setViewByTab()
end

function NationalWarMainView:reloadCombatPhase(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "NationalWarMainView.reloadCombatPhase", 10)
	self.m_dataFightArea = {}
	if tbl.stage then
		self.m_dataFightArea = tbl.stage
		local stageNum = math.min(#self.m_dataFightArea, 3)
		for i=1, stageNum do
			self.m_dataFightArea[i]["index"] = i
			if periodConfig[i] then
				self.m_dataFightArea[i]["name"] = periodConfig[i].name
				self.m_dataFightArea[i]["BG_csm_name"] = periodConfig[i].BG_csm_name
				self.m_dataFightArea[i]["icon"] = periodConfig[i].icon
			else
				self.m_dataFightArea[i]["name"] = "2000813"
				self.m_dataFightArea[i]["BG_csm_name"] = "BG_csm_door_pvp_dead"
				self.m_dataFightArea[i]["icon"] = "Ativity_iconLogo_1.png"
			end
			if i == 1 then 
				self.m_dataFightArea[i]["order"] = 1
				self.m_dataFightArea[i]["rewardId"] = tbl.towerReward
				self.m_dataFightArea[i]["timeConfig"] = tbl.towerTime1
			elseif i == 2 then
				self.m_dataFightArea[i]["order"] = 2
				self.m_dataFightArea[i]["rewardId"] = tbl.towerReward
				self.m_dataFightArea[i]["timeConfig"] = tbl.towerTime2
			elseif i == 3 then
				self.m_dataFightArea[i]["order"] = 3
				self.m_dataFightArea[i]["rewardId"] = tbl.throneReward
				self.m_dataFightArea[i]["timeConfig"] = tbl.throneTime
			end

		end
	end

	-- 海域争雄
	self:setScoreRankInfo(tbl)

	-- 国战优化 
	self:setNewToweInfo(tbl)

	-- 添加和平阶段
	if tbl.peaceStage then
		local data = {}
		data["order"] = 4
		data["index"] = 0
		data["name"] = periodConfig[4].name
		data["BG_csm_name"] = periodConfig[4].BG_csm_name
		data["icon"] = periodConfig[4].icon
		data["rewardId"] = ""
		data["st"] = 0
		data["et"] = tonumber(tbl.peaceStage.et)
		data["haveKing"] = tbl.peaceStage.haveKing
		table.insert( self.m_dataFightArea, #self.m_dataFightArea + 1, data)
	end
	-- GameController:call("getInstance"):call("removeWaitInterface")
	self:setViewByTab()
end

-- 海域争雄
function NationalWarMainView:setScoreRankInfo(tbl)
	if nwCtl:isScoreRankOpen() and tbl.scoreStage then
		local scoreRank = 0
		local reward = ""
		if tbl.scoreStage.rankReward then
			for k, v in pairs (tbl.scoreStage.rankReward) do
				local selfServerId = 0
				if nwCtl:isInNationalServerMap() then
					selfServerId = PlayerInfoController:getCrossFightSrcServerId()
				else
					selfServerId = PlayerInfoController:getSelfServerId()
				end
				if tonumber(v.server) == selfServerId then
					scoreRank = tonumber(v.rank)
					reward = v.reward
				end
			end
		end
		local data = {}
		if tbl.scoreStage.state == "0" then -- 结束期
			data["order"] = 5
		else
			data["order"] = 0
		end
		data["scoreRankState"] = tonumber(tbl.scoreStage.state) or 0
		data["scoreRank"] = scoreRank
		data["index"] = 5
		data["name"] = periodConfig[5].name
		data["BG_csm_name"] = periodConfig[5].BG_csm_name
		data["icon"] = periodConfig[5].icon
		data["rewardId"] = reward
		data["st"] = 0
		data["et"] = tonumber(tbl.scoreStage.endTime)
		table.insert( self.m_dataFightArea, #self.m_dataFightArea + 1, data)
	end
end

function NationalWarMainView:setNewToweInfo(tbl)
	if nwCtl:isNewTowerOpen() and tbl and tbl.stage and tbl.towerStage then
		table.remove( self.m_dataFightArea, 1 )
		table.remove( self.m_dataFightArea, 1 )
		local data = tbl.towerStage
		data["order"] = 2
		data["index"] = 1
		data["name"] = "9200940"
		data["BG_csm_name"] = periodConfig[1].BG_csm_name
		data["icon"] = periodConfig[1].icon
		data["rewardId"] = tbl.towerReward
		data["timeConfig"] = tbl.towerTime1
		data["dayAward"] = tbl.dayAward
		table.insert( self.m_dataFightArea, 1 , data)
	end
end

function NationalWarMainView:onEnter()
	local function callback1(params)
		self:reloadPersonalTask(params)
	end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "NationalWarPersonalTaskInfoMsg")

	local function callback2(params)
		self:reloadKingBuff(params)
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "NationalWarKingBuffMsg")

	local function callback3(params)
		self:reloadCombatPhase(params)
	end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "NationalWarCombatPhaseMsg")

	local function callback4(params)
		self:updatePersonalTask(params)
	end
	local handler4 = self:registerHandler(callback4)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, "NationalWarGetPersonalTaskRewardMsg")

	local function callback5() self:removeWaitInterface() end
	local handler5 = self:registerHandler(callback5)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler5, "NationalWarRemoveWait")

end

function NationalWarMainView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarPersonalTaskInfoMsg")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarKingBuffMsg")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarCombatPhaseMsg")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarGetPersonalTaskRewardMsg")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarRemoveWait")
end

function NationalWarMainView:removeWaitInterface()
	GameController:call("getInstance"):call("removeWaitInterface")
end

function NationalWarMainView:onTipBtnClick()
	LuaController:call("showFAQ", "45303")
end

function NationalWarMainView:onClickJoin()
	if nwCtl:isInNationalServerMap() == true then
		nwCtl:outNationalWarServerMap()
	else
		nwCtl:gotoNaitonalWarServerMap()
	end
end

function NationalWarMainView:onBtnExploreTaskInfo()
	local params = {}
    params.title = getLang("102271")
    params.info = getLang("9200846") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function NationalWarMainView:onBtnKingBuffInfo()
	local params = {}
    params.title = getLang("102271")
    params.info = getLang("9200839") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return NationalWarMainView
