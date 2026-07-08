local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuSoldierSpriteCom = class("PaoKuSoldierSpriteCom", PaoKuGameObjCom)
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuSoundUtil = Drequire("game.paoku.CommonUtil.PaoKuSoundUtil")
PaoKuSoldierSpriteCom.key_name = "PaoKuSoldierSpriteCom"

function PaoKuSoldierSpriteCom:create(obj, param)
    local com = PaoKuSoldierSpriteCom.new()
    com:init(obj, param)
    return com
end

function PaoKuSoldierSpriteCom:init(obj, param)
    PaoKuSoldierSpriteCom.super.init(self, obj, param)

    local sprite = obj:getCom("PaoKuSprite")
    if not sprite then
        sprite = Drequire("game.paoku.CommonCom.PaoKuSprite"):create(obj, param)
    else
        sprite:init(obj, param)
    end
    
    sprite:setScale(obj:getScale())
    sprite:setAnchorPoint(obj:getSpAnchorPoint())
    sprite:setZOrder(param.zIndex)
    self:upDateInitAnimation(param.direction, self.m_obj:getWeaponLevel())

    -- 注意 spine 三件套（PaoKuSpine / PaoKuLevelUpDownSpine / PaoKuSoldierAppearSpine）复用规则：
    --   * 首次构造：拼一份带 jsonPath/atlasPath/parentNode 的"嵌套 config"，传给 PaoKuSpine:create。
    --   * 池复用且 m_sprite 仍在：直接 setVisible(false)，*不要*再 init（避免重复 IFSkeletonAnimation:create）。
    --   * 池复用但 m_sprite 为空：士兵死亡时 PaoKuGameObj:recycle → PaoKuSpine:recycle 会
    --     removeFromParent 并置 nil；此时必须用正确嵌套 cfg 调 init 重建，不能 setVisible。
    --   同一局内：m_gameCtrl 不变、layer 不变、shengji/appear 资源在所有 soldier 间共用，复用绝对安全。
    local function ensureSpine(comKey, createCls, subCfg, parentNode)
        local spine = self.m_obj:getCom(comKey)
        local cfg = {
            jsonPath      = subCfg.jsonPath,
            atlasPath     = subCfg.atlasPath,
            jsonNameFile  = subCfg.jsonNameFile,
            atlasNameFile = subCfg.atlasNameFile,
            isLocal       = param.isLocal,
            parentNode    = parentNode,
        }
        if not spine then
            spine = createCls:create(obj, cfg)
        elseif not spine.m_sprite then
            spine:init(obj, cfg)
        end
        -- create / init 都会把 m_sprite 设为 visible；特效 spine 默认应隐藏，
        -- 等 showAppearEffect / showLevelUpEffect 再打开。预加载池子 startPos=(0,0)，
        -- 若漏 hide 会在左下角一直闪 appear 光效。
        if spine.m_sprite then
            spine:setVisible(false)
        end
        return spine
    end

    ensureSpine("PaoKuSpine", Drequire("game.paoku.CommonCom.PaoKuSpine"),
        param.shengji, self.m_obj:getUpEffectLayer())
    ensureSpine("PaoKuLevelUpDownSpine", Drequire("game.paoku.Player.PaoKuLevelUpDownSpine"),
        param.shengji, self.m_obj:getDownEffectLayer())
    ensureSpine("PaoKuSoldierAppearSpine", Drequire("game.paoku.Player.PaoKuSoldierAppearSpine"),
        param.appear, self.m_obj:getUpEffectLayer())

    if param.shadowName then
        local shadow = obj:getCom("PaoKuShadow")
        if not shadow then
            shadow = Drequire("game.paoku.CommonCom.PaoKuShadow"):create(obj, param)
        else
            shadow:init(obj, param)
        end
    end

    self:setPosition(param.startPos)
end

function PaoKuSoldierSpriteCom:upDateInitAnimation(direction, level)
    if direction ~= PaoKuCommon.MoveDirection.No then
        self:setAnimation("move")
        return
    end
    self:setIdle(level)
end

function PaoKuSoldierSpriteCom:upDateStopMove(direction, inFire)
    if direction ~= PaoKuCommon.MoveDirection.No then
        if inFire then
            self:setAnimationOnce("attack")
        else
            self:setIdle(self.m_obj:getWeaponLevel())
        end
    else
        if inFire then
            self:setIdle(self.m_obj:getWeaponLevel())
        end
    end
end

function PaoKuSoldierSpriteCom:setIdle(level)
    if self:isContinuousAttack(level) then
        self:setAnimation("attack")
    else
        self:setAnimation("idle")
    end
end

function PaoKuSoldierSpriteCom:isContinuousAttack(level)
    return PaoKuCommon.WeaponConfig[level].shootOffsetTime == 0
end

function PaoKuSoldierSpriteCom:showLevelUpEffect()
    local spine = self.m_obj:getCom("PaoKuSpine")
    spine:setAnimation("UP", fales, function()
        spine:setVisible(false)
    end)
    spine:setVisible(true)
    local spineDown = self.m_obj:getCom("PaoKuLevelUpDownSpine")
    spineDown:setAnimation("DOWN", fales, function()
        spineDown:setVisible(false)
    end)
    spineDown:setVisible(true)
end

function PaoKuSoldierSpriteCom:showAppearEffect()
    -- 桶板加 6 兵会同帧 6 次触发 paoku_add_soldier，节流到 1 次
    PaoKuSoundUtil.play(SoundName.paoku_add_soldier)
    local spineAppear = self.m_obj:getCom("PaoKuSoldierAppearSpine")
    spineAppear:setAnimation("animation", fales, function()
        spineAppear:setVisible(false)
    end)
    spineAppear:setVisible(true)
end

function PaoKuSoldierSpriteCom:setPosition(pos)
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:setPosition(pos)
    local spine = self.m_obj:getCom("PaoKuSpine")
    spine:setPosition(pos)
    local spineDown = self.m_obj:getCom("PaoKuLevelUpDownSpine")
    spineDown:setPosition(pos)
    local spineAppear = self.m_obj:getCom("PaoKuSoldierAppearSpine")
    spineAppear:setPosition(pos)
    local shadow = self.m_obj:getCom("PaoKuShadow")
    if shadow then
        shadow:setPosition(pos)
    end
end

function PaoKuSoldierSpriteCom:setAnimation(name)
    local arrayFrame = self.m_obj:getAnimationFrames(name)
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:stopAnimation()
    sprite:setAnimation(arrayFrame, PaoKuCommon.Speed)
end

function PaoKuSoldierSpriteCom:setAnimationOnce(name)
    local arrayFrame = self.m_obj:getAnimationFrames(name)
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:stopAnimation()
    sprite:setAnimationOnce(arrayFrame, PaoKuCommon.Speed)
end

function PaoKuSoldierSpriteCom:stopAllAnimation()
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:stopAnimation()
end

function PaoKuSoldierSpriteCom:setRotation(rotation)
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:setRotation(rotation)
end

function PaoKuSoldierSpriteCom:getSprite()
    return self.m_obj:getCom("PaoKuSprite"):getSprite()
end

return PaoKuSoldierSpriteCom