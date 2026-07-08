--[[ 
    14级天使兵设置单元格
    @author: Awen
    @date: 2020-08-26
 ]]
local AngelArmySettingCell = class("AngelArmySettingCell", function() return cc.Layer:create() end)

function AngelArmySettingCell:create()
    local view = AngelArmySettingCell.new()
    Drequire("game.army.angel.AngelArmySettingCell_ui"):create(view)
    view:initView()
    return view
end

function AngelArmySettingCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function AngelArmySettingCell:refreshCell(info, idx)
    self.data = info
    -- 头像
    local picName = ArmyController:call("getInstance"):call("getArmyIconById", info.armyId)
    local star = ArmyController:call("getInstance"):call("getStarlvById", info.armyId)
    local pic = SoldierIconCell:call("create", picName, 130, info.armyId, true, star, info.canTouch == false)
    self.ui.m_nodeHead:removeAllChildren()
    self.ui.m_nodeHead:addChild(pic)
    -- 等级
    local level = CCCommonUtilsForLua:getPropByIdGroup("arms", info.armyId, "level")
    local levelSf = CCLoadSprite:call("getSF", string.format("Roman_%s.png", level))
    if levelSf then
        self.ui.m_sprLevel:setSpriteFrame(levelSf)
    end

    -- 
    if info.canTouch == false then
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprBg, true)
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprLevel, true)
        if self.ui.m_sprSelect:isVisible() then
            CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprSelect, true)
        end
    end

    self.m_ctrl = require("game.army.angel.AngelArmyController").getInstance()
    if isFunOpenByKey("14army_attack_anyway") then
        self.ui.m_sprSelect:setVisible(self.m_ctrl:isArmySelected(info.type, info.armyId))
    else
        local group = self.m_ctrl:getSpecialArmyGroup(info.armyId)
        local armyId = self.m_ctrl:getSettingArmyByGroup(info.type, group)
        self.ui.m_sprSelect:setVisible(info.armyId == armyId)
    end
end

function AngelArmySettingCell:onTouchBegan(x, y)
    if self.data.canTouch and isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self.touchX = x
        self.touchY = y
        return true
    end
    return false
end

function AngelArmySettingCell:onTouchMoved(x, y)
end

function AngelArmySettingCell:onTouchEnded(x, y)
    if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 50 then
        return
    end

    require("game.army.angel.AngelArmyController").getInstance():setSettingArmy(self.data.type, self.data.armyId, self.data.index)
end

return AngelArmySettingCell