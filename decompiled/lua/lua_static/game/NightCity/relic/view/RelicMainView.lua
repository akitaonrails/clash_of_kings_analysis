-- @Author: yanwei
-- @Date: 2022-02-25 17:22:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-25 17:22:54
-- 圣器 背包、套装总界面
local RelicMainView = class('RelicMainView', cc.Node)

function RelicMainView:create(conSize)
    local view = RelicMainView.new()
    CCBLoadFile('RelicMainView', view, conSize)
    view:initView()
    return view
end

function RelicMainView:initView()
    -- body
    registerNodeEventHandler(self)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.m_bgColor:getContentSize()
		self.m_bgColor:setContentSize(cc.size(cSize.width, cSize.height+Cocos_iPhoneXBottomSpace))
	end
    self.m_idx = 1 --点击的按钮
    self.m_views = {} -- 页面view
    local dialogs = {'52376389', '52376390'}
    for i,v in ipairs(dialogs) do
        CCCommonUtilsForLua:setButtonTitle(self['m_btnTab'..i], getLang(v))
    end
end

function RelicMainView:updateView()
    -- body
    self:updateTab()
end

function RelicMainView:updateTab()
    -- 头部标签
    local btnSel = {'relic_btn_01.png', 'relic_btn_02.png'}
    for i = 1, 2 do
        self['m_btnTab'..i]:setEnabled(self.m_idx ~= i)
        local path = btnSel[2]
        if self.m_idx == i then
            path = btnSel[1]
        end
        self['m_sprTab'..i]:setSpriteFrame(CCLoadSprite:call("loadResource", path))
    end
    local Views = {'RelicGroupView', 'RelicSuitView'}
    local conSize = self.m_nodeContent:getContentSize()
    local view = self.m_views[self.m_idx]
    if not view then
        local View = Drequire('game.NightCity.relic.view.'..Views[self.m_idx])
        view = View:create(conSize)
        self.m_nodeContent:addChild(view)
        self.m_views[self.m_idx] = view
    end
    for i,v in pairs(self.m_views) do
        v:setVisible(i == self.m_idx)
    end
    view:updateView()
end

function RelicMainView:onClickTab1()
    -- 圣器图鉴
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_idx = 1
    self:updateView()
end

function RelicMainView:onClickTab2()
    -- 圣器套装
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_idx = 2
    self:updateView()
end

function RelicMainView:onEnter()
    -- body
end

function RelicMainView:onExit()
    -- body
end

return RelicMainView