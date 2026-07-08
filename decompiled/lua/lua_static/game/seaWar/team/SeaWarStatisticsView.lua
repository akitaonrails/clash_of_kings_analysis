-- 新海域阵营统计详情
local SeaWarStatisticsView = class( "SeaWarStatisticsView", function() return PopupBaseView:create() end)

function SeaWarStatisticsView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar2_face")
	local view = SeaWarStatisticsView.new()
	Drequire("game.seaWar.team.SeaWarStatisticsView_ui"):create(view, 1)
	view:initView()
	return view
end

function SeaWarStatisticsView:initView()
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	self.endTime = 0
	self.tab = 1
	self.unionData = {}
	self.ui:setTableViewDataSource("m_tvTab", {})
	self.ui.m_btnPoint:setVisible(self.swCtrl.carry1v7)
	self.swCtrl:reqFightKingRankInfo("campKsvksRank")
end

function SeaWarStatisticsView:updateTab(data)
	if data.sIdx then
		self.tab = data.sIdx
		self:reloadTabView()
	end
end

function SeaWarStatisticsView:reloadTabView()
	local campId = ""
	local showData = {}
	table.insert(showData, {type = 1, sIdx = self.tab})
	for k, v in ipairs(self.tvData) do
		self.endTime = atoi(v.endTime)/1000
		v.sIdx = self.tab 
		if atoi(v.rank) == self.tab - 1 then
			campId = v.campId
		end
		v.type = 2
		table.insert(showData, v)
	end
	local offset = self.ui.m_tvTab:getContentOffset()
	self.ui:setTableViewDataSource("m_tvTab", showData)
	if offset then
		self.ui.m_tvTab:setContentOffset(offset)
	end
	if not string.isNilOrEmpty(campId) then
		self.swCtrl:reqFightKingRankInfo(campId)
	else
		self:refreshContentView({rank = self.tvData})
	end
end

function SeaWarStatisticsView:refreshTabView(data)
	self.tvData = data.rank or {}
	self:updateUnionData(data.rank)
	self:reloadTabView()
end

function SeaWarStatisticsView:refreshContentView(data)
	local tvData = data.rank or {}
	self.ui:setTableViewDataSource("m_tvContent", tvData)
end

function SeaWarStatisticsView:updateUnionData(rank)
	self.unionData = {}
	for k, v in ipairs(rank) do
		if table.isNilOrEmpty(self.unionData[v.unionId]) then
			self.unionData[v.unionId] = {}
		end
		table.insert(self.unionData[v.unionId], v)
	end
end

function SeaWarStatisticsView:onClickKingBuff()
	local params = {
		needRequest = true
	}
    local view = Drequire("game.seaWar.SW_MainInfoDetailView"):create(params)
    PopupViewController:addPopupView(view)
end

function SeaWarStatisticsView:onClickBtnPoint()
	local view = Drequire("game.seaWar.team.SeaWarStatisticsPointsView"):create(self.unionData)
	PopupViewController:addPopupView(view)
end

function SeaWarStatisticsView:onClickBtnInfo()
	local params = {}
    params.title = getLang("102271")
    params.info = getLang("80000288") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SeaWarStatisticsView:update()
	local now = GlobalData:call("getTimeStamp")
    if self.endTime > 0 then
        if now < self.endTime then
            self.ui.m_tipTxt:setString(getLang("138560"))
            local leftTime = math.max(0, self.endTime - now)
            self.ui.m_timeTxt:setString(getLang("140060", CC_SECTOA(leftTime)))
        else
            self.ui.m_tipTxt:setString(getLang("140095"))
            self.ui.m_timeTxt:setString("")
        end
    else
        self.ui.m_tipTxt:setString(getLang("140095"))
        self.ui.m_timeTxt:setString("")
    end
end

function SeaWarStatisticsView:onEnter()
	gNotifierCenter:listen("MsgUpdateFightKingRankTabInfo", self.refreshTabView, self)
	gNotifierCenter:listen("MsgUpdateFightKingRankInfo", self.refreshContentView, self)
	gNotifierCenter:listen("MsgUpdateSeaWarStatisticsTab", self.updateTab, self)
	self.entry = scheduleLuaScriptFunc(self, self.update)
end

function SeaWarStatisticsView:onExit()
	gNotifierCenter:ignoreScope(self)
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

return SeaWarStatisticsView