local GodGiftChooseNode = class("GodGiftChooseNode", cc.Node)

function GodGiftChooseNode:create(viewSize)
    local node = GodGiftChooseNode.new()
    Drequire("game.WelfareIntegrate.godGift.GodGiftChooseNode_ui"):create(node, 0, viewSize)
    if node:initNode() then return node end
end

function GodGiftChooseNode:ctor()
    self.selectId = 0
    self.ctrl = require("game.WelfareIntegrate.godGift.GodGiftController").getInstance()
end

function GodGiftChooseNode:initNode()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self:sortItemByOrder()

    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_listNode:addChild(self.m_tableView)

    self.ui.m_chooseTitle:setString(getLang("681005"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_chooseBtn, getLang("101731"))

    return true
end

function GodGiftChooseNode:sortItemByOrder()
    local function sort(itemId1, itemId2)
        local data1 = self.ctrl:getConfigData(itemId1)
        local data2 = self.ctrl:getConfigData(itemId2)
        return atoi(data1.order) < atoi(data2.order)
    end

    table.sort(self.ctrl.items, sort)
end

function GodGiftChooseNode:select(pObj)
    if pObj then
        local cInt = tolua.cast(pObj, "CCInteger")
        if cInt then
            self.selectId = cInt:getValue()
            CCSafeNotificationCenter:postNotification("GodGift.SelectDone")
        end
    end
end

function GodGiftChooseNode:onEnter()
    registerScriptObserver(self, self.select, "GodGift.Select")
end

function GodGiftChooseNode:onExit()
    unregisterScriptObserver(self, "GodGift.Select")
end

function GodGiftChooseNode:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.ctrl.items then return end
    
    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.WelfareIntegrate.godGift.GodGiftChooseCell"):create(self.ui.m_listNode) 
    end
    local function selectCb(itemId)
        return self.selectId == atoi(itemId)
    end

    local itemId = self.ctrl.items[luaIdx]
    local data = self.ctrl:getConfigData(itemId)
    cell:refreshCell(self.ctrl.items[luaIdx], selectCb, atoi(data.color))
	return cell
end

function GodGiftChooseNode:numberOfCellsInTableView()
    return math.ceil(#self.ctrl.items / 5)
end

function GodGiftChooseNode:numberOfGridsInCell()
    return 5
end

function GodGiftChooseNode:gridSizeForTable()
    return 120, 120
end

function GodGiftChooseNode:onClickChoose()
    if self.selectId == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681007"))
        return
    end

    self.ctrl:chooseItem(self.selectId)
end

return GodGiftChooseNode