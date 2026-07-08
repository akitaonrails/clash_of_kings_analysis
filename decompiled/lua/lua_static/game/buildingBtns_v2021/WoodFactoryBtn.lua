--伐木场
local WoodFactoryBtn = class("WoodFactoryBtn", Drequire("game.buildingBtns_v2021.BuildResourceBtn"))

function WoodFactoryBtn:ctor(param)
    WoodFactoryBtn.super.ctor(self, param)
end

function WoodFactoryBtn:create(param)
    local btn = WoodFactoryBtn.new(param)
    btn:initBtn()    
    return btn
end

function WoodFactoryBtn:initBtn()
    -- 提速
    self:addBoostBtn(WorldResourceType.Wood)

    -- 道具提速
    self:addBoostByToolBtn(WorldResourceType.Wood)

    -- 详情
    self:addDetailBtn()

    -- 资源田升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 收集
    self:addCollectBtn(WorldResourceType.Wood)

    self.buildKey = self.param:valueForKey("buildKey"):intValue()
    self:addExtensionBtn()

end

return WoodFactoryBtn