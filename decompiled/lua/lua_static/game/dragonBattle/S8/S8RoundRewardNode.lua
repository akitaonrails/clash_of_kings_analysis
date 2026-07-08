-- 巨龙s8 轮次奖励node
local S8RoundRewardNode = class("S8RoundRewardNode", cc.Node)

function S8RoundRewardNode:create(viewSize)
    local node = S8RoundRewardNode.new(viewSize)
    node:initNode()    
    return node
end

function S8RoundRewardNode:ctor(viewSize)
    self.viewSize = viewSize
    self.xmlData = {}
end

function S8RoundRewardNode:initNode()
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

    local xmlData = CCCommonUtilsForLua:getGroupByKey("wap_reward")
    if xmlData then
        for k,v in pairs(xmlData) do
            table.insert( self.xmlData, #self.xmlData+1, v)
        end
        table.sort( self.xmlData, function ( a, b )
            return atoi(a.id) < atoi(b.id)
        end )
    end
    self:refreshNode()
end

function S8RoundRewardNode:refreshNode()
    self.showData = {}

    local mainTitle = { title1 = getLang("10200569") }

    if not table.isNilOrEmpty(self.xmlData) then
        table.insert(self.showData, mainTitle)
        for _, value in ipairs(self.xmlData) do
            local title = ""
            if value.name then
                title = getLang(value.name)
            end
            
            table.insert(self.showData, { title2 = title, tag = "wap", open = (self.showTitle == title and self.showTag == "wap") })
            if self.showTitle == title and self.showTag == "wap" and value.goods_show ~= "" then
                local goodsArr = string.split(value.goods_show, "|")
                for k, v in ipairs(goodsArr) do
                    local itemArr = string.split(v, ";")
                    local reward = {
                        type = 7,
                        value = {
                            id = atoi(itemArr[1]),
                            num = atoi(itemArr[2])
                        }
                    }
                    table.insert(self.showData, reward)
                end
            end
        end
    end

    self.m_tabView:reloadData()
end

function S8RoundRewardNode:onEnter()

end

function S8RoundRewardNode:onExit()
    
end

function S8RoundRewardNode:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
        if self.showData[idx + 1].title1 then
            return 640, 60
        elseif self.showData[idx + 1].title2 then
            return 640, 67
        else
            return 640, 65
        end
    end

    return 0, 0
end

function S8RoundRewardNode:numberOfCellsInTableView(tab)
    return #self.showData
end

function S8RoundRewardNode:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.DragonBattleRewardCell1"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function S8RoundRewardNode:tableCellTouched(tab, cell)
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


return S8RoundRewardNode

