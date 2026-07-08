-- 远征捐献排行榜
local ExpeditionDonateRankView = class('ExpeditionDonateRankView', PopupBaseView)

function ExpeditionDonateRankView:create()
    local view = ExpeditionDonateRankView.new()
    Drequire("game.fortress.donate.ExpeditionDonateRankView_ui"):create(view, 1, viewSize)
    if view:initView() then
        return view
    end
end

function ExpeditionDonateRankView:initView()
    self.ctrl = require("game.fortress.donate.ExpeditionDonateController").getInstance()
    self.data = {}
    self.ctrl:reqRankInfo()
    return true
end

function ExpeditionDonateRankView:refreshRankView(tbl)
    self.ui.m_timeTitleText:setString(getLang("171029", getLang("170042")))
    if tbl.selfrank and tbl.selfrank.rank then
        local rankStr = atoi(tbl.selfrank.rank) <= 0 and getLang("52441246") or tbl.selfrank.rank
        self.ui.m_timeTitleText:setString(getLang("171029", rankStr))
    end

    self:createTableView()

    if not table.isNilOrEmpty(tbl.rank) then
        self.data = {}
        for k, v in ipairs(tbl.rank) do
            local tmp = {
                type = 3,
                ranking = v.rank,
                score = v.score,
                serverId = v.sid,
                uid = v.uid,
                name = v.u_info.name,
                abbr = v.u_info.abbr,
                pic = v.u_info.pic,
                picfraId = v.u_info.picfraId,
                picVer = v.u_info.picVer,
            }
            
            table.insert(self.data, tmp)
        end
        table.sort(self.data, function (a, b)
            return atoi(a.ranking) < atoi(b.ranking)
        end)

        self.tableView:reloadData()
    end
end

function ExpeditionDonateRankView:createTableView()
    self.tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
    self.tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.tableView:setDelegate()
    self.tableView:registerScriptHandler(function(table, idx) return self:cellSizeForTable(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.tableView:registerScriptHandler(function(table, idx) return self:tableCellAtIndex(table, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.tableView:registerScriptHandler(function(table) return self:numberOfCellsInTableView(table) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_nodeList:addChild(self.tableView)
end

function ExpeditionDonateRankView:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.data) then
		return 0, 0
	end
    return 640, 70
end

function ExpeditionDonateRankView:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.data) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.data[idx]
    tid.serverId= ""
	if cell then
		cell:refreshCell(tid, idx)
	else
		cell = Drequire("game.fortress.FortressScoreRankCell"):create(tid, idx)
	end

	return cell
end

function ExpeditionDonateRankView:numberOfCellsInTableView(table)
	return #self.data
end

function ExpeditionDonateRankView:onEnter()
    gNotifierCenter:listen("ExpeditionDonateRank_refresh", self.refreshRankView, self)
end

function ExpeditionDonateRankView:onExit()
    gNotifierCenter:ignoreScope(self)
end




return ExpeditionDonateRankView