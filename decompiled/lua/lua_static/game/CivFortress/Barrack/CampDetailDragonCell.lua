local CampDetailDragonCell = class("CampDetailDragonCell", function()
    return cc.Layer:create()
end)

function CampDetailDragonCell:create()
    local view = CampDetailDragonCell.new()
    Drequire("game.CivFortress.Barrack.CampDetailHeroCell_ui"):create(view, 0)
    return view
end

function CampDetailDragonCell:setData(dragonId)
    local base_id = CCCommonUtilsForLua:getPropByIdGroup("dragon_new", dragonId, "base_id")
    local level = CCCommonUtilsForLua:getPropByIdGroup("dragon_new", dragonId, "level")
    self.ui.m_lvLabel:setString(level)

    local name  = CCCommonUtilsForLua:getPropByIdGroup("dragon_base", base_id, "name")
    local picName = CCCommonUtilsForLua:getPropByIdGroup("dragon_base", base_id, "head_icon")..".png"
    --Dprint("@@ ",picName)
    local headIcon = CCLoadSprite:call("createSprite", picName)
    CCCommonUtilsForLua:setSpriteMaxSize(headIcon, 80, false)
    self.ui.m_headNode:removeAllChildren()
    self.ui.m_headNode:addChild(headIcon)

    self.ui.m_nameLabel:setString(getLang(name))
end

return CampDetailDragonCell