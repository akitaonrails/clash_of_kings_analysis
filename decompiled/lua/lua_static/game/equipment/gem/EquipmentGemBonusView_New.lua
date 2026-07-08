local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

local EquipmentGemBonusView_New = class("EquipmentGemBonusView_New", PopupBaseView)

function EquipmentGemBonusView_New:create(data) 
    local view = EquipmentGemBonusView_New.new()
    Drequire("game.equipment.gem.EquipmentGemBonusView_New_ui"):create(view, 1)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function EquipmentGemBonusView_New:initView(suitData)
    self.m_listData = EquipmentGemController:getGemSuitUIData(suitData)

    local func1 = function (tab, idx)
        idx = idx + 1
        if idx > #self.m_listData then
            return 535, 50
        end
        local data = self.m_listData[idx]
        local height = 50
        height = height + (#data - 1) * 40
        return 535, height
    end

    local func2 = function (tab, idx)
        idx = idx + 1
        if idx > #self.m_listData then
            return nil
        end

        local data = self.m_listData[idx]

        local cell = tab:dequeueCell()
        if cell ~= nil then
            cell:refreshNode(data, idx)
        else
            cell = Drequire("game.equipment.gem.EquipmentGemBonusViewNode_New"):create()
            cell:refreshNode(data, idx)
        end

        return cell
    end

    local func3 = function (tab, idx)
        return #self.m_listData
    end

    self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(func1, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(func2, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(func3, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_infoList:addChild(self.m_tableView)  
    self.m_tableView:reloadData()
    return true
end

function EquipmentGemBonusView_New:onClickCloseBtn()
    self:closeSelf()
end

return EquipmentGemBonusView_New