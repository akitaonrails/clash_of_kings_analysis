local VoidBattlefieldTombCell =
    class(
    "VoidBattlefieldTombCell",
    function()
        return cc.Layer:create()
    end
)

VoidBattlefieldTombCell.__index = VoidBattlefieldTombCell

function VoidBattlefieldTombCell:create(idx)
    local ret = VoidBattlefieldTombCell.new()
    require("game.VoidBattlefield.VoidBattlefieldTombCell_ui"):create(ret)
    return ret
end

function VoidBattlefieldTombCell:refreshCell(info, idx)
    local name = CCCommonUtilsForLua:call("getNameById", info.armyId)
    local level = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", info.armyId, "level")
    self.ui.m_desLabel1:setString(getLang("4514085") .. _lang_1("9401200", level)  .. " " .. name)
    self.ui.m_desLabel2:setString(_lang_1("4514138", info.dead))

    self.ui.m_desLabel3:setString(getLang("4514085") .. _lang_1("9401200", level)  .. " " .. name)
    self.ui.m_desLabel4:setString(_lang_1("4514139", info.live))

    local index = tonumber(info.armyId)/100 - 1070 + 200
    local icon = ArmyController:call("getArmyIconById", info.armyId)
    CCLoadSprite:call("doResourceByCommonIndex", index, true)

    self.ui.m_iconNode:removeAllChildren()
    local pic = SoldierIconCell:call("create", icon, 140,info.armyId,true,0)
    self.ui.m_iconNode:addChild(pic)
    
end

function VoidBattlefieldTombCell:onEnterFrame()
end

function VoidBattlefieldTombCell:onEnter()
end

function VoidBattlefieldTombCell:onExit()
end

return VoidBattlefieldTombCell
