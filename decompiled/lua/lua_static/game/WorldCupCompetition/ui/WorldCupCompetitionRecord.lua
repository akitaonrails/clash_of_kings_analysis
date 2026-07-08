local WorldCupCompetitionRecord = class("WorldCupCompetitionRecord", function()
    return PopupBaseView:create()
end)

local MSG_BET_RECORD = "fifa2026WorldCupGuess.betRecord"

local WorldCupCompetitionCtlCls = require("game.WorldCupCompetition.WorldCupCompetitionCtl")

local HEADER_H = 93
local SUMMARY_BAND_H = HEADER_H + 6
local RECORD_SUMMARY_DETAIL_GAP = 12
local DETAIL_TOP_H = 48
local DETAIL_ROW_H = 78
local DETAIL_MAX_VISIBLE_ROWS = 4
local kInnerDetailOuterListRecoverTag = 91357202

local function safeNum(v)
    local n = tonumber(v)
    if n == nil then
        return 0
    end
    return n
end

local function formatProfitStr(m)
    local n = safeNum(m)
    if n > 0 then
        return "+" .. tostring(n)
    end
    return tostring("- -")
end

local function outcomeLabelColor(guess,out)
    local str = string.split(guess,"|")
     local s = str[1]
    if s == out then
        return cc.c3b(230, 64, 64)
    end
    if s ~= out then
        return cc.c3b(64, 190, 110)
    end
   
    return cc.c3b(168, 168, 168)
end

local function profitLabelColor(m)
    local n = safeNum(m)
    if n > 0 then
        return cc.c3b(230, 64, 64)
    end
    if n <= 0 then
        return cc.c3b(64, 190, 110) 
    end
    return cc.c3b(118, 118, 118)
end


-- —— 投注记录摘要行（只负责加载 RecordCell CCB + 绑定数据 / 排布） ——

local WorldCupCompetitionRecordCell = class("WorldCupCompetitionRecordCell", function()
    return cc.Node:create()
end)

function WorldCupCompetitionRecordCell:create(recordView, rowIndex)
    local n = WorldCupCompetitionRecordCell.new()
    n.m_recordView = recordView
    n.m_rowIndex = rowIndex
    return n
end

function WorldCupCompetitionRecordCell:loadSummaryUi()
    if self.m_summaryUiLoaded then
        return
    end
    self.m_summaryUiLoaded = true
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionRecordCell_ui"):create(self, 0)
end

function WorldCupCompetitionRecordCell:onOpenClick()
    if self.m_recordView and self.m_rowIndex ~= nil then
        self.m_recordView:toggleExpand(self.m_rowIndex)
    end
end

function WorldCupCompetitionRecordCell:refreshSummary(rec, expanded)
    rec = rec or {}
    if self.ui.m_pLabelTTF42 and not tolua.isnull(self.ui.m_pLabelTTF42) then
        self.ui.m_pLabelTTF42:setString(tostring(rec.tag or ""))
    end
    if self.ui.m_pLabelTTF43 and not tolua.isnull(self.ui.m_pLabelTTF43) then
        local m = tonumber(rec.m) or 0
        self.ui.m_pLabelTTF43:setString(m > 0 and getLang("53171905") or getLang("53171907"))
        self.ui.m_pLabelTTF43:setColor(profitLabelColor(rec.m))
    end
    if self.ui.m_pLabelTTF44 and not tolua.isnull(self.ui.m_pLabelTTF44) then
        self.ui.m_pLabelTTF44:setString(formatProfitStr(rec.m))
        self.ui.m_pLabelTTF44:setColor(profitLabelColor(rec.m))
    end
    if self.ui.m_pSprite45 and not tolua.isnull(self.ui.m_pSprite45) then
        self.ui.m_pSprite45:setRotation(expanded and 180 or 0)
    end
end

function WorldCupCompetitionRecordCell:layoutSummaryBand(expandH, gap)
    if self.ui.nodeccb and not tolua.isnull(self.ui.nodeccb) then
        self.ui.nodeccb:setAnchorPoint(cc.p(0, 0))
        self.ui.nodeccb:setPosition(cc.p(0, expandH + gap))
    end
end

-- —— 展开区：RecordCellContent CCB + m_listNode 内 TableView，行用 WorldCupPlaceBetCell_ui ——

local function getGuessStateDisplay(state)
    if state == "HOME" then
        return getLang("53171905")
    elseif state == "DRAW" then
        return getLang("53171906")
    elseif state == "AWAY" then
        return getLang("53171907")
    end
    return tostring(state or "")
end

local WorldCupCompetitionRecordBetRowCell = class("WorldCupCompetitionRecordBetRowCell", function()
    return cc.TableViewCell:new()
end)

function WorldCupCompetitionRecordBetRowCell:create(detail, idx)
    local c = WorldCupCompetitionRecordBetRowCell.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupPlaceBetCell_ui"):create(c, 0)
    c:refreshCell(detail, idx)
    return c
end

function WorldCupCompetitionRecordBetRowCell:refreshCell(detail, idx)
    detail = detail or {}
    local home = tostring(detail.homeSide or "")
    local away = tostring(detail.awaySide or "")

    local homeName = WorldCupCompetitionCtlCls:getInstance():getNameByCode(detail.homeSide) 
	local awayName = WorldCupCompetitionCtlCls:getInstance():getNameByCode(detail.awaySide) 
	
    if self.ui.m_abbreviationL and not tolua.isnull(self.ui.m_abbreviationL) then
        self.ui.m_abbreviationL:setString(getLang(homeName.nameid))
    end
    if self.ui.m_abbreviationR and not tolua.isnull(self.ui.m_abbreviationR) then
        self.ui.m_abbreviationR:setString(getLang(awayName.nameid))
    end

    local nationL = WorldCupCompetitionCtlCls.getTeamFlagFrameName(home)
    local nationR = WorldCupCompetitionCtlCls.getTeamFlagFrameName(away)
    if self.ui.m_nationL and not tolua.isnull(self.ui.m_nationL) then
        local sf = nationL and CCLoadSprite:call("getSF", nationL .. ".png")
        if sf then
            self.ui.m_nationL:setSpriteFrame(sf)
        end
    end
    if self.ui.m_nationR and not tolua.isnull(self.ui.m_nationR) then
        local sf = nationR and CCLoadSprite:call("getSF", nationR .. ".png")
        if sf then
            self.ui.m_nationR:setSpriteFrame(sf)
        end
    end

    if self.ui.m_pLabelTTF41 and not tolua.isnull(self.ui.m_pLabelTTF41) then
        self.ui.m_pLabelTTF41:setString("VS")
    end

    local guess = detail.guess
    local setout = tostring(detail.setout or "")
    local guessStr = tostring(guess or "")
    local stateText = getGuessStateDisplay(setout)
    if setout ~= "" then
        --stateText = stateText .. " / " .. setout
    end
    if self.ui.m_stateLab and not tolua.isnull(self.ui.m_stateLab) then
        self.ui.m_stateLab:setString(stateText)
        self.ui.m_stateLab:setColor(outcomeLabelColor(guessStr,setout))
    end

    if self.ui.m_colorBg and not tolua.isnull(self.ui.m_colorBg) then
        self.ui.m_colorBg:setVisible(idx % 2 == 1)
    end
end

local WorldCupCompetitionRecordCellContent = class("WorldCupCompetitionRecordCellContent", function()
    return cc.Node:create()
end)

function WorldCupCompetitionRecordCellContent:create()
    local n = WorldCupCompetitionRecordCellContent.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionRecordCellContent_ui"):create(n, 0)
    n.m_details = {}
    n.m_recordView = nil
    return n
end

function WorldCupCompetitionRecordCellContent:setRecordView(recordView)
    self.m_recordView = recordView
end

function WorldCupCompetitionRecordCellContent:scrollViewDidScroll(view)
    if self.m_recordView and self.m_recordView.pauseOuterListForInnerDetailScroll then
        self.m_recordView:pauseOuterListForInnerDetailScroll()
    end
end

function WorldCupCompetitionRecordCellContent:layoutRoot(listW, expandH)
    self:setContentSize(cc.size(listW, expandH))
    if self.ui.nodeccb and not tolua.isnull(self.ui.nodeccb) then
        self.ui.nodeccb:setAnchorPoint(cc.p(0, 0))
        self.ui.nodeccb:setPosition(cc.p(0, 0))
    end
end

--- 与 expandHeightForRecord 一致：至少 1 行占位，最多 4 行 visible 高度
function WorldCupCompetitionRecordCellContent:visibleRowCount()
    local n = #self.m_details
    if n <= 0 then
        n = 1
    end
    return math.min(n, DETAIL_MAX_VISIBLE_ROWS)
end

--- m_listNode / m_bgColor 高度 = 实际展示行数 * 行高（最多 4 行）
function WorldCupCompetitionRecordCellContent:syncListAreaLayout(listW,expandH)
    local visibleRows = self:visibleRowCount()
    local listH = visibleRows * DETAIL_ROW_H
    local innerW = math.max(1, math.min(534, listW - 16))

    if self.ui.m_listNode and not tolua.isnull(self.ui.m_listNode) then
        self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width, listH))
    end
    if self.ui.m_bgColor and not tolua.isnull(self.ui.m_bgColor) then
        local colorH = self.ui.m_listNode:getContentSize().height + DETAIL_TOP_H
        self.ui.m_bgColor:setContentSize(cc.size(self.ui.m_bgColor:getContentSize().width, colorH))
        --self.ui.m_bgColor:setPositionY(colorH / 2 + 5)
        self.ui.m_titileNode:setPositionY(colorH - DETAIL_TOP_H + 6)
        self.ui.m_listNode:setPositionY(0)
        self.ui.m_rootNode:setPositionY(expandH - self.ui.m_bgColor:getContentSize().height)
    end

    return innerW, listH
end

function WorldCupCompetitionRecordCellContent:ensureTableView()
    if self.m_tableView and not tolua.isnull(self.m_tableView) then
        return
    end
    local listNode = self.ui.m_listNode
    if not listNode or tolua.isnull(listNode) then
        return
    end
    local sz = listNode:getContentSize()
    self.m_cellW = sz.width
    self.m_cellH = DETAIL_ROW_H
    self.m_tableView = cc.TableView:create(sz)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:setAnchorPoint(cc.p(0, 0))
    self.m_tableView:setPosition(cc.p(0, 0))
    listNode:addChild(self.m_tableView)
    if self.m_tableView.setSwallowsTouches then
        self.m_tableView:setSwallowsTouches(true)
    end

    local owner = self
    self.m_tableView:registerScriptHandler(function(view)
        owner:scrollViewDidScroll(view)
    end, cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tableView:registerScriptHandler(function()
        return owner.m_cellW, owner.m_cellH
    end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function()
        local n = #owner.m_details
        if n <= 0 then
            return 1
        end
        return n
    end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(function(tv, idx)
        return owner:tableRowAtIndex(tv, idx)
    end, cc.TABLECELL_SIZE_AT_INDEX)
end

function WorldCupCompetitionRecordCellContent:tableRowAtIndex(tv, idx)
    local cell = tv:dequeueCell()
    local rowIdx = idx + 1
    local detail = self.m_details[rowIdx] or {}
    if cell then
        cell:refreshCell(detail, rowIdx)
    else
        cell = WorldCupCompetitionRecordBetRowCell:create(detail, rowIdx)
    end
    return cell
end

--- @param details table 场次明细列表（homeSide / awaySide / guess / setout）
function WorldCupCompetitionRecordCellContent:refresh(details, listW, expandH)
    self.m_details = details or {}
    --self:layoutRoot(listW, expandH)
    local innerW, listH = self:syncListAreaLayout(listW,expandH)
    self.m_cellW = innerW
    self.m_cellH = DETAIL_ROW_H
    self:ensureTableView()
    if not self.m_tableView or tolua.isnull(self.m_tableView) then
        return
    end
    self.m_tableView:setViewSize(cc.size(innerW, listH))
    self.m_tableView:reloadData()
    local n = #self.m_details
    local needScroll = n > DETAIL_MAX_VISIBLE_ROWS
    self.m_tableView:setTouchEnabled(needScroll)
    if self.m_tableView.setSwallowsTouches then
        self.m_tableView:setSwallowsTouches(needScroll)
    end

    local layerLeft = cc.LayerColor:create(cc.c4b(0x2a, 0x29, 0x2f, 0xFF), 10, 100)
	layerLeft:ignoreAnchorPointForPosition(false)
	layerLeft:setPosition(cc.p(0, 0))
	layerLeft:setAnchorPoint(cc.p(0, 1))
	self:addChild(layerLeft)

end

function WorldCupCompetitionRecord:create(requestCode)
    local view = WorldCupCompetitionRecord.new()
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCupCompetition_face")
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionRecord_ui"):create(view, 0)
    if view:initView(requestCode) then
        return view
    end
end

function WorldCupCompetitionRecord:showPopup(requestCode)
    local view = WorldCupCompetitionRecord:create(requestCode or "")
    if view then
        PopupViewController:call("addPopupView", view)
    end
    return view
end

function WorldCupCompetitionRecord:initView(requestCode)
    self.m_requestCode = tostring(requestCode or "")
    self.m_recordArr = {}
    self.m_openIndex = nil
    self.m_cmd = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance():getCmd()
    self.m_totalProfit = 0

    self.ui.m_mainTitle:setString(getLang("53171814"))

    self:initTableView()
    self:requestData()
    return true
end

function WorldCupCompetitionRecord:onEnter()
    gNotifierCenter:listen(MSG_BET_RECORD, self.onBetRecordNotify, self)
end

function WorldCupCompetitionRecord:onExit()
    gNotifierCenter:ignore(MSG_BET_RECORD, self.onBetRecordNotify, self)
    self:stopActionByTag(kInnerDetailOuterListRecoverTag)
    if self.m_tableView and not tolua.isnull(self.m_tableView) then
        self.m_tableView:setTouchEnabled(true)
    end
end

function WorldCupCompetitionRecord:pauseOuterListForInnerDetailScroll()
    if not self.m_tableView or tolua.isnull(self.m_tableView) then
        return
    end
    self.m_tableView:setTouchEnabled(false)
    self:stopActionByTag(kInnerDetailOuterListRecoverTag)
    local seq = cc.Sequence:create(
        cc.DelayTime:create(0.15),
        cc.CallFunc:create(function()
            if self.m_tableView and not tolua.isnull(self.m_tableView) then
                self.m_tableView:setTouchEnabled(true)
            end
        end)
    )
    seq:setTag(kInnerDetailOuterListRecoverTag)
    self:runAction(seq)
end

function WorldCupCompetitionRecord:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function WorldCupCompetitionRecord:requestData()
    if self.m_cmd and self.m_cmd.reqChampionGuessbetRecord then
        self.m_cmd:reqChampionGuessbetRecord(self.m_requestCode)
    end
end

function WorldCupCompetitionRecord:onBetRecordNotify(params)
    local tbl = params
    self.m_recordArr = tbl.recordArr or tbl.records or {}

    if tbl.totalProfit ~= nil then
        self.m_totalProfit = tbl.totalProfit
    elseif tbl.total ~= nil then
        self.m_totalProfit = tbl.total
    elseif tbl.sum ~= nil then
        self.m_totalProfit = tbl.sum
    else
        local acc = 0
        for _, r in ipairs(self.m_recordArr) do
            acc = acc + r.m
        end
        self.m_totalProfit = acc
    end

     local compare = function(a, b)
        local tagA = tostring(a and a.tag or "")
        local tagB = tostring(b and b.tag or "")
        return tagA < tagB
    end
    
    table.sort(self.m_recordArr, compare)

    self:refreshSummary()
    if self.m_tableView then
        self.m_tableView:reloadData()
    end
end

function WorldCupCompetitionRecord:refreshSummary()
    local profitStr = self.m_totalProfit

    self.ui.m_pLabelTTF44:setString(getLang("53171815"))

    if self.ui and self.ui.m_pLabelTTF47 and self.ui.m_pLabelTTF47.setString then
        self.ui.m_pLabelTTF47:setString(profitStr)
        --self.ui.m_pLabelTTF47:setColor(profitLabelColor(self.m_totalProfit))
    end
end

function WorldCupCompetitionRecord:toggleExpand(idx)
    if self.m_openIndex == idx then
        self.m_openIndex = nil
    else
        self.m_openIndex = idx
    end
    if self.m_tableView then
        self.m_tableView:reloadData()
    end
end

function WorldCupCompetitionRecord:expandHeightForRecord(rec)
    local details = rec and rec.details or {}
    local n = #details
    if n <= 0 then
        n = 1
    end
    local visibleRows = math.min(n, DETAIL_MAX_VISIBLE_ROWS)
    return DETAIL_TOP_H + visibleRows * DETAIL_ROW_H 
end

function WorldCupCompetitionRecord:cellHeightAtIndex(idx)
    local rowH = SUMMARY_BAND_H
    local rec = self.m_recordArr[idx + 1]
    if rec and self.m_openIndex == idx then
        rowH = rowH + RECORD_SUMMARY_DETAIL_GAP + self:expandHeightForRecord(rec)
    end
    return rowH
end

function WorldCupCompetitionRecord:initTableView()
    local y = self.ui.m_listNode:getPositionY()
    self.ui.m_listNode:setContentSize(cc.size( self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getPositionY() ))
    local listNode = self.ui and self.ui.m_listNode
    if not listNode or tolua.isnull(listNode) then
        return
    end
    local listSize = listNode:getContentSize()
    self.m_listW = listSize.width
    self.m_listH = listSize.height

    self.m_tableView = cc.TableView:create(listSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:setPosition(cc.p(0, 0))
    listNode:addChild(self.m_tableView)

    self.m_tableView:registerScriptHandler(function(_, idx)
        return self.m_listW, self:cellHeightAtIndex(idx)
    end, cc.TABLECELL_SIZE_FOR_INDEX)

    self.m_tableView:registerScriptHandler(function()
        return #self.m_recordArr
    end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

    self.m_tableView:registerScriptHandler(function(tv, idx)
        return self:tableCellAtIndex(tv, idx)
    end, cc.TABLECELL_SIZE_AT_INDEX)
end

function WorldCupCompetitionRecord:tableCellAtIndex(tv, idx)
    local cell = tv:dequeueCell()
    if not cell then
        cell = cc.TableViewCell:new()
    end
    cell:removeAllChildren()

    local rec = self.m_recordArr[idx + 1]
    if not rec then
        return cell
    end

    local expandH = 0
    if self.m_openIndex == idx then
        expandH = self:expandHeightForRecord(rec)
    end
    local gap = (expandH > 0) and RECORD_SUMMARY_DETAIL_GAP or 0
    local totalH = SUMMARY_BAND_H  + expandH

    local rowRoot = WorldCupCompetitionRecordCell:create(self, idx)
    rowRoot:setContentSize(cc.size(self.m_listW, totalH))
    rowRoot:setAnchorPoint(cc.p(0, 0))
    rowRoot:setPosition(cc.p(0, 0))
    cell:addChild(rowRoot)

    	

    if expandH > 0 then
        local detailPanel = WorldCupCompetitionRecordCellContent:create()
        detailPanel:setRecordView(self)
        rowRoot:addChild(detailPanel, 0)
        detailPanel:setAnchorPoint(cc.p(0, 0))
        local y = 50*(#rec.details)
        --detailPanel:setPosition(cc.p(0,expandH/2 ))
        detailPanel:refresh(rec.details or {}, self.m_listW, expandH)
    end
 
    rowRoot:loadSummaryUi()
    rowRoot:setContentSize(cc.size(self.m_listW, totalH))
    rowRoot:refreshSummary(rec, self.m_openIndex == idx)
    rowRoot:layoutSummaryBand(expandH, gap)

    return cell
end

return WorldCupCompetitionRecord
