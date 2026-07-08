-- @Author: yanwei
-- @Date: 2021-11-09 14:57:05
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-11-09 14:57:05
-- 英雄选择宠物测item
local NCPetHeroItem = class('NCPetHeroItem', cc.Layer)

function NCPetHeroItem:create(selectInfo)
    local item = NCPetHeroItem.new()
    CCBLoadFile('NCPetHeroItem', item)
    item:initView(selectInfo)
    return item
end

function NCPetHeroItem:initView(selectInfo)
    -- body
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.m_selectInfo = selectInfo
    self:setUseTouchScale(true)
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function NCPetHeroItem:refreshItem(info, idx)
    -- refresh
    self.m_info = info
    self.m_idx = idx
    local state = info.state
    local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
    NCPetBaseInfo:setPetInfo({
        rarity = self.m_sprRarity,
        level = self.m_lblName,
        iconType = self.m_iconType,
        iconPet = self.m_iconPet,
        train = self.m_lbTrain,
        hero = {parent = self.m_heroNode, node = self.m_heroPicNode, width = 38},
    }, info)

    NCPetBaseInfo:setPetItemBg(self.m_cellBg, info.stage)

    self.m_select:setVisible(info == self.m_selectInfo.petObj)
end

function NCPetHeroItem:setIdx()
    -- body
end

function NCPetHeroItem:onTouchBegan(x, y)
    if not self:isVisible(true) then
        return false
    end
    self._oldPos = cc.p(x, y)
    self._touchMoved = false
    if touchInside(self.m_nodeCell, x, y) then
        self:setTouchScaled(true)
        return true
    end
end

function NCPetHeroItem:onTouchMoved(x, y)
    if self._touchMoved == false then
        if ccpSquareDistance(self._oldPos, cc.p(x, y)) > 50 then
            self._touchMoved = true
        end
    end
end

function NCPetHeroItem:onTouchEnded(x, y)
    self:setTouchScaled(false)
    if self._touchMoved then
        return
    end
    if touchInside(self.m_nodeCell, x, y) then
       -- clickSelf
       self:onClickSelf()
    end
end

function NCPetHeroItem:onClickSelf()
    if self.m_info == self.m_selectInfo.petObj then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_selectInfo.petObj = self.m_info
    self.control:getNoticeCenter():trigger(NightCityEvents.NightPetHeroSelectItem)
end

return NCPetHeroItem