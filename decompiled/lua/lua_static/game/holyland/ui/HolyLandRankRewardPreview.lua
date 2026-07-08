HolyLandRankRewardPreview = class("HolyLandRankRewardPreview", PopupBaseView)

HolyLandRankRewardCell = class("HolyLandRankRewardCell", cc.Layer)

function HolyLandRankRewardCell:ctor()
    Drequire("game.holyland.ui.HolyLandRewardCell1_ui"):create(self, 1)
    self:createTableView()
end

function HolyLandRankRewardCell:createTableView()
    local tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
    self.ui.m_pNodeList:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:numberOfCellsInTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()

    self.tableView = tableView
end

function HolyLandRankRewardCell:cellSizeForTable(tab, idx)
    return 90, 60
end

function HolyLandRankRewardCell:cellAtIndex(tab, idx)
    idx = idx + 1
    local info = self.rewardData[idx]
    local cell = cc.Layer:create()
    Drequire("game.chapter.ChapterRewardCell_ui"):create(cell)
    LibaoCommonFunc.createRewardItemInfo(info, cell.ui.m_picNode, 96, nil, nil, nil, true)
    cell.ui.m_numLabel:setString('x'..(info.value.count or info.value.num))
    cell:setScale(0.7)
    return cell
end

function HolyLandRankRewardCell:numberOfCellsInTableView(tab, idx)
    if self.rewardData then
        return #self.rewardData
    end
    return 0
end

function HolyLandRankRewardCell:refreshCell(data)
    if data.first == data.last then
        self.ui.m_numLab:setVisible(false)
        self.ui.m_pRankSp:setVisible(true)
        self.ui.m_pRankSp:setSpriteFrame(string.format("hanshuang_icon_paiming%d.png", data.first))
    else
        self.ui.m_numLab:setVisible(true)
        self.ui.m_pRankSp:setVisible(false)
        self.ui.m_numLab:setString(string.format("%d-%d", data.first, data.last))
    end
    local reward = GlobalData:call("getCachedRewardData", data.reward)
    if reward then
        self.rewardData = arrayToLuaTable(reward)
        self.tableView:reloadData()
    end
end

function HolyLandRankRewardPreview:ctor(rankRewardConfig)
    self.randRewardConfig = rankRewardConfig
    Drequire("game.holyland.ui.HolyLandRankRewardPreview_ui"):create(self, 0)
    self.ui.m_titleLabel:setString(getLang("350405"))
    self.ui.m_pTip:setString(getLang("52585073"))       -- 奖励通过邮件发放

    self.ui.m_pRankLabel:setString(getLang("170008"))   -- 排名
    self.ui.m_pRewardsLabel:setString(getLang("102139"))    -- 奖励

    self:createTableView()
end

function HolyLandRankRewardPreview:createTableView()
    local tableView = cc.TableView:create(self.ui.m_pTableViewNode:getContentSize())
    self.ui.m_pTableViewNode:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellsInRewardsTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()
    self.rewardsTableView = tableView
end

function HolyLandRankRewardPreview:cellSizeForTable(tab, idx)
    return 534,110
end

function HolyLandRankRewardPreview:cellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = HolyLandRankRewardCell.new()
    end
    cell:refreshCell(self.randRewardConfig[idx])
    return cell
end

function HolyLandRankRewardPreview:cellsInRewardsTableView(tab, idx)
    return #self.randRewardConfig
end

function HolyLandRankRewardPreview:onCloseButtonClick()
    self:closeSelf()
end

return HolyLandRankRewardPreview