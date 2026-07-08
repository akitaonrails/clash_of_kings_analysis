-- s8巨龙榜界面
local DragonBattleS8RankView = class("DragonBattleS8RankView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8RankView.__index = DragonBattleS8RankView

function DragonBattleS8RankView:create()
	local view = DragonBattleS8RankView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8RankView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleS8RankView:initView()
	CCLoadSprite:doResourceByCommonIndex(7, true)
	CCLoadSprite:doResourceByCommonIndex(204, true)
	CCLoadSprite:doResourceByCommonIndex(504, true)
	CCLoadSprite:doResourceByCommonIndex(11, true)
	CCLoadSprite:doResourceByCommonIndex(205, true)
		
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.m_tab = 0 
	self.selfRank = -1
	-- self.ui.m_labelTips:setString(getLang("173342", self.dbs8Ctrl:getRankRefreshTime()))
	local playerInfo = GlobalData:call("shared"):getProperty('playerInfo')
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	if allianceInfo then 
		self.learderName = allianceInfo:getProperty("leader")
		self.leaderUid = allianceInfo:getProperty("leaderUid")
	end
	self.ui.m_leaderNode:setVisible(false)
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	self.ui.m_nodeTab:setVisible(dragonBattleState ~= DragonBattleState.rank_apply)
	if dragonBattleState == DragonBattleState.rank_apply then -- 巨龙榜报名阶段不分tab
		self.ui.m_nodeBottom:setVisible(self.dbs8Ctrl:getSelfAllianceId() ~= "")
		if not self.orgTab2Size then
			self.orgTab2Size = self.ui.m_layerTab2:getContentSize()
		end
		local size = self.ui.m_nodeBottom:isVisible() and cc.size(self.orgTab2Size.width, self.orgTab2Size.height-150) or self.orgTab2Size
		self.ui.m_layerTab2:setContentSize(size)
		self.ui.m_layerTab2:setVisible(true)
		self:setViewByState(self.ui.m_layerTab2)
		local battleInfo = self.dbs11Ctrl:getBattleInfo()
		self.apply = false
		if battleInfo and battleInfo.rankApplyState then
			self.apply = atoi(battleInfo.rankApplyState) == 0
		end
	else
		self.ui.m_layerTab1:setVisible(true)
		self:setViewByTab(1, true)
	end

	return true
end

function DragonBattleS8RankView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgDragonBattleS8UpdateRankView")
end

function DragonBattleS8RankView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleS8UpdateRankView")
	self.dbs8Ctrl:resetDragonRankData()
end

function DragonBattleS8RankView:updateView()
	local selfRankInfo = self.dbs8Ctrl.selfRankInfo
	self.selfRank = atoi(selfRankInfo.rank)
	local icon = ""
	local rankDesc = ""
	local serverId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
	local temp = selfRankInfo.serverId and "#"..selfRankInfo.serverId or "#"..serverId--selfRankInfo.country or ""
	local name = selfRankInfo.name or ""
	if self.selfRank > 0 then
		local rankName = ""
		if self.selfRank <= self.dbs8Ctrl.allPlayerNum then
			rankName = getLang("10200396")
		else
			rankName = getLang("10200395")
		end
		rankDesc = tostring(self.selfRank).."（".. rankName.. "）"
		self.ui.m_winTxt:setString(selfRankInfo.score)
		icon = selfRankInfo.icon

		local seedType = self.dbs8Ctrl:getSeedTypeByRank(selfRankInfo.uid)
		if seedType ~= nil then
			local seedIconPath = "DBS11_zhongzi0"..tostring(seedType)..".png"
			self.ui.m_seedNode:setVisible(seedType ~= nil and frame ~= nil)
			local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(seedIconPath)
        	if frame then self.ui.m_sprSeed:setSpriteFrame(frame) end
		end
	else
		rankDesc = "10000+".."（".. getLang("140145").. "）"
		local playerInfo = GlobalData:call("shared"):getProperty('playerInfo')
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		if allianceInfo then
			name = allianceInfo and allianceInfo:getProperty("name")
			icon = allianceInfo:getProperty("icon")
		end
	end
	if string.len(name) > 10 then
		name = CCCommonUtilsForLua:call("subStrByUtf8", name, 0, 10)
		name = name .. "..."
	end
	self.ui.m_allianceDesc:setString(temp.." " ..name) 
	local showLeader = false
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	if dragonBattleState == DragonBattleState.rank_apply then 
		showLeader = self.selfRank == -1 and self.apply and self.leaderUid ~= PlayerInfoController:getUid()
		self.ui.m_leaderNode:setVisible(showLeader)
		if showLeader then 
			rankDesc = "10000+"
		end
	end
	self.ui.m_rankValue:setString(getLang("140023", rankDesc))
	self.dbs8Ctrl:setAllianceFlag(icon, self.ui.m_flagNode, 110)
	self.ui.m_pScoreNpde:setVisible(self.selfRank ~= -1)
end

function DragonBattleS8RankView:setViewByState(parent)
	parent:removeAllChildren()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8RankNode"):create(parent, self.m_tab, self)
	parent:addChild(view)
end

function DragonBattleS8RankView:setViewByTab(tab, isInit)
	if tab == self.m_tab and (not isInit) then 
		return
	end
	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab == 2)
	self.ui.m_btnRight:setEnabled(self.m_tab == 1)
	for index = 1, 2 do
		self.ui["m_btnTabSprBg"..index]:setVisible(self.m_tab ~= index)
		self.ui["m_btnTabSpr"..index]:setVisible(self.m_tab == index )
	end
	self.ui.m_nodeBottom:setVisible(self.dbs8Ctrl:getSelfAllianceId() ~= "")
	if not self.orgTabLSize then
		self.orgTabLSize = self.ui.m_layerTab1:getContentSize()
	end
	local size = self.dbs8Ctrl:getSelfAllianceId() ~= "" and self.orgTabLSize or self.ui.m_layerTab10:getContentSize()
	self.ui.m_layerTab1:setContentSize(size)
	self.ui.m_pScoreNpde:setVisible(self.selfRank ~= -1)

	self:setViewByState(self.ui.m_layerTab1)
end

function DragonBattleS8RankView:onBtnLeft()
	self:setViewByTab(1)
end

function DragonBattleS8RankView:onBtnRight()
	self:setViewByTab(2)
end

function DragonBattleS8RankView:onBtnInfo()
	local params = {}
	params.title = getLang("140236")
	params.info = getLang("10200543") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function DragonBattleS8RankView:onLeaderClick()
	local playerInfo = GlobalData:call("shared"):getProperty('playerInfo')
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	if not allianceInfo then return end
	local learderName = allianceInfo:getProperty("leader")
	local leaderUid = allianceInfo:getProperty("leaderUid")
	if string.isNilOrEmpty(learderName) or string.isNilOrEmpty(leaderUid) then return end
	MailController:call("getInstance"):call("openMailDialogViewFirst", learderName, leaderUid)
end

function DragonBattleS8RankView:onClickBtnBack()
	self:call("closeSelf")
end

return DragonBattleS8RankView
