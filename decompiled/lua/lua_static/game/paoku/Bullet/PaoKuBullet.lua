local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameObj = Drequire("game.paoku.PaoKuGameObj")
local PaoKuBullet = class("PaoKuBullet", PaoKuGameObj)

function PaoKuBullet:ctor(ctrl, system, config)
    PaoKuBullet.super.ctor(self, ctrl)
    self.m_system = system
    self.m_t = 0
    self.m_state = PaoKuCommon.BulletState.Live
end

function PaoKuBullet:resetData()
    PaoKuBullet.super.resetData(self)
    self.m_t = 0
    self.m_state = PaoKuCommon.BulletState.Live
end

function PaoKuBullet:parseParam(param)
    PaoKuBullet.super.parseParam(self, param)
    -- 注意：必须新建独立 cc.p，*不能*直接 setPosition(param.startPos)。
    -- param.startPos 同时也被存在 m_config.startPos 里（getConfigType("startPos") 会读它），
    -- 如果 m_currentPos 与 m_config.startPos 引用同一张表：
    --   1) update 走 setPositionX/Y 原地写时会写穿"起点"，下一帧位置公式起点漂移；
    --   2) getMoveDistance = currentPos.y - startPos.y 永远是 0，isMoveEnd 永远 false，
    --      子弹超距离也不回收。
    -- 与 PaoKuGameEnemy / PaoKuBlock / PaoKuSoldier 的 parseParam 保持同样的"独立 m_currentPos"约定。
    self.m_currentPos = cc.p(param.startPos.x, param.startPos.y)
end

function PaoKuBullet:recycle()
    PaoKuBullet.super.recycle(self)
end

function PaoKuBullet:onCollision()
end

-- 缓存热路径会用到的 com 引用，避免 update 每帧两次 m_com[key] hash 查找。
-- 与 PaoKuGameEnemy:cacheComRefs 同思路。
function PaoKuBullet:cacheComRefs()
    self.m_moveToEndCom = self:getCom("PaoKuBulletMoveToEndCom")
    self.m_spriteCom    = self:getCom("PaoKuBulletSpriteCom")
end

function PaoKuBullet:isState(state)
    return self.m_state == state
end

function PaoKuBullet:setState(state)
    self.m_state = state
end

function PaoKuBullet:getMoveDistance()
    return self:getPosition().y - self:getConfigType("startPos").y
end

function PaoKuBullet:isMoveEnd()
    return self:getMoveDistance() >= self:getConfigType("distance")
end

function PaoKuBullet:getSystem()
    return self.m_system
end

return PaoKuBullet