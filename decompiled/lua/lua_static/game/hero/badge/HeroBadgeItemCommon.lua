-- @Author: yanwei
-- @Date: 2021-04-16 14:13:40
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-16 14:15:11
-- 公用的信物item
local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeItemCommon = class('HeroBadgeItemCommon', cc.Node, HeroBadgeItemBase)
function HeroBadgeItemCommon:create()
    local cell = HeroBadgeItemCommon.new()
	CCBLoadFile('HeroBadgeBagCell', cell)
    cell:initView()
    return cell
end

function HeroBadgeItemCommon:initView()
    self.control = HeroBadgeController:getInstance()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.m_btnItem:setSwallowsTouches(false)
end

function HeroBadgeItemCommon:refreshCell(info, idx)
    -- 刷新
    self.m_idx = idx
    self.m_info = info
    self:setNormalPros({
        icon = self.m_badgeIcon,
        star = self.m_badgeStar,
        colorCell = self.m_badgeColor,
        hero = self.m_nodeHero,
        lock = self.m_badgeLock,
    }, info)

    if idx == 0 then 
        LuaScriptGuideController:getInstance():addUI("AmuletWH_INF_1", self)
    end
end

function HeroBadgeItemCommon:setIdx( idx )
	-- body
end

function HeroBadgeItemCommon:onClickSelf()
    gNotifierCenter:trigger(Events.HeroBadgeSelectBagItem, self.m_idx+1)
end

function HeroBadgeItemCommon:onClickLock()
    -- 点击锁定
    self.control:getCmdManager():reqLock(self.m_info.uuid, function (tbl)
        -- 效率高
        self:onLock(tbl)
    end)
end

function HeroBadgeItemCommon:onLock()
    -- 锁定
    local lock = self.m_info.lock
    self:setBadgeLock(self.m_badgeLock, lock)
end

function HeroBadgeItemCommon:onEnter()
    -- body
    -- gNotifierCenter:listen(Events.HeroBadgeOnLock, self.onLock, self)
end

function HeroBadgeItemCommon:onExit()
    -- body
    -- gNotifierCenter:ignoreScope(self)
end

return HeroBadgeItemCommon