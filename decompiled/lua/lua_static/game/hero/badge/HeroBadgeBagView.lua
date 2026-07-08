-- @Author: yanwei
-- @Date: 2021-03-25 16:43:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-25 16:43:54
-- 英雄信物背包
local HeroBadgeBagView = class('HeroBadgeBagView', PopupBaseView)
local HEROBADGE_GUIDE = 'heroBadge_guide'
function HeroBadgeBagView:create(tabIdx)
    local view = HeroBadgeBagView.new()
    Drequire("game.hero.badge.HeroBadgeBagView_ui"):create(view, 1)
    if view:initView(tabIdx) then
        return view
    end
end

function HeroBadgeBagView:initView(tabIdx)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.ui.m_nodeContent:getContentSize()
		self.ui.m_nodeContent:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
    end
    self.control = HeroBadgeController:getInstance()
    self.m_uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    self.m_tabIdx = tabIdx or 1 --选中哪个标签
    self.m_contentsNode = {} --中间节点
    self.m_events = {LOG_HEROBADGE_ENTERPANEL, LOG_HEROBADGE_ENTERBAG}

    LuaScriptGuideController:getInstance():addUI("AmuletMain_INF_2", self.ui.m_btnTab2)
    return true
end

function HeroBadgeBagView:refreshTab()
    for index = 1, 2 do
        self.ui['m_btnTab'..index]:setEnabled(index ~= self.m_tabIdx)
        local node = self.m_contentsNode[index]
        if node and node:getParent() then
            node:retain()
            node:removeFromParent()
        end
    end
    local node = self.m_contentsNode[self.m_tabIdx]
    if not node then
        local contentSize = self.ui.m_nodeContent:getContentSize()
        if self.m_tabIdx == 2 then
            node = Drequire('game.hero.badge.HeroBadgeBagNode'):create(contentSize)
        elseif self.m_tabIdx == 1 then
            node = Drequire('game.hero.badge.HeroBadgeLuckyDraw'):create(contentSize)
        end
        self.ui.m_nodeContent:addChild(node)
        self.m_contentsNode[self.m_tabIdx] = node
    else
        self.ui.m_nodeContent:addChild(node)
        node:release()
    end
    node:refreshView()

    -- 打点
    LogController:postEventLog(self.m_events[self.m_tabIdx])
end

function HeroBadgeBagView:showGuide()
    -- 首次进入要弹出
    local record = CCUserDefault:sharedUserDefault():getStringForKey(HEROBADGE_GUIDE .. self.m_uid, "")
    if record ~= '1' then
        self:onClickFAQ()
        CCUserDefault:sharedUserDefault():setStringForKey(HEROBADGE_GUIDE .. self.m_uid, '1')
        CCUserDefault:sharedUserDefault():flush()
    end
end

function HeroBadgeBagView:onClickBadge()
    self.m_tabIdx = 1
    self:refreshTab()
end

function HeroBadgeBagView:onClickBadgeGem()
    self.m_tabIdx = 2
    self:refreshTab()
end

function HeroBadgeBagView:onClickFAQ()
    -- 说明
    self.control:showGuideView()
end

function HeroBadgeBagView:onEnter()
    self:refreshTab()

    self:showGuide()
end

function HeroBadgeBagView:onExit()
    
end

return HeroBadgeBagView