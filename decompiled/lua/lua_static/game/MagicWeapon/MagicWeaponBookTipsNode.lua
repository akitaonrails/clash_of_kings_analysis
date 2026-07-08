local MagicWeaponBookTipsNode = class("MagicWeaponBookTipsNode", function()
    return cc.Node:create()
end)
local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()

function MagicWeaponBookTipsNode:create()
    local view = MagicWeaponBookTipsNode.new()
    Drequire("game.MagicWeapon.MagicWeaponBookTipsNode_ui"):create(view)
    return view
end

function MagicWeaponBookTipsNode:setData(data)
    self.m_data = data
    local weaponData = MagicWeaponController:getWeaponDataById(data.magic_weapon)
    self.m_weaponData = weaponData

    local name = weaponData.xmlData.name
    local stageName = weaponData.xmlData.stageName
    self.ui.m_name:setString(getLang(name))

    local des = getLang(data.stage_name)..getLang("53110405", data.stage_level, data.stage_level_max)
    self.ui.m_nameDes:setString(des)

    if MagicWeaponController:checkPowerOpen() then
        self.ui.m_powerNode:setVisible(true)
        local power = MagicWeaponController:getSingleWeaponPower(data)
        self.ui.m_power:setString(CC_CMDITOA(power))
    else
        self.ui.m_powerNode:setVisible(false)
    end

    local desc = getLang(weaponData.xmlData.desc)
    self.ui.m_des:setString(desc)

    if not self.m_cell then
        self.m_cell = Drequire("game.MagicWeapon.MagicWeaponBookCell"):create()
        self.ui.m_iconNode:addChild(self.m_cell)
        self.m_cell:setScale(0.8)
    end
   
    self.m_cell:setData(data.id)


    self:initScrollView()
end

function MagicWeaponBookTipsNode:initScrollView()
    if not self.m_scrollView then
        self.m_scrollView = cc.ScrollView:create()
        self.m_listViewSize = self.ui.m_listNode:getContentSize()
        self.m_scrollView:setViewSize(self.m_listViewSize)
        self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_scrollView:ignoreAnchorPointForPosition(true)
        self.m_scrollView:setClippingToBounds(true)
        self.m_scrollView:setBounceable(true)
        self.ui.m_listNode:addChild(self.m_scrollView)
    else
        self.m_scrollView:getContainer():removeAllChildren()
    end

    local weaponData = {
        weaponId = self.m_data.magic_weapon,
        level = self.m_data.level
    }
    --local listData = MagicWeaponController:getWeaponStageAttList(self.m_data)
    local listData = MagicWeaponController:getWeaponLevelAttList(weaponData)

    local viewSize = self.ui.m_listNode:getContentSize()

    local cellHeight = 40
    local height = #listData * cellHeight
    local viewSize = self.ui.m_listNode:getContentSize()
    if height < viewSize.height then
        height = viewSize.height
    end

    for i, data in ipairs(listData) do
        local cell = Drequire("game.MagicWeapon.MagicWeaponLabelNode"):create()
        cell:setData(1, data)
        cell:setType1FontSize(18)
        cell:setPosition(cc.p(0, height - (i - 1) * 40 - 40))
        cell:setShowBg(i)
        self.m_scrollView:addChild(cell)
    end

    self.m_scrollView:setContentSize(cc.size(viewSize.width, height))
    self.m_scrollView:setTouchEnabled(height > viewSize.height)
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height))
end

function MagicWeaponBookTipsNode:getArrow()
    return self.ui.m_arrow
end




return MagicWeaponBookTipsNode