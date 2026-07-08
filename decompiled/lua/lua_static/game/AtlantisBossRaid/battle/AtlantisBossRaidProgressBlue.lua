


local AtlantisBossRaidProgressBlue = class("AtlantisBossRaidProgressBlue", cc.Layer)

function AtlantisBossRaidProgressBlue:create(hp)
    local view = AtlantisBossRaidProgressBlue.new()
    Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidProgressBlue_ui"):create(view, 0)
    if view:initView(hp) then
        return view
    end
end

function AtlantisBossRaidProgressBlue:initView(hp)
    self:setHp(hp)
    return true
end

function AtlantisBossRaidProgressBlue:setHp(chp)
    local hp = tonumber(chp)
    self.curHp = hp
    -- self.ui.m_hp_1:setVisible(false)
    for index = 1, 5 do
        self.ui["m_hp_"..index]:setVisible(index <= hp)
    end
end

function AtlantisBossRaidProgressBlue:getHp()
    return self.curHp
end

return AtlantisBossRaidProgressBlue