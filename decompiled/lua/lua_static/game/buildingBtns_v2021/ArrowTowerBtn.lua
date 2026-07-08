--箭塔
local ArrowTowerBtn = class("ArrowTowerBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function ArrowTowerBtn:create(param)
    local btn = ArrowTowerBtn.new(param)
    btn:initBtn()    
    return btn
end

function ArrowTowerBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    self:addExtensionBtn()

end

return ArrowTowerBtn