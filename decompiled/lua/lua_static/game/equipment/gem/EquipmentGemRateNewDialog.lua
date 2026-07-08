--[[ 
    装备宝石：挖掘概率
    2021.3.12   Awen
 ]]
local EquipmentGemRateNewDialog = class("EquipmentGemRateNewDialog", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemRateNewDialog.create()
    local view = EquipmentGemRateNewDialog.new()
    Drequire("game.equipment.gem.EquipmentGemRateNewDialog_ui"):create(view, 0)
    view:initView(index, isOpen)
    return view
end

function EquipmentGemRateNewDialog:initView()
    registerTouchHandler(self)

    local data = {}
    local gem_dig = CCCommonUtilsForLua:getGroupByKey("gem_dig")
    local xmlData = {}
    for key, v in pairs(gem_dig) do
        table.insert(xmlData,v)
    end
    table.sort(xmlData, function(d1, d2)    
        return tonumber(d1.id) > tonumber(d2.id)   
    end)
    local total = 0
    for i, v in ipairs(xmlData) do
        local temp = {}
        temp.itemId = v.itemId
        temp.weight = tonumber(v.weight)
        temp.name = getLang(CCCommonUtilsForLua:call("getPropById", v.itemId, "name"))
        total = total + temp.weight
        table.insert(data, temp)
    end
    for i,v in ipairs(data) do
        v.rate = v.weight / total
        v.rate = string.format("%.2f%%", v.rate*100)
    end
    self.ui:setTableViewDataSource("m_tableView", data)
end

function EquipmentGemRateNewDialog:onCloseButtonClick()
    self:closeSelf()
end
-------------------------------------------------------------- 
function EquipmentGemRateNewDialog:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function EquipmentGemRateNewDialog:onTouchMoved(x, y)
end

function EquipmentGemRateNewDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) and not isTouchInsideVis(self.ui.m_sprBg, self.touchX, self.touchY) then
        self:onCloseButtonClick()
    end
end

return EquipmentGemRateNewDialog