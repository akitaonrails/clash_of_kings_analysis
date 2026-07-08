--步兵兵营
local BuildInfantryBtn = class("BuildInfantryBtn", Drequire("game.buildingBtns_v2021.BuildSoldierBtn"))

function BuildInfantryBtn:ctor(param)
    BuildInfantryBtn.super.ctor(self, param)
end

function BuildInfantryBtn:create(param)
    local btn = BuildInfantryBtn.new(param)
    btn:initBtn()    
    return btn
end

function BuildInfantryBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()
    self:addExtensionBtn()

end

return BuildInfantryBtn