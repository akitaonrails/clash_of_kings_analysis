-- 王国星级排行榜
local CountryStarRankView = class("CountryStarRankView",
	function()
		return PopupBaseView:create()
	end
)
CountryStarRankView.__index = CountryStarRankView

local labelArr = {
	{"115825", "4502055"}, -- type =1
}

function CountryStarRankView:create(params)
	local view = CountryStarRankView.new()
	Drequire("game.rank.CountryStarRankView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function CountryStarRankView:initView(params)
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local now = getTimeStamp()
	self.ctrl = require("game.rank.CountryStarRankController").getInstance()
	self.m_params = params
	self.m_type = self.m_params.type
	self:setView()
	return true
end

function CountryStarRankView:setView()
	self.ui.m_titleTxt:setString(self.m_params.title)
	self.ui.m_textTitle1:setString(getLang(labelArr[self.m_type][1]))
	self.ui.m_textTitle2:setString(getLang(labelArr[self.m_type][2]))

	if CCCommonUtilsForLua:isFunOpenByKey("star_achievement") then
		self.ui.m_nodeAchieveReward:setVisible(true)
	end
	self:sendCmdGetData()
end

function CountryStarRankView:sendCmdGetData()
	self.ctrl:requestData(self.m_type)
end

function CountryStarRankView:reloadInfo(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "CountryStarRankView:reloadInfo", 10)
	local sourceData = tbl.rank or {}
	for k, v in pairs(sourceData) do
		v.type = self.m_type
	end
	self.ui:setTableViewDataSource("m_listTableView", sourceData)

	if self.m_type == 1 then
		local myCountryRank = self.ctrl:getMyCountryRank(sourceData)
		self.ui.m_rankTitle:setString(getLang("623988", myCountryRank))
	end
end

function CountryStarRankView:onEnter()
	UIComponent:call("showPopupView", 1)
	local function callback1(params)
		self:reloadInfo(params)
	end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MsgCountryStarRankCommand")
end

function CountryStarRankView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgCountryStarRankCommand")
end

function CountryStarRankView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function CountryStarRankView:onClickAchieveReward()
	Drequire ("game.role.WallOfHonor")
    local openType = 0
    local view = WallOfHonor:create(openType)
    PopupViewController:call("addPopupInView", view)
end

return CountryStarRankView
