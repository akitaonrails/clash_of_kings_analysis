-- @Author: yanwei
-- @Date: 2021-06-18 14:18:46
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-18 14:18:46
-- 信物作为奖励的预览item
local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgePreviewItem = class('HeroBadgePreviewItem', cc.Node)
function HeroBadgePreviewItem:create()
    HeroBadgeController:getInstance():loadBadgeRes()
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge2_face")
    local item = HeroBadgePreviewItem.new()
    CCBLoadFile('HeroBadgeLuckyDrawItem', item)
    item:initView()
    return item
end

function HeroBadgePreviewItem:initView()
    self.control = HeroBadgeController:getInstance()
    self.badgeModel = self.control:getBadgeModel()
    self:setAnchorPoint(cc.p(0.5, 0.5))
end

function HeroBadgePreviewItem:refreshItem(itemId)
    -- 刷新
    local badgeObj = {
        itemId = itemId,
    }
    self.badgeModel:setBaseConfig(badgeObj)
    self.m_badgeObj = badgeObj
    dump(badgeObj)

    HeroBadgeItemBase:setNormalPros({
        icon = self.m_badgeIcon,
        colorCell = self.m_badgeColor,
    }, badgeObj)
end

function HeroBadgePreviewItem:setItemSize(iconSize)
    local scale = iconSize/self:getContentSize().width
    self:setScale(scale)
end

return HeroBadgePreviewItem