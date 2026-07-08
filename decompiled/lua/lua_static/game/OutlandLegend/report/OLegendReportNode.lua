-- 老国王报告页内容
local OLegendReportNode = class("OLegendReportNode", cc.Node)
local OLegendReportController = require("game.OutlandLegend.report.OLegendReportController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_MapController = require("game.OutlandLegend.map.OLegendMapController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

function OLegendReportNode:create(contentNode, tabtype, parent)
    local node = OLegendReportNode.new(contentNode, tabtype, parent)
    node:initNode()
    return node
end

function OLegendReportNode:ctor(contentNode, tabtype, parent)
    self.contentNode = contentNode
    self.tabtype = tabtype -- 1:日志 2:图鉴
    self.parent = parent
    self.m_data = {}
    self.curLogPage = 1
    self.viewSize = contentNode:getContentSize()
    self.cellTbl = {
        "game.OutlandLegend.report.OLegendReportLogCell",
        "game.OutlandLegend.report.OLegendReportTJCell"
    }
    self.cellNodes = {}
    local logSettingCfg = OL_Controller:getOutlandLegendModle():getSetings_log()
    self.maxPage = logSettingCfg.maxPage
    self.pageSize = logSettingCfg.pageSize
    self.cellSelectedIdx = 0
    self.mapModule = OL_MapController:getMapModule()
end

function OLegendReportNode:initNode()
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map_face")

    self.m_tableView = CCTableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(
        function(tab, idx)
            return self:cellSizeForTable(tab, idx)
        end,
        cc.TABLECELL_SIZE_FOR_INDEX
    )
    self.m_tableView:registerScriptHandler(
        function(tab)
            return self:numberOfCellsInTableView(tab)
        end,
        cc.NUMBER_OF_CELLS_IN_TABLEVIEW
    )
    self.m_tableView:registerScriptHandler(
        function(tab, idx)
            return self:tableCellAtIndex(tab, idx)
        end,
        cc.TABLECELL_SIZE_AT_INDEX
    )

    self:setAnchorPoint(ccp(0, 0))
    self:setContentSize(self.viewSize)
    self:addChild(self.m_tableView)

    registerNodeEventHandler(self)
end

local groupCellHeight = 100
function OLegendReportNode:getCellHeightByType(data)
    local width, height = 640, 110
    if self.tabtype == OLegendReportController.tabType.Log then
        width, height = 640, 200
        if not table.isNilOrEmpty(data.rewardArray) then
            height = 200 + 150
        end
        local descHeight = self:getDescHeight(data, 465, 0)
        if descHeight > 100 then
            height = height + (descHeight - 100)
        end
    elseif self.tabtype == OLegendReportController.tabType.Collect then
        width, height = 640, 105
        local unFoldData = data.unFoldData
        if not table.isNilOrEmpty(unFoldData) then
            local vHeight = 0
            if #unFoldData.list > 0 then
                vHeight = math.ceil(#unFoldData.list / 4) * groupCellHeight
            end
            vHeight = vHeight + self:getDescHeight(unFoldData, 540, 60) + 105 + 30
            width, height = 640, vHeight
        end
    end
    return width, height
end

function OLegendReportNode:getCollectDataById(curId, isShow)
    local cfg = OLegendReportController:getTjCollectsCfg()
    local unfoldHeight = 0
    local data = {}
    for _, v in pairs(cfg) do
        local cData = OLegendReportController:getTjCollectDataById(v.id) or {}
        cData.showType = 0
        local unfold = isShow == true and v.id == curId
        cData.hasShow = unfold
        cData.cfg = v
        cData.receivesOrder = cData.receives == "2" and -1 or atoi(cData.receives)
        cData.unFoldData = {}
        if unfold then
            cData.unFoldData = self:getCollectExpData(v, cData)
        end
        local width, height = self:getCellHeightByType(cData)
        cData.groupBgHeight = height
        table.insert(data, cData)
        if unfold then
            unfoldHeight = height - 105
        end
    end
    table.sort(
        data,
        function(a, b)
            if a.receivesOrder ~= b.receivesOrder then
                return tonumber(a.receivesOrder) > tonumber(b.receivesOrder)
            else
                return tonumber(a.cfg.order) < tonumber(b.cfg.order)
            end
        end
    )
    self.unfoldHeight = unfoldHeight
    return data
end

function OLegendReportNode:getCollectExpData(v, cData)
    if string.isNilOrEmpty(v.collects_id) then
        return {}
    end
    local collectList = cData.collectList
    local collectsid = string.split(v.collects_id, ";")
    local temp = {}
    local arr = {}
    for _, mid in ipairs(collectsid) do
        local monsterCfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(mid)
        local winNum = (collectList and collectList[mid]) and atoi(collectList[mid].win) or 0
        table.insert(arr, {cfg = monsterCfg, winNum = winNum})
    end
    local v = {list = arr, desc = v.desc}
    return v
end

function OLegendReportNode:getDescHeight(data, lbWidth, offset)
    local dHeight = 30
    if not lbWidth then
        lbWidth = 480
    end
    local desc = self.tabtype == OLegendReportController.tabType.Collect and getLang(data.desc) or data.desc
    local desLabel = cc.Label:createWithSystemFont(desc, "Helvetica", 18, cc.size(lbWidth, 0))
    dHeight = desLabel:getContentSize().height + offset
    return dHeight
end

function OLegendReportNode:cellSizeForTable(tab, idx)
    local width, height = 640, 110
    if idx < #self.m_data then
        local data = self.m_data[idx + 1]
        width, height = self:getCellHeightByType(data)
    end
    return width, height
end

function OLegendReportNode:numberOfCellsInTableView(tab)
    return #self.m_data
end

function OLegendReportNode:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.m_data) then
        return
    end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire(self.cellTbl[self.tabtype]):create()
    end
    cell:refreshCell(self.m_data[idx + 1], idx)
    self.cellNodes[idx] = cell
    return cell
end

function OLegendReportNode:updateUnfold(data)
    local cell = self.cellNodes[data.idx]
    if cell then
        self.preUnfoldHeight = self.unfoldHeight
        if data.hasShow then
            self.m_data = self:getCollectDataById("", false)
        else
            self.m_data = self:getCollectDataById(data.cfg.id, true)
        end
        self:updateTableView(data.idx, true)
    end
end

function OLegendReportNode:updateTableView(idx, updUnfold)
    self.cellSelectedIdx = idx
    self.parent.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.m_data))
    if self.tabtype == OLegendReportController.tabType.Collect then
        local addHeight = 0
        for k = 1, #self.m_data do
            local v = self.m_data[k]
            if idx + 1 < k then
                local width, height = self:getCellHeightByType(v)
                addHeight = addHeight + height
            end
        end
        local offset = self.m_tableView:getContentOffset()
        self.m_tableView:reloadData()
        local contentSizeH = self.m_tableView:getContentSize().height
        local y = self.viewSize.height - contentSizeH
        if self.preUnfoldHeight ~= nil and updUnfold then
            if self.unfoldHeight == 0 then
                y = offset.y + self.preUnfoldHeight
            else
                y = offset.y - (self.unfoldHeight - self.preUnfoldHeight)
                if y < -addHeight then
                    y = -addHeight
                end
            end
        end
        self.m_tableView:setContentOffset(cc.p(0, y))
    else
        self.m_tableView:reloadData()
        local contentSizeH = self.m_tableView:getContentSize().height
        self.m_tableView:setContentOffset(cc.p(0, self.viewSize.height - contentSizeH))
    end
end

function OLegendReportNode:getDescByType(value)
    local logType = value.type
    local details = value.details
    local triggerType = details.triggerType
    local desc = ""
    if logType == OLegendReportController.logType.Fight then
        local monsterCfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(details.enemy)
        local enemyName = getLang(monsterCfg.name)
        if triggerType ~= nil then
            local cfg = OLegendReportController:getReportCfgByType(logType, nil, triggerType)
            desc = getLang(cfg.desc, enemyName)
            if triggerType == 4 and not table.isNilOrEmpty(details.miniGameResp) then
                desc = getLang(cfg.desc, enemyName, details.miniGameResp[1])
            end
        end
    elseif logType == OLegendReportController.logType.MovePoint then
        local mapData = self.mapModule:getMapPointConfigById(details.pointId)
        local pointStr = mapData and getLang(mapData.area_name) or ""
        if triggerType ~= nil then
            local cfg = OLegendReportController:getReportCfgByType(logType, nil, triggerType)
            desc = getLang(cfg.desc, pointStr)
        end
    elseif logType == OLegendReportController.logType.Shop then
        local itemid = details.item.itemId
        local itemnum = atoi(details.item.count)
        local goodCfg = OLegendItemController:getInstance():getItemModle():getItemConfig(itemid)
        local itemName = getLang(goodCfg.name) .. "x" .. itemnum or ""
        local cfg = OLegendReportController:getReportCfgByType(logType, nil, 1)
        desc = getLang(cfg.desc, itemName)
    elseif logType == OLegendReportController.logType.Use then
        local itemid = details.itemId
        local itemnum = atoi(details.num)
        local goodCfg = OLegendItemController:getInstance():getItemModle():getItemConfig(itemid)
        local itemName = getLang(goodCfg.name) .. "x" .. itemnum or ""
        local rewardDesc = value.rewardDesc or ""
        triggerType = goodCfg.type
        local cfg = OLegendReportController:getReportCfgByType(logType, nil, triggerType)
        if cfg then
            desc = getLang(cfg.desc, itemName, rewardDesc)
            if atoi(goodCfg.type) == OLegendItemController.BagType.PhysicalStrength then
                local addNum = atoi(goodCfg.para1) * itemnum
                desc = getLang(cfg.desc, itemName, addNum)
            end
        end
    elseif logType == OLegendReportController.logType.Game then
        local cfg = OLegendReportController:getReportCfgByType(logType, details.type, details.triggerType)
        if cfg then
            local descTbl = string.split(cfg.desc, ";")
            local did = descTbl[1]
            if details.index and details.index > 0 then
                did = descTbl[details.index]
            end
            for index = 1, 2 do
                local param = details["param" .. index]
                if param and tonumber(param) == nil then
                    local pTbl = string.split(param, "_")
                    if #pTbl > 1 and pTbl[1] == "enemyId" then
                        local monsterCfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(pTbl[2])
                        local enemyName = getLang(monsterCfg.name)
                        details["param" .. index] = enemyName
                    end
                end
            end
            if details.param then
                if details.triggerType == 1 then
                    desc = getLang(did, details.param)
                elseif details.triggerType == 2 then
                    local monsterCfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(details.param)
                    local enemyName = getLang(monsterCfg.name)
                    desc = getLang(did, enemyName)
                elseif details.triggerType == 4 then
                    local keyData =  OLegendItemController:getInstance():getItemModle():getItemById(details.param)
                    if keyData then 
                        desc = getLang(did, getLang(keyData.config.name))
                    end
                else
                    desc = getLang(did, details.param)
                end
            else
                desc = getLang(did, details.param1, details.param2)
            end
        end
    end
    return desc
end

function OLegendReportNode:getLogRewards(detailsData, vType)
    local rewardDesc = ""
    local rewards = detailsData.reward
    local rewardTbl = {}
    if table.isNilOrEmpty(rewards) then
        return rewardTbl, rewardDesc
    end
    for _, _value in pairs(rewards) do
        _value.num = atoi(_value.count)
        local rData = {type = getRewardType(_value.itemId), value = _value}
        table.insert(rewardTbl, rData)

        if vType == OLegendReportController.logType.Use then
            local goodCfg = OLegendItemController:getInstance():getItemModle():getItemConfig(_value.itemId)
            local itemName = goodCfg and getLang(goodCfg.name) or ""
            if not string.isNilOrEmpty(itemName) then
                local str = string.isNilOrEmpty(rewardDesc) and "" or ","
                rewardDesc = string.format("%s%s%s", rewardDesc, str, itemName)
            end
        end
    end
    return rewardTbl, rewardDesc
end

function OLegendReportNode:refreshView(tbl)
    if self.tabtype == OLegendReportController.tabType.Log then
        if tbl.totalPage then
            self.maxPage = math.max(1, math.min(atoi(tbl.totalPage), self.maxPage))
        end
        local list = {}
        for index, value in ipairs(tbl.logs or {}) do
            local detailsData = utils.jsonDecode(value.details)
            value.details = detailsData
            value.rewardArray, value.rewardDesc = self:getLogRewards(detailsData, value.type)
            value.desc = self:getDescByType(value)
            table.insert(list, value)
        end
        self.m_data = list
        self.parent.ui.m_lbPage:setString(string.format("%d/%d", self.curLogPage, self.maxPage))
        self.parent.ui.m_btn1:setVisible(self.curLogPage ~= 1)
        self.parent.ui.m_btn2:setVisible(self.curLogPage > 1)
        self.parent.ui.m_btn3:setVisible(self.curLogPage < self.maxPage)
        self.parent.ui.m_btn4:setVisible(self.curLogPage ~= self.maxPage)
    elseif self.tabtype == OLegendReportController.tabType.Collect then
        self.m_data = self:getCollectDataById("", true)
    end
    self:updateTableView(self.cellSelectedIdx)
end

function OLegendReportNode:openTjDetailView(data)
    OL_Controller:openMonsterDetailView(data.monsterId, data)
end

function OLegendReportNode:changePage(tag)
    if tag == 1 then
        self.curLogPage = 1
    elseif tag == 2 then
        self.curLogPage = self.curLogPage < 1 and 1 or self.curLogPage - 1
    elseif tag == 3 then
        self.curLogPage = self.curLogPage >= self.maxPage and self.maxPage or self.curLogPage + 1
    elseif tag == 4 then
        self.curLogPage = self.maxPage
    end
    OLegendReportController:reqLog(self.curLogPage)
end

function OLegendReportNode:onTjCollectReward(tbl)
    self:updateTableView(self.cellSelectedIdx)
end

function OLegendReportNode:onEnter()
    if self.tabtype == OLegendReportController.tabType.Log then
        OLegendReportController:reqLog(self.curLogPage)
    elseif self.tabtype == OLegendReportController.tabType.Collect then
        OLegendReportController:reqGetTjCollectInfo()
    end
    gNotifierCenter:listen("outlandLegend_allLog", self.refreshView, self)
    gNotifierCenter:listen("outlandLegend_logChangePage", self.changePage, self)
    gNotifierCenter:listen("outlandLegend_collectInfo", self.refreshView, self)
    gNotifierCenter:listen("outlandLegend_openTjDetail", self.openTjDetailView, self)
    gNotifierCenter:listen("outlandLegend_tjCollectReward", self.onTjCollectReward, self)
    gNotifierCenter:listen("outlandLegend_TJCellClick", self.updateUnfold, self)
end

function OLegendReportNode:onExit()
    gNotifierCenter:ignore("outlandLegend_allLog", self.refreshView, self)
    gNotifierCenter:ignore("outlandLegend_logChangePage", self.changePage, self)
    gNotifierCenter:ignore("outlandLegend_collectInfo", self.refreshView, self)
    gNotifierCenter:ignore("outlandLegend_openTjDetail", self.openTjDetailView, self)
    gNotifierCenter:ignore("outlandLegend_tjCollectReward", self.onTjCollectReward, self)
    gNotifierCenter:ignore("outlandLegend_TJCellClick", self.updateUnfold, self)
end

return OLegendReportNode
