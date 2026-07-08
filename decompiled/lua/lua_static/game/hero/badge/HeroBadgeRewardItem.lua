-- @Author: yanwei
-- @Date: 2021-06-21 18:19:05
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-21 18:19:05
-- 通用奖励展示item
local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeRewardItem = class('HeroBadgeRewardItem', cc.Node, HeroBadgeItemBase)
function HeroBadgeRewardItem:create()
    HeroBadgeController:getInstance():loadBadgeRes()
    local cell = HeroBadgeRewardItem.new()
	CCBLoadFile('HeroBadgeRewardItem', cell)
    cell:initView()
    return cell
end

function HeroBadgeRewardItem:initView()
    self.control = HeroBadgeController:getInstance()
    self.badgeModel = self.control:getBadgeModel()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.m_btnItem:setSwallowsTouches(false)
    self.m_btnItem:setEnabled(false)
    self:setAnchorPoint(cc.p(0.5, 0.5))
end

function HeroBadgeRewardItem:refreshCell(info, idx)
    -- 刷新
    self.m_idx = idx
    self.m_info = info
    self.badgeModel:setBaseConfig(self.m_info)
    self:setNormalPros({
        icon = self.m_badgeIcon,
        star = self.m_badgeStar,
        colorCell = self.m_badgeColor,
    }, info)
end

function HeroBadgeRewardItem:refreshCellById(hero_badge_goods_id, idx)
    -- 根据信物奖励Id刷新信物
    local tbl = CCCommonUtilsForLua:getPropDictByIdGroup("hero_badge_goods", hero_badge_goods_id)
    if not table.isNilOrEmpty(tbl) then
        local info = {}
        info.itemId = tbl.base
        info.star = tbl.star
        info.level = tbl.level

        self:refreshCell(info, idx)
    end
end

function HeroBadgeRewardItem:setItemSize(iconSize)
    local scale = iconSize/self:getContentSize().width
    self:setScale(scale)
end

function HeroBadgeRewardItem:setTouchState(enabled)
    self.m_btnItem:setEnabled(enabled)
end

function HeroBadgeRewardItem:onClickSelf()
    local view = Drequire('game.hero.badge.HeroBadgeDetailView'):create(self.m_info)
	view:setBtnVisible(false)
    PopupViewController:addPopupView(view)
end


function HeroBadgeRewardItem:onEnter()
    -- body
    -- gNotifierCenter:listen(Events.HeroBadgeOnLock, self.onLock, self)
end

function HeroBadgeRewardItem:onExit()
    -- body
    -- gNotifierCenter:ignoreScope(self)
end

return HeroBadgeRewardItem