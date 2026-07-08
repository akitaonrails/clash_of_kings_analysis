-- 【英雄抽卡奖励单元：视图类】
-- 【用于抽卡奖励和奖励池】
-- 【Awen 2017-12-19】

local HeroManager = require("game.hero.HeroManager")

-------------------------------------------- HeroLuckDrawRewardCell Start --------------------------------------------
local HeroLuckDrawRewardCell = class("HeroLuckDrawRewardCell", function()
    return cc.Layer:create()
end)

HeroLuckDrawRewardCell.__index = HeroLuckDrawRewardCell

-- anim: 是否显示动画
-- itemid: 物品或英雄的id
-- itemnum：物品数量
-- showhero：true当为英雄时显示英雄   false当为英雄时显示碎片
function HeroLuckDrawRewardCell.create(anim, itemid, itemnum, showhero)
    local view = HeroLuckDrawRewardCell.new()
    Drequire("game.hero.LuckDraw.HeroLuckDrawRewardCell_ui"):create(view, 0)
    if view:initView(anim, itemid, itemnum, showhero) == false then
        return nil
    end
    return view    
end

function HeroLuckDrawRewardCell:initView(anim, itemid, itemnum, showhero)
    Dprint("HeroLuckDrawRewardCell:initView itemid="..itemid)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
    if not CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face") then
        self.ui.m_name:setColor(cc.c3b(255, 255, 255))
    end
    
    -- 如果需要播放动画，则先全部隐藏
    if anim then
        self.ui.m_rootLayer:setVisible(false)
        self.ui.m_iconNode:setVisible(false)
        self.ui.m_num:setVisible(false)
        self.ui.m_name:setVisible(false)
    end

    local heroInfo = HeroManager.getHeroInfoById(itemid)
    self.isHeroOrFragment = false  -- 是否为英雄或碎片
    if heroInfo then
        self.isHeroOrFragment = true
        local heroType = heroInfo.type or 0
        if showhero then
            local frame = CCLoadSprite:call('getSF', string.format('hero_luckdraw_bg%d.png', tonumber(heroType)))
            if frame then
                self.ui.m_bg:setScale(1.8)
                self.ui.m_bg:setSpriteFrame(frame)
            end
            
            local head = HeroManager.createHeroHead(itemid)
            if head then
                head:setScale(0.8)
                head:setAnchorPoint(cc.p(0.5, 0.5))
                head:setTag(1)
                self.ui.m_iconNode:addChild(head)
            end
            self.ui.m_num:setVisible(false)
            self.ui.m_name:setString(getLang(heroInfo.name))
            return
        else
            if heroInfo.draw_id then
                local list = string.split(tostring(heroInfo.draw_id), ';')
                if list and #list >= 2 then
                    itemid = list[1]
                    if itemnum > 0 then
                        itemnum = list[2]
                    end
                end
            end
        end
    end


    -- 添加图标背景
    local itemColor = CCCommonUtilsForLua:getPropById(tostring(itemid), "color")
    local color = math.min(math.max((tonumber(itemColor)) , 0) , 5)
    -- 因为英雄的背景道具背景规则不一致，需要重新匹配，背景以英雄为准
    -- 英雄：012345，白橙绿蓝紫金
    -- 道具：012345，白绿蓝紫橙金
    if color==1 then color=2
    elseif color==2 then color=3
    elseif color==3 then color=4
    elseif color==4 then color=1
    end
	local colorBg = CCLoadSprite:call('getSF', "hero_luckdraw_bg"..color..".png")
	if colorBg then
        self.ui.m_bg:setScale(1.8)
        self.ui.m_bg:setSpriteFrame(colorBg)
	end

    -- 添加图标
    local pic = CCCommonUtilsForLua:call("getIcon", tostring(itemid))
    -- Dprint("HeroLuckDrawRewardCell:initView pic="..pic)
    if pic then
        local spr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        if spr then
            spr:setTag(1)
            self.ui.m_iconNode:addChild(spr)
        end
    end

    -- 设置数量
    if tonumber(itemnum) > 0 then
        self.ui.m_num:setString("x"..itemnum)
    else
        self.ui.m_num:setVisible(false)
    end

    -- 设置名称
    self.ui.m_name:setString(getLang(CCCommonUtilsForLua:getPropById(tostring(itemid), "name")))
end

-- 显示动画 【当size为1时，多一个背景框动画；当为英雄或碎片时显示一个光效】
function HeroLuckDrawRewardCell:showAnim( size )
    Dprint("HeroLuckDrawRewardCell:showAnim size="..size, self.isHeroOrFragment)
    self.ui.m_rootLayer:setVisible(true)

    if self.isHeroOrFragment then
        -- 当为英雄或碎片时显示一个光效
        self:showAnimFlash(size)
    else
        if size == 1 then
            -- 当size为1时，多一个背景框动画
            self:showAnim_0() 
        end
        self:showAnim_1()
    end

end

function HeroLuckDrawRewardCell:showAnimFlash( size )
    self.ui.m_nodeParticle:removeAllChildren()
    for i=1,5 do
        local particle = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukaExplosion_'..i)
        if particle then
           self.ui.m_nodeParticle:addChild(particle)
        end
    end

    local delay = cc.DelayTime:create(0.2)
    local function callback() 
        if size == 1 then
            self:showAnim_0() 
        end
        self:showAnim_1()
    end
    local call = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(delay, call)
    self.ui.m_nodeParticle:runAction(sequence)
end

function HeroLuckDrawRewardCell:showAnim_0(  )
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

function HeroLuckDrawRewardCell:showAnim_1(  )
    -- 图标
    if self.ui.m_iconNode then
        self.ui.m_iconNode:setVisible(true)
        local icon = self.ui.m_iconNode:getChildByTag(1)
        if icon then
            icon:setScale(3.5)
            icon:setOpacity(80)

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

function HeroLuckDrawRewardCell:showParticleStar(  )
    Dprint('HeroLuckDrawRewardCell:showParticleStar')
    self.ui.m_nodeParticle:removeAllChildren()
    local particle = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukaxingxing2')
    if particle then
       self.ui.m_nodeParticle:addChild(particle)
    end
end


function HeroLuckDrawRewardCell:onEnter()
end

function HeroLuckDrawRewardCell:onExit()
end

return HeroLuckDrawRewardCell