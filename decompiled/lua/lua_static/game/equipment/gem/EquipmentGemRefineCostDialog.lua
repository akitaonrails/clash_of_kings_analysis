--[[ 
    装备宝石：精炼选择消耗宝石界面
    2022.1.10   Awen
 ]]
local EquipmentGemRefineCostDialog = class("EquipmentGemRefineCostDialog", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemRefineCostDialog.create(parent, index, data)
    local view = EquipmentGemRefineCostDialog.new()
    Drequire("game.equipment.gem.EquipmentGemRefineCostDialog_ui"):create(view, 0)
    view:initView(parent, index, data)
    return view
end
 
function EquipmentGemRefineCostDialog:initView(parent, index, data)
    self.parent = parent
    self.index = index
    self.data = data
    registerTouchHandler(self)
 
    if #self.data > 0 then
        local delegate = {}
        delegate.gridAtIndex              = function(tab, idx)  return self:gridAtIndex(tab, idx)           end
        delegate.numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableView(tab)   end
        delegate.numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCell(tab)        end
        delegate.gridSizeForTable         = function(tab, idx)  return self:cellSizeForTable(tab, idx)      end
    
        self.m_tableView = require("game.utility.TableViewMultiCol").new(self.ui.m_nodeList:getContentSize())
        self.m_tableView:setDelegate(delegate)
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
        self.m_tableView:setSwallowsTouches(true)
        self.m_tableView:setPosition(cc.p(0, 0))
        self.m_tableView:setAnchorPoint(cc.p(0, 0))
        self.ui.m_nodeList:addChild(self.m_tableView)
        self.m_tableView:reloadData()
        self.ui.m_btnOk:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("150347"))
    else
        self.ui.m_labelEmpty:setString(getLang("80000017"))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("105690"))
        --self.ui.m_btnOk:setVisible(false)
    end
end

function EquipmentGemRefineCostDialog:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.data then
        return nil
    end

    local data = self.data[idx]
    local grid = tab:dequeueGrid()
    if grid ~= nil then
        grid:setData(data)
    else
        grid = Drequire("game.equipment.gem.EquipmentGemRefineCostCell"):create(data)
    end
    return grid
end

function EquipmentGemRefineCostDialog:numberOfCellsInTableView(tab)
    return math.ceil(#self.data/6)
end

function EquipmentGemRefineCostDialog:numberOfGridsInCell( tab )
    return 4
end

function EquipmentGemRefineCostDialog:cellSizeForTable(tab, idx)
    return 122, 105
end

function EquipmentGemRefineCostDialog:recordGemUuid(dict)
    local data = dictToLuaTable(dict)
    if data then
        if data.op > 0 then
            self.gemUuid = data.uuid
            self.ui.m_btnOk:setEnabled(true)
        else
            self.gemUuid = nil
            self.ui.m_btnOk:setEnabled(false)
        end            
    end
end

function EquipmentGemRefineCostDialog:onEnter()
    registerScriptObserver(self, self.recordGemUuid, "EquipmentGemRefineCostCell:setSelect")
end

function EquipmentGemRefineCostDialog:onExit()
    unregisterScriptObserver(self, "EquipmentGemRefineCostCell:setSelect")
end

function EquipmentGemRefineCostDialog:onClickBtnOk()
    if string.isNilOrEmpty(self.gemUuid) and #self.data > 0 then
        for i,v in ipairs(self.data or {}) do
            v.extra.isSelect = 0
        end
    else
        self.parent:refreshRefineCostGem(self.index, self.gemUuid)
    end
    self:closeSelf()
end

function EquipmentGemRefineCostDialog:onClickBtnClose()
    for i,v in ipairs(self.data or {}) do
        v.extra.isSelect = 0
    end
    self:closeSelf()
end

function EquipmentGemRefineCostDialog:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function EquipmentGemRefineCostDialog:onTouchMoved(x, y)
end

function EquipmentGemRefineCostDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) and not isTouchInsideVis(self.ui.m_sprBg, self.touchX, self.touchY) then
        self:onClickBtnClose()
    end
end

return EquipmentGemRefineCostDialog 