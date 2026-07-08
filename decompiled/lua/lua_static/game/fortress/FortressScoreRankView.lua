--[[ 
    最强王国积分排行界面
    @author: Awen
    @date: 2022-02-07
 ]]
local FortressScoreRankView = class("FortressScoreRankView", function() return PopupBaseView:create() end)
require("game.fortress.FortressController")
function FortressScoreRankView.create()
    local view = FortressScoreRankView.new()
    Drequire("game.fortress.FortressScoreRankView_ui"):create(view, 0)
    view:initView()
    return view
end

function FortressScoreRankView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 208, true)
    
    self.tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
    self.tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.tableView:setDelegate()
    self.tableView:registerScriptHandler(function(table, idx) return self:cellSizeForTable(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.tableView:registerScriptHandler(function(table, idx) return self:tableCellAtIndex(table, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.tableView:registerScriptHandler(function(table) return self:numberOfCellsInTableView(table) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_nodeList:addChild(self.tableView)

    self.curStage = FortressController.getInstance():getCurStage()
    FortressController.getInstance():reqScoreRank(self.curStage)
end

function FortressScoreRankView:refresh(param)
    local index = param and tolua.cast(param,"CCInteger"):getValue() or self.curStage
    local showStage = FortressController.getInstance():getShowStage(self.curStage)
    self.data = {}
    for _,v in ipairs(FortressController.getInstance().ScoreRankData or {}) do
        if v.stage == index then
            table.insert(self.data, {type = 1, title = v.title, stage = v.stage, unfold = true})
            if showStage >= v.showStage then
                if showStage > v.showStage then
                    table.insert(self.data, {type = 2, title = "690325"})--690325=该阶段已结束
                else
                    table.insert(self.data, {type = 2, title = "9900151", endTime = v.endTime})--9900151=结束倒计时
                end

                if table.isNilOrEmpty(v.scoresArray1) == false and #v.scoresArray1 >= 1 then
                    table.insert(self.data, {type = 2, title = "150468"})--150468=顶尖王国
                    for ii,vv in ipairs(v.scoresArray1 or {}) do
                        vv.ranking = ii
                        vv.type = 3
                        table.insert(self.data, vv)
                    end
                end

                if table.isNilOrEmpty(v.scoresArray2) == false and #v.scoresArray2 >= 1 then
                    table.insert(self.data, {type = 2, title = "170972"})--170972=顶尖领主
                    for _,vv in ipairs(v.scoresArray2 or {}) do
                        vv.type = 3
                        table.insert(self.data, vv)
                    end
                end
            else
                table.insert(self.data, {type = 2, title = "690326"})--690326=当前还不是该排名阶段！
            end
        else
            table.insert(self.data, {type = 1, title = v.title, stage = v.stage})
        end
    end

    self.tableView:reloadData()
end

function FortressScoreRankView:cellSizeForTable(table, idx)
	idx = idx + 1
	if (idx > #self.data) then
		return 0, 0
	end
	local tid = self.data[idx]
    if tid.type == 2 then
        return 640, 50
    elseif tid.type == 3 then
        return 640, 70
    end
    return 640, 85
end

function FortressScoreRankView:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.data) then
		return nil
	end

	local cell = table:dequeueCell()
	local tid = self.data[idx]
	if cell then
		cell:refreshCell(tid, idx)
	else
		cell = Drequire("game.fortress.FortressScoreRankCell"):create(tid, idx)
	end

	return cell
end

function FortressScoreRankView:numberOfCellsInTableView(table)
	return #self.data
end

function FortressScoreRankView:onEnter()
    self:setTitleName(getLang("160694"))--160694=积分排行榜
    registerScriptObserver(self, self.refresh, "FortressScoreRankView:refresh")
	self:call("showCloseBtn", true)
end

function FortressScoreRankView:onExit()
    FortressController.getInstance().ScoreRankData = nil
    unregisterScriptObserver(self, "FortressScoreRankView:refresh")
end

return FortressScoreRankView