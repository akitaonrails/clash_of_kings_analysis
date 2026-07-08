


local AtlantisBossRaidProgressPanle = class("AtlantisBossRaidProgressPanle", cc.Layer)

function AtlantisBossRaidProgressPanle:create(hp)
    local view = AtlantisBossRaidProgressPanle.new()
    Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidProgressPanle_ui"):create(view, 0)
    if view:initView(hp) then
        return view
    end
end

function AtlantisBossRaidProgressPanle:initView(hp)
    self:setHp(hp)
    return true
end

function AtlantisBossRaidProgressPanle:setHp(chp)
    local hp = tonumber(chp)
    self.curHp = hp
    -- self.ui.m_hp_1:setVisible(false)
    for index = 1, 5 do
        self.ui["m_hp_"..index]:setVisible(index <= hp)
    end
end

function AtlantisBossRaidProgressPanle:getHp()
    return self.curHp
end

return AtlantisBossRaidProgressPanle