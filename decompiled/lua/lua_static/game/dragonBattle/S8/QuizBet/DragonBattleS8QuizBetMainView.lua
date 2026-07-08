-- s8巨龙竞猜主界面 view
local DragonBattleS8QuizBetMainView = class("DragonBattleS8QuizBetMainView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8QuizBetMainView.__index = DragonBattleS8QuizBetMainView

function DragonBattleS8QuizBetMainView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
	local view = DragonBattleS8QuizBetMainView.new()
	Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetMainView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleS8QuizBetMainView:initView()
	self.m_data = {}
	self.betEndTime = 0
	self.winnerEndTime = 0
	self.curVersion = 1
	self.maxPro = 1
	self.curPro = 0
	self.question = {}
	self.isFinalBetEnd = false
	self.dbs8QBCtrl = require("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetController").getInstance()
	self.dbs8ShopCtrl = require("game.dragonBattle.S8.shop.DragonBattleS8ShopController").getInstance()
	for k=1, 6 do
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_tabBtn" .. k], self.dbs8QBCtrl.quizTimeConfig[k] or "")
	end
	self:updateMainView()
	return true
end

function DragonBattleS8QuizBetMainView:updateMainView()
	self.m_tab = 0
	self:sendCmdGetData(0)
end

function DragonBattleS8QuizBetMainView:sendCmdGetData(version)
	utils.requestServer('dragonBattleGamble.info', 
    {{"version", CCInteger:create(version)}}, nil, function ( tbl )
			-- dump(tbl, "dragonBattleGamble.info", 10)
            self:refreshView(tbl)
	end)
end

function DragonBattleS8QuizBetMainView:refreshView(tbl)
	self:setSourceData(tbl)
	if self.m_tab == 0 then -- 看当前轮次，界面不变
		self.ui.m_curPoints:setString(getLang("10200681", tbl.score or 0))
		local itemNum = self.dbs8QBCtrl:getDBS8ItemNum(self.dbs8ShopCtrl:getCurrenceId(1))
		self.ui.m_sprItem:setSpriteFrame(utils.getSafeSpriteFrame(self.dbs8ShopCtrl:getCurrenceIcon(1)))
		self.ui.m_lblItemNum:setString(itemNum)
		self.winnerEndTime = tonumber(tbl.winnerEndTime) or 0
		self:updateTime(1)
		local strTag = getLang("10200402")
		if atoi(tbl.curVersion) == 1 then
			strTag = getLang("10200676")
		elseif atoi(tbl.curVersion) == 6 then
			strTag = getLang("10200436")
		end
		self.ui.m_lblTimeTip1:setString(strTag)
		self:setViewByTab(atoi(tbl.curVersion))
		self:createScoreRewardView(tbl.rewardList)
	else
		self:setViewByTab(atoi(tbl.version))
	end
end

function DragonBattleS8QuizBetMainView:setSourceData(tbl)
	self.m_data = {}
	self.betEndTime = tonumber(tbl.betEndTime) or 0
	for k, v in ipairs(tbl.games or {}) do
		v.curVersion = tbl.curVersion
		v.version = tbl.version
		table.insert( self.m_data, #self.m_data+1, v )
	end

	if tbl.question then
		local now = WorldController:call("getInstance"):call("getTime") 
		tbl.question.dialog = self.dbs8QBCtrl.quizQuestionConfig[1] or ""
		tbl.question.left.txt = tbl.games[1].team1.abbr
		tbl.question.right.txt = tbl.games[1].team2.abbr
		if atoi(tbl.curVersion) == 6 and now < self.betEndTime then
			tbl.question.canBet = "1"
		else
			tbl.question.canBet = "0"
		end
		self.question = tbl.question
	end
	self.maxPro = tonumber(tbl.total_score) or 1
	self.curPro = tonumber(tbl.score) or 0
	self.curVersion = tonumber(tbl.curVersion) or 1
end

function DragonBattleS8QuizBetMainView:setViewByTab(tab)
	if tab == self.m_tab or tab <1 or tab > 6 then 
		return
	end

	self.m_tab = tab
	for k=1, 6 do
		self.ui["m_tabBtn" .. k]:setEnabled(self.m_tab ~= k)
	end

	self.ui.m_nodeQuestion:setVisible(self.m_tab == 6)
	self.ui.m_listNode:setVisible(self.m_tab ~= 6)
	self.ui:setTableViewDataSource("m_listTableView", self.m_data)
	if self.m_tab == 6 and not table.isNilOrEmpty(self.question) then
		self:setQuestionView()
	end
end

function DragonBattleS8QuizBetMainView:setQuestionView()
	self.ui.m_nodeQuestion:removeAllChildren()
	local cell = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetQuestionCell"):create()
	cell:refreshCell(self.question, 1)
	self.ui.m_nodeQuestion:addChild(cell)
end

function DragonBattleS8QuizBetMainView:onBtnSub(pSender, event)
	local tag = pSender:getTag() - 1000
	if tag == self.m_tab then
		return
	elseif tag > self.curVersion then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200701"))
		return
	end
	self:sendCmdGetData(tag)
end

function DragonBattleS8QuizBetMainView:onClickBetFinalBtn()
	local view = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetChampionView"):create(self.isFinalBetEnd)
	PopupViewController:addPopupView(view)
end

function DragonBattleS8QuizBetMainView:onClickItemDetailBtn()
	local view = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetItemDetailView"):create()
	PopupViewController:addPopupView(view)
end

function DragonBattleS8QuizBetMainView:onTipBtnClick()
	LuaController:call("showFAQ", "45216")
end

function DragonBattleS8QuizBetMainView:onBtnInfo()
	local params = {}
	params.title = getLang("681820")
	params.info = getLang("10200682") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function DragonBattleS8QuizBetMainView:updateTime(t)
	local now = WorldController:call("getInstance"):call("getTime")
	if self.betEndTime > now then
		local timeLeft = self.betEndTime - now 
		self.ui.m_lblTime1:setString(CC_SECTOA(timeLeft/1000))
	else
		local timeStr1 = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", self.betEndTime/1000), CCCommonUtilsForLua:call("timeStampToHour", self.betEndTime/1000) )
		self.ui.m_lblTime1:setString(timeStr1)
	end

	if self.winnerEndTime > now then
		local timeLeft = self.winnerEndTime - now 
		self.ui.m_lblTime2:setString(CC_SECTOA(timeLeft/1000))
	else
		-- local timeStr2 = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", self.winnerEndTime/1000), CCCommonUtilsForLua:call("timeStampToHour", self.winnerEndTime/1000) )
		-- self.ui.m_lblTime2:setString(timeStr2)
		self.ui.m_lblTime2:setString(getLang("10200704"))
		self.isFinalBetEnd = true
	end
end

function DragonBattleS8QuizBetMainView:onEnter()
	UIComponent:call("showPopupView", 1)
	if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))
	registerScriptObserver(self, self.updateMainView, "MsgDragonBattleS8QuizBetMainView")
end

function DragonBattleS8QuizBetMainView:onExit()
	if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
	unregisterScriptObserver(self, "MsgDragonBattleS8QuizBetMainView")	
end

function DragonBattleS8QuizBetMainView:createScoreRewardView(rewardList)
	local data = self:getScoreRewardData(rewardList)
	self.ui.m_rewardNode:removeAllChildren()
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data, 600)
		if view then
			self.ui.m_rewardNode:addChild(view)
		end
	end
end

function DragonBattleS8QuizBetMainView:getScoreRewardData(rewardList)
	local data = {}
	for k, v in ipairs(rewardList or {}) do
		if self.curPro >= atoi(v.score) and v.state == "0" then
			v.state = "2"
		end
		data[#data+1] = {reward=v.rewardId, state=v.state, target=atoi(v.score), rewardIndex=k, curPro=self.curPro, maxPro=self.maxPro, hideRate = true}
	end

	local function sortfunc(a,b)
		return tonumber(a.target) < tonumber(b.target) 
	end

	local this = self
	if data and #(data) > 0 then
		table.sort(data, sortfunc)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				utils.requestServer('dragonBattleGamble.take', 
					{{"index", CCInteger:create(data[i].rewardIndex)}}, nil, function ( tbl )
							-- dump(tbl, "dragonBattleGamble.take", 10)
							if tbl.rewardArray then
								local allRewards = {}
								for k, v in pairs(tbl.rewardArray) do
									allRewards[#allRewards + 1] = v
								end
								createTableFlyReward(allRewards)
							end

							if tbl.rewardList then
								this:createScoreRewardView(tbl.rewardList)
							end
					end )
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	return data
end

return DragonBattleS8QuizBetMainView
