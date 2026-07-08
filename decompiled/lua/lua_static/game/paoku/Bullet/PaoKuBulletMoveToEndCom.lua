local PaoKuMoveToEndCom = Drequire("game.paoku.CommonCom.PaoKuMoveToEndCom")
local PaoKuBulletMoveToEndCom = class("PaoKuBulletMoveToEndCom", PaoKuMoveToEndCom)
PaoKuBulletMoveToEndCom.key_name = "PaoKuBulletMoveToEndCom"

function PaoKuBulletMoveToEndCom:create(obj, param)
    local com = PaoKuBulletMoveToEndCom.new()
    com:init(obj, param)
    return com
end

function PaoKuBulletMoveToEndCom:init(obj, param)
    PaoKuBulletMoveToEndCom.super.init(self, obj, param)
    -- 子弹一旦发射后 m_rotation 锁定，vx/vy 全程是常量。
    -- 老版本每帧 update + peekPositionAfterDt 共算 2 次 _velocityDir = 4 次 cos/sin，
    -- 同时还跑 4 次 getConfigType hash 查找。改成 init 阶段算一次缓存：
    --   * m_vx / m_vy           —— 速度单位向量（rotation 决定，常量）
    --   * m_startX / m_startY   —— 出生位置标量
    --   * m_speed               —— 父类 init 已缓存
    -- 整局子弹密度大时这条路径调用极高频，省下来很可观。
    --
    -- 注意：不能复用父类缓存的 self.m_startPos 引用！PaoKuBullet:parseParam 里有
    -- `self:setPosition(param.startPos)`，把 obj.m_currentPos 直接 *aliased* 到了
    -- param.startPos 这张表。父类的 m_startPos = param.startPos 与 m_currentPos 指同一表，
    -- update 里 setPositionX/Y 一旦原地写就会写穿"起点"，下一帧 startPos.x 已经飘了，
    -- 累计起来速度看似变快、距离判定也错乱。所以这里拆成标量做一次性快照。
    self.m_startX = param.startPos.x
    self.m_startY = param.startPos.y
    self.m_vx, self.m_vy = self:_computeVelocityDir(obj.m_rotation)
    -- peek 出来的位置是临时值（仅在 _getBulletSweepRect 那一行短暂使用）。
    -- 复用同一个 cc.p 表，省掉每帧每个子弹一次 cc.p 分配。
    self.m_peekPos = self.m_peekPos or cc.p(0, 0)
end

--- 根据角度算速度单位向量。保留原始三角公式：angle>0 是右偏，<0 是左偏，向上飞。
function PaoKuBulletMoveToEndCom:_computeVelocityDir(angle)
    local vx, vy
    if angle > 0 then
        vx = math.cos((90 - angle) * math.pi / 180)
        vy = math.sin((90 - angle) * math.pi / 180)
    else
        vx = -math.cos((90 + angle) * math.pi / 180)
        vy = math.sin((90 + angle) * math.pi / 180)
    end
    return vx, vy
end

--- 本帧即将移动一步后的位置（不修改 m_t），用于扫掠碰撞防穿模。
--- 返回 self.m_peekPos 复用表 —— 调用方必须当作 read-only 瞬时值，不要长期持有。
function PaoKuBulletMoveToEndCom:peekPositionAfterDt(dt)
    local obj = self.m_obj
    local p = self.m_peekPos
    if not dt or dt <= 0 then
        local cur = obj:getPosition()
        p.x = cur.x
        p.y = cur.y
        return p
    end
    local t = obj.m_t + dt
    local speed = self.m_speed
    p.x = self.m_startX + self.m_vx * speed * t
    p.y = self.m_startY + self.m_vy * speed * t
    return p
end

function PaoKuBulletMoveToEndCom:update(dt)
    local obj = self.m_obj
    obj.m_t = obj.m_t + dt
    local t = obj.m_t
    local speed = self.m_speed
    -- 原地写 X/Y，避免每帧 cc.p 分配。
    -- 这里读 m_startX/m_startY 标量而非 self.m_startPos 引用，原因见 init 里的说明。
    obj:setPositionX(self.m_startX + self.m_vx * speed * t)
    obj:setPositionY(self.m_startY + self.m_vy * speed * t)
end

return PaoKuBulletMoveToEndCom
