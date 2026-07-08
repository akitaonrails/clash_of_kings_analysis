-- @Author: yanwei
-- @Date: 2022-03-01 11:48:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-01 11:48:02
-- 圣物基础操作
local RelicBase = class('RelicBase')
local Utils = Drequire('game.formationTrain.utils.Utils')
-- 背景图
local BGColor={
    [0]="relic_tool_1.png",
	[1]="relic_tool_2.png",
    [2]="relic_tool_3.png",
    [3]="relic_tool_4.png",
    [4]="relic_tool_5.png",
    [5]="relic_tool_6.png",
}
--白绿蓝紫橙
local ColorsC3B = {
	[0] = cc.c3b(199, 190, 179),
	[1] = cc.c3b(86, 229, 120),
	[2] = cc.c3b(69, 153, 248),
	[3] = cc.c3b(175, 73, 234),
	[4] = cc.c3b(232, 119, 31),
	[5] = cc.c3b(237, 213, 56),
}

local ColorsFF = {
    [0] = 'c7beb3',
	[1] = '56e578',
	[2] = '4599f8',
	[3] = 'af49ea',
	[4] = 'e8771f',
	[5] = 'edd538'
}

function RelicBase:setRelicUI(ui, relicObj)
    -- 设置样式
    --[[
        star
    ]]
    if not relicObj then
        return
    end
    local baseConfig = relicObj.baseConfig
    local star = ui.star
    if star then
        self:setRelicStar(star, relicObj.level)
    end
    self:setRelicBaseUI(ui, baseConfig)
end

function RelicBase:setRelicBaseUI(ui, baseConfig)
    -- 设置基础样式
    --[[
        color 颜色
        icon 图片
        name 名字
    ]]
    if not baseConfig then
        return
    end
    local color = ui.color
    if color then
        self:setRelicBg(color, baseConfig.color)
    end
    local icon = ui.icon
    if icon then
        self:setRelicIcon(icon, baseConfig.icon)
    end
    local name = ui.name
    if name then
        name:setString(getLang(baseConfig.name))
    end
end

function RelicBase:setRelicStar(params, level)
    -- 设置星级
    local node = params.node --节点
    local align = params.align or 'center' --对齐，默认center
    local width = params.width or 40 --星星width
    node:removeAllChildren()
    level = tonumber(level or 1)
    local x = 0
    local startNode = cc.Node:create()
    node:addChild(startNode)
    local starCfg = {
        {sLv = 1, eLv = 5, icon = 'relic_lv_star.png'},
        {sLv = 6, eLv = 10, icon = 'relic_lan_star.png'},
        {sLv = 11, eLv = 15, icon = 'relic_zi_star.png'},
        {sLv = 16, eLv = 20, icon = 'relic_jin_star.png'},
    }
    local idx = math.floor((level-1)/5+1)
    assert(idx<=#starCfg, string.format('not find level %d', level))
    local cfg = starCfg[idx]
    for i = cfg.sLv, level do
        local spr = CCLoadSprite:createSprite(cfg.icon)
        spr:setAnchorPoint(cc.p(0.5, 0.5))
        startNode:addChild(spr)
        spr:setPositionX(width/2+x)
        x = x+width
    end
    if align == 'center' then
        startNode:setPositionX(-x/2)
    end
end

function RelicBase:setRelicIcon(icon, pic)
    -- 设置icon
    pic = string.format('relic_%s.png', pic)
    local frame = CCLoadSprite:call("getSF", pic)
    if not frame then
        pic = 'relic_1.png'
        CCLoadSprite:loadResource(pic)
    end
    icon:setSpriteFrame(frame)
end

function RelicBase:setRelicBigIcon(icon, pic)
    -- 设置大图
    pic = string.format('relic_big_%s.png', pic)
    local frame = CCLoadSprite:call("getSF", pic)
    if not frame then
        pic = 'relic_big_1.png'
        CCLoadSprite:loadResource(pic)
    end
    icon:setSpriteFrame(frame)
end

function RelicBase:setRelicBg(bg, color)
    -- 设置背景图片
    color = tonumber(color)
    -- bg:setSpriteFrame(CCLoadSprite:loadResource(BGColor[color]))
    -- 修改为固定背景
    bg:setSpriteFrame(CCLoadSprite:loadResource('relic_tool_bg.png'))
end

function RelicBase:setBuilding(icon, pic)
    -- 设置建筑
    pic = pic..'_2.png'
    local frame = CCLoadSprite:loadResource(pic)
    if frame then
        icon:setSpriteFrame(frame)
    end
    icon:setScale(1)
    local maxSize = 240
    local sw = maxSize/icon:getContentSize().width
    local sh = maxSize/icon:getContentSize().height
    icon:setScale(math.min(sw, sh))
end

function RelicBase:setNameColor(name, color)
    -- 设置名字颜色
    color = tonumber(color)
    name:setColor(ColorsC3B[color] or ColorsC3B[0])
end

function RelicBase:playMoveAction(params)
    -- 飞的动画
    local parent = params.parent --父节点
    local startPos = params.startPos --开始位置
    local endPos = params.endPos -- 结束位置
    local callback = params.callback --回调
    local controlX = params.controlX or -100 --控制点
    local node = Utils.createParticle('petupgrade_lizituowei1')
    node:setPosition(startPos)
    parent:addChild(node)
    -- local moveTo = cc.MoveTo:create(0.5, endPos)
    local beziercofig = {}
    -- end
	beziercofig[3] = cc.p(endPos.x, endPos.y)
    -- control
    beziercofig[1] = cc.p(startPos.x+controlX, startPos.y+(endPos.y-startPos.y)/2)
    beziercofig[2] = beziercofig[1]
    local moveTo = cc.BezierTo:create(0.8, beziercofig)
    moveTo = tolua.cast(moveTo, "cc.ActionInterval")
    node:runAction(cc.Sequence:create(moveTo, cc.CallFunc:create(function ()
        parent:removeAllChildren()
        local particle = Utils.createParticle('petupgrade_lizituowei2')
        particle:setPosition(node:getPosition())
        parent:addChild(particle)
        if callback then
            callback()
        end
    end), cc.RemoveSelf:create()))
end


return RelicBase