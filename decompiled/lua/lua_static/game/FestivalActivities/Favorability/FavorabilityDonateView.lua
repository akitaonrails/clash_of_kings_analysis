local FavorabilityDonateView = class("FavorabilityDonateView", PopupBaseView)


function FavorabilityDonateView:create(actId)
    local view = FavorabilityDonateView.new(actId)
    Drequire("game.FestivalActivities.Favorability.FavorabilityDonateView_ui"):create(view, 1)
    if view:initView() then return view end
end

function FavorabilityDonateView:ctor(actId)
    self.actId = actId
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
end

function FavorabilityDonateView:initView()
    self:updateUI()
    self.ui.m_titleTxt:setString(getLang("650166"))
    return true
end

function FavorabilityDonateView:updateUI()
    local data = self.ctrl:getData(self.actId)
	if not data then
		return
    end
    
    self.ui.m_contentTxt:setString(getLang("650171", CC_CMDITOA(data.score)))
    self.ui.m_limitTxt:setString(getLang("650170", CC_CMDITOA(data.todayGetScore), CC_CMDITOA(data.todayGetScoreLimit)))
    
    local rate = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para7")
    for index, item in ipairs(data.donateList) do
        item.score = item.score * atoi(rate)
    end
    self.ui:setTableViewDataSource("m_listTableView", data.donateList)
end

function FavorabilityDonateView:donate(params)
    local tbl = dictToLuaTable(params)
	if tbl.itemId and tbl.count then
	    self.ctrl:donate(self.actId, tbl.itemId, tbl.count)
	end
end

function FavorabilityDonateView:onEnter()
    local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
    registerScriptObserver(self, self.donate, "favorability_donate_notify")
end

function FavorabilityDonateView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
    unregisterScriptObserver(self, "favorability_donate_notify")
end

return FavorabilityDonateView