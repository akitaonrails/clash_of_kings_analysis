--[[
  NEUTRAL_OP 据点：effectCenter.single(type=NEUTRAL_OP) 下发的作用号，仅在 m_attributeListNode 内 TableView 展示。
  Cell 复用 DLSCodeAttributeCell.ccbi（与 DLS 属性条一致，格式 effectId:value）。
]]

local NewWorldNeuralNeutralOpEffectView = class("NewWorldNeuralNeutralOpEffectView", function()
    return PopupBaseView:create()
end)
NewWorldNeuralNeutralOpEffectView.__index = NewWorldNeuralNeutralOpEffectView

local NeuralCtrl = require("game.NewWorldNeural.NewWorldNeuralController")
local MSG_EFFECT_SINGLE_UPDATED = "LuaEffectController.effectSingleUpdated"

local NeutralOpEffectRowCell = class("NeutralOpEffectRowCell", function()
    return cc.Layer:create()
end)
NeutralOpEffectRowCell.__index = NeutralOpEffectRowCell

local ROW_H = 39

function NeutralOpEffectRowCell:create(pairStr, idx, rowWidth)
    local node = NeutralOpEffectRowCell.new()
    node._rowWidth = rowWidth or 510
    if node:initNode(pairStr, idx) then
        return node
    end
end

function NeutralOpEffectRowCell:initNode(config, idx)
    local ccbUri = "DLSCodeAttributeCell.ccbi"
    local proxy = cc.CCBProxy:create()
    local root = CCBReaderLoad(ccbUri, proxy, self)
    self:addChild(root)
    self.m_addLab:setVisible(true)
    self.m_nameLab:setVisible(true)
    self:refreshCell(config, idx)
    self.m_nameLab:setColor(cc.c3b(182, 158, 119))
    self.m_addLab:setColor(cc.c3b(182, 158, 119))
    return true
end

function NeutralOpEffectRowCell:refreshCell(config, idx)
    local arr = string.split(config, ":")
    self.m_idx = idx
    local effId = arr[1]
    local effVal = arr[2]
    local descKey = DataController.LuaEffectController:getEffectDescStrNew(effId)
    local desc = descKey and descKey ~= "" and getLang(descKey) or tostring(effId)
    local value = DataController.LuaEffectController:getEffectFormatStr(effId, effVal)
    self.m_nameLab:setString(desc)
    self.m_addLab:setString(value)
    self.m_bg:setVisible(idx % 2 == 0)
    self.m_bg:setPositionX(-15)
    self.m_addLab:setAnchorPoint(1, 0.5)
    local rw = self._rowWidth or 510
    self.m_addLab:setPositionX(math.max(rw - 10, 200))
end

function NewWorldNeuralNeutralOpEffectView:create()
    local view = NewWorldNeuralNeutralOpEffectView.new()
    CCLoadSprite:call("doResourceByCommonIndex", 666, true)
    Drequire("game.NewWorldNeural.NewWorldNeuralNeutralOpEffectView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function NewWorldNeuralNeutralOpEffectView:initView()
    -- 标题见 NewWorldNeuralNeutralOpEffectView_ui:initLang（如 9461627）；属性区标题单独设
    self.ui.m_titleLabel:setString(getLang("53169869"))
    self.m_attributeArr = {}
    local listNode = self.ui.m_attributeListNode
    listNode:setVisible(true)
    self._attrListW = listNode:getContentSize().width

    self.m_tableView = cc.TableView:create(listNode:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    listNode:addChild(self.m_tableView)

    self:applyEmptyState(true)
    return true
end

function NewWorldNeuralNeutralOpEffectView:applyEmptyState(isEmpty)
    local noneLbl = self.ui.m_pLabelNone
    if noneLbl then
        noneLbl:setVisible(isEmpty)
        if isEmpty then
            noneLbl:setString(getLang("53169870"))
        end
    end
    -- 旧占位控件若仍在 CCB 中，避免与 m_pLabelNone 重复显示
    if self.ui.m_attributeEmpLab then
        self.ui.m_attributeEmpLab:setVisible(false)
    end
end

function NewWorldNeuralNeutralOpEffectView:refreshPanelFromEffectCache()
    local rows = NeuralCtrl.parseNeutralOpEffectCenterRows()
    self.m_attributeArr = {}
    for i = 1, #rows do
        local pair = rows[i].effectPairStr
        if pair then
            self.m_attributeArr[#self.m_attributeArr + 1] = pair
        end
    end
    self:applyEmptyState(#self.m_attributeArr == 0)
    if self.m_tableView then
        self.m_tableView:reloadData()
    end
end

function NewWorldNeuralNeutralOpEffectView:onEffectSingleUpdated(key)
    if key ~= NeuralCtrl.EFFECT_CENTER_TYPE_NEUTRAL_OP then
        return
    end
    self:refreshPanelFromEffectCache()
end

function NewWorldNeuralNeutralOpEffectView:onEnter()
    gNotifierCenter:listen(MSG_EFFECT_SINGLE_UPDATED, self.onEffectSingleUpdated, self)
    local cached = DataController.LuaEffectController:getEffectInfoByKey(NeuralCtrl.EFFECT_CENTER_TYPE_NEUTRAL_OP)
    if next(cached) then
        self:refreshPanelFromEffectCache()
    end
    NeuralCtrl.requestNeutralOpEffectCenterSingle()
end

function NewWorldNeuralNeutralOpEffectView:onExit()
    gNotifierCenter:ignore(MSG_EFFECT_SINGLE_UPDATED, self.onEffectSingleUpdated, self)
end

function NewWorldNeuralNeutralOpEffectView:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NewWorldNeuralNeutralOpEffectView:onCloseButtonClick()
    self:playClickSound()
    PopupViewController:call("removePopupView", self)
end

function NewWorldNeuralNeutralOpEffectView:cellSizeForTable(tab, idx)
    idx = idx + 1
    if idx > #self.m_attributeArr then
        return 0, 0
    end
    return self._attrListW or 510, ROW_H
end

function NewWorldNeuralNeutralOpEffectView:tableCellAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.m_attributeArr then
        return nil
    end
    local cell = tab:dequeueCell()
    local tid = self.m_attributeArr[idx]
    local rw = self._attrListW or 510
    if cell then
        cell._rowWidth = rw
        cell:refreshCell(tid, idx)
    else
        cell = NeutralOpEffectRowCell:create(tid, idx, rw)
    end
    return cell
end

function NewWorldNeuralNeutralOpEffectView:numberOfCellsInTableView(tab)
    return #self.m_attributeArr
end

return NewWorldNeuralNeutralOpEffectView
