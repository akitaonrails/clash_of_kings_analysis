--[[
    科研工坊
    ScienceStoneBtn
]]

local ScienceStoneBtn = class("ScienceStoneBtn", Drequire("game.buildingBtns_v2021.BuildResourceBtn"))
function ScienceStoneBtn:create(param)
    local btn = ScienceStoneBtn.new(param)
    btn:initBtn()    
    return btn
end

function ScienceStoneBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 提速
    self:addBoostBtn()

    -- 道具提速
    self:addBoostByToolBtn()

    -- 详情
    self:addDetailBtn()

    -- 资源田升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 收集
    self:addCollectBtn()

    -- 扩建
    self:addExtensionBtn()
end

return ScienceStoneBtn