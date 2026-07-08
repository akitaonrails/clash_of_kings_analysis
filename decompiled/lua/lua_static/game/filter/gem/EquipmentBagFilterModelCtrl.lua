local FilterModelCtrl = Drequire("game.filter.OwnerFilter").FilterModelCtrl
local EquipmentBagFilterModelCtrl = class("EquipmentBagFilterModelCtrl", FilterModelCtrl)

function EquipmentBagFilterModelCtrl:filter(data)
    if not self.m_filter then
        self.m_filter = self:createFilter()
    end
    local array = {}
    local models = self:getModels()
    for i,v in ipairs(models) do
        if v.hide then
            table.insert(array, v)
        else
            if not v:isAllSelect() and not v:isAllNoSelect() then
                table.insert(array, v)
            end
        end
    end
    return self.m_filter:filter(data, array)
end

return EquipmentBagFilterModelCtrl