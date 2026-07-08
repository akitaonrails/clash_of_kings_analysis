-- @Author: yanwei
-- @Date: 2021-07-19 15:50:05
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-19 15:50:05
-- 宠物列表item
local NCPetListItem = class('NCPetListItem', cc.Layer)

local PetState = {
    CanMerge = 1, -- 可合成
    HaveMerge = 2, --已合城
    NoMerge = 3, -- 不可合成
}

function NCPetListItem:create()
    local item = NCPetListItem.new()
    CCBLoadFile('NCPetListItem', item)
    item:initItem()
    return item
end

function NCPetListItem:initItem()
    -- init
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self:setUseTouchScale(true)
    registerTouchHandler(self)
    self:setSwallowsTouches(false)

    --102323=点击获得
    self.m_lblGet:setString(getLang('102323'))
end

function NCPetListItem:refreshItem(info, idx)
    -- refresh
    self.m_info = info
    self.m_idx = idx
    local state = info.state
    local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
    self.m_lblFragment:setVisible(state ~= PetState.HaveMerge)
    self.m_lblName:setVisible(state == PetState.HaveMerge)
    self.m_lbTrain:setVisible(false)
    if state == PetState.HaveMerge then
        NCPetBaseInfo:setPetInfo({
            rarity = self.m_sprRarity,
            level = self.m_lblName,
            iconType = self.m_iconType,
            iconPet = self.m_iconPet,
            train = self.m_lbTrain,
        }, info.petObj)
        NCPetBaseInfo:setPetItemBg(self.m_cellBg, info.petObj.stage)
    else
        NCPetBaseInfo:setPetBaseConfigInfo({
            rarity = self.m_sprRarity,
            name = self.m_lblName,
            merge_frag = self.m_lblFragment,
            iconType = self.m_iconType,
            iconPet = self.m_iconPet,
        }, info.baseConfig)
        NCPetBaseInfo:setPetFragItemBg(self.m_cellBg, 1)
    end
    CCCommonUtilsForLua:setSpriteGray(self.m_iconPet, state == PetState.NoMerge)
    self.m_nodeMerge:setVisible(state == PetState.CanMerge)
    self:showRedPoint()

    if self.control:isDebug() then
        self.m_nodeDebug:setVisible(true)
        self.m_debugName:setString(getLang(info.baseConfig.name))
    end
end

function NCPetListItem:onTouchBegan(x, y)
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

function NCPetListItem:onTouchMoved(x, y)
    if self._touchMoved == false then
        if ccpSquareDistance(self._oldPos, cc.p(x, y)) > 50 then
            self._touchMoved = true
        end
    end
end

function NCPetListItem:onTouchEnded(x, y)
    self:setTouchScaled(false)
    if self._touchMoved then
        return
    end
    if touchInside(self.m_nodeCell, x, y) then
       -- clickSelf
       self:onClickSelf()
    end
end

function NCPetListItem:showRedPoint()
    -- 红点
    self.m_redPoint:setVisible(false)
    local state = self.m_info.state
    if state == PetState.HaveMerge then
        local stageInfo = self.petModel:getPetUpStageInfo(self.m_info.petObj)
        self.m_redPoint:setVisible(stageInfo.canStage)
    end

    -- 旗子
    local canShowFlag = self.m_info.baseConfig.armyskill_group_switch == '1'
    canShowFlag = canShowFlag and self.control:isOpenArmySkill()
    self.m_redFlag:setVisible(canShowFlag)

end

function NCPetListItem:showDetailView()
    -- 宠物详情
    local noticeCenter = self.control:getNoticeCenter()
    noticeCenter:trigger(NightCityEvents.NightPetShowDetail, self.m_info)
end

function NCPetListItem:onClickSelf()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    Dprint('click self')
    if self.m_info.state == PetState.CanMerge then
        self.control:getCmdManager():reqItemMerge(self.m_info.baseConfig.id)
        return
    end
    self:showDetailView()
end

return NCPetListItem