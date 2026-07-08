-- @Author: yanwei
-- @Date: 2022-02-25 17:10:22
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-25 17:10:22
-- 圣器 总界面
local RelicView = class('RelicView', PopupBaseView)

function RelicView:create(idx)
    CCLoadSprite:call("loadDynamicResourceByName", "relic_face")
    CCLoadSprite:call("loadDynamicResourceByName", "relicItem_face")
    local view = RelicView.new()
    CCBLoadFile('RelicView', view)
    if view:initView(idx) then
        return view
    end
end

function RelicView:initView(idx)
    if not self:init(true, 1) then
    	return false
	end
    registerNodeEventHandler(self)
    -- iphonex适配
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.m_nodeContent:getContentSize()
		self.m_nodeContent:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
	end
    self.m_idx = idx or 2 --头部按钮下标
    self.m_views = {}

    local dialogs = {'52376377', '52376379', '52376380'}
    for i,v in ipairs(dialogs) do
        CCCommonUtilsForLua:setButtonTitle(self['m_btnTab'..i], getLang(v))
    end
    --52376376=珍宝阁
    self.m_titleTxt:setString(getLang('52376376'))
    return true
end

function RelicView:updateView()
    self:updateTab()
end

function RelicView:updateTab()
    -- 头部标签
    for i = 1, 3 do
        self['m_btnTab'..i]:setEnabled(self.m_idx ~= i)
    end
    local Views = {'RelicLuckyView', 'RelicMainView', 'RelicUseView'}
    local conSize = self.m_nodeContent:getContentSize()
    local view = self.m_views[self.m_idx]
    if not view then
        local View = Drequire('game.NightCity.relic.view.'..Views[self.m_idx])
        view = View:create(conSize)
        self.m_nodeContent:addChild(view)
        self.m_views[self.m_idx] = view
    else
        self.m_nodeContent:addChild(view)
        view:release()
    end
    for i,v in pairs(self.m_views) do
        if i ~= self.m_idx and v:getParent() then
            v:retain()
            v:removeFromParent()
            Dprint(i, v:getReferenceCount())
        end
    end
    view:updateView()
end

function RelicView:onClickTab1()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_idx = 1
    self:updateView()
end

function RelicView:onClickTab2()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_idx = 2
    self:updateView()
end
function RelicView:onClickTab3()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_idx = 3
    self:updateView()
end

function RelicView:onClickFAQ()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- faq
    FaqHelper:call("getInstance"):call("showSingleFAQ", '45326')
end

function RelicView:onEnter()
    -- body
    self:updateView()
end

function RelicView:onExit()
    -- body
end

function RelicView:onCleanup()
    for i,v in pairs(self.m_views) do
        if not v:getParent() then
            v:release()
        end
    end
end

return RelicView