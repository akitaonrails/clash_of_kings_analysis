--铁矿场
local IronFactoryBtn = class("IronFactoryBtn", Drequire("game.buildingBtns_v2021.BuildResourceBtn"))

function IronFactoryBtn:ctor(param)
    IronFactoryBtn.super.ctor(self, param)
end

function IronFactoryBtn:create(param)
    local btn = IronFactoryBtn.new(param)
    btn:initBtn()    
    return btn
end

function IronFactoryBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 提速
    self:addBoostBtn(WorldResourceType.Iron)

    -- 道具提速
    self:addBoostByToolBtn(WorldResourceType.Iron)

    -- 详情
    self:addDetailBtn()

    -- 资源田升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 收集
    self:addCollectBtn(WorldResourceType.Iron)
    
    self:addExtensionBtn()

end

return IronFactoryBtn