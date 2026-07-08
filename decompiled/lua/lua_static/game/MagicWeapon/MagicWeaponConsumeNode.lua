local MagicWeaponConsumeNode = class("MagicWeaponConsumeNode", function()
    return cc.Node:create()
end)

local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()

function MagicWeaponConsumeNode:create()
	local view = MagicWeaponConsumeNode.new()
    Drequire("game.MagicWeapon.MagicWeaponConsumeNode_ui"):create(view)
	return view
end

function MagicWeaponConsumeNode:setData(itemId, count)
    if itemId and count then
        self.m_itemId = itemId
        self.m_needCount = tonumber(count)
    end

    local info = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_itemId))
	local count = info ~= nil and info:call("getCNT") or 0

    self.ui.m_have:setString(CC_ITOA_K(count))
    self.ui.m_cost:setString("/"..tostring(self.m_needCount))

    if count < self.m_needCount then
        self.m_isEnough = false
        self.ui.m_have:setColor(cc.c3b(255, 0, 0))
    else
        self.m_isEnough = true
        self.ui.m_have:setColor(cc.c3b(255, 255, 255))
    end

    local icon = info:getProperty("icon")..".png"
    local spIcon = CCLoadSprite:call("getSF", icon)
    if spIcon then
        self.ui.m_item:setSpriteFrame(spIcon)
        CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_item, 84, true)
    end
end

function MagicWeaponConsumeNode:isEnough()
    return self.m_isEnough
end

function MagicWeaponConsumeNode:onClickGet()
    local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.m_itemId)
    PopupViewController:call("addPopupView", view)
end

return MagicWeaponConsumeNode