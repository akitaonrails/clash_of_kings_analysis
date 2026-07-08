--骑兵兵营
local BuildCavalryBtn = class("BuildCavalryBtn", Drequire("game.buildingBtns_v2021.BuildSoldierBtn"))

function BuildCavalryBtn:ctor(param)
    BuildCavalryBtn.super.ctor(self, param)
end

function BuildCavalryBtn:create(param)
    local btn = BuildCavalryBtn.new(param)
    btn:initBtn()    
    return btn
end

function BuildCavalryBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()
    self:addExtensionBtn()

end

return BuildCavalryBtn