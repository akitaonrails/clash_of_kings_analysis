-- @Author: yanwei
-- @Date: 2022-02-22 10:40:35
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-22 10:40:35
-- 关卡界面
local DungeonMainView = class('DungeonMainView', PopupBaseView)
local TheHeavensController = require("game.TheHeavens.TheHeavensController")
local DungeonBase = Drequire('game.dungeon.DungeonBase')
local DungeonDot = class('DungeonDot', cc.Layer)
local Utils = Drequire('game.formationTrain.utils.Utils')

function DungeonMainView:create(info)
    local view = DungeonMainView.new()
    -- CCLoadSprite:call("loadDynamicResourceByName", "dungeon_bg_face")
    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_bg_face.plist')
    Drequire("game.dungeon.DungeonMainView_ui"):create(view, 1)
    if view:initView(info) then
        return view
    end
end

function DungeonMainView:initView(info)
    self.control = DungeonController:getInstance()
    self.dungeonModel = self.control:getDungeonModel()
    self.configModel = self.control:getConfigModel()
    self.m_chapterInfo = info
    self.m_listDot = nil -- 点数组

    self.ui.m_lblText:setString(getLang(info.config.name))
    DungeonBase:setBackGround(self.ui.m_sprBg, info.config.id)
    return true
end

function DungeonMainView:initDots()
    -- 初始化点
    self.m_listDot = {}
    self.ui.m_dots:removeAllChildren()
    local groupId = self.m_chapterInfo.config.id
    for i,info in ipairs(self.m_listData) do
        local nodeDot = DungeonDot:create(info.config, groupId)
        self.ui.m_dots:addChild(nodeDot)
        table.insert(self.m_listDot, nodeDot)
    end
end

function DungeonMainView:showDotEffect(dot)
    local pos = dot:getEffectNode():getParent():convertToWorldSpace(cc.p(dot:getEffectNode():getPosition()))
    pos = self.ui.m_dotEffect:convertToNodeSpace(pos)
    if not self.m_dotSpine then
        local spine = Utils.createSpineLocal('Spine/Dungeon/pve_zhiyin_face', 'animation', 'Dungeon_face/sk_pve_zhiyin_face')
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

function DungeonMainView:updateView()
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
    local curPower = self.dungeonModel:getCurPower()
    self.ui.m_lblFight:setString(utils.splitNum(curPower))

    -- guide
    self:checkGuide()
end

function DungeonMainView:checkGuide()
    
    -- 检查引导
    --章节引导
    local groupCfg = self.m_chapterInfo.config
    local groupId = groupCfg.id
    local guideid = groupCfg.guideid
    local ret = self.dungeonModel:showGuide(guideid)
    if ret then
        return
    end
    --关卡引导
    local dungeonInfo = self.dungeonModel:getDungeonInfo()
    local mainId = dungeonInfo.group[groupId]
    if mainId then
        local mainCfg = self.configModel:getDungeonMainById(mainId)
        local mainGuideId = mainCfg.guideid
        ret = self.dungeonModel:showGuide(mainGuideId)
    end
end

function DungeonMainView:onClickBack()
    PopupViewController:call("goBackPopupView")
end

function DungeonMainView:onEnter()
    UIComponent:call('hideReturnBtn')
    self:updateView()
end

function DungeonMainView:onExit()
    
end

-- 获取引导结点
function DungeonMainView:getGuideNode( key )
	if key == 'LUA_DM_cell' then
        return nil
	elseif key == 'LUA_DM_back' then
		return self.ui.m_btnBack
	end
end
---------------DungeonDot--------------------
function DungeonDot:create(config, groupId)
    local node = DungeonDot.new()
    CCBLoadFile('DungeonDot', node)
    node:initView(config, groupId)
    return node
end

function DungeonDot:initView(config, groupId)
    registerTouchHandler(self)
    self.config = config -- 点配置信息
    self.m_groupId = groupId
    self.isGuide = false
    self:setDotType()
    --pos
    local pos = config.pos or ''
    pos = string.split(pos, ',')
    if #pos>=2 then
        local size = self.m_sprDot:getContentSize()
        local x = tonumber(pos[1])
        local y = tonumber(pos[2])
        -- transform ps pos to cocos pos
        x = x+size.width/2
        y = 1136-y-size.height/2
        self:setPosition(cc.p(x, y))
    end
end

function DungeonDot:setDotType()
    -- 点样式
    local type = self.config.type
    local path = {
        ['1'] = 'pve_guanqia1.png',
        ['2'] = 'pve_guanqia2.png',
        ['3'] = 'pve_guanqia3_boss.png',
    }
    self.m_sprDot:setSpriteFrame(CCLoadSprite:call("loadResource", path[type]))
end

function DungeonDot:refreshDot(info)
    -- 刷新
    self.m_info = info
    local open = info.open -- 0未通过  1当前关  2已通过
    CCCommonUtilsForLua:setSpriteGray(self.m_sprDot, open==0)
    self.m_effectNode:removeAllChildren()
end

function DungeonDot:getEffectNode()
    return self.m_effectNode
end

function DungeonDot:onTouchBegan(x, y)
    if isTouchInside(self.m_sprDot, x, y) then
        return true
    end
    return false
end

function DungeonDot:onTouchMoved(x, y)
end

function DungeonDot:onTouchEnded(x, y)
    if isTouchInside(self.m_sprDot, x, y) then
        self:onClickDot()
    end
end

function DungeonDot:onClickDot()
    local open = self.m_info.open
    if open == 0 then
        return
    end
    local view = Drequire('game.dungeon.DungeonDotDetail'):create(self.m_info.config.id, self.m_groupId)
    PopupViewController:addPopupView(view)
    
end

function DungeonDot:setIsGuide(guide)
    self.isGuide = guide
end

function DungeonDot:getGuideNode()
    return self.m_sprDot
end

return DungeonMainView
