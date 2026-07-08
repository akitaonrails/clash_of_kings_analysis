-- 联盟任务活跃度界面
local AllianceActiveRankView = class("AllianceActiveRankView",
	function() 
		return cc.Layer:create()
	end
)

function AllianceActiveRankView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "AllianceActive_face")
	local view = AllianceActiveRankView.new()
	Drequire("game.AllianceActive.AllianceActiveRankView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function AllianceActiveRankView:initView()
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:setScale(1)
	end
	self.aaCtrl = require("game.AllianceActive.AllianceActiveController").getInstance()
	self:sendCmdGetData()
	return true
end

function AllianceActiveRankView:sendCmdGetData()
	self.aaCtrl:requestActiveInfoData()
end

function AllianceActiveRankView:refreshView(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceActiveRankView:refreshView", 10)

	-- 联盟内排行
	if tbl.aArray then
		local sourceData = tbl.aArray
		table.sort(sourceData, function (a, b)
			return tonumber(a.curScore) > tonumber(b.curScore)
		end)
	end
	self.ui:setTableViewDataSource("m_listTableView", tbl.aArray)

	-- 个人活跃等级
	self.ui.m_lblNowPoint:setString(tbl.mActivity)

	-- 个人活跃进度
	local ratioInfo = self.aaCtrl:getPersonActiveRatio(tbl.mScore)
	if ratioInfo.left == 0 and  ratioInfo.right ~= 0 then
		self.ui.m_lblPointProcess:setString(tbl.mScore .. "/" .. ratioInfo.right)
		local ratio = (tonumber(tbl.mScore)-ratioInfo.left)/(ratioInfo.right-ratioInfo.left)
		self.ui.m_progress:setScaleX(math.min(1, ratio))
	elseif ratioInfo.left ~= 0 and  ratioInfo.right == 0 then
		self.ui.m_lblPointProcess:setString(tbl.mScore .. "/" .. ratioInfo.left)
		self.ui.m_progress:setScaleX(1)
	else
		self.ui.m_lblPointProcess:setString(tbl.mScore .. "/" .. ratioInfo.right)
		local ratio = (tonumber(tbl.mScore)-ratioInfo.left)/(ratioInfo.right-ratioInfo.left)
		self.ui.m_progress:setScaleX(math.min(1, ratio))
	end

	-- 联盟活跃度
	local text = IFHyperlinkText:call("create",getLang("42500207", tbl.aScore),cc.size(560,0),false,false)
	text:setAnchorPoint(cc.p(0, 0.5))
	text:setPosition(self.ui.m_lblCurActive:getPosition())
	self.ui.m_nodeHytext:addChild(text)

	-- 奖励
	self:setRewardIcon(tbl)
	local allianceData = self.aaCtrl:getAllianceDetailInfo(tbl.aRank)
	if allianceData then
		if table.isNilOrEmpty(allianceData.cData) then
			self.ui.m_spr9RwBg1:setVisible(true)
			local str = getLang("42500205", tbl.aRank) 
			self:setAllianceRankTxt(str)
		else
			local quality = allianceData.cData.quality or "1"
			self.ui["m_spr9RwBg" .. quality]:setVisible(true)
			self.ui.m_lblRewardDes:setString(getLang(allianceData.cData.dialog))
			self.ui.m_lblRewardDes:setColor(self.aaCtrl:getColorByQuality(quality).rgb)
		end

		if table.isNilOrEmpty(allianceData.nData) then
			local str = getLang("42500205", tbl.aRank) .. "  " .. getLang("42500225")
			self:setAllianceRankTxt(str)
		else
			local quality = allianceData.nData.quality or "1"
			local str = getLang("42500205", tbl.aRank) .. "  " .. getLang("42500206",allianceData.nData.rightNum) .. "<s 18><c " .. self.aaCtrl:getColorByQuality(quality).rgba .. ">" .. getLang(allianceData.nData.dialog)
			self:setAllianceRankTxt(str)
		end
	end

	-- 奖励倒计时
	self.m_endTime = tonumber(tbl.calcTime) or 0
	self:update(1)
end

function AllianceActiveRankView:setAllianceRankTxt(str)
    local text = IFHyperlinkText:call("create",str,cc.size(560,0),false,false)
	text:setAnchorPoint(cc.p(0, 0.5))
	text:setPosition(self.ui.m_lblCurRank:getPosition())
	self.ui.m_nodeHytext:addChild(text)
end

-- 联盟排行
function AllianceActiveRankView:onClickAllianceRank()
    local view = Drequire("game.AllianceActive.AllianceActiveAllRankView"):create()
    PopupViewController:addPopupView(view)
end

function AllianceActiveRankView:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	registerScriptObserver(self, self.refreshView, "MsgAllianceActiveInfo")
end

function AllianceActiveRankView:onExit()
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
	unregisterScriptObserver(self, "MsgAllianceActiveInfo")
end

function AllianceActiveRankView:update(dt)
	if self.m_endTime then
		local now = WorldController:call("getInstance"):call("getTime")
		local timeLeft = math.max(0, self.m_endTime - now)
		self.ui.m_lblGetRewardTime:setString(getLang("42500209", CC_SECTOA(timeLeft/1000)))
	end
end

function AllianceActiveRankView:setRewardIcon(tbl)
	self.ui:setTableViewDataSource("m_listRewardTableView", {})
	local rwdData = self.aaCtrl:getAllianceRewardTbl(tbl.aRankConfig, tbl.mActivity)
	if #rwdData > 0 then
		self.ui:setTableViewDataSource("m_listRewardTableView", rwdData)
	end
end

return AllianceActiveRankView