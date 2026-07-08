--农田
local FarmlandBtn = class("FarmlandBtn", Drequire("game.buildingBtns_v2021.BuildResourceBtn"))

function FarmlandBtn:ctor(param)
    FarmlandBtn.super.ctor(self, param)
end

function FarmlandBtn:create(param)
    local btn = FarmlandBtn.new(param)
    btn:initBtn()    
    return btn
end

function FarmlandBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 提速
    self:addBoostBtn(WorldResourceType.Food)

    -- 道具提速
    self:addBoostByToolBtn(WorldResourceType.Food)

    -- 详情
    self:addDetailBtn()

    -- 资源田升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 收集
    self:addCollectBtn(WorldResourceType.Food)

    -- 扩建
    self:addExtensionBtn()

end

return FarmlandBtn