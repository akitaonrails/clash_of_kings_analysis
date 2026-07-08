--弓兵兵营
local BuildArcherBtn = class("BuildArcherBtn", Drequire("game.buildingBtns_v2021.BuildSoldierBtn"))

function BuildArcherBtn:ctor(param)
    BuildArcherBtn.super.ctor(self, param)
end

function BuildArcherBtn:create(param)
    local btn = BuildArcherBtn.new(param)
    btn:initBtn()    
    return btn
end

function BuildArcherBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()
    self:addExtensionBtn()

end

return BuildArcherBtn