local QuickEquipmentDetailTabCell_v2 = class("QuickEquipmentDetailTabCell_v2", function()
    return cc.Layer:create()
end)

QuickEquipmentDetailTabCell_v2.__index = QuickEquipmentDetailTabCell_v2
function QuickEquipmentDetailTabCell_v2:create(idx)
    local ret = QuickEquipmentDetailTabCell_v2.new()
    Drequire("game.QuickEquipment.QuickEquipmentDetailTabCell_v2_ui"):create(ret)
    return ret
end

function QuickEquipmentDetailTabCell_v2:refreshCell(info , idx)
    if nil == info then 
        return
    end
    self.m_info = info
    self.m_index = idx
    self.ui.m_descLabel2:setString(self.m_info.title)
    self.ui.spr_lock:setVisible(not self.m_info.isOpen)
    self.ui.m_descLabel2:setVisible(self.m_info.isOpen)
    self.ui.spr_clicked:setVisible(self.m_info.clicked)
end

function QuickEquipmentDetailTabCell_v2:onTitleClick()
    self.ui.m_titleButton:setEnabled(false)
    local dict = CCDictionary:create() 
    dict:setObject(CCInteger:create(self.m_info.skillType), "MagicWearTitleTag")
    CCSafeNotificationCenter:postNotification("magic.wear.titleClicked", dict)
end

function QuickEquipmentDetailTabCell_v2:onEnter()
    -- Dprint("QuickEquipmentDetailTabCell_v2:onEnter")
    registerScriptObserver(self, self.refreshClickState, "QuickEquipmentDetailTabCell_v2_clicked")
end

function QuickEquipmentDetailTabCell_v2:onExit()
    -- Dprint("QuickEquipmentDetailTabCell_v2:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquipmentDetailTabCell_v2_clicked")
end

function QuickEquipmentDetailTabCell_v2:refreshClickState( dict )
    local tbl = dictToLuaTable(dict)
    if tbl.idx and tonumber(tbl.idx) ~= self.m_index then
        self.ui.spr_clicked:setVisible(false)
        self.ui.btn_tab:setEnabled(true)
    end
end

function QuickEquipmentDetailTabCell_v2:onTabClicked(  )
    if not self.m_info.isOpen then
        return
    end
    self.ui.btn_tab:setEnabled(false)
    self.ui.spr_clicked:setVisible(true)

    QuickEquipmentController.getInstance():setCurIndex(self.m_index + 1)

    local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.m_index), "idx")
    CCSafeNotificationCenter:postNotification("QuickEquipmentDetailTabCell_v2_clicked", dict) 
end

return QuickEquipmentDetailTabCell_v2