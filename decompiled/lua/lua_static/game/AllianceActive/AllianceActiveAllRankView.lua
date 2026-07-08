-- 联盟活跃度排行榜
local AllianceActiveAllRankView = class("AllianceActiveAllRankView",
	function()
		return PopupBaseView:create()
	end
)
AllianceActiveAllRankView.__index = AllianceActiveAllRankView

local labelArr = {"42500234", "115825", "42500236"}

function AllianceActiveAllRankView:create()
	local view = AllianceActiveAllRankView.new()
	Drequire("game.AllianceActive.AllianceActiveAllRankView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AllianceActiveAllRankView:initView()
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local now = getTimeStamp()
	self.aaCtrl = require("game.AllianceActive.AllianceActiveController").getInstance()
	self:setView()
	return true
end

function AllianceActiveAllRankView:setView()
	self.ui.m_titleTxt:setString(getLang(labelArr[1]))
	self.ui.m_textTitle1:setString(getLang(labelArr[2]))
	self.ui.m_textTitle2:setString(getLang(labelArr[3]))
	self:sendCmdGetData()
end

function AllianceActiveAllRankView:sendCmdGetData()
	-- 请求联盟活跃排行榜信息
	self.rkCtrl = Drequire("game.CommonPopup.commonRank.CommonRankController").new()
	local params = {
		type = "ali_activity",
		group = "local",
		page = 0,
		pageSize = 500,
		selfId = utils.getSelfUid(),
	}
	self.rkCtrl:reqData(params)
end

function AllianceActiveAllRankView:reloadInfo()
	local tbl = self.rkCtrl:getRankDataByGroup("local")
	-- dump(tbl, "AllianceActiveAllRankView:reloadInfo", 10)
	local myCountryRank = self.aaCtrl:getMyAllianceRank(tbl.rank)
	self.ui.m_rankTitle:setString(getLang("42500235") .. myCountryRank)

	local sourceData = tbl.rank or {}
	for k, v in pairs (sourceData) do 
		v.myRank = myCountryRank
		v.callback = function(x) self:onRewardButtonClick(tonumber(x)) end
	end
	self.ui:setTableViewDataSource("m_listTableView", sourceData)
end

function AllianceActiveAllRankView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.reloadInfo, "msg.CommonRankView.getLocalPlayerRank")
end

function AllianceActiveAllRankView:onExit()
	unregisterScriptObserver(self, "msg.CommonRankView.getLocalPlayerRank")
end

function AllianceActiveAllRankView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function AllianceActiveAllRankView:onRewardButtonClick(idx)
	self.m_idx = idx
	self:getRewardDataAndOpenView()
end

-- 获取奖励数据并打开奖励界面
function AllianceActiveAllRankView:getRewardDataAndOpenView()
	self.m_rewardIdTab = self.aaCtrl:getAllianceRankRdInfo()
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
		local rwdData = self.m_rewardIdTab[i].rwTbl
		for _, v in pairs(rwdData) do
			rewardTab[#rewardTab + 1] = v
		end
	end
	local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, index, getLang("107059"))
	PopupViewController:call("addPopupView", view)
end

return AllianceActiveAllRankView
