-- @Author: yanwei
-- @Date: 2022-03-09 11:36:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-09 11:36:02
-- pve卡牌
local AbyssWarCard = class('AbyssWarCard', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')

function AbyssWarCard:create(monsterId)
    local card = AbyssWarCard.new()
    CCBLoadFile('AbyssWarCard', card)
    card:initView(monsterId)
    return card
end

function AbyssWarCard:initView(monsterId)
    -- self.control = DungeonController:getInstance()
    -- self.configModel = self.control:getConfigModel()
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

function AbyssWarCard:renderNode(node)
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

function AbyssWarCard:createRole()
    -- 创建自己的形象
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local pic = playerInfo:getProperty("pic")
    local node = CCCommonUtilsForLua:makeRolePortrait(pic)
    node:setScale(0.6)
    node:setPosition(cc.p(0, 0))
    local textureNode = self:renderNode(node)
    return textureNode
end

function AbyssWarCard:createMonster(monsterId)
    -- 创建敌人

    local pNode = cc.Node:create()

    
    
  
    local spriteBust = CCLoadSprite:createSprite(string.format("body_%s.png",monsterId)) 
    -- CCLoadSprite:createSprite(string.format("%s.png", sprName))
    if spriteBust then
        if orientation == '2' then
            spriteBust:setFlippedX(true)
        end
        pNode:addChild(spriteBust)
    end
    local scale = self.m_sprBg:getContentSize().height/spriteBust:getContentSize().height
   
    pNode:setScale(scale)
    local pos = cc.p(0, 0)
    local effect_offset = nil 
    --monsterCfg.effect_offset
    if not string.isNilOrEmpty(effect_offset) then
        effect_offset = string.split(effect_offset, ';')
        pos.x = tonumber(effect_offset[1])
        pos.y = tonumber(effect_offset[2])
    end
    pNode:setPosition(pos)
    local textureNode = self:renderNode(pNode)
    return textureNode
end

function AbyssWarCard:getEffectNode()
    -- body 特效点
    return self.m_effectNode
end

function AbyssWarCard:playSuccess()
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

return AbyssWarCard