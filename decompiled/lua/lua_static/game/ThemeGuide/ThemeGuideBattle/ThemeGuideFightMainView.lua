-- @Author: yanwei
-- @Date: 2022-02-22 10:40:35
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-22 10:40:35
-- 关卡界面
local ThemeGuideFightMainView = class('ThemeGuideFightMainView', PopupBaseView)
local DungeonBase = Drequire('game.dungeon.DungeonBase')
local ThemeGuideDot = class('ThemeGuideDot', cc.Layer)
local Utils = Drequire('game.formationTrain.utils.Utils')

function ThemeGuideFightMainView:create(info)

    local view = ThemeGuideFightMainView.new()
    Drequire("game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightMainView_ui"):create(view, 1)
    if view:initView(info) then
        return view
    end
end

function ThemeGuideFightMainView:initView(info)
    self.control = DungeonController:getInstance()
    self.dungeonModel = self.control:getDungeonModel()
    self.configModel = self.control:getConfigModel()
    self.m_chapterInfo = info
    self.m_listDot = nil -- 点数组

    self.ui.m_lblText:setString(getLang(info.config.name))
    DungeonBase:setThemeBackGround(self.ui.m_sprBg, info.config.id)
    return true
end

function ThemeGuideFightMainView:initDots()
    -- 初始化点
    self.m_listDot = {}
    self.ui.m_dots:removeAllChildren()
    local groupId = self.m_chapterInfo.config.id
    for i,info in ipairs(self.m_listData) do
        local nodeDot = ThemeGuideDot:create(info.config, groupId)
        self.ui.m_dots:addChild(nodeDot)
        table.insert(self.m_listDot, nodeDot)
    end
end

function ThemeGuideFightMainView:showDotEffect(dot)
    local pos = dot:getEffectNode():getParent():convertToWorldSpace(cc.p(dot:getEffectNode():getPosition()))
    pos = self.ui.m_dotEffect:convertToNodeSpace(pos)
    if not self.m_dotSpine then
        -- local spine = Utils.createSpineLocal('Spine/Dungeon/pve_zhiyin_face', 'animation', 'Dungeon_face/sk_pve_zhiyin_face')
        local spine = cc.Node:create()
        local par = Utils.createParticle('ytlds_sunguang')
        if par then
            spine:addChild(par)
            par:setPositionY(-10)
        end
        par = Utils.createParticle('ytlds_liangdian')
        if par then
            spine:addChild(par)
            par:setPositionY(70)
        end
        local spr = CCLoadSprite:createSprite('ytlds_guanqiajiantou.png')
        spr:setAnchorPoint(cc.p(0.5, 0))
        spr:setScale(0.6)
        spr:runAction(cc.RepeatForever:create(cc.Sequence:create(
            cc.MoveTo:create(0.5, cc.p(0, 20)),
            cc.MoveTo:create(0.5, cc.p(0, 0))
        )))
        spine:addChild(spr)
        if spine then
            self.ui.m_dotEffect:addChild(spine)
        end
        self.m_dotSpine = spine
    end
    if self.m_dotSpine then
        self.ui.m_dotEffect:setVisible(true)
        self.m_dotSpine:setPosition(pos)
    end
end

function ThemeGuideFightMainView:showBGEffect()
    -- 背景上的动画
    self.ui.m_nodeEffect:removeAllChildren()
    local background_plot = self.m_chapterInfo.config.background_plot
    if string.isNilOrEmpty(background_plot) then
        return
    end
    local function createSpine(name, x, y)
        -- 创建单个动画 先行走，在循环
        local spine = Utils.createSpine(name, nil, 'sk_ytlds_ship_bg')
        if spine then
            self.ui.m_nodeEffect:addChild(spine)
            spine:setPosition(ccp(x, y))
            spine:setAnimation(0, 'ani1', false)
            spine:registerSpineEventHandler(function(event) 
                spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
                spine:setAnimation(0, 'ani2_loop', true)
            end, spEventType.SP_ANIMATION_COMPLETE)
        end
    end
    --左边spine名;110,120|左边spine名;410,320
    --background_plot = theme_cover_small;81,-480|theme_cover_small;543,-480
    local anis = string.split(background_plot, '|')
    for i,ani in ipairs(anis) do
        local cfg = string.split(ani, ';')
        if #cfg>=2 then
            local spineName = cfg[1]
            local pos = string.split(cfg[2], ',')
            createSpine(spineName, tonumber(pos[1]), tonumber(pos[2]))
        end
    end
end

function ThemeGuideFightMainView:updateView()
    self:showBGEffect();
    self.m_listData = self.dungeonModel:getDotList(self.m_chapterInfo.config.id)
    if not self.m_listDot then
        self:initDots()
    end
    -- dot
    self.ui.m_dotEffect:setVisible(false)
    for i,dot in ipairs(self.m_listDot) do
        dot:refreshDot(self.m_listData[i])
        if self.m_listData[i].open == 1 then
            self:showDotEffect(dot)
        end
    end
    -- fight
    local curPower = self.dungeonModel:getThemePower()
    self.ui.m_lblFight:setString(utils.splitNum(curPower))

    -- guide
    self:checkGuide()
end

function ThemeGuideFightMainView:checkGuide()
    
    -- 检查引导
    --章节引导
    local groupCfg = self.m_chapterInfo.config
    local groupId = groupCfg.id
    local guideid = groupCfg.guideid
    if self.dungeonModel:canGuide(guideid) then
        self.m_juqing = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self:getContentSize())
        self.ui.m_nodeAni:addChild(self.m_juqing)
        self.m_juqing:setPlayAni({startGuideID = guideid, endCallBack = function ()
            self.dungeonModel:setGuide(guideid)
        end})
        return
    end

    --关卡引导
    local dungeonInfo = self.dungeonModel:getDungeonInfo()
    local mainId = dungeonInfo.group[groupId]
    if mainId then
        local mainCfg = self.configModel:getDungeonMainById(mainId)
        local mainGuideId = mainCfg.guideid
        if self.dungeonModel:canGuide(mainGuideId) then
            self.m_juqing = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self:getContentSize())
            self.ui.m_nodeAni:addChild(self.m_juqing)
            self.m_juqing:setPlayAni({startGuideID = mainGuideId, endCallBack = function ()
                self.dungeonModel:setGuide(mainGuideId)
            end})
        end
    end
end

function ThemeGuideFightMainView:onClickBack()
    PopupViewController:call("goBackPopupView")
end

function ThemeGuideFightMainView:onEnter()
    UIComponent:call('hideReturnBtn')
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:updateView()
end

function ThemeGuideFightMainView:onExit()
    
end

-- 获取引导结点
function ThemeGuideFightMainView:getGuideNode( key )
	if key == 'LUA_DM_cell' then
        return nil
	elseif key == 'LUA_DM_back' then
		return self.ui.m_btnBack
	end
end
---------------ThemeGuideDot--------------------
function ThemeGuideDot:create(config, groupId)
    local node = ThemeGuideDot.new()
    CCBLoadFile('ThemeGuideDot', node)
    node:initView(config, groupId)
    return node
end

function ThemeGuideDot:initView(config, groupId)
    registerTouchHandler(self)
    self.config = config -- 点配置信息
    self.m_groupId = groupId
    self.isGuide = false
    self.control = DungeonController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.groupConfig = self.configModel:getDungeonGroupById(groupId)
    self:setDotType()
    --pos
    local pos = config.pos or ''
    pos = string.split(pos, ',')
    if #pos>=2 then
        local size = self.m_sprDot:getContentSize()
        local x = tonumber(pos[1])
        local y = tonumber(pos[2])
        -- transform pos
        y = 1136-y
        self:setPosition(cc.p(x, y))
    end
end

function ThemeGuideDot:setDotType()
    -- 点样式
    local icon = self.config.icon
    if not string.isNilOrEmpty(icon) then
        self.m_sprDot:setSpriteFrame(CCLoadSprite:call("loadResource", icon..'.png'))
        if icon ~= 'pve_guanqia1' then
            self.m_sprDot:setScale(0.6)
            self.m_sprDot:setPositionY(-38)
        end
    end

    --lelel
    local haveName = not string.isNilOrEmpty(self.config.level)
    self.m_nodeName:setVisible(haveName)
    if haveName then
        self.m_lblLevel:setString(table.concat({self.groupConfig.chapter, '-', self.config.level}))
    end
    -- self.m_lblLevel:setPositionY(self.m_sprDot:getPositionY()-self.m_sprDot:getContentSize().height/2)
end

function ThemeGuideDot:refreshDot(info)
    -- 刷新
    self.m_info = info
    local open = info.open -- 0未通过  1当前关  2已通过
    CCCommonUtilsForLua:setSpriteGray(self.m_sprDot, open==0)
    self.m_effectNode:removeAllChildren()
end

function ThemeGuideDot:getEffectNode()
    return self.m_effectNode
end

function ThemeGuideDot:onTouchBegan(x, y)
    if isTouchInside(self.m_touchNode, x, y) then
        return true
    end
    return false
end

function ThemeGuideDot:onTouchMoved(x, y)
end

function ThemeGuideDot:onTouchEnded(x, y)
    if isTouchInside(self.m_touchNode, x, y) then
        self:onClickDot()
    end
end

function ThemeGuideDot:onClickDot()
    local open = self.m_info.open
    if open == 0 then
        return
    end
    local view = Drequire('game.ThemeGuide.ThemeGuideBattle.ThemeGuideDotDetail'):create(self.m_info.config.id, self.m_groupId)
    PopupViewController:addPopupView(view)
end

function ThemeGuideDot:setIsGuide(guide)
    self.isGuide = guide
end

function ThemeGuideDot:getGuideNode()
    return self.m_sprDot
end

return ThemeGuideFightMainView
