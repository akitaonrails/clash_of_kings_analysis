-- @Author: yanwei
-- @Date: 2021-04-13 10:29:03
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-13 10:29:03
--  抽卡奖励cell
local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeLuckyDrawRewardCell = class('HeroBadgeLuckyDrawRewardCell', CCTableViewCell)

function HeroBadgeLuckyDrawRewardCell:create( data )
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")
	local view = HeroBadgeLuckyDrawRewardCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"HeroBadgeLuckyDrawRewardCell.ccbi",0,nil,true,{
        "onClickSelf",
    })
	if view:initView(data) then
		return view
	end
end

function HeroBadgeLuckyDrawRewardCell:initView(data )
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_data = data
    self.ui.m_rootLayer:setVisible(false)
    if data.itemUUid then
        --道具
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
		item:refreshCell({quiz = 1,num = data.itemCount,itemId = data.itemId})
        item:setAnchorPoint(0.5,0.5)
        item:setScale(1.8)
        self.ui.m_equipNode:addChild(item)
        return true
    end
    HeroBadgeItemBase:setNormalPros({
        icon = self.ui.m_badgeIcon,
        star = self.ui.m_badgeStar,
        colorCell = self.ui.m_badgeColor,
    }, data)

	return true
end

function HeroBadgeLuckyDrawRewardCell:showResult()
    -- 直接展示
    self.ui.m_rootLayer:setVisible(true)
end

function HeroBadgeLuckyDrawRewardCell:setRootCenter()
    -- 居中显示
    self.ui.m_nodeBg:setPosition(cc.p(0, 0))
    self.ui.m_iconNode:setPosition(cc.p(0, 0))
end

-- 显示动画 【当size为1时，多一个背景框动画；当为英雄或碎片时显示一个光效】
function HeroBadgeLuckyDrawRewardCell:showAnim( size )
    self.ui.m_rootLayer:setVisible(true)
    self.m_playedAnim = true

    if size == 1 then
        -- 当size为1时，多一个背景框动画
        self:showAnim_0() 
    end
    self:showAnim_1()

end

function HeroBadgeLuckyDrawRewardCell:showAnim_0(  )
    -- 发亮背景框
    local frame = CCLoadSprite:call('getSF', 'hero_luckdraw_4.png')
    if frame then
        self.v_sprBg = CCLoadSprite:createSprite('hero_luckdraw_4.png')
        if self.v_sprBg then
            self.ui.m_nodeBg:addChild(self.v_sprBg)
            self.v_sprBg:setScale(2)
            self.v_sprBg:setOpacity(100)

            local delay = cc.DelayTime:create(0.45)
            local fadeIn = cc.FadeTo:create(0.2, 255)
            local fadeOut = cc.FadeTo:create(0.2, 100)

            local sequence = cc.Sequence:create(delay, fadeIn, fadeOut)
            self.v_sprBg:runAction(sequence)
        end
    end
end

function HeroBadgeLuckyDrawRewardCell:setCascadeOpacity(node)
    -- 设置node的透明度迭代
    node:setCascadeOpacityEnabled(true)
    local children = node:getChildren()
    for i,n in ipairs(children) do
        self:setCascadeOpacity(n)
    end
end

function HeroBadgeLuckyDrawRewardCell:showAnim_1(  )
    -- 图标
    if self.ui.m_iconNode then
        self.ui.m_iconNode:setVisible(true)
        local icon = self.ui.m_iconNode:getChildByTag(1)
        if icon then
            icon:setScale(3.5)
            icon:setOpacity(80)
            -- icon:setCascadeOpacityEnabled(true)
            self:setCascadeOpacity(icon)

            local action1_0 = cc.FadeTo:create(0.5, 255)
            local action1_1 = cc.ScaleTo:create(0.5, 0.9)
            local action1_2 = cc.EaseSineIn:create(action1_1)
            local spawn1 = cc.Spawn:create(action1_0, action1_2)

            local action2_0 = cc.ScaleTo:create(0.2, 1.2)
            local action2_1 = cc.EaseSineIn:create(action2_0)
            local spawn2 = cc.Spawn:create(action2_1)

            local action3_0 = cc.ScaleTo:create(0.1, 1)
            local spawn3 = cc.Spawn:create(action3_0)

            local function callback() self:showParticleStar() end
            local call = cc.CallFunc:create(callback)

            local sequence = cc.Sequence:create(spawn1, spawn2, call, spawn3)
            icon:runAction(sequence)
        end
    end  

    -- 数字
    if self.ui.m_num then
        local delay = cc.DelayTime:create(0.5)
        local show = cc.Show:create()
        local fadeto = cc.FadeTo:create(0, 102)
        local fadein = cc.FadeIn:create(0.5)
        self.ui.m_num:runAction(cc.Sequence:create(delay, show, fadeto, fadein))
    end

    -- 名字
    if self.ui.m_name then
        local delay = cc.DelayTime:create(0.5)
        local show = cc.Show:create()
        local fadeto = cc.FadeTo:create(0, 102)
        local fadein = cc.FadeIn:create(0.5)
        self.ui.m_name:runAction(cc.Sequence:create(delay, show, fadeto, fadein))
    end
end

function HeroBadgeLuckyDrawRewardCell:showParticleStar(  )
    self.ui.m_nodeParticle:removeAllChildren()
    local particle = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukaxingxing2')
    if particle then
       self.ui.m_nodeParticle:addChild(particle)
    end
end

function HeroBadgeLuckyDrawRewardCell:onClickSelf(  )
    -- 详情
    if self.m_data.itemUUid then
        --道具
        return
    end
    local FTDetailView = Drequire('game.hero.badge.HeroBadgeDetailView')
    local view = FTDetailView:create(self.m_data)
    view:setBtnVisible(false)
    PopupViewController:addPopupView(view)
end

function HeroBadgeLuckyDrawRewardCell:onEnter()
    -- body
end

function HeroBadgeLuckyDrawRewardCell:onExit()
    -- body
end

return HeroBadgeLuckyDrawRewardCell