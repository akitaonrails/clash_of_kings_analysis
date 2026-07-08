local MagicWeaponBookCell = class("MagicWeaponBookCell", function()
    return cc.Node:create()
end)

local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()

function MagicWeaponBookCell:create()
    local view = MagicWeaponBookCell.new()
    Drequire("game.MagicWeapon.MagicWeaponBookCell_ui"):create(view)
    return view
end

function MagicWeaponBookCell:setData(data, parent)
    self.m_parent = parent
    local levelData = MagicWeaponController:getWeaponLevelDataById(data)
    self.m_data = levelData
    local level = tonumber(levelData.level)
    local weaponData = MagicWeaponController:getWeaponDataById(levelData.magic_weapon)
    self.m_weapon = weaponData
    if not weaponData then
        return
    end


    local colorBg = MagicWeaponController:getWeaponColorBG2(levelData.color)
    local spColor = CCLoadSprite:call("getSF", colorBg)
    if spColor then
        self.ui.m_colorBg:setSpriteFrame(spColor)
    end

    local icon = levelData.icon
    local spWeapon = CCLoadSprite:call("getSF", icon..".png")
    if spWeapon then
        self.ui.m_icon:setSpriteFrame(spWeapon)
        CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_icon, 110, true)
    end

    local curLevel = tonumber(weaponData.level)
    self.m_lock = false
    if curLevel < level then
        self.m_lock = true 
    end
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_colorBg, self.m_lock)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_icon, self.m_lock)
end

function MagicWeaponBookCell:showEffect()
    self.ui.m_light:setVisible(false)
    local curLevelData = MagicWeaponController:getWeaponLevelData(self.m_data.magic_weapon, self.m_weapon.level)
    if curLevelData.stage == self.m_data.stage and not self.m_lock then
        self.ui.m_light:setVisible(true)
    end
end

function MagicWeaponBookCell:onClickBookCell()
    if self.m_parent then
        local worldPos = self:convertToWorldSpace(cc.p(0,0))
        self.m_parent:refreshTips(self.m_data, worldPos)
    end
end


return MagicWeaponBookCell
