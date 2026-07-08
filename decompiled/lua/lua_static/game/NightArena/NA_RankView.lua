--[[ 
    决战暗影岛:排行榜界面
    @author: Awen
 ]]
local NA_RankView = class("NA_RankView", PopupBaseView)
local NA_Controller = require("game.NightArena.NA_Controller").getInstance()

function NA_RankView.create(isExit)
    local view = NA_RankView.new()
    Drequire("game.NightArena.NA_RankView_ui"):create(view, 0)
    view:initView(isExit)
    return view
end

function NA_RankView:initView(isExit)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    self.isExit = isExit
    registerTouchHandler(self)

    self.ui.m_btnClose:setVisible(not isExit)
    self.ui.m_btnExit:setVisible(isExit)
    local size = self.ui.m_nodeList:getContentSize()
    if isExit then
        size.height = size.height - 65
        self.ui.m_nodeList:setContentSize(size)
    end

    self.m_tableView = cc.TableView:create(size)
    local cellSizeForTable = function(tab, idx)
        return self:cellSizeForTable(tab, idx)
    end
    local tableCellAtIndex = function(tab, idx)
        return self:tableCellAtIndex(tab, idx)
    end
    local numberOfCellsInTableView = function(tab)
        return self:numberOfCellsInTableView(tab)
    end

    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_nodeList:addChild(self.m_tableView)

    NA_Controller:reqRank()
    self:refreshView()
end

function NA_RankView:refreshView()
    self.data = NA_Controller.RankData
    if table.isNilOrEmpty(self.data) then
        self.ui.m_noDataText:setVisible(true)
    else
        self.ui.m_noDataText:setVisible(false)
        self.m_tableView:reloadData()
    end
end

function NA_RankView:cellSizeForTable(view, idx)
    return 500, 68
end

function NA_RankView:tableCellAtIndex(view, idx)
    idx = idx+1
    local data = self.data
    if idx > #data then
        return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then
        cell:refreshCell(self.data[idx], idx)
    else
        cell = Drequire("game.NightArena.NA_RankCell"):create(self.data[idx], idx)
    end
    return cell
end

function NA_RankView:numberOfCellsInTableView(view, idx)
    if self.data then
        return #self.data
    end
    return 0
end

function NA_RankView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
    registerScriptObserver(self, self.refreshView, "NA_RankView:refreshView")
end

function NA_RankView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
    unregisterScriptObserver(self, "NA_RankView:refreshView")
end

function NA_RankView:onClickBtnExit()
    self.ui.m_btnExit:setEnabled(false)
    NA_Controller:reqExitBattle()
end

function NA_RankView:onClickBtnClose()
    self:closeSelf()
end

-------------------------------------------------------------- 
function NA_RankView:onTouchBegan(x, y)
    if (not self.isExit) and isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        return true
    end
    return false
end

function NA_RankView:onTouchMoved(x, y)
end

function NA_RankView:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        self:onClickBtnClose()
    end
end

return NA_RankView