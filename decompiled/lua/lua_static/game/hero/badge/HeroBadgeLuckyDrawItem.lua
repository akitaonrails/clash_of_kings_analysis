-- @Author: yanwei
-- @Date: 2021-04-16 10:35:06
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-16 10:35:06
-- 最佳奖励Item
local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeLuckyDrawItem = class('HeroBadgeLuckyDrawItem', cc.Layer)

function HeroBadgeLuckyDrawItem:create()
    local item = HeroBadgeLuckyDrawItem.new()
    CCBLoadFile('HeroBadgeLuckyDrawItem', item)
    item:initView()
    return item
end

function HeroBadgeLuckyDrawItem:initView()
    self.control = HeroBadgeController:getInstance()
    self.badgeModel = self.control:getBadgeModel()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
end

function HeroBadgeLuckyDrawItem:refreshItem(info, winNode, panelInfo)
    -- 刷新
    local badgeObj = {
        itemId = info,
    }
    self.badgeModel:setBaseConfig(badgeObj)
    self.m_badgeObj = badgeObj
    self.m_winNode = winNode
    self.m_panelInfo = panelInfo

    HeroBadgeItemBase:setNormalPros({
        icon = self.m_badgeIcon,
        colorCell = self.m_badgeColor,
    }, badgeObj)
end

function HeroBadgeLuckyDrawItem:addWin()
    local name = self.m_badgeObj.baseConfig.name
    local content = self.m_badgeObj.baseConfig.desc or ''
    local descNode = CommonItemDescNode:call("create", getLang(name), getLang(content), false)
    self.m_winNode:removeAllChildren()
    self.m_winNode:addChild(descNode)

    LogController:postEventLog(LOG_HEROBADGE_CLICKPANELSUPER, 
        {panelId = self.m_panelInfo.gachaPanelId, itemId = self.m_badgeObj.itemId}
    )
end

function HeroBadgeLuckyDrawItem:onTouchBegan(x, y)
    if isTouchInside(self.m_root, x, y) then
        self:addWin()
        return true
    end
    return false
end

function HeroBadgeLuckyDrawItem:onTouchMoved(x, y)
    
end

function HeroBadgeLuckyDrawItem:onTouchEnded(x, y)
    self.m_winNode:removeAllChildren()
end


return HeroBadgeLuckyDrawItem