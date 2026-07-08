-- @Author: yanwei
-- @Date:   2019-12-30 18:05:06
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-26 19:01:20
--抽卡奖励展示的cell
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTLuckDrawRewardCell = class('FTLuckDrawRewardCell', CCTableViewCell, FTIconBase)
-- anim: 是否显示动画
-- itemid: 物品或英雄的id
-- itemnum：物品数量
function FTLuckDrawRewardCell:create( anim, ftObj )
	-- body
	local view = FTLuckDrawRewardCell.new()
	Drequire("game.formationTrain.luck.FTLuckDrawRewardCell_ui"):create(view, 0)
	if view:initView(anim, ftObj) then
		return view
	end
end

function FTLuckDrawRewardCell:initView( anim, ftObj )
	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")
    if anim then
        self.ui.m_rootLayer:setVisible(false)
        self.ui.m_iconNode:setVisible(false)
        self.ui.m_name:setVisible(false)
    end
    self.ftObj = ftObj
    self.isHeroOrFragment = false
    self:setNormalPros({icon = self.ui.m_icon, bg = self.ui.m_kuang_bg, name_pos = self.ui.m_name, pros = self.ui.m_prosNode,}, ftObj)
    local baseConfig = ftObj.baseConfig
    local quality = baseConfig.quality -- 品质
    self:setNameColor(self.ui.m_name, quality)
    self.ui.m_nodeParticle1:setVisible(false)
    self.ui.m_nodeParticle2:setVisible(false)
    self.m_playDrawOrange = false
    self:showAutoBreak()
	return true
end

function FTLuckDrawRewardCell:showAutoBreak(  )
    --[[
        autoBreak(int)  1，用来表示被分解了，没被分解的没有这个字段
        basicId(String) 基础属性（样式、名字、位置等等）配置id（formation_train_basic表）
        extraEffect(String) 随机属性
        goods(array)    分解成什么道具了
         "<var>" = {
             1 = {
                 "type"  = "7"
                 "value" = {
                     "id"  = "36005005"
                     "num" = "100"
                 }
             }
         }
    ]]
    local autoBreak = self.ftObj.autoBreak
    if autoBreak == '1' then
        self.ui.m_nodeBreak:setVisible(true)
        local goods = self.ftObj.goods
        for i, v in ipairs(goods) do
            local itemId = v.value.id
            local rewardAdd = v.value.num
            CCCommonUtilsForLua:createGoodsIcon(itemId, self.ui.m_iconBreak, cc.size(36, 36))
            self.ui.m_iconBreak:removeChildByTag(GOODS_BG_TAG)
            self.ui.m_lblIconBreak:setString('+'..rewardAdd)
            break
        end
    end
end

-- 显示动画 【当size为1时，多一个背景框动画；当为英雄或碎片时显示一个光效】
function FTLuckDrawRewardCell:showAnim( size )
    self.ui.m_rootLayer:setVisible(true)
    self.m_playedAnim = true

    if self.isHeroOrFragment then
        -- 当为英雄或碎片时显示一个光效
        self:showAnimFlash(size)
    else
        local quality = atoi(self.ftObj.baseConfig.quality)
        if quality > 4  then
            self.m_playDrawOrange = true
            self:showDrawOrange()
        elseif size == 1 then
            -- 当size为1时，多一个背景框动画
            self:showAnim_0() 
        end
        self:showAnim_1()
    end

end

function FTLuckDrawRewardCell:showAnimFlash( size )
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

function FTLuckDrawRewardCell:showAnim_0(  )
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

function FTLuckDrawRewardCell:setCascadeOpacity(node)
    -- 设置node的透明度迭代
    node:setCascadeOpacityEnabled(true)
    local children = node:getChildren()
    for i,n in ipairs(children) do
        self:setCascadeOpacity(n)
    end
end

function FTLuckDrawRewardCell:showAnim_1(  )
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

function FTLuckDrawRewardCell:showParticleStar(  )
    Dprint('MagicLuckDrawRewardCell:showParticleStar')
    self.ui.m_nodeParticle:removeAllChildren()
    local particle = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukaxingxing2')
    if particle then
       self.ui.m_nodeParticle:addChild(particle)
    end
end

function FTLuckDrawRewardCell:isPlayDrawOrange()
    return self.m_playDrawOrange
end

function FTLuckDrawRewardCell:isNotPlayedAnim()
    return not self.m_playedAnim
end

function FTLuckDrawRewardCell:showDrawOrange(  )
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    --粒子
	local plistPath1 = rootPath .. "skinparticle/loopplist1.plist"
    local particle1 = ParticleController:call("createParticleForLua", plistPath1)
    local plistPath2 = rootPath .. "skinparticle/loopplist1.plist"
    local particle2 = ParticleController:call("createParticleForLua", plistPath2)
    if plistPath1 and plistPath2 then
        self.ui.m_nodeParticle1:addChild(particle1)
        self.ui.m_nodeParticle2:addChild(particle2)
    end
    local skin_file = rootPath .. "sk_formation_draworange.atlas" 
    local skin_json = rootPath .. "sk_formation_draworange.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if cktx then
        	local function spineEventHandler( event )
                -- 播放完成
                self.ui.m_nodeParticle1:setVisible(true)
                self.ui.m_nodeParticle2:setVisible(true)
                self.m_playDrawOrange = false
        	end
        	cktx:setToSetupPose()
            cktx:setAnimation(0, "animation", false)
            cktx:registerSpineEventHandler(function(event) spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
            self.ui.m_showDrawOrange:addChild(cktx)
        end
    else
        self.m_playDrawOrange = false
    end
end

function FTLuckDrawRewardCell:onClickSelf(  )
    -- 详情
    local FTDetailView = Drequire('game.formationTrain.main.FTDetailView')
    local view = FTDetailView:create(self.ftObj, {title = getLang('9711885')})
    PopupViewController:addPopupView(view)
end

function FTLuckDrawRewardCell:onEnter(  )
	
end

function FTLuckDrawRewardCell:onExit(  )
	
end

return FTLuckDrawRewardCell