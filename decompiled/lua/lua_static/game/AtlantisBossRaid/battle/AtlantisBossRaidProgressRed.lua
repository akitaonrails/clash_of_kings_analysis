

local AtlantisBossRaidProgressRed = class("AtlantisBossRaidProgressRed", cc.Layer)

function AtlantisBossRaidProgressRed:create(hp, maxHp)
    local view = AtlantisBossRaidProgressRed.new()
    Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidProgressRed_ui"):create(view, 0)
    if view:initView(tonumber(hp), tonumber(maxHp)) then
        return view
    end
end

function AtlantisBossRaidProgressRed:initView(hp, maxHp)
    self.maxHP = tonumber(maxHp)
    self:setHp(hp)
    return true
end

function AtlantisBossRaidProgressRed:setHp(hp)
    self.ui.m_hp:setScaleX( tonumber(hp)/self.maxHP )
end

return AtlantisBossRaidProgressRed