--[[
    QuickEquipmentDetailTabCell_v2020
    一键换装 - 功能页签按钮
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailTabCell_v2020 = class("QuickEquipmentDetailTabCell_v2020", function()
    return cc.Layer:create()
end)

QuickEquipmentDetailTabCell_v2020.__index = QuickEquipmentDetailTabCell_v2020
function QuickEquipmentDetailTabCell_v2020:create(idx)
    local ret = QuickEquipmentDetailTabCell_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailTabCell_v2020_ui"):create(ret)
    if ret:initView() then
        return ret
    end
end

function QuickEquipmentDetailTabCell_v2020:initView()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)
    return true
end

function QuickEquipmentDetailTabCell_v2020:refreshCell(info , idx)
    if nil == info then 
        return
    end
    self.m_info = info
    self.m_index = idx
    self.ui.m_descLabel2:setString(self.m_info.title)
    self.ui.spr_lock:setVisible(not self.m_info.isOpen)
    self.ui.m_descLabel2:setVisible(self.m_info.isOpen)
    local curIndex = QuickEquipmentController_v2020.getInstance().m_curIndex
    local isCur = self.m_index == curIndex - 1
    self.ui.spr_clicked:setVisible(isCur)
end

function QuickEquipmentDetailTabCell_v2020:onTitleClick()
    self.ui.m_titleButton:setEnabled(false)
    local dict = CCDictionary:create() 
    dict:setObject(CCInteger:create(self.m_info.skillType), "MagicWearTitleTag")
    CCSafeNotificationCenter:postNotification("QuickEquip_V2020.magic.wear.titleClicked", dict)
end

function QuickEquipmentDetailTabCell_v2020:onEnter()
    registerScriptObserver(self, self.refreshClickState, "QuickEquipmentDetailTabCell_v2020_clicked")
end

function QuickEquipmentDetailTabCell_v2020:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquipmentDetailTabCell_v2020_clicked")
end

function QuickEquipmentDetailTabCell_v2020:refreshClickState( dict )
    local tbl = dictToLuaTable(dict)
    if tbl.idx and tonumber(tbl.idx) ~= self.m_index then
        self.ui.spr_clicked:setVisible(false)
    end
end

function QuickEquipmentDetailTabCell_v2020:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if touchInside(self.ui.m_touchNode, x, y) then
        return true
    end

    return false
end

function QuickEquipmentDetailTabCell_v2020:onTouchMoved(x, y)

end

function QuickEquipmentDetailTabCell_v2020:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if touchInside(self.ui.m_touchNode, x, y) then
        -- 点击区域
        self:onTabClicked()
    end
end

function QuickEquipmentDetailTabCell_v2020:onTabClicked(  )
    if not self.m_info.isOpen then
        return
    end

    self.ui.spr_clicked:setVisible(true)

    QuickEquipmentController_v2020.getInstance():setCurIndex(self.m_index + 1)

    local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.m_index), "idx")
    CCSafeNotificationCenter:postNotification("QuickEquipmentDetailTabCell_v2020_clicked", dict) 
end

return QuickEquipmentDetailTabCell_v2020