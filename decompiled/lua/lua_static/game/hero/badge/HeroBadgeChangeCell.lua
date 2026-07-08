-- @Author: yanwei
-- @Date: 2021-03-26 11:27:56
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-26 11:27:56
-- 更换界面cell
local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeChangeCell = class('HeroBadgeChangeCell', cc.TableViewCell, HeroBadgeItemBase)

function HeroBadgeChangeCell:create(heroId)
    local cell = HeroBadgeChangeCell.new()
    CCBLoadFile('HeroBadgeChangeCell', cell)
    cell:initView(heroId)
    return cell
end

function HeroBadgeChangeCell:initView(heroId)
    -- 初始化
    -- self.m_btnEquip:setSwallowsTouches(false)
    self.control = HeroBadgeController:getInstance()
    self.m_selects = {}
    self.m_heroId = heroId
end

function HeroBadgeChangeCell:refreshCell(info, idx, selects)
    -- 刷新
    self.m_info = info
    self.idx = idx
    self.m_selects = selects
    self:setNormalPros({
        icon = self.m_badgeIcon,
        star = self.m_badgeStar,
        level = self.m_badgeLevel,
        fight = self.m_badgeFight,
        name = self.m_badgeName,
        colorCell = self.m_badgeColor,
        hero = self.m_nodeHero,
    }, info)

    local put = tonumber(self.m_info.put) or 0
    if put > 0 then
        self.m_btnEquip:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnEquip, getLang('9711893')) --9711893=已穿戴
    else
        self.m_btnEquip:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnEquip, getLang('111758')) --装备
    end

    self:refreshSelect()
end

function HeroBadgeChangeCell:refreshSelect()
    local uuid = self.m_info.uuid
    if self.m_selects[uuid] then
        local params = {pos = 1}
        local prosNode, height = self:createBadgePros(self.m_info, params)
        local space = 30
        height = height+space
        self.m_nodeBadge:setPositionY(70+height)
        self.m_nodePros:setPositionY(0+height)
        self.m_bg:setContentSize(cc.size(610, 130+height))
        self.m_nodePros:setVisible(true)
        self.m_nodePros:removeAllChildren()
        self.m_nodePros:addChild(prosNode)
    else
        self.m_nodeBadge:setPositionY(70)
        self.m_bg:setContentSize(cc.size(610, 130))
        self.m_nodePros:setVisible(false)
    end
end

function HeroBadgeChangeCell:onClickEquip()
    -- 装备
    local uuid = self.m_info.uuid
    self.control:getCmdManager():reqPutOn(self.m_heroId, uuid)
end

function HeroBadgeChangeCell:cellTouched()
    -- 点击cell
    local uuid = self.m_info.uuid
    self.m_selects[uuid] = not self.m_selects[uuid]
end

return HeroBadgeChangeCell