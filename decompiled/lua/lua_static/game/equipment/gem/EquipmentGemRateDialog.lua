--[[ 
    装备宝石：挖掘概率
    2021.3.12   Awen
 ]]
local EquipmentGemRateDialog = class("EquipmentGemRateDialog", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemRateDialog.create(index, isOpen)
    local view = EquipmentGemRateDialog.new()
    Drequire("game.equipment.gem.EquipmentGemRateDialog_ui"):create(view, 0)
    view:initView(index, isOpen)
    return view
end

function EquipmentGemRateDialog:initView(index, isOpen)
    self.index = index
    registerTouchHandler(self)

    if isOpen then
        self:refresh(CCInteger:create(7 - index))
    else
        self:refresh()
    end
end

function EquipmentGemRateDialog:refresh(data)
    local index = data and tolua.cast(data,"CCInteger"):getValue() or -1
    local rateData = EquipmentGemController:getDigRateData()
    local data = {}
    for i,v in ipairs(rateData or {}) do
        if table.isNilOrEmpty(v.data[self.index]) == false then
            local open = i == index
            table.insert(data, {title = v.title, isOpen = open, index = i, range = v.range[self.index]})
            if open then
                for _,vv in ipairs(v.data[self.index] or {}) do
                    table.insert(data, {title = vv.title, rate = vv.rate})
                end
            end
        end
    end
    self.ui:setTableViewDataSource("m_tableView", data)
end

function EquipmentGemRateDialog:onEnter()
    registerScriptObserver(self, self.refresh, "EquipmentGemRateDialog:refresh")
end

function EquipmentGemRateDialog:onExit()
    unregisterScriptObserver(self, "EquipmentGemRateDialog:refresh")
end

function EquipmentGemRateDialog:onCloseButtonClick()
    self:closeSelf()
end
-------------------------------------------------------------- 
function EquipmentGemRateDialog:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function EquipmentGemRateDialog:onTouchMoved(x, y)
end

function EquipmentGemRateDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) and not isTouchInsideVis(self.ui.m_sprBg, self.touchX, self.touchY) then
        self:onCloseButtonClick()
    end
end

return EquipmentGemRateDialog