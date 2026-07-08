-- @Author: yanwei
-- @Date: 2020-11-23 09:56:28
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-04 16:46:38
-- 自动扫货功能结果展示
local FTAuctionSearchResult = class('FTAuctionSearchResult', PopupBaseView)
local REQNUM = 1
function FTAuctionSearchResult:create(tpe, price, sumNum)
    local view = FTAuctionSearchResult.new()
    Drequire("game.formationTrain.auction.FTAuctionSearchResult_ui"):create(view, 1)
    if view:initView(tpe, price, sumNum) then
        return view
    end
end

function FTAuctionSearchResult:initView(tpe, price, sumNum)
    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
    self.control = FormationTrainCtr:getInstance()
    self.m_type = tpe --1竞拍 2购买
    self.m_price = price --单价
    self.m_sumNum = sumNum --总共请求的次数
    self.m_nowNum = 0
    self.m_getNum = 0
    self.m_nowCost = {}--已花费
    self.m_stop = false
    self.m_data = {}
    self:createTableView()
    self:refreshBottom()
    self.ui.m_titleLabel:setString(getLang('6100023')) --一键购买
    self.ui.m_lblTips:setString(getLang('6100031'))--购买中
    if self.m_type == 1 then
        self.ui.m_titleLabel:setString(getLang('52082006')) --52082006=一键竞拍
        self.ui.m_lblTips:setString(getLang('52082007'))--52082007=竞拍中
    end
    return true
end

function FTAuctionSearchResult:createTableView()
	local tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(tableView)
    self.m_tableView = tableView
end

function FTAuctionSearchResult:reloadData( tv )
	-- 刷新tableview
    tv:reloadData()
    local maxOffset = tv:maxContainerOffset()
    local minOffset = tv:minContainerOffset()
    local nowOffset = maxOffset
    if nowOffset.y<minOffset.y then
        nowOffset.y = minOffset.y
    end
    tv:setContentOffset(nowOffset)
end



function FTAuctionSearchResult:cellSizeForTable(tab, idx)
    return 560, 150
end

function FTAuctionSearchResult:numberOfCellsInTableView(tab)
    return #self.m_data
end

function FTAuctionSearchResult:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.formationTrain.auction.FTAuctionSearchResultCell'):create(self.m_sumNum, self.m_type)
    end
    cell:refreshCell(self.m_data[idx+1], idx, self.m_nowCost[idx+1])
    return cell
end

function FTAuctionSearchResult:refreshBottom()
    -- 请求完成后刷新底部
    local stop = self.m_stop
    self.ui.m_nodeContinue:setVisible(not stop)
    self.ui.m_nodeStop:setVisible(stop)
end

function FTAuctionSearchResult:cancelSchedule(stop)
    if self.schedule then
        self:getScheduler():unscheduleScriptEntry(self.schedule)
        self.schedule = nil
    end
    if stop then
        self.m_stop = stop
    end
end

function FTAuctionSearchResult:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function FTAuctionSearchResult:onClickStop()
    self:cancelSchedule(true)
end

function FTAuctionSearchResult:onUpdate()
    -- body
    local cmdManager = self.control:getAuctionCmd()
    if self.m_type == 1 then
        cmdManager:reqQuickAuction(self.m_price, REQNUM, self.m_nowNum)
    else
        cmdManager:reqQuickBuy(self.m_price, REQNUM, self.m_nowNum)
    end
    self.m_nowNum = self.m_nowNum+REQNUM
    if self.m_nowNum>=self.m_sumNum then
        self:cancelSchedule()
    end
end

function FTAuctionSearchResult:onQuickBuy(tbl)
    local status = tonumber(tbl.status) or 0
    local ftObjs = tbl.ftObjs or {}
    for i,v in ipairs(ftObjs) do
        self.m_data[#self.m_data+1] = v
        local price = tonumber(v.buyPrice)
        if self.m_type == 1 then
            price = tonumber(v.auctionPrice) or 0
            if price == 0 then
                price = tonumber(v.initPrice)
            end
        end
        if #self.m_nowCost <= 0 then
            table.insert(self.m_nowCost, price)
        else
            table.insert(self.m_nowCost, price+self.m_nowCost[#self.m_nowCost])
        end
    end
    self.m_getNum = self.m_getNum + #ftObjs
    if status == 0 or self.m_getNum>=self.m_sumNum then
        self:cancelSchedule(true)
    end

    self:reloadData(self.m_tableView)
    self:refreshBottom()
    if #self.m_data<=0 then
        self.ui.m_lblNone:setVisible(true)
    end
end

function FTAuctionSearchResult:onQuickAuction( tbl )
    -- 竞拍
    self:onQuickBuy(tbl)
end

function FTAuctionSearchResult:onEnter()
    gNotifierCenter:listen(Events.FTAuctionQuickBuy, self.onQuickBuy, self)
    gNotifierCenter:listen(Events.FTAuctionQuickAuction, self.onQuickAuction, self)

    self.schedule = self:getScheduler():scheduleScriptFunc(function(dt) self:onUpdate() end, 1, false)
    self:onUpdate()
end

function FTAuctionSearchResult:onExit()
    gNotifierCenter:ignoreScope(self)
    self:cancelSchedule(true)
end

return FTAuctionSearchResult