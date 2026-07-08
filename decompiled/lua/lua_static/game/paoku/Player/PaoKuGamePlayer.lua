local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameObj = Drequire("game.paoku.PaoKuGameObj")
local PaoKuGamePlayer = class("PaoKuGamePlayer", PaoKuGameObj)

function PaoKuGamePlayer:ctor(ctrl)
    PaoKuGamePlayer.super.ctor(self, ctrl)
    self.m_hp = 0
    self.m_state = PaoKuCommon.PlayerState.Live
end

function PaoKuGamePlayer:resetData()
    PaoKuGamePlayer.super.resetData(self)
    self.m_hp = 0
    self.m_state = PaoKuCommon.PlayerState.Live
end

function PaoKuGamePlayer:recycle()
    PaoKuGamePlayer.super.recycle(self)
end

function PaoKuGamePlayer:parseParam(param)
    PaoKuGamePlayer.super.parseParam(self, param)
    self.m_hp = param.hp
end

function PaoKuGamePlayer:beAttacked(enemy)
    if self:isState(PaoKuCommon.PlayerState.Dead) then
        return
    end
    local hurt = enemy:getConfigType("hurt")
    self.m_hp = self.m_hp - hurt
    self.m_gameCtrl:onHit(self, -hurt, self.m_hp <= 0, true, true)
end

function PaoKuGamePlayer:getHpBarOffset()
    return self:getConfigType("hpBarOffset")
end

function PaoKuGamePlayer:isState(state)
    return self.m_state == state
end

function PaoKuGamePlayer:setState(state)
    self.m_state = state
end

return PaoKuGamePlayer