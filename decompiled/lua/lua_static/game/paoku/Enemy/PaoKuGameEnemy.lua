local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameObj = Drequire("game.paoku.PaoKuGameObj")
local PaoKuGameEnemy = class("PaoKuGameEnemy", PaoKuGameObj)

function PaoKuGameEnemy:ctor(ctrl)
    PaoKuGameEnemy.super.ctor(self, ctrl)
    self.m_state = PaoKuCommon.EnemyState.none
    self.m_hp = 0
end

function PaoKuGameEnemy:resetData()
    PaoKuGameEnemy.super.resetData(self)
    self.m_state = PaoKuCommon.EnemyState.none
    self.m_hp = 0
end

function PaoKuGameEnemy:recycle()
    PaoKuGameEnemy.super.recycle(self)
end

function PaoKuGameEnemy:isState(state)
    return self.m_state == state
end

function PaoKuGameEnemy:setState(state)
    self.m_state = state
end

function PaoKuGameEnemy:parseParam(param)
    PaoKuGameEnemy.super.parseParam(self, param)
    self.m_hp = param.hp
    self.m_currentPos = cc.p(param.startPos.x, param.startPos.y)

    -- 展平热路径字段，避免每帧 getConfigType("xxx") 做 hash 查找
    self.m_collisionSize = param.collisionSize
    self.m_speedAbs = param.speed and math.abs(param.speed) or 0
    self.m_atkSpeed = param.atkSpeed
end

-- 组件全部 create/init 完成后调用，缓存热路径需要的组件引用
function PaoKuGameEnemy:cacheComRefs()
    self.m_moveToEndCom     = self:getCom("PaoKuMoveToEndCom")
    self.m_shieldUpdateCom  = self:getCom("PaoKuShieldUpdateCom")
    self.m_spriteCom        = self:getCom("PaoKuEnemySpriteCom")
    self.m_moveScaleCom     = self:getCom("PaoKuMoveScaleCom")
    self.m_spriteAnim       = self:getCom("PaoKuSprite")
end

function PaoKuGameEnemy:onCollisionBullet(bullet)
end

function PaoKuGameEnemy:getHpPercent()
    local maxHp = self:getConfigType("hp")
    if maxHp > 0 then
        return self.m_hp / maxHp
    end
    return 0
end

function PaoKuGameEnemy:getCollisionRect(pos, out)
    if not pos then
        pos = self.m_currentPos
    end
    local anchorPoint = self.m_anchorPoint
    local size = self.m_collisionSize or self:getConfigType("collisionSize")
    local w = size.width
    local h = size.height
    local rectX = pos.x - w * anchorPoint.x
    local rectY = pos.y - h * anchorPoint.y
    if out then
        out.x = rectX
        out.y = rectY
        out.width = w
        out.height = h
        return out
    end
    return cc.rect(rectX, rectY, w, h)
end

function PaoKuGameEnemy:isCollisionOther()
    return true
end

function PaoKuGameEnemy:isCanCollisionOther()
    return true
end

return PaoKuGameEnemy