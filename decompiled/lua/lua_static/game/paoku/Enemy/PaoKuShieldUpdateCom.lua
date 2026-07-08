local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuShieldUpdateCom = class("PaoKuShieldUpdateCom", PaoKuGameObjCom)
PaoKuShieldUpdateCom.key_name = "PaoKuShieldUpdateCom"

-- 注意：敌人的移动 / y 叠摞 / 后排插队 / x 轴追踪玩家 / 同排组合并
-- 全部由 PaoKuEnemySystem:updateTest 统一驱动；本组件只负责每帧的
-- 精灵 / 缩放 / 阴影刷新，不再参与移动逻辑，也不再做 appear→move→attack 的状态机切换。
-- 老版本里 isMoveToCollision / getMoveTarget / getAttackTarget / getMoveTargetPos /
-- isMoveOver / isInAttackRange 及对应的 update 都已删除，避免与新的行列模式冲突。

function PaoKuShieldUpdateCom:create(obj, param)
    local com = PaoKuShieldUpdateCom.new()
    com:init(obj, param)
    return com
end

function PaoKuShieldUpdateCom:init(obj, param)
    PaoKuShieldUpdateCom.super.init(self, obj, param)
end

function PaoKuShieldUpdateCom:update(dt)
    local obj = self.m_obj
    if obj:isState(PaoKuCommon.EnemyState.dead) then
        return
    end
    local moveScaleCom = obj.m_moveScaleCom or obj:getCom("PaoKuMoveScaleCom")
    if moveScaleCom then
        moveScaleCom:update(dt)
    end
    local sprite = obj.m_spriteCom or obj:getCom("PaoKuEnemySpriteCom")
    if sprite then
        sprite:update()
    end
end

return PaoKuShieldUpdateCom
