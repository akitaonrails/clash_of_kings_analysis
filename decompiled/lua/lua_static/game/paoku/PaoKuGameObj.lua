local PaoKuGameObj = class("PaoKuGameObj")

function PaoKuGameObj:ctor(ctrl)
    self.m_gameCtrl = ctrl
    self.m_currentPos = cc.p(0, 0)
    self.m_spAnchorPoint = cc.p(0.5, 0.5)
    self.m_anchorPoint = cc.p(0.5, 0.5)
    self.m_config = nil
    self.m_com = {}
    self.m_scale = 1
    self.m_rotation = 0
end

function PaoKuGameObj:setConfig(config)
    self.m_config = config
end

function PaoKuGameObj:getConfig()
    return self.m_config
end

function PaoKuGameObj:getConfigType(name)
    if not self.m_config then
        return nil
    end
    return self.m_config[name]
end

function PaoKuGameObj:resetData()
    self.m_currentPos = cc.p(0, 0)
    self.m_spAnchorPoint = cc.p(0.5, 0.5)
    self.m_anchorPoint = cc.p(0.5, 0)
    self.m_config = nil
    self.m_scale = 1
    self.m_rotation = 0
end

function PaoKuGameObj:parseParam(param)
    self.m_scale = param.startScale or 1
    self.m_anchorPoint = param.anchorPoint or cc.p(0.5, 0)
    self.m_spAnchorPoint = param.spAnchorPoint or cc.p(0.5, 0.5)
end

function PaoKuGameObj:getAnchorPoint()
    return self.m_anchorPoint
end

function PaoKuGameObj:getSpAnchorPoint()
    return self.m_spAnchorPoint
end

function PaoKuGameObj:getPosition()
    return self.m_currentPos
end

function PaoKuGameObj:setPosition(pos)
    self.m_currentPos = pos
end

function PaoKuGameObj:setPositionY(y)
    self.m_currentPos.y = y
end

function PaoKuGameObj:getPositionY()
    return self.m_currentPos.y
end

function PaoKuGameObj:setPositionX(x)
    self.m_currentPos.x = x
end

function PaoKuGameObj:getPositionX()
    return self.m_currentPos.x
end

function PaoKuGameObj:getScale()
    return self.m_scale
end

function PaoKuGameObj:setScale(scale)
    self.m_scale = scale
end

function PaoKuGameObj:setRotation(rotation)
    self.m_rotation = rotation
end

function PaoKuGameObj:getRotation()
    return self.m_rotation
end

function PaoKuGameObj:setCom(key, com)
    self.m_com[key] = com
end

function PaoKuGameObj:getCom(key)
    return self.m_com[key]
end

-- 注意：getSize / getRect 都改为「per-obj 缓存复用」——
--   每次调用把字段写回 self.m_sizeCache / self.m_rectCache 后返回该表，不再每次 new。
--   保证两个不同对象返回不同表（互不污染）；同对象连续两次调用返回的是同一张表，
--   后一次会覆盖前一次的字段。
-- 持有同一对象 rect 跨第二次 getRect 调用的代码（如 _getBulletSweepRect、
-- PaoKuPlayerSystem.m_soldierSize 长期缓存）必须先 snapshot 出 4 个数 / clone 一份。
-- 这层 cache 抹平了热路径上巨量 cc.rect / cc.size 分配（碰撞检测 / 网格重建 / 血条），
-- 是 paoku 主要 GC 压力来源之一。

function PaoKuGameObj:getSize(out)
    local size = self:getConfigType("size")
    local scale = self.m_scale
    local w = size.width * scale
    local h = size.height * scale
    if out then
        out.width = w
        out.height = h
        return out
    end
    local sz = self.m_sizeCache
    if not sz then
        sz = cc.size(0, 0)
        self.m_sizeCache = sz
    end
    sz.width = w
    sz.height = h
    return sz
end

function PaoKuGameObj:getRect(pos, out)
    if not self.m_config then
        if out then
            out.x = 0; out.y = 0; out.width = 0; out.height = 0
            return out
        end
        return cc.rect(0, 0, 0, 0)
    end
    if not pos then
        pos = self.m_currentPos
    end
    -- 复用 size 缓存：getRect 内部不要再 new cc.size
    local size = self:getSize()
    local anchorPoint = self.m_anchorPoint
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
    local rect = self.m_rectCache
    if not rect then
        rect = cc.rect(0, 0, 0, 0)
        self.m_rectCache = rect
    end
    rect.x = rectX
    rect.y = rectY
    rect.width = w
    rect.height = h
    return rect
end

function PaoKuGameObj:recycle()
    for key, value in pairs(self.m_com) do
        value:recycle()
    end
end

function PaoKuGameObj:getGameCtrl()
    return self.m_gameCtrl
end

function PaoKuGameObj:getObjType()
    return tonumber(self.m_config.type)
end

return PaoKuGameObj