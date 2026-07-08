local NationalWarScoreRankView = class("NationalWarScoreRankView",
	function()
        return PopupBaseView:create()
    end
)
NationalWarScoreRankView.__index = NationalWarScoreRankView

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarScoreRankView:create()
	local view = NationalWarScoreRankView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
	Drequire("game.NationalWar.NationalWarScoreRankView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function NationalWarScoreRankView:initView()
	self.titleConfig = {"9201140", "9201136", "9201137", "9201138", "9201139"}
	self.ui.m_tipsLabel:setString(getLang("221125")) -- 221125=每小时刷新一次
	self.ui.m_tNameLabel:setString(getLang("170008")) -- 170008=排名
	self.ui.m_tPowerLabel:setString(getLang("9201144")) -- 9201144=当天获得积分
	self.ui.m_tServerLabel:setString(getLang("102139")) -- 102139=奖励
	nwCtl:getScoreRankData()
	return true
end

function NationalWarScoreRankView:rankDataSuccess(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "NationalWarScoreRankView:rankDataSuccess", 10)

	self.state = tonumber(tbl.kingdomRank.state) or 0
	self:setTitleName(getLang(self.titleConfig[self.state + 1]))

	if tbl.kingdomRank and tbl.kingdomRank.rank then
		local rankMap = {}
		rankMap = tbl.kingdomRank.rank

		-- 前三名初始化
		local len = 3
		if #rankMap < 3 then
			len = #rankMap
		end

		for i = 1, 3 do
			self.ui["m_nameLabel" .. i]:setString("")
			self.ui["m_powerLabel" .. i]:setString("")
			self.ui["m_serverLabel" .. i]:setString("")
		end

		for i = 1, len do
			local str = getLang("108533") .. rankMap[i].server
			self.ui["m_nameLabel" .. i]:setString(str)
			self.ui["m_powerLabel" .. i]:setString(rankMap[i].score)
			self.ui["m_headNode" .. i]:removeAllChildren()

			local pic = "icon_nationalwarRankCup" .. rankMap[i].rank .. ".png"
			local head = CCLoadSprite:call("createSprite", pic)
			head:setScale(0.5)
			self.ui["m_headNode" .. i]:addChild(head)
		end

		for i = 1, len do
			table.remove(rankMap, 1)
		end

		self.m_rankMap = {}
		if #rankMap > 0 then
			-- 为 cell 添加查看奖品的回调
			for i = 1, #rankMap do
				rankMap[i].callback = function(x) self:onRewardButtonClick(tonumber(x)) end
				rankMap[i].dataType = 0 -- 排名数据
				self.m_rankMap[#self.m_rankMap + 1] = rankMap[i]
			end
		else
			self.m_rankMap[#self.m_rankMap + 1] = {dataType = 2} -- 没有更多数据
		end

		self.ui:setTableViewDataSource("m_listTableView", self.m_rankMap)
	end

	self:addScoreRewardNode(tbl)
	
	-- self.m_leftTime = 0
	-- if tbl.endTime then
	-- 	local leftTime = (tbl.endTime / 1000) - LuaController:call("getWorldTime")
	-- 	if leftTime > 0 then
	-- 		self.m_leftTime = leftTime
	-- 	end
	-- end
	-- self:updateUI()
end

function NationalWarScoreRankView:onEnter()
	self:onEnterFrame(0)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))

	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestingRewardIdTab and #self.m_requestingRewardIdTab > 0 then
			for i = 1, #self.m_requestingRewardIdTab do
				if rewardId == self.m_requestingRewardIdTab[i] then
					table.remove(self.m_requestingRewardIdTab, i)
					break
				end
			end
			if #self.m_requestingRewardIdTab == 0 then
				GameController:call("removeWaitInterface")
				self:getRewardDataAndOpenView()
			end
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

	registerScriptObserver(self, self.rankDataSuccess, 'NationalWarScoreRankSuccessMsg')
end

function NationalWarScoreRankView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	unregisterScriptObserver(self, 'NationalWarScoreRankSuccessMsg')
end

function NationalWarScoreRankView:onEnterFrame(dt)
	-- if self.m_leftTime > 0 then
	-- 	self.m_leftTime = self.m_leftTime - dt
	-- 	self:updateUI()
	-- end
end

function NationalWarScoreRankView:updateUI()
	if self.m_leftTime > 0 then
		self.ui.m_timeLabel:setString(getLang("182043", CC_SECTOA(self.m_leftTime)))	--182043={0}后发放奖励
	else
		self.ui.m_timeLabel:setString("")
	end
end

function NationalWarScoreRankView:onRewardButton1Click(pSender, event)
	self:onRewardButtonClick(1)
end

function NationalWarScoreRankView:onRewardButton2Click(pSender, event)
	self:onRewardButtonClick(2)
end

function NationalWarScoreRankView:onRewardButton3Click(pSender, event)
	self:onRewardButtonClick(3)
end

function NationalWarScoreRankView:onRewardButtonClick(idx)
	self.m_idx = idx
	self:getRewardDataWithCheck()
end

-- 解析奖励
function NationalWarScoreRankView:parseRewardId()
	if not self.m_rewardIdTab then
		self.m_rewardIdTab = {}

		local k2 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_contest_reward", "k2") -- 全民屠龙
		local k3 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_contest_reward", "k3") -- 全民采集
		local k4 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_contest_reward", "k4") -- 全民杀怪
		local k5 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_contest_reward", "k5") -- 全民杀敌

		local rewardTypeArr = {k2, k3, k4, k5}
		local currentArr = ""
		if self.state > 0 and self.state < 5 then
			currentArr = rewardTypeArr[self.state]
		end

		local rwdTab = string.split(currentArr, "|")
		for i = 1, #rwdTab do
			local rwdItem = string.split(rwdTab[i], ";")
			if #rwdItem == 3 then
				self.m_rewardIdTab[i] = {left = tonumber(rwdItem[1]), right = tonumber(rwdItem[1]), rewardId = rwdItem[3]}
			end
		end

	end
end

-- 检查奖励数据
function NationalWarScoreRankView:checkRewardData()
	self:parseRewardId()

	self.m_requestingRewardIdTab = {}
	for i = 1, #self.m_rewardIdTab do
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData == 0 then
			self.m_requestingRewardIdTab[#self.m_requestingRewardIdTab + 1] = self.m_rewardIdTab[i].rewardId
		end
	end
end

-- 获取奖励数据（没有时向服务器请求）
function NationalWarScoreRankView:getRewardDataWithCheck()
	self:checkRewardData()

	if #self.m_requestingRewardIdTab == 0 then
		self:getRewardDataAndOpenView()
	else
		GameController:call("getInstance"):call("showWaitInterface")
		for i = 1, #self.m_requestingRewardIdTab do
			GlobalData:call("requestRewardData", self.m_requestingRewardIdTab[i])
		end
	end
end

-- 获取奖励数据并打开奖励界面
function NationalWarScoreRankView:getRewardDataAndOpenView()
	local idx = self.m_idx or 1
	local found = false
	local index = 0
	local rewardTab = {}
	for i = 1, #(self.m_rewardIdTab or {}) do
		local left = self.m_rewardIdTab[i].left
		local right = self.m_rewardIdTab[i].right
		if not found then
			if left <= idx and idx <= right then
				found = true
				index = #rewardTab
			end
		end

		local titleStr = ""
		if left ~= right then
			titleStr = getLang("221119", tostring(left), tostring(right))
		else
			titleStr = getLang("221121", tostring(left))
		end
		rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		for _, v in pairs(rwdData) do
			rewardTab[#rewardTab + 1] = v
		end
	end
	local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, index, getLang("9201145"))
	PopupViewController:call("addPopupView", view)
end

function NationalWarScoreRankView:addScoreRewardNode(tbl)
	local data = {}
	self.curPro = tonumber(tbl.userScore.score) or 0
	if tbl.userScore.task then
		self.maxPro = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "ek_score_task", tbl.userScore.task[#tbl.userScore.task].id, "num")) or 0
		-- data.state: 0,不可领，灰色；1,已领取；2,可领取，金色
		-- v.state 0，未达到，1已达到未领取，2已领取
		for k, v in pairs(tbl.userScore.task) do
			local rewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_score_task", v.id, "reward")
			local target_score = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "ek_score_task", v.id, "num")) or 0
			local state = "0"
			if v.state == "0" then
				state = "0"
			elseif v.state == "1" then 
				state = "2"
			else 
				state = "1"
			end

			data[#data+1] = {reward=rewardId, state=state, target=target_score, rewardIndex=v.id, curPro=self.curPro, maxPro=self.maxPro}
		end
	end

	local function sortfunc(a,b)
		return tonumber(a.target) < tonumber(b.target) 
	end

	if data and #(data) > 0 then
		table.sort(data, sortfunc)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				self:requestRankReward(data[i].rewardIndex)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end

	self.ui.m_rewardNode:removeAllChildren()
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data, 600)
		if view then
			self.ui.m_rewardNode:addChild(view)
		end
	end
end

function NationalWarScoreRankView:requestRankReward(rewardIndex)
	nwCtl:getScoreRankReward(rewardIndex)
end

return NationalWarScoreRankView