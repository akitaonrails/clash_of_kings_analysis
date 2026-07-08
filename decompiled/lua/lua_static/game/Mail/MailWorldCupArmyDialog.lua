--[[ 
	世界杯boss战报：领主部队界面
 ]]
local MailWorldCupArmyDialog = class("MailWorldCupArmyDialog", function() return PopupBaseView:create() end)

function MailWorldCupArmyDialog.create(userInfo)
    local view = MailWorldCupArmyDialog.new()
    Drequire("game.Mail.MailWorldCupArmyDialog_ui"):create(view, 5)
    view:initView(userInfo)
    return view
end
 
function MailWorldCupArmyDialog:initView(userInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")

    registerTouchHandler(self)
	self:setTouchEnabled(true)

    self.ui.m_labelTitle:setString(userInfo.userName)
    self.data = {}
    if table.isNilOrEmpty(userInfo.general) == false then
        userInfo.general.type = 1
        table.insert(self.data, userInfo.general)
    end
    if table.isNilOrEmpty(userInfo.dragon) == false then
        userInfo.dragon.type = 2
        table.insert(self.data, userInfo.dragon)
    end
    local total = 0
    for i,v in ipairs(userInfo.soldier or {}) do
        total = total + atoi(v.count)
        table.insert(self.data, v)
    end
    self.ui.m_labelArmy:setString(getLang("105103") .. CC_CMDITOA(total))  --105103=出征部队：

    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    local list_size = self.ui.m_nodeList:getContentSize()
    self.m_tabView = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabView:setDelegate(delegate)
    self.m_tabView:setDirection(kCCScrollViewDirectionVertical)
    self.m_tabView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.ui.m_nodeList:addChild(self.m_tabView)
    self.m_tabView:reloadData()
    self.m_tabView:setPosition(cc.p(0, 0))
end

function MailWorldCupArmyDialog:gridAtIndex(table, idx)
    if idx >= #self.data then
        return nil
    end

    local cell = table:dequeueGrid()
    if not cell then 
        cell = Drequire("game.Mail.MailWorldCupArmyCell"):create() 
    end
    cell:refreshCell(self.data[idx + 1], idx)
    return cell
end

function MailWorldCupArmyDialog:numberOfCellsInTableView(table)
    return math.ceil(#self.data/2)
end

function MailWorldCupArmyDialog:numberOfGridsInCell(multiTable)
    return 2
end

function MailWorldCupArmyDialog:gridSizeForTable(table)
    return 285, 115
end

function MailWorldCupArmyDialog:onTouchBegan(x, y)
    return not isTouchInsideVis(self.ui.m_sprBg, x, y)
end

function MailWorldCupArmyDialog:onTouchMoved(x, y)
end

function MailWorldCupArmyDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:closeSelf()
    end
end

return MailWorldCupArmyDialog