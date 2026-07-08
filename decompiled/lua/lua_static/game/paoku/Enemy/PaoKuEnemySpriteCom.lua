local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuEnemySpriteCom = class("PaoKuEnemySpriteCom", PaoKuGameObjCom)
PaoKuEnemySpriteCom.key_name = "PaoKuEnemySpriteCom"

-- 模块级缓存：全场共用 winSize，避免每敌人每帧去 C++ 取
local _winSize = nil
local function _getWinSize()
    if not _winSize then
        _winSize = cc.Director:getInstance():getWinSize()
    end
    return _winSize
end

function PaoKuEnemySpriteCom:create(obj, param)
    local com = PaoKuEnemySpriteCom.new()
    com:init(obj, param)
    return com
end

function PaoKuEnemySpriteCom:init(obj, param)
    PaoKuEnemySpriteCom.super.init(self, obj, param)
    local sprite = obj:getCom("PaoKuSprite")
    if not sprite then
        sprite = Drequire("game.paoku.CommonCom.PaoKuSprite"):create(obj, param)
    else
        sprite:init(obj, param)
    end

    sprite:setAnchorPoint(obj:getSpAnchorPoint())
    sprite:setScale(obj:getScale())

    if param.shadowName then
        local shadow = obj:getCom("PaoKuShadow")
        if not shadow then
            shadow = Drequire("game.paoku.CommonCom.PaoKuShadow"):create(obj, param)
        else
            shadow:init(obj, param)
        end
    end

    if param.box then
        local box = obj:getCom("PaoKuCollisionBox")
        if not box then
            box = Drequire("game.paoku.CommonCom.PaoKuCollisionBox"):create(obj, param)
        else
            box:init(obj, param)
        end
    end

    -- 热路径引用缓存：避免 update 每帧做 m_com[key] 的 hash 查找
    self.m_sprite = sprite
    self.m_shadow = obj:getCom("PaoKuShadow")
    self.m_box = obj:getCom("PaoKuCollisionBox")

    -- dirty 状态：用于跳过未变化时的 set* 调用，避免 cocos 反复置脏 / 父节点重排
    self.m_lastPosX = nil
    self.m_lastPosY = nil
    self.m_lastZ = nil
    self.m_lastScale = nil

    self:update()
end

function PaoKuEnemySpriteCom:recycle()
    -- 回收后下次复用时需要重新同步一次 transform
    self.m_lastPosX = nil
    self.m_lastPosY = nil
    self.m_lastZ = nil
    self.m_lastScale = nil
end

function PaoKuEnemySpriteCom:update()
    local obj = self.m_obj
    local pos = obj:getPosition()
    local sprite = self.m_sprite

    local px, py = pos.x, pos.y
    if px ~= self.m_lastPosX or py ~= self.m_lastPosY then
        sprite:setPosition(pos)
        local shadow = self.m_shadow
        if shadow then
            shadow:setPosition(pos)
        end
        local box = self.m_box
        if box then
            box:setPosition(pos)
        end
        self.m_lastPosX = px
        self.m_lastPosY = py
    end

    local winSize = _getWinSize()
    -- 取整，避免亚像素微变化频繁触发 setZOrder（setZOrder 会标脏父节点的 children 排序）
    local z = math.floor((winSize.height - py) * winSize.width + winSize.width - px)
    if z ~= self.m_lastZ then
        sprite:setZOrder(z)
        self.m_lastZ = z
    end

    local scale = obj:getScale()
    if scale ~= self.m_lastScale then
        sprite:setScale(scale)
        self.m_lastScale = scale

        local shadow = self.m_shadow
        if shadow then
            local tempScale = math.max(scale, 0.6)
            shadow:setScale(scale)
        end
    end
end

return PaoKuEnemySpriteCom
