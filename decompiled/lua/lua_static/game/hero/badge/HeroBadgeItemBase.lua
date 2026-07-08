-- @Author: yanwei
-- @Date: 2021-03-26 10:14:42
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-26 10:14:42
-- 信物道具基类的一些方法
--白绿蓝紫橙
local QualityColorsCC = {
	cc.c3b(255, 255, 255),
	cc.c3b(132, 233, 170),
	cc.c3b(61, 164, 198),
	cc.c3b(156, 100, 174),
    cc.c3b(208, 124, 68),
    cc.c3b(237, 213, 56)
}

local QualityColorsFF = {
	'FFFFFFFF',
	'84E9AAFF',
	'3DA4C6FF',
	'9C64AEFF',
    'D07C44FF',
    'EDD538FF'
}

local QualityColorsDialog = {
	'119043',-- 119043=白色
	'119044',-- 119044=绿色
	'119045',-- 119045=蓝色
	'119046',-- 119046=紫色
    '119047',-- 119047=橙色
    '119048',-- 金色
}

local QualityBg = {
    'hushenfu_bai.png',
    'hushenfu_lv.png',
    'hushenfu_lan.png',
    'hushenfu_zi.png',
    'hushenfu_cheng.png',
    'hushenfu_jin.png'
}
local QualityBgCell = {
    'hushenfu_white.png',
    'hushenfu_green.png',
    'hushenfu_blue.png',
    'hushenfu_purple.png',
    'hushenfu_orange.png',
    'hushenfu_gold.png'
}

local StarPosConfig = {
    {ccp(0,0)},
    {ccp(-26, 2), ccp(26, 2)},
    {ccp(-50, 6), ccp(0, 0), ccp(50, 6)},
    {ccp(-70, 17), ccp(-26, 2), ccp(26, 2), ccp(70, 17)},
    {ccp(-94, 25), ccp(-50, 6), ccp(0, 0), ccp(50, 6), ccp(94, 25)},
    {ccp(-113, 39), ccp(-70, 17), ccp(-26, 2), ccp(26, 2), ccp(70, 17), ccp(113, 39)},
    {ccp(-138, 49), ccp(-94, 25), ccp(-50, 6), ccp(0, 0), ccp(50, 6), ccp(94, 25), ccp(138, 49)},
}
-- 花纹颜色
local FrameColor = {
    cc.c3b(126, 152, 179),
    cc.c3b(51, 148, 122),
    cc.c3b(22, 148, 255),
    cc.c3b(156, 70, 255),
    cc.c3b(220, 106, 30),
    cc.c3b(202, 162, 33),
}
-- 对应的背景颜色动画名字
local ColorToAniName = {
    [0] = 'white',
    [1] = 'green',
    [2] = 'blue',
    [3] = 'purple',
    [4] = 'orange',
    [5] = 'yellow',
}

local HeroBadgeItemBase = class('HeroBadgeItemBase')

function HeroBadgeItemBase:setNormalPros(ui, itemData)
    -- 设置信物的一些基础信息
    --[[
        ui = {
            icon, -- 图标
            name, -- 名字
            star, -- 星星node
            starParams, -- 星星的配置
            level, -- 等级
            fight, -- 战斗力
            color, -- 品质
            colorCell, -- cell的品质
            hero, -- 头像
            lock, -- 锁
            belong, -- 专属
            frameColor, -- 花纹颜色
            colorEffect, -- 背景颜色动画
        }
    ]]
    local control = HeroBadgeController:getInstance()
    local configModel = control:getConfigModel()
    local badgeModel = control:getBadgeModel()
    local baseConfig = itemData.baseConfig or ''
    local color = tonumber(baseConfig.color)
    if ui.name then
        ui.name:setString(getLang(baseConfig.name))
    end
    if ui.icon then
        ui.icon:setSpriteFrame(CCLoadSprite:loadResource(baseConfig.icon..'.png'))
    end
    if ui.star then
        local star = tonumber(itemData.star)
        if ui.star.setString then
            ui.star:setString('×'..star)
        else
            local maxStar = configModel:getMaxStarByColor(color)
            local starParams = ui.starParams or {}
            self:setBadgeStar(ui.star, star, maxStar, starParams)
        end
    end
    if ui.level then
        local level = itemData.level or 0
        ui.level:setString('Lv'..level) 
    end
    if ui.fight then
        local power = self.control:getSingleHeroBadgeAllPower(itemData.attUpLevel, itemData.baseConfig.color, itemData.star, itemData.level)
        if power <= 0 then
            power = itemData.power or 0
        end
        ui.fight:setString(getLang('108553')..CC_CMDITOA(power)) -- 108553=战斗力：
    end
    if ui.color then
        self:setBadgeColor(ui.color, color)
    end
    if ui.colorCell then
        self:setBadgeColorCell(ui.colorCell, color)
    end
    if ui.hero then
        local put = itemData.put
        self:setBadgeHero(ui.hero, put)
    end
    if ui.lock then
        local lock = itemData.lock
        self:setBadgeLock(ui.lock, lock)
    end
    if ui.belong then
        local belong = baseConfig.belong
        self:setBadgeHero(ui.belong, belong)
    end
    if ui.frameColor then
        self:setFrameColor(ui.frameColor, color)
    end
    if ui.colorEffect then
        self:setColorEffect(ui.colorEffect, color)
    end
end

function HeroBadgeItemBase:setColorEffect(colorEffect, color)
    -- 颜色动画
    local Utils = Drequire('game.formationTrain.utils.Utils')
    colorEffect:removeAllChildren()
    color = tonumber(color)
    local particleNames = {
        ColorToAniName[color]..'_guang',
        ColorToAniName[color]..'_liangdian',
        -- ColorToAniName[color]..'_shine',
    }
    for i,v in ipairs(particleNames) do
        local particle = Utils.createParticle(v)
        if particle then
            colorEffect:addChild(particle)
        end
    end
end

function HeroBadgeItemBase:setBadgeLock(spr, lock)
    -- 设置锁定/解锁
    lock = tonumber(lock)
    local imgPath = 'ICON_suo02.png'
    if lock == 1 then
        imgPath = 'ICON_suo01.png'
    end
    spr:setSpriteFrame(CCLoadSprite:loadResource(imgPath))
end

function HeroBadgeItemBase:setBadgeHero(node, heroId)
    -- 创建英雄头像
    if string.isNilOrEmpty(heroId) or heroId == '0' then
        node:setVisible(false)
    else
        node:setVisible(true)
        local headNode = node:getChildByTag(2) --控制缩放
        local pic = HeroManager.createHeroHead(heroId)
        pic:setAnchorPoint(ccp(0.5, 0.5))
        headNode:removeAllChildren()
        headNode:addChild(pic)
    end
end

function HeroBadgeItemBase:setBadgeColor(spr, color)
    -- 设置颜色
    color = tonumber(color)
    color = color+1
    local image = QualityBg[color]
    spr:setSpriteFrame(CCLoadSprite:loadResource(image))
end

function HeroBadgeItemBase:setBadgeColorCell(spr, color)
    -- 设置颜色
    color = tonumber(color)
    color = color+1
    local image = QualityBgCell[color]
    spr:setSpriteFrame(CCLoadSprite:loadResource(image))
end

function HeroBadgeItemBase:setBadgeStar(node, num, maxStar, params)
    -- 设置星级 dir 方向0，1，2左中右
    -- params  starMax starScale starDir
    local dir = 1
    local children = node:getChildren()
    maxStar = params.starMax or maxStar
    maxStar = tonumber(maxStar)
    dir = params.starDir or dir
    local starScale = params.starScale or 1
    local max = math.max(maxStar, #children)

    local starWidth = 60
    starWidth = starWidth*starScale
    local startX = starWidth/2
    if dir == 1 then
        startX = -starWidth*maxStar/2+startX
    elseif dir == 2 then
        startX = -starWidth*maxStar+startX
    end

    local function setStarPos(star, idx)
        -- 设置星星位置
        star:setPositionX(startX+(idx-1)*starWidth)
    end
    for i = 1, max do
        local star = children[i]
        if i<=maxStar then
            if not star then
                star = CCLoadSprite:createSprite('hushenfu_star.png')
                node:addChild(star)
            end
            if i<=num then
                -- 激活
                star:setSpriteFrame(CCLoadSprite:loadResource('hushenfu_star.png'))
            else
                -- 未激活
                star:setSpriteFrame(CCLoadSprite:loadResource('hushenfu_star_base.png'))
            end
            star:setScale(starScale)
            star:setVisible(true)
            setStarPos(star, i)
        elseif star then
            star:setVisible(false)
        end
    end
end

function HeroBadgeItemBase:createBadgePros(itemData, params)
    -- 创建信物属性
    -- params pos显示的位置 space大属性之间的间隔 next是否显示升级数据 bg是否显示背景
    local control = HeroBadgeController:getInstance()
    local badgeModel = control:getBadgeModel()
    local BadgeProsNode = Drequire('game.hero.badge.HeroBadgeProsNode')
    params = params or {pos = 0} -- pos处理哪个界面 pos 0详情 1cell
    local pos = params.pos
    local function insertToTable(from, to)
        for i,v in ipairs(from) do
            if pos == 0 then
                table.insert(to, v)
            elseif pos == 1 then
                if v.active then
                    table.insert(to, v)
                end
            elseif pos == 2 then
                if v.type == 3 then
                    table.insert(to, v)
                elseif v.active or v.nextStar then
                    table.insert(to, v)
                end
            end
        end
    end
    local sumHeight = 0
    local space = params.space or 0
    local root = cc.Node:create()
    local res = badgeModel:getBadgePros(itemData, params.next)
    if params.showAdvance then
        params.showAdvance_data = badgeModel:getBadgePros(params.showAdvance)
    end
    if params.showAdvance_data then
        params.showAdvance_data.notShowAdd = true
        local base_fixed = params.showAdvance_data.fixed[1]
        local baseValue = self.control:getEffectStr2(base_fixed.config.effect, base_fixed.value)
        local info = res.fixed[1]
        params.showAdvance_data.notShowAdd = atoi(info.value) <= atoi(base_fixed.value)
        if params.showAdvance_data.notShowAdd then
            for index, value in ipairs(params.showAdvance_data.random) do
                local item_data = value
                if item_data and item_data.active then
                    local temp_info = res.random[index]
                    local baseValue = self.control:getEffectStr2(item_data.config.effect, item_data.value)
                    local temp_data = self.control:getRandomData(temp_info.baseConfig.id, temp_info.star)
                    params.showAdvance_data.notShowAdd = atoi(temp_data.value_min) <= atoi(item_data.value)
                    if not params.showAdvance_data.notShowAdd then
                        break
                    end
                end
            end
        end
    end
    local prosKey = {'fixed', 'special', 'random'}
    for i,key in ipairs(prosKey) do
        local data = {}
        insertToTable(res[key], data)
        local proNode = BadgeProsNode:create(data, key, params)
        root:addChild(proNode)
        proNode:setPositionY(-sumHeight)
        local height = proNode:getProsHeight()
        sumHeight = sumHeight + height
        if height>0 then
            sumHeight = sumHeight+space
        end
    end
    sumHeight = sumHeight - space

    return root, sumHeight, res
end

function HeroBadgeItemBase:getCCColor(color)
    -- cc.Color
    color = tonumber(color) or 0
    color = color+1
    return QualityColorsCC[color] or QualityColorsCC[1]
end

function HeroBadgeItemBase:getFFColor(color)
    -- color FF表示
    color = tonumber(color) or 0
    color = color+1
    return QualityColorsFF[color] or QualityColorsFF[1]
end

function HeroBadgeItemBase:getColorDialog(color)
    -- color dialog
    color = tonumber(color) or 0
    color = color+1
    return QualityColorsDialog[color] or QualityColorsDialog[1]
end

function HeroBadgeItemBase:setFrameColor(node, color)
    -- 设置花纹颜色
    local color = tonumber(color) or 0
    color = color+1
    node:setCascadeColorEnabled(true)
    node:setColor(FrameColor[color] or FrameColor[1])
end

function HeroBadgeItemBase:getPosConfigByStar(star)
    -- 根据星级获取位置的配置
    star = tonumber(star)
    return StarPosConfig[star]
end

function HeroBadgeItemBase:adjustStarPos(node,badgeObj,params)
    -- 调整星级的位置 starMax最大星级
    params = params or {}
    local control = HeroBadgeController:getInstance()
    local configModel = control:getConfigModel()
    local badgeModel = control:getBadgeModel()
    local baseConfig = badgeObj.baseConfig
    local starMax = params.starMax or configModel:getMaxStarByColor(baseConfig.color)
    starMax = tonumber(starMax)
    local children = node:getChildren()
    local posConfig = self:getPosConfigByStar(starMax)
    for i = 1, starMax do
        local child = children[i]
        local pos = posConfig[i]
        if child then
            child:setPosition(pos)
        end
    end
end

return HeroBadgeItemBase
