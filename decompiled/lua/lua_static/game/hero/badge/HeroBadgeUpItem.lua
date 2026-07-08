-- @Author: yanwei
-- @Date: 2021-03-26 15:50:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-26 15:50:02
-- 信物升级界面item
local HeroBadgeUpItem = class('HeroBadgeUpItem', cc.Node)

function HeroBadgeUpItem:create()
    local item = HeroBadgeUpItem.new()
    CCBLoadFile('HeroBadgeUpItem', item)
    item:initView()
    return item
end

function HeroBadgeUpItem:initView()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_btnItem:setSwallowsTouches(false)

    self.m_selects = {}
end

function HeroBadgeUpItem:refreshItem(info, idx, selects)
    -- 刷新
    self.m_info = info
    self.m_idx = idx
    self.m_selects = selects
    self:refreshSelect()
end

function HeroBadgeUpItem:refreshSelect()
    -- 刷新点击状态
    self.m_selectSpr:setVisible(self.m_selects[self.m_info.uuid])
end

function HeroBadgeUpItem:setIdx(idx)
    -- body
end

function HeroBadgeUpItem:onClickSelf()
    -- 点击自己
    self.m_selects[self.m_info.uuid] = not self.m_selects[self.m_info.uuid]
    if not self.m_selects[self.m_info.uuid] then
        self.m_selects[self.m_info.uuid] = nil
    end
    self:refreshSelect()
    gNotifierCenter:trigger(Events.HeroBadgeSelectUpItem)
end

function HeroBadgeUpItem:onEnter()
    
end

function HeroBadgeUpItem:onExit()
    
end

return HeroBadgeUpItem