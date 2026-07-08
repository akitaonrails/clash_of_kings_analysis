local HeroSkinCell = class("HeroSkinCell", cc.TableViewCell)

function HeroSkinCell:create()
    local cell = HeroSkinCell.new()
    Drequire("game.hero.HeroSkinCell_ui"):create(cell, 0)
    return cell
end

function HeroSkinCell:ctor()
    self.skinManager = require("game.hero.HeroSkinManager").getInstance()
end

function HeroSkinCell:refreshCell(info, idx)
    self.info = info
    self.isClassic = info.isClassic or false
    self.ui.m_picNode:removeAllChildren()
    if self.isClassic then
        if self.skinManager:hasEquipSkin(self.info.hero_id) then
            self.ui.m_equipSp:setVisible(false)
        else
            self.ui.m_equipSp:setVisible(true)
        end

        local suit = string.format("%s_classic.png", self.info.hero_id or "")
        local icon = CCLoadSprite:createSprite(suit)
        self.ui.m_picNode:addChild(icon)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 56, true)
    else
        local suit = string.format("%s.png", self.info.suitIcon or "")
        local icon = CCLoadSprite:createSprite(suit)
        self.ui.m_picNode:addChild(icon)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 56, true)

        local skinMap = self.skinManager:getHeroSkinMap(self.info.hero_id)
        skinMap = skinMap[self.info.id]
        local nowTime = GlobalData:call("getTimeStamp")
        if nowTime < atoi(skinMap.endTime) or atoi(skinMap.endTime) < 0 then
            --激活
            CCCommonUtilsForLua:setSpriteGray(icon, false)
        else
            --未激活
            CCCommonUtilsForLua:setSpriteGray(icon, true)
        end

        --穿戴
        if atoi(skinMap.state) == HeroSkinState.EquipOn then
            self.ui.m_equipSp:setVisible(true)
        --未穿戴
        elseif atoi(skinMap.state) == HeroSkinState.Free then
            self.ui.m_equipSp:setVisible(false)
        --未激活
        elseif atoi(skinMap.state) == HeroSkinState.UnActive then
            self.ui.m_equipSp:setVisible(false)
        else
            self.ui.m_equipSp:setVisible(false)
        end
    end

    local beSelected = self.info.select(self)
    self.ui.m_selectSp:setVisible(beSelected)
end

function HeroSkinCell:isClassicSkin()
    return self.isClassic
end

function HeroSkinCell:getSkinId()
    return self.info.id
end

function HeroSkinCell:select()
    self.ui.m_selectSp:setVisible(true)
end

function HeroSkinCell:unSelect()
    self.ui.m_selectSp:setVisible(false)
end

function HeroSkinCell:getSkinName()
    return self.info.dialog_id
end

function HeroSkinCell:getItemId()
    if self.isClassic then
        return AvatarType_HeroSkin
    else
        local slots = splitString(self.info.status_id, ";")
        local statusId = slots[#slots]
        return atoi(CCCommonUtilsForLua:getPropByIdGroup("status", statusId, "itemId"))
    end
end

function HeroSkinCell:getSkinData()
    return self.info
end

return HeroSkinCell