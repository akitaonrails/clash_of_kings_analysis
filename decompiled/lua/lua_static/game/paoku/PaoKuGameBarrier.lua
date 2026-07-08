local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameObj = Drequire("game.paoku.PaoKuGameObj")
local PaoKuGameBarrier = class("PaoKuGameBarrier", PaoKuGameObj)

function PaoKuGameBarrier:ctor(ctrl)
    PaoKuGameBarrier.super.ctor(self, ctrl)
    self.m_t = 0
    self.m_state = PaoKuCommon.BarrierState.Live
end

function PaoKuGameBarrier:resetData()
    PaoKuGameBarrier.super.resetData(self)
    self.m_t = 0
    self.m_state = PaoKuCommon.BarrierState.Live
end

function PaoKuGameBarrier:parseParam(param)
    PaoKuGameBarrier.super.parseParam(self, param)
    self.m_currentPos = cc.p(param.startPos.x, param.startPos.y)
end

function PaoKuGameBarrier:recycle()
    PaoKuGameBarrier.super.recycle(self)
end

function PaoKuGameBarrier:isState(state)
    return self.m_state == state
end

function PaoKuGameBarrier:setState(state)
    self.m_state = state
end

return PaoKuGameBarrier