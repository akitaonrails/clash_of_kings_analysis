--通用扩建按钮 针对只添加扩建按钮的建筑
local ExtensionBtn = class("ExtensionBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function ExtensionBtn:create(param)
    local btn = ExtensionBtn.new(param)
    btn:initBtn()    
    return btn
end

function ExtensionBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()
    self:addExtensionBtn()

end

return ExtensionBtn