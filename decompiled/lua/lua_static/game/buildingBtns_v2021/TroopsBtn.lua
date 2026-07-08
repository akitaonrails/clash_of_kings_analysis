--行军帐篷
local TroopsBtn = class("TroopsBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function TroopsBtn:create(param)
    local btn = TroopsBtn.new(param)
    btn:initBtn()    
    return btn
end

function TroopsBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()
    
    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()
    
    self:addExtensionBtn()

end

return TroopsBtn