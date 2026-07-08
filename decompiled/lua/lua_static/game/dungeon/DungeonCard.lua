-- @Author: yanwei
-- @Date: 2022-03-09 11:36:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-09 11:36:02
-- pve卡牌
local DungeonCard = class('DungeonCard', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')

function DungeonCard:create(monsterId)
    local card = DungeonCard.new()
    CCBLoadFile('DungeonCard', card)
    card:initView(monsterId)
    return card
end

function DungeonCard:initView(monsterId)
    self.control = DungeonController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.isSelf = not monsterId
    local node = nil
    self.m_nodeHero:removeAllChildren()
    if self.isSelf then
        node = self:createRole()
    else
        self.m_sprBg:setSpriteFrame(CCLoadSprite:call("loadResource", 'pve_banshenxiangdikuang_hong.png'))
        node = self:createMonster(monsterId)
    end
    self.m_cardSpr = node
    self.m_nodeHero:addChild(node)
end

function DungeonCard:renderNode(node)
    -- 截图
    local renderNode = cc.Node:create()
    local size = cc.size(238, 310)
    renderNode:setContentSize(size)
    renderNode:addChild(node)
    local x, y = node:getPosition()
    node:setPosition(cc.p(size.width/2+x, size.height/2+y))
    local textureNode = cc.RenderTexture:create(size.width,size.height,2,21)
    textureNode:beginWithClear(0,0,0,0)
    renderNode:visit()
    textureNode:endToLua()
    textureNode:setAnchorPoint(cc.p(0.5, 0.5))
    return textureNode
end

function DungeonCard:createRole()
    -- 创建自己的形象
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local pic = playerInfo:getProperty("pic")
    local node = CCCommonUtilsForLua:makeRolePortrait(pic)
    node:setScale(0.6)
    node:setPosition(cc.p(0, 0))
    local textureNode = self:renderNode(node)
    return textureNode
end

function DungeonCard:createMonster(monsterId)
    -- 创建敌人
    local monsterCfg = self.configModel:getDungeonMonsterById(monsterId)
    local pNode = cc.Node:create()
    local sprName = monsterCfg.pic
    local orientation = monsterCfg.orientation
    local heroId = monsterCfg.heroid
    if not string.isNilOrEmpty(heroId) then
        local pic_path = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",heroId, "pic_body")
		CCLoadSprite:call("loadDynamicResourceByName", pic_path)
		CCLoadSprite:call("loadDynamicResourceByName", string.format("%s_face", pic_path))
    else
        CCLoadSprite:call("doResourceByGeneralIndex", 100, true)
        CCLoadSprite:doResourceByCommonIndex(307,true)
    end
    local spriteBust = CCLoadSprite:createSprite(string.format("%s.png", sprName))
    if spriteBust then
        if orientation == '2' then
            spriteBust:setFlippedX(true)
        end
        pNode:addChild(spriteBust)
    end
    local scale = self.m_sprBg:getContentSize().height/spriteBust:getContentSize().height
    local zoom = monsterCfg.zoom
    if not string.isNilOrEmpty(zoom) then
        scale = scale*tonumber(zoom)
    end
    pNode:setScale(scale)
    local pos = cc.p(0, 0)
    local effect_offset = monsterCfg.effect_offset
    if not string.isNilOrEmpty(effect_offset) then
        effect_offset = string.split(effect_offset, ';')
        pos.x = tonumber(effect_offset[1])
        pos.y = tonumber(effect_offset[2])
    end
    pNode:setPosition(pos)
    local textureNode = self:renderNode(pNode)
    return textureNode
end

function DungeonCard:getEffectNode()
    -- body 特效点
    return self.m_effectNode
end

function DungeonCard:playSuccess()
    --back
    local spine = Utils.createSpineLocal('Spine/Dungeon/pve_winlight_face', 'KPg2', 'Dungeon_face/sk_pve_winlight_face')
    if spine then
        self.m_effectNode:addChild(spine)
    end
    -- role
    self.m_cardSpr:retain()
    self.m_cardSpr:removeFromParent()
    self.m_effectNode:addChild(self.m_cardSpr)
    self.m_cardSpr:release()
    -- front
    spine = Utils.createSpineLocal('Spine/Dungeon/pve_winlight_face', 'KPg1', 'Dungeon_face/sk_pve_winlight_face')
    if spine then
        self.m_effectNode:addChild(spine)
    end
end

return DungeonCard