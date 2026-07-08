local ArmsDrillBoxRewardCell = class('ArmsDrillBoxRewardCell', function()
    return cc.Layer:create()
end)

function ArmsDrillBoxRewardCell:create( data )
	local view = ArmsDrillBoxRewardCell.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillBoxRewardCell_ui"):create(view)
    view:initView(data)
	return view
end

function ArmsDrillBoxRewardCell:initView(data )
    self.m_data = data
    self.ui.m_rootLayer:setVisible(false)
    local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    if data.itemId then
        item:refreshCell({quiz = 1,num = data.itemCount,itemId = data.itemId})
    else
        item:refreshCell(data)
    end
    item:setAnchorPoint(0.5,0.5)
    item:setScale(1.8)
    self.ui.m_equipNode:addChild(item)
    self.m_item = item
	return true
end

function ArmsDrillBoxRewardCell:refreshItem(data)
    self.ui.m_rootLayer:setVisible(true)
    if data.itemId then
        self.m_item:refreshCell({quiz = 1,num = data.itemCount,itemId = data.itemId})
    else
        self.m_item:refreshCell(data)
    end
    self.ui.m_iconNode:setScale(1.45)
end

-- 显示动画 【当size为1时，多一个背景框动画；当为英雄或碎片时显示一个光效】
function ArmsDrillBoxRewardCell:showAnim( size )
    self.ui.m_rootLayer:setVisible(true)
    self.m_playedAnim = true

    if size == 1 then
        -- 当size为1时，多一个背景框动画
        self:showAnim_0() 
    end
    self:showAnim_1()

end

function ArmsDrillBoxRewardCell:showAnim_0(  )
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

function ArmsDrillBoxRewardCell:setCascadeOpacity(node)
    -- 设置node的透明度迭代
    node:setCascadeOpacityEnabled(true)
    local children = node:getChildren()
    for i,n in ipairs(children) do
        self:setCascadeOpacity(n)
    end
end

function ArmsDrillBoxRewardCell:showAnim_1(  )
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

            local sequence = cc.Sequence:create(spawn1, spawn2, spawn3, call)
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

function ArmsDrillBoxRewardCell:showParticleStar(  )
    -- self.ui.m_nodeParticle:removeAllChildren()
    -- local particle = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukaxingxing2')
    -- if particle then
    --    self.ui.m_nodeParticle:addChild(particle)
    -- end
    if self.m_view then
        self.m_view:cellAniEnd()
    end
end

function ArmsDrillBoxRewardCell:onClickSelf(  )
    -- 详情
    if self.m_data.itemUUid then
        --道具
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local FTDetailView = Drequire('game.hero.badge.HeroBadgeDetailView')
    local view = FTDetailView:create(self.m_data)
    view:setBtnVisible(false)
    PopupViewController:addPopupView(view)
end

function ArmsDrillBoxRewardCell:onEnter()
    -- body
end

function ArmsDrillBoxRewardCell:onExit()
    -- body
end

function ArmsDrillBoxRewardCell:setView(view)
    self.m_view = view    
end

return ArmsDrillBoxRewardCell