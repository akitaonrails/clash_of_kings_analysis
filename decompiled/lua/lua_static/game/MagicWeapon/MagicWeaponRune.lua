local MagicWeaponRune = class("MagicWeaponRune", function()
    return cc.Node:create()
end)

local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()
local RUNE_ARROW_FLOAT_ACTION_TAG = 53110501

function MagicWeaponRune:create()
	local view = MagicWeaponRune.new()
    Drequire("game.MagicWeapon.MagicWeaponRune_ui"):create(view)
	return view
end

function MagicWeaponRune:onEnter()
	registerScriptObserver(self, self.offChoose, "MagicWeaponRune_offChoose")
end

function MagicWeaponRune:onExit()
    unregisterScriptObserver(self, "MagicWeaponRune_offChoose")
    self:stopArrowFloatAction()
end

function MagicWeaponRune:offChoose()
    self.ui.m_spLight:setVisible(false)
end

function MagicWeaponRune:setData(weapon, data, index)
    if weapon then
        self.m_weaponData = weapon
    end

    self.m_data = data
    self.m_index = index

    self.ui.m_spLock:setVisible(data.lock and data.lock == "0")
    self.ui.m_spIcon:setVisible(data.lock and data.lock == "1")

    local icon = luaXmlController:getPropByIdGroup("luaxml_magic_weapon_rune", self.m_data.runeId, "icon")
    local spIcon = CCLoadSprite:call("getSF", icon..".png")
    if spIcon then
        self.ui.m_spIcon:setSpriteFrame(spIcon)
    end

    if self.m_parent and self.m_parent.m_runeIndex == index then
        self.ui.m_spLight:setVisible(true)
    else
        self.ui.m_spLight:setVisible(false)
    end

    self.ui.m_lbLevel:setVisible(data.lock and data.lock == "1")
    self.ui.m_lbLevel:setString("Lv."..self.m_data.runeLevel)

    self:refreshArrow()
end

function MagicWeaponRune:refresh(data)
    self:setData(nil, data, self.m_index)
end

function MagicWeaponRune:refreshArrow()
    local canUpgrade = MagicWeaponController:checkRuneCanUpgrade(self.m_weaponData, self.m_data, self.m_index)
    self.ui.m_arrow:setVisible(canUpgrade)
    if canUpgrade then
        self:startArrowFloatAction()
    else
        self:stopArrowFloatAction()
    end
end

function MagicWeaponRune:showUpgradeSpine()
    if not self.m_anim then
        self.m_anim = utils.createSpineAnimation("sk_MagicWeapon_Effect_face.atlas", "skinparticle/MagicWeapon_Effect.json")
        self.ui.m_spineNode:addChild(self.m_anim)
    end
    if self.m_anim then
        self.m_anim:setAnimation(0, "animation2", false)
    end
end 

function MagicWeaponRune:startArrowFloatAction()
    if not self.ui or not self.ui.m_arrow then
        return
    end

    local arrow = self.ui.m_arrow
    if not self.m_arrowOriginY then
        self.m_arrowOriginY = arrow:getPositionY()
    end

    arrow:stopActionByTag(RUNE_ARROW_FLOAT_ACTION_TAG)
    arrow:setPositionY(self.m_arrowOriginY)

    local moveUp = cc.MoveBy:create(1, cc.p(0, 10))
    local moveDown = cc.MoveBy:create(1, cc.p(0, -10))
    local seq = cc.Sequence:create(moveUp, moveDown)
    local action = cc.RepeatForever:create(seq)
    action:setTag(RUNE_ARROW_FLOAT_ACTION_TAG)
    arrow:runAction(action)
end

function MagicWeaponRune:stopArrowFloatAction()
    if not self.ui or not self.ui.m_arrow then
        return
    end

    local arrow = self.ui.m_arrow
    arrow:stopActionByTag(RUNE_ARROW_FLOAT_ACTION_TAG)
    if self.m_arrowOriginY then
        arrow:setPositionY(self.m_arrowOriginY)
    end
end

function MagicWeaponRune:setParent(view)
    self.m_parent = view
end

function MagicWeaponRune:setChoose(bChoose)
    self.ui.m_spLight:setVisible(bChoose)
end

function MagicWeaponRune:onClickRune()
    if self.m_parent then
        self.m_parent:chooseRune(self.m_data, self.m_index)
        CCSafeNotificationCenter:postNotification("MagicWeaponRune_offChoose")
        self.ui.m_spLight:setVisible(true)
    end
end

return MagicWeaponRune
