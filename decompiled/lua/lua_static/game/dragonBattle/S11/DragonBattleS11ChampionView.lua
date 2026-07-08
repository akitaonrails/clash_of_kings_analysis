-- s11冠军场界面
local DragonBattleS11ChampionView = class("DragonBattleS11ChampionView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS11ChampionView.__index = DragonBattleS11ChampionView

function DragonBattleS11ChampionView:create(params)
	local view = DragonBattleS11ChampionView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11ChampionView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS11ChampionView:initView(params)
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.battleInfo = self.dbs11Ctrl:getBattleInfo()
	self:setData(params)
	return true
end

function DragonBattleS11ChampionView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgDragonBattleS8ChooseGroup")
end

function DragonBattleS11ChampionView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleS8ChooseGroup")
end

function DragonBattleS11ChampionView:setData(params)
	self.params = params
	local groupInfo = params.groupInfo
	self.groupInfo = groupInfo
	self.state = atoi(groupInfo.state)
	self.selfGroup = atoi(groupInfo.selfGroup)
	self.groupState = atoi(params.groupState)
	self.groupTurn = atoi(params.groupTurn)

	local showPlus = self.state == DragonBattleState.champion_choose_group and self.dbs8Ctrl.champion == 1
	local canAdd = showPlus and self.selfGroup == 0
	local groupMemNum = self.dbs8Ctrl.allPlayerNum / self.dbs8Ctrl.groupNum
	self.m_data = {}
	for k=1, self.dbs8Ctrl.groupNum / 2 do
		local v = {}
		v.selfGroup = self.selfGroup
		v.group = 2*k - 1
		v.state = self.state
		v.showPlus = showPlus
		v.canAdd = canAdd
		v.alliance = {}
		local tempTbl1 = {}
		local tempTbl2 = {}
		for i=1, groupMemNum do
			local vv1 = clone(v)
			local vv2 = clone(v)
			vv2.group = 2*k
			table.insert( tempTbl1, #tempTbl1+1, vv1)
			table.insert( tempTbl2, #tempTbl2+1, vv2)
		end 
		table.insert( self.m_data, #self.m_data+1, {tempTbl1,tempTbl2})
	end

	for k, v in ipairs(groupInfo.teams or {}) do
		local group = atoi(v.group)
		local index = atoi(v.index)
		local main_i = math.floor((group - 1)/2) + 1
		local sub_i = (group - 1) % 2 + 1
		local insertGroup = self.m_data[main_i]
		if insertGroup and insertGroup[sub_i] and insertGroup[sub_i][index] then
			insertGroup[sub_i][index].alliance = v
		end
	end

	local cnodeType = cc.Director:getInstance():getIFWinSize().height > 1139 and 1 or 2
	local startPosY = cnodeType == 2 and -215 or -245 
	local cellHeight = cnodeType == 2 and 230 or 270
	for k=1, self.dbs8Ctrl.groupNum do
		local main_i = math.floor((k - 1)/2) + 1
		
		local node = self.ui.m_listNode:getChildByTag(3000+k)
		if node == nil then
			node = Drequire("game.dragonBattle.S11.DragonBattleS11ChampionGroupNode"):create(cnodeType)
			node:setTag(3000+k)	
			local posX = (k%2==0) and 473 or 163
			local posY = startPosY - (main_i - 1) * cellHeight
			node:setPosition(ccp(posX, posY))	
			self.ui.m_listNode:addChild(node)
		end
		local sub_i = (k - 1) % 2 + 1
		local groupData = (self.m_data and self.m_data[main_i]) and self.m_data[main_i][sub_i] or {}
		node:refreshView(k, groupData, canAdd, self.groupInfo) 
	end

	-- 回看描述提示
	self:playDotAni(groupInfo.championTip == true)
	local hideRecord = false
	if self.dbs8Ctrl.champion == 1 then
		self.championState = atoi(self.battleInfo.championState)
		hideRecord = self.championState < DragonBattleState.champion_draw and true or table.isNilOrEmpty(self.battleInfo.userEmployeeData)
	end
	self.ui.m_recordBtnNode:setVisible(not hideRecord)
	if hideRecord then
		self.ui.m_rankBtnNode:setPositionX(160)
	end

	if params.champion and params.champion == "0" then
		self.ui.m_rankBtnNode:setVisible(true)
	end
end

function DragonBattleS11ChampionView:updateView(dict)
	local dictTbl = dictToLuaTable(dict)
	utils.requestServer('dragonBattle8.championInfo', nil, nil, function ( tbl )
		-- dump( tbl, 'dragonBattle8.championInfo,,,' , 10)
		if not table.isNilOrEmpty(tbl.groupInfo) then
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			local selfAllianceId = playerInfo:call("getAllianceId")
			if dictTbl.group and dictTbl.groupIndex then
				for k, v in ipairs(tbl.groupInfo.teams or {}) do
					if selfAllianceId == v.allianceId then
						v.group = dictTbl.group
						v.index = dictTbl.groupIndex
					end
				end
			end
			
			self:setData(tbl)
		end
    end )
end

function DragonBattleS11ChampionView:playDotAni(state)
	self.ui.m_lblDesc:setVisible(state)
	if not state then return end
	local dots = {"",".","..","..."}
	self.idx = 1
	local fun = cc.CallFunc:create(function ( ... )
		local idx = self.idx % 5
		local str = dots[idx]
		str = getLang("52525631") .. str
		self.idx = self.idx + 1 
		if self.idx == 5 then
			self.idx = 1
		end
		self.ui.m_lblDesc:setString(str)
	end)
    local seq = cc.Sequence:create( fun, cc.DelayTime:create(0.5))
    self.ui.m_lblDesc:runAction(cc.RepeatForever:create(seq))
end

function DragonBattleS11ChampionView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS11ChampionView:onClickRecordBtn()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionRecordView"):create(1)
	PopupViewController:addPopupInView(view)
end

function DragonBattleS11ChampionView:onBtnReward()
	self.dbs8Ctrl:openRewardView()
end

function DragonBattleS11ChampionView:onClickRuleBtn()
	self.dbs11Ctrl:openDragonBattleCommonInfoView("140236", "52525557")
end

function DragonBattleS11ChampionView:onClickRankBtn()
	local view = Drequire("game.dragonBattle.S12.DragonBattleS12GroupStageRankingView"):create()
	PopupViewController:addPopupInView(view)
end

return DragonBattleS11ChampionView
