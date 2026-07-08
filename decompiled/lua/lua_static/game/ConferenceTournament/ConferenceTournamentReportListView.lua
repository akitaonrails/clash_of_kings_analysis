-- 联盟锦标赛战报界面
local ConferenceTournamentReportListView = class("ConferenceTournamentReportListView",
	function()
		return PopupBaseView:create()
	end
)

ConferenceTournamentReportListView.__index = ConferenceTournamentReportListView

function ConferenceTournamentReportListView:create(params)
	local view = ConferenceTournamentReportListView.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentReportListView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function ConferenceTournamentReportListView:initView(params)
	self.index = params
	self:sendCmdGetData()
	return true
end

function ConferenceTournamentReportListView:sendCmdGetData()
	utils.requestServer('allianceTournament.listMail', {{"index",CCInteger:create(self.index)}}, nil, function ( tbl )
        -- dump( tbl, 'allianceTournament.listMail,,,' , 10)
		self:setView(tbl)
    end )
end

function ConferenceTournamentReportListView:setView(tbl)
	self.reportList = tbl.array
	if self.reportList then
		table.sort(self.reportList,function ( a,b )
			return tonumber(a.now) > tonumber(b.now)
		end)
		local nameTemp = {}
		for k, v in ipairs (self.reportList) do
			if not nameTemp[v.name1] then
				nameTemp[v.name1] = 1 
			else
				nameTemp[v.name1] = nameTemp[v.name1] + 1
			end
			if not nameTemp[v.name2] then
				nameTemp[v.name2] = 1 
			else
				nameTemp[v.name2] = nameTemp[v.name2] + 1
			end
		end

		local nameTbl = {}
		for k, v in pairs (nameTemp) do
			local tmp = {
				name = k, 
				times = v,
				parent = self.ui.m_layerSelect
			}
			table.insert(nameTbl, tmp)
		end

		-- 插入"全部战报"条目
		table.insert(nameTbl, {name=getLang("52248395"), times=10000, parent=self.ui.m_layerSelect})

		table.sort(nameTbl,function ( a,b )
			return tonumber(a.times) > tonumber(b.times)
		end)
		self.nameTbl = nameTbl
		self.ui:setTableViewDataSource("m_listTableView1", self.reportList)
		self.ui:setTableViewDataSource("m_listTableView2", nameTbl)
	end
end

function ConferenceTournamentReportListView:refreshData(params)
	local tbl = dictToLuaTable(params)
	self.ui.m_lblName:setString(tbl and tbl.name)
	self.ui.m_layerSelect:setVisible(not self.ui.m_layerSelect:isVisible())
	if self.reportList and tbl.name then
		local sourceData = {}
		if tbl.name == getLang("52248395") then
			sourceData = self.reportList
		else
			for k, v in ipairs(self.reportList) do
				if v.name1 == tbl.name or v.name2 == tbl.name then
					table.insert(sourceData, v)
				end
			end
		end
		self.ui:setTableViewDataSource("m_listTableView1", sourceData)
		self.ui:setTableViewDataSource("m_listTableView2", self.nameTbl)
	end
end

function ConferenceTournamentReportListView:onClickChoose()
	self.ui.m_layerSelect:setVisible(not self.ui.m_layerSelect:isVisible())
end

function ConferenceTournamentReportListView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.refreshData, "MsgConferenceTournamentSearchReportCell")
end

function ConferenceTournamentReportListView:onExit()
	unregisterScriptObserver(self, "MsgConferenceTournamentSearchReportCell")
end

function ConferenceTournamentReportListView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return ConferenceTournamentReportListView
