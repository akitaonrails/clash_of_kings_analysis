local MagicWeaponPart = class("MagicWeaponPart", function()
    return cc.Node:create()
end)

local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()

function MagicWeaponPart:create(index)
	local view = MagicWeaponPart.new()
    Drequire("game.MagicWeapon.MagicWeaponPart_ui"):create(view)
    view:initView(index)
	return view
end

function MagicWeaponPart:onEnter()
	registerScriptObserver(self, self.offChoose, "MagicWeaponPart_offChoose")
end

function MagicWeaponPart:onExit()
    unregisterScriptObserver(self, "MagicWeaponPart_offChoose")
end

function MagicWeaponPart:offChoose()
    self.ui.m_spLight:setVisible(false)
end

function MagicWeaponPart:initView(index)
    self.m_index = index

    self:refresh()
end

function MagicWeaponPart:refresh()
    self.m_data = MagicWeaponController:getWeaponDataByIndex(self.m_index)
    local levelData = MagicWeaponController:getWeaponLevelData(self.m_data.weaponId, self.m_data.level)
    local icon = levelData.icon
    local spIcon = CCLoadSprite:call("getSF", icon..".png")
    if spIcon then
        self.ui.m_spIcon:setSpriteFrame(spIcon)
        CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_spIcon, 100, true)
    end

    for i, rune in ipairs(self.m_data.runeList) do
        local spName = "MagicWeapon_shenqi_icon_fuwen0.png"
        if rune.lock == "1" then
            spName = luaXmlController:getPropByIdGroup("luaxml_magic_weapon_rune", rune.runeId, "icon")..".png"
        end
        local frame = CCLoadSprite:call("getSF", spName)
        if frame then
            self.ui["m_spRune"..i]:setSpriteFrame(frame)
        end
    end

    local levelData = MagicWeaponController:getWeaponLevelData(self.m_data.weaponId, self.m_data.level)
    local colorBg = MagicWeaponController:getWeaponColorBG(levelData.color)
    local spColor = CCLoadSprite:call("getSF", colorBg)
    if spColor then
        self.ui.m_spColor:setSpriteFrame(spColor)
        CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_spColor, 100, true)
    end
end

function MagicWeaponPart:refreshArrow()
    local canUpgrade = MagicWeaponController:checkWeaponCanUpgrade(self.m_data.weaponId)
    self.ui.m_arrow:setVisible(canUpgrade)
end

function MagicWeaponPart:setParent(view)
    self.m_parent = view
end

function MagicWeaponPart:getWeaponId()
    return self.m_data.weaponId
end

function MagicWeaponPart:setChoose()
    if self.m_parent then
        self.m_parent:chooseWeapon(self.m_data, 1)
        CCSafeNotificationCenter:postNotification("MagicWeaponPart_offChoose")
        self.ui.m_spLight:setVisible(true)
    end
end

function MagicWeaponPart:onClickWeapon()
    if self.m_parent then
        self.m_parent:chooseWeapon(self.m_data)
        CCSafeNotificationCenter:postNotification("MagicWeaponPart_offChoose")
        self.ui.m_spLight:setVisible(true)
    end
end

function MagicWeaponPart:onClickRune()
    if self.m_parent then
        self.m_parent:chooseWeapon(self.m_data, 2)
        CCSafeNotificationCenter:postNotification("MagicWeaponPart_offChoose")
        self.ui.m_spLight:setVisible(true)
    end
end

return MagicWeaponPart
