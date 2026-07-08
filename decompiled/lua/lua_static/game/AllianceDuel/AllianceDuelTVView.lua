-- 联盟对决TV界面
local AllianceDuelTVView = class("AllianceDuelTVView",
	function()
		return PopupBaseView:create()
	end
)

AllianceDuelTVView.__index = AllianceDuelTVView

function AllianceDuelTVView:create()
	local view = AllianceDuelTVView.new()
	Drequire("game.AllianceDuel.AllianceDuelTVView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AllianceDuelTVView:initView()
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.m_curTvPeriod = self.adCtrl.m_curTvPeriod
	if self.m_curTvPeriod == 1 then -- 荣誉期
		self.ui.m_lblSubTitle:setString(getLang("624071"))
	else -- 投票期
		self.ui.m_lblSubTitle:setString(getLang("624070"))
	end
	self:sendCmdGetData()
	return true
end

function AllianceDuelTVView:sendCmdGetData()
	if self.m_curTvPeriod == 1 then -- 荣誉期
		local params = {period=self.adCtrl.period-1}
		self.adCtrl:requestData(self.adCtrl:getMsgStr("top"), params)
	else -- 投票期
		self.adCtrl:requestData(self.adCtrl:getMsgStr("tv"))
	end
end

function AllianceDuelTVView:refreshData(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceDuelTVView:refreshData", 10)
	local sourceData = {}
	if tbl.tvAry then
		sourceData = self:parseArrayData(tbl.tvAry)
	elseif tbl.topTVAry then
		sourceData = self:parseArrayData(tbl.topTVAry)
	end
	self.ui:setTableViewDataSource("m_listTableView", sourceData)
end

function AllianceDuelTVView:parseArrayData(infoArr)
	for i=1, #infoArr do 
		local pre_info = infoArr[i]
		pre_info.leftName = "COK_ROBBOT"
		pre_info.rightName = "COK_ROBBOT"
		pre_info.leftIcon = ""
		pre_info.rightIcon = ""
		pre_info.leftCountry = "UN"
		pre_info.rightCountry = "UN"
		if pre_info.lInfo and pre_info.lInfo ~= "" then
			local data = utils.jsonDecode(pre_info.lInfo)
			pre_info.leftName = data.name
			pre_info.leftIcon = data.icon
			pre_info.leftCountry = data.cty
			pre_info.laid = data.uid
			pre_info.lsid = data.sid or 1
		end
		if pre_info.rInfo and pre_info.rInfo ~= "" then
			local data = utils.jsonDecode(pre_info.rInfo)
			pre_info.rightName = data.name
			pre_info.rightIcon = data.icon
			pre_info.rightCountry = data.cty
			pre_info.raid = data.uid
			pre_info.rsid = data.sid or 1
		end
	end
	return infoArr
end

function AllianceDuelTVView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.refreshData, "MsgAllianceDuelTVInfoCommand")
	registerScriptObserver(self, self.refreshData, "MsgAllianceDuelTVTopCommand")
	local function callback()
		self:sendCmdGetData()
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MsgAllianceDuelThumbCommand")
end

function AllianceDuelTVView:onExit()
	unregisterScriptObserver(self, "MsgAllianceDuelTVInfoCommand")
	unregisterScriptObserver(self, "MsgAllianceDuelTVTopCommand")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgAllianceDuelThumbCommand")
end

function AllianceDuelTVView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return AllianceDuelTVView
