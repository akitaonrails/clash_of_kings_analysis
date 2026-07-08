local AllianceActiveSalaryRewardNode = class("AllianceActiveSalaryRewardNode",
	function() 
		return cc.Layer:create()
	end
)

function AllianceActiveSalaryRewardNode:create(params)
	local view = AllianceActiveSalaryRewardNode.new()
	Drequire("game.AllianceActive.AllianceActiveSalaryRewardNode_ui"):create(view, 0)
	if view:initView(params) then
		return view
	end
end

function AllianceActiveSalaryRewardNode:initView(params)
	self.aaCtrl = require("game.AllianceActive.AllianceActiveController").getInstance()
	self.m_params = params
	self.m_endTime = tonumber(self.m_params.calcTime) or 0
	self.m_hasNoRank = false
	self:update(1)
	self:setView()
	return true
end

function AllianceActiveSalaryRewardNode:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	local function onGetRwdDetailBack(param) self:getRewardDetailBack(param) end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function AllianceActiveSalaryRewardNode:onExit()
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function AllianceActiveSalaryRewardNode:update(dt)
	if self.m_endTime then
		local now = WorldController:call("getInstance"):call("getTime")
		local timeLeft = math.max(0, self.m_endTime - now)
		self.ui.m_lblDes2:setString(getLang("42500209", CC_SECTOA(timeLeft/1000)))
	end
end

function AllianceActiveSalaryRewardNode:setView()
	local allianceData = self.aaCtrl:getAllianceDetailInfo(self.m_params.aRank)
	self.m_allianceData = allianceData
	-- dump(allianceData, "allianceDataallianceData", 10)
	if allianceData then
		if table.isNilOrEmpty(allianceData.cData) then
			self.m_hasNoRank = true
			self.ui.m_nodeReward1:setVisible(false)
			self.ui.m_lblNoDes1:setVisible(true)
			self.ui.m_lblAllianceRankDes1:setString(getLang("42500223", 0))
		else
			self.ui.m_nodeReward1:setVisible(true)
			self.ui.m_lblNoDes1:setVisible(false)
			local quality = allianceData.cData.quality
			self:setRwBg(self.ui.m_sprBoxBg1, quality)
			self.ui.m_lblRwQuality1:setString(getLang(allianceData.cData.dialog))
			self.ui.m_lblRwQuality1:setColor(self.aaCtrl:getColorByQuality(quality).rgb)
			self.ui.m_lblAllianceRankDes1:setString(getLang("42500223", allianceData.cRank))
		end

		if table.isNilOrEmpty(allianceData.nData) then
			self.ui.m_nodeReward2:setVisible(false)
			self.ui.m_lblNoDes2:setVisible(true)
			self.ui.m_lblAllianceRankDes2:setString(getLang("42500225"))
		else
			self.ui.m_nodeReward2:setVisible(true)
			self.ui.m_lblNoDes2:setVisible(false)
			local quality = allianceData.nData.quality
			self:setRwBg(self.ui.m_sprBoxBg2, quality)
			self.ui.m_lblRwQuality2:setString(getLang(allianceData.nData.dialog))
			self.ui.m_lblRwQuality2:setColor(self.aaCtrl:getColorByQuality(quality).rgb)
			self.ui.m_lblAllianceRankDes2:setString(getLang("42500224", allianceData.nData.rightNum))
		end
	end
	self.type_str = {
		{type="member", str= "42500222", rd_c=allianceData.cData.member or "",
		 rd_n=allianceData.nData.member or ""},
		{type="official", str="42500221", rd_c=allianceData.cData.official or "",
		rd_n=allianceData.nData.official or ""},
		{type="leader", str="42500220", rd_c=allianceData.cData.leader or "",
		rd_n=allianceData.nData.leader or ""},
	}

	self:refreshView(1)
end

function AllianceActiveSalaryRewardNode:setRwBg(spr, quality)
	local bg_arr = {
		"AA_bg_bai.png",
		"AA_bg_lv.png",
		"AA_bg_lan.png",
		"AA_bg_zi.png",
		"AA_bg_cheng.png",
		"AA_bg_jin.png",
	}
	local index = math.max(1, tonumber(quality) or 1)
    index = math.min(index, 6)
	local _spr = CCLoadSprite:call('getSF', bg_arr[index])
	if _spr then
		spr:setSpriteFrame(_spr)
	end
end

function AllianceActiveSalaryRewardNode:refreshView(index)
	self.m_curIndex = index
	self.ui.m_lblDes1:setVisible(false)
	self.ui.m_lblDes2:setVisible(false)
	if self.type_str[index].type == self.m_params.type then
		if self.m_hasNoRank then -- 无排名
			self.ui.m_lblDes1:setVisible(true)
			self.ui.m_lblDes1:setString(getLang(self.type_str[index].str))
		else
			self.ui.m_lblDes2:setVisible(true)
		end
	else
		self.ui.m_lblDes1:setVisible(true)
		self.ui.m_lblDes1:setString(getLang(self.type_str[index].str))
	end
end

function AllianceActiveSalaryRewardNode:getRwdArr()
    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    local rwdData = arrayToLuaTable(rwd)
    local count = #rwdData
	if count == 0 then
		GlobalData:call("checkAndRequestRewardData", self.rewardId)
	else
		local view = Drequire("commonView.RewardListShowView"):create({
			reward = rwdData,
			callBack = nil,
			titleName = getLang("105055"),
			btnName = getLang("105260"),
		})
		PopupViewController:addPopupView(view)
	end
end

function AllianceActiveSalaryRewardNode:onControlReward1()
	self.rewardId = self.type_str[self.m_curIndex].rd_c
	self:getRwdArr()
end

function AllianceActiveSalaryRewardNode:onControlReward2()
	self.rewardId = self.type_str[self.m_curIndex].rd_n
	self:getRwdArr()
end
function AllianceActiveSalaryRewardNode:getRewardDetailBack(param)
	if param then
		local rewardId = param:getCString()
		if rewardId == "" or self.rewardId ~= rewardId then return end
		self:getRwdArr()
	end
end

return AllianceActiveSalaryRewardNode