--秘银矿
local SilverFactoryBtn = class("SilverFactoryBtn", Drequire("game.buildingBtns_v2021.BuildResourceBtn"))

function SilverFactoryBtn:ctor(param)
    SilverFactoryBtn.super.ctor(self, param)
end

function SilverFactoryBtn:create(param)
    local btn = SilverFactoryBtn.new(param)
    btn:initBtn()    
    return btn
end

function SilverFactoryBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 提速
    self:addBoostBtn(WorldResourceType.Stone)

    -- 道具提速
    self:addBoostByToolBtn(WorldResourceType.Stone)

    -- 详情
    self:addDetailBtn()

    -- 资源田升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 收集
    self:addCollectBtn(WorldResourceType.Stone)

    self:addExtensionBtn()

end

return SilverFactoryBtn