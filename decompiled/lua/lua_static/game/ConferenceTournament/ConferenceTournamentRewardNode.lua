-- 联盟锦标赛奖励node
local ConferenceTournamentRewardNode = class("ConferenceTournamentRewardNode", cc.Node)

function ConferenceTournamentRewardNode:create(viewSize)
    local node = ConferenceTournamentRewardNode.new(viewSize)
    node:initNode()    
    return node
end

function ConferenceTournamentRewardNode:ctor(viewSize)
    self.viewSize = viewSize
    self.xmlData = {}
end

function ConferenceTournamentRewardNode:initNode()
    local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    local tableCellTouched = function(tab, cell) self:tableCellTouched(tab, cell) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    
    self.m_tabView = cc.TableView:create(self.viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)
    self:addChild(self.m_tabView)

    registerNodeEventHandler(self)
    self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
    self.pos = ccp(0, 0)
    self:refreshNode()
end

function ConferenceTournamentRewardNode:refreshNode()
    self.rewardData = self.ctCtrl.rewardData
    self.showData = {}

    local mainTitle = { title1 = getLang("3200051") }

    if not table.isNilOrEmpty(self.rewardData) then
        table.insert(self.showData, mainTitle)
        for _, value in ipairs(self.rewardData) do
            local title = ""
            if value.level then
                title = getLang("52248399", value.level)
            end
            
            table.insert(self.showData, { title2 = title, tag = "ct", open = (self.showTitle == title and self.showTag == "ct") })
            if self.showTitle == title and self.showTag == "ct" and value.data then
                for k, v in ipairs(value.data) do
                    table.insert(self.showData, v)
                end
            end
        end
    end
    self.m_tabView:reloadData()
end

function ConferenceTournamentRewardNode:onEnter()

end

function ConferenceTournamentRewardNode:onExit()
    
end

function ConferenceTournamentRewardNode:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
        if self.showData[idx + 1].title1 then
            return 640, 60
        elseif self.showData[idx + 1].title2 then
            return 640, 60
        else
            return 640, 87
        end
    end

    return 0, 0
end

function ConferenceTournamentRewardNode:numberOfCellsInTableView(tab)
    return #self.showData
end

function ConferenceTournamentRewardNode:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.ConferenceTournament.ConferenceTournamentRewardCell"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function ConferenceTournamentRewardNode:tableCellTouched(tab, cell)
    if cell and cell.info and cell.info.title2 then
        if cell.info.open == true then
            self.showTitle = ""
            self.showTag = ""
        else
            self.showTitle = cell.info.title2
            self.showTag = cell.info.tag
        end
        self:refreshNode()
    end
end


return ConferenceTournamentRewardNode

