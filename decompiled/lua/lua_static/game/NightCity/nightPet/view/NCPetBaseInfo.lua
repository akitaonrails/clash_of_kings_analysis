-- @Author: yanwei
-- @Date: 2021-07-23 15:03:37
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-23 15:03:37
-- 宠物基础属性设置
local NCPetBaseInfo = class('NCPetBaseInfo')

local PetTypeName = {
    ['0'] = '52236986',-- 52236986=suoyou 
    ['1'] = '52236987',-- 52236987=城建型
    ['2'] = '52236988', -- 52236988=战斗型
    ['3'] = '52236989', -- 52236989=辅助型
}

local PetTypeIcon = {
    ['0'] = 'ICON_leixingtubiao_quanbu',
    ['1'] = 'mochong_jianzao',
    ['2'] = 'mochong_gongji',
    ['3'] = 'mochong_fuzhu',
}

local PetStageName = {
    ['1'] = '52237019',-- 52237019=幼年体
    ['2'] = '52237020',-- 52237020=成长体
    ['3'] = '52237021',-- 52237021=完全体
    ['4'] = '52802632',-- 52802632=究极体
}

local PetItemBgByColor = {
    ['1'] = 'mochong_white',
    ['2'] = 'mochong_green',
    ['3'] = 'mochong_blue',
    ['4'] = 'mochong_purple',
    ['5'] = 'mochong_orange',
    ['6'] = 'mochong_gold',
}

local NCPET_SKILL_DESC = 'ncpet_skill_desc'

function NCPetBaseInfo:setPetInfo(ui, petObj)
    -- 设置pet基础信息
    --[[
        level: 等级
        lvName: 等级名字
        exp: {lbl:文字, progress:进度条, width进度条宽度}经验
        stage_frag 进阶碎片
        train 训练中
        hero 英雄头像
    ]]
    local baseConfig = petObj.baseConfig
    local level = petObj.level
    if ui.level then
        ui.level:setString('Lv.'..level)
    end
    if ui.lvName then
        ui.lvName:setString('Lv.'..level..' '..getLang(baseConfig.name))
    end
    if ui.exp then
        self:setPetExp(ui.exp, petObj)
    end
    if ui.stage_frag then
        self:setPetStageFragment(ui.stage_frag, petObj)
    end
    if ui.train then
        local train = petObj.train
        ui.train:setVisible(train == '1')
        ui.train:setString(getLang('52236992'))-- (训练中)
    end
    if ui.hero then
        local heroId = petObj.heroId
        self:setHeroHead(ui.hero, heroId)
    end
    self:setPetBaseConfigInfo(ui, baseConfig)
end

function NCPetBaseInfo:setPetBaseConfigInfo(ui, baseConfig)
    -- 设置pet碎片信息
    --[[
        rarity: 稀有度
        merge_frag: 合成碎片
        name: 名字
        iconType: type图标
        iconPet: 宠物图片
        desc: 描述
    ]]
    local rarity = baseConfig.value
    if ui.rarity then
        self:setPetRarity(ui.rarity, rarity)
    end
    if ui.merge_frag then
        self:setPetMergeFragment(ui.merge_frag, baseConfig.id)
    end
    if ui.name then
        ui.name:setString(getLang(baseConfig.name))
    end
    if ui.iconType then
        self:setPetTypeIcon(ui.iconType, baseConfig.pet_type)
    end
    if ui.iconPet then
        self:setPetIcon(ui.iconPet, baseConfig.icon)
    end
    if ui.desc then
        ui.desc:setString(getLang(baseConfig.des))
    end
end

function NCPetBaseInfo:setHeroHead(params, heroId)
    -- 设置英雄头像
    local parent = params.parent
    if not heroId then
        if parent then
            parent:setVisible(false)
        end
        return
    end
    parent:setVisible(true)
    local node = params.node
    local width = params.width or 50
    local head = HeroManager.createHeroHead(heroId)
    head:setAnchorPoint(ccp(0.5, 0.5))
    node:removeAllChildren()
    node:addChild(head)
    CCCommonUtilsForLua:setSpriteMaxSize(head, width, true)
end

function NCPetBaseInfo:setPetRarity(ui, rarity)
    -- 设置稀有度
    if ui.setString then
        ui:setString(rarity)
    else
        local icon = 'NCPet_Roman_'..rarity..'.png'
        ui:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
    end
end

function NCPetBaseInfo:setPetMergeFragment(fragment, baseId)
    -- 设置合成碎片
    local control = NCPetController:getInstance()
    local petModel = control:getPetModel()
    local can, cur, max = petModel:canItemMergePet(baseId)
    fragment:setString(cur..'/'..max)
end

function NCPetBaseInfo:setPetStageFragment(stage_frag, petObj)
    local control = NCPetController:getInstance()
    local petModel = control:getPetModel()
    local upStageInfo = petModel:getPetUpStageInfo(petObj)
    stage_frag:setString(upStageInfo.curFrag..'/'..upStageInfo.needFrag)
end

function NCPetBaseInfo:setPetExp(ui, petObj)
    -- 设置经验
    local control = NCPetController:getInstance()
    local petModel = control:getPetModel()
    local expInfo = petModel:getPetUpgradeInfo(petObj)
    if ui.lbl then
        ui.lbl:setString(expInfo.cur..'/'..expInfo.need)
    end
    if ui.progress then
        local cur = tonumber(expInfo.cur) or 1
        local need = tonumber(expInfo.need) or 1
        local clip = tolua.cast(ui.progress, "ClippingRectangleNode")
        if clip then
            local rect = clip:getClippingRegion()
            rect.width = ui.width*cur/need
            clip:setClippingRegion(rect)
        end
    end
end

function NCPetBaseInfo:getPetTypeName(type)
    -- 类型对应名字
    type = tostring(type)
    return getLang(PetTypeName[type])
end

function NCPetBaseInfo:getPetTypeIcon(type)
    -- 类型对应icon
    type = tostring(type)
    return PetTypeIcon[type]..'.png'
end

function NCPetBaseInfo:setPetTypeIcon(spr, type)
    local icon = self:getPetTypeIcon(type)
    spr:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
end

function NCPetBaseInfo:getPetStageName(stage)
    -- 阶段对应名字
    stage = tostring(stage)
    local control = NCPetController:getInstance()
    local configModel = control:getConfigModel()
    local stageCfg = configModel:getNightPetStageExpConfigByStage(stage)
    if stageCfg then
        return getLang(stageCfg.name)
    end
    return getLang(PetStageName[stage])
end

function NCPetBaseInfo:setPetIcon(spr, icon)
    -- 设置宠物Icon
    -- icon = 'chongwu_1' -- test
    icon = icon..'.png'
    spr:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
end

function NCPetBaseInfo:createPetIcon(baseConfig)
    -- 宠物Icon
    local path = baseConfig.icon
    -- path = 'chongwu_1'-- yanwei Test
    path = path..'.png'
    local icon = CCLoadSprite:call("createSprite", path)
    return icon
end

function NCPetBaseInfo:setPetItemBg(spr, stage)
    -- 设置item背景
    stage = tostring(stage)
    local control = NCPetController:getInstance()
    local configModel = control:getConfigModel()
    local stageCfg = configModel:getNightPetStageExpConfigByStage(stage)
    local color = stageCfg.color or '1'
    local bg = PetItemBgByColor[color]..'.png'
    spr:setSpriteFrame(CCLoadSprite:call("loadResource", bg))
    spr:setPreferredSize(cc.size(148, 170))
end

function NCPetBaseInfo:setPetFragItemBg(spr, stage)
    -- 设置宠物碎片item背景
    stage = tostring(stage)
    local bg = PetItemBgByColor[stage]..'.png'
    spr:setSpriteFrame(CCLoadSprite:call("loadResource", bg))
    spr:setPreferredSize(cc.size(148, 170))
end

function NCPetBaseInfo:getPetAnimation(baseConfig)
    -- 宠物的动画形象
    local model = baseConfig.model
    local control = NCPetController:getInstance()
    local configModel = control:getConfigModel()
    local config = configModel:getNightPetResConfigById(model)
    local rootNode = cc.Node:create()
    local aniNode = nil
    if config then
        local type = config.type
        if type == '1' then
            aniNode = self:createAnimationMonster(config)
        elseif type == '2' then
            aniNode = self:createAnimationSkin(config)
        end
    end
    if aniNode then
        rootNode:addChild(aniNode)
    end
    -- pos and scale
    local zoom = tonumber(config.zoom) or 1
    rootNode:setScale(zoom)
    local effect_offset = config.effect_offset or ''
    effect_offset = string.split(effect_offset, ';')
    if #effect_offset>=2 then
        rootNode:setPosition(ccp(tonumber(effect_offset[1]), tonumber(effect_offset[2])))
    end
    return rootNode
end

function NCPetBaseInfo:createAnimation3D()
    -- 3d动画
    local modelName = 'qilin_red'
    local textureName = 'kirin'
    local actionName = 'daiji'
    local packageName = 'dragonEgg_kylin_face'
    local modelScale = 5
    local rotationAngle = cc.vec3(-20, -135, 0)
    local petModel = IF3DModelForUI:call("create", modelName, textureName, actionName, 100, 640, 600)
    petModel:call("setTexture", DragonController:call("getDragon3DTexture", packageName, textureName))
    petModel:call("GetModel"):call("setRotation3D", rotationAngle)
    petModel:call("GetModel"):call("autoTabDefaultAction", true)
    -- petModel:call("GetModel"):call('setAnchorPoint', cc.p(0.5, 0.5))
    petModel:call("GetModel"):setScale(modelScale)
    return petModel
end

function NCPetBaseInfo:createAnimationMonster(config)
    -- spine野怪
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local smallpackname = config.smallpackname
    local skinname = config.skinname
    local actname = 'dj'
    local atlasname = config.atlasname
    if not DynamicResourceController2:call("checkDynamicResource", smallpackname) then
        DynamicResourceController2:call("bringFront", smallpackname)
        -- 默认形象
    end
    local spine = Utils.createSpine( skinname,actname,atlasname )
    return spine
end

function NCPetBaseInfo:createAnimationSkin(config)
    -- spine皮肤
    local skinconfig = config.skinconfig
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinconfig)
    return avatarShow
end

function NCPetBaseInfo:setPetSkillInfo(ui, petSkillObj)
    -- 设置宠物技能
    --[[ui
        level 等级
        name 名字
        desc 描述
        icon_skill 技能图标
        exp: {lbl:文字, progress:进度条, width进度条宽度}经验
    ]]
    local control = NCPetController:getInstance()
    local configModel = control:getConfigModel()
    local level = petSkillObj.level
    local groupId = petSkillObj.groupId
    local groupConfig = configModel:getNightPetSkillGroupById(groupId)
    local baseConfig = configModel:getNightPetSkillBaseByGroupLv(groupId, level)
    if ui.level then
        ui.level:setString(level)
    end
    if ui.name then
        ui.name:setString(getLang(groupConfig.name))
    end
    if ui.desc then
        self:setPetSkillDesc(ui.desc, baseConfig)
    end
    if ui.icon_skill then
        self:setPetSkillIcon(ui.icon_skill, groupConfig)
    end
    if ui.exp then
        self:setPetSkillExp(ui.exp, petSkillObj)
    end

end

function NCPetBaseInfo:toHexColor(color)
    -- c3b转化为16进制字符串
    local tbl = {color.r, color.g, color.b, 255}
    local array = {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F'}
    local function toHex(value)
        local _tbl = {}
        while value>0 do
            local v1 = value%16
            table.insert(_tbl, 1, array[v1+1])
            value = math.floor(value/16)
        end
        return table.concat(_tbl)
    end
    local res = {}
    for i,v in ipairs(tbl) do
        table.insert(res, toHex(v))
    end
    return table.concat(res)
end

function NCPetBaseInfo:createRichByLable(lbl, content)
    -- 创建富文本
    local size = lbl:getContentSize()
    local isCenter = lbl:getHorizontalAlignment() == cc.TEXT_ALIGNMENT_CENTER
    local rich = IFHyperlinkText:call("create", content, cc.size(size.width,0), isCenter, false)
    rich:setAnchorPoint(lbl:getAnchorPoint())
    rich:setPosition(lbl:getPosition())
    lbl:getParent():addChild(rich)
    return rich
end

function NCPetBaseInfo:setPetSkillDesc(lblInfo, baseConfig)
    -- 技能描述
    local lbl = lblInfo.lbl
    local needRich = lblInfo.rich
    local des = baseConfig.des
    des = string.split(des, '|')
    local params = {}
    local control = NCPetController:getInstance()
    local configModel = control:getConfigModel()
    local skill_effect = {
        [0] = function (eft)
            --取作用号
            local eNum = 6
            for i = 1, eNum do
                local effectId = eft['effectId_'..i]
                local value = eft['value_'..i]
                if not string.isNilOrEmpty(effectId) and not string.isNilOrEmpty(value) then
                    local format = DataController.LuaEffectController:getEffectFormatConfigByEffect(effectId)
                    if format and format.format == '2' then
                        value = tostring(tonumber(value)/10)
                    end
                    table.insert(params, value)
                end
            end
        end,
        [19] = function (eft)
            -- status
            local para_1 = eft.para_1
            if string.isNilOrEmpty(para_1) then
                return
            end
            local effect = CCCommonUtilsForLua:call("getPropByIdGroup", "status", para_1, 'effect')
            if not string.isNilOrEmpty(effect) then
                effect = string.splitNSep(effect, '|;')
                for i,v in ipairs(effect) do
                    if #v >= 2 then
                        table.insert(params, v[2])
                    end
                end
            end
            local time = CCCommonUtilsForLua:call("getPropByIdGroup", "status", para_1, 'time')
            if not string.isNilOrEmpty(time) then
                table.insert(params, control:formatLeftTime(tonumber(time) or 0))
            end
        end,
        [30] = function (eft)
            -- 体力
            local para_1 = eft.para_1
            if string.isNilOrEmpty(para_1) then
                return
            end
            local values = string.split(para_1, ';')
            table.insert(params, values[2])
        end,
        [34] = function (eft)
            -- 获得步兵
            local para_1 = eft.para_1
            local para_2 = eft.para_2
            table.insert(params, para_1)
            table.insert(params, para_2)
        end,
        [35] = function (eft)
            -- 获得骑兵
            local para_1 = eft.para_1
            local para_2 = eft.para_2
            table.insert(params, para_1)
            table.insert(params, para_2)
        end,
        [36] = function (eft)
            -- 获得弓兵
            local para_1 = eft.para_1
            local para_2 = eft.para_2
            table.insert(params, para_1)
            table.insert(params, para_2)
        end,
        [37] = function (eft)
            -- 获得车兵
            local para_1 = eft.para_1
            local para_2 = eft.para_2
            table.insert(params, para_1)
            table.insert(params, para_2)
        end,
        [42] = function (eft)
            -- 城内资源田产量
            local para_1 = eft.para_1
            para_1 = string.split(para_1, ';')
            table.insert(params, control:formatLeftTime(tonumber(para_1[2]) or 0))
        end,
        [43] = function (eft)
            -- 城防值
            local para_1 = eft.para_1
            table.insert(params, para_1)
        end
    }
    local parseSkillEffect = function (effectId)
        -- 解析技能效果
        local skillEffect = configModel:getNightPetSkillEffectById(effectId)
        if table.isNilOrEmpty(skillEffect) then
            return
        end
        local tpe = tonumber(skillEffect.type)
        if skill_effect[tpe] then
            skill_effect[tpe](skillEffect)
        end
    end
    local effectNum = 6
    for i = 1, effectNum do
        local effect = baseConfig['effect_'..i]
        if not string.isNilOrEmpty(effect) then
            parseSkillEffect(effect)
        end
    end
    local dialog = getLang(des[1], unpack(params))
    for i = 2, #des do
        dialog = dialog..getLang(des[i])
    end
    lbl:setString(dialog)
    lbl:getParent():removeChildByName(NCPET_SKILL_DESC)
    if #des>1 and needRich then
        -- ccb中用的是lableTTF，getSystemFontSize这个方法不正确
        local fontSize = lbl:getTTFConfig().fontSize
        local tbl = {'<s ', fontSize, '>', '<c ', self:toHexColor(lbl:getColor()), '>'}
        dialog = getLang(des[1], unpack(params))
        table.insert(tbl, dialog)
        if #des>1 then
            for i = 2, #des-1 do
                dialog = getLang(des[i])
                table.insert(tbl, dialog)
            end
            table.insert(tbl, '<c 5FFFCBFF>')
            table.insert(tbl, getLang(des[#des]))
        end
        local rich = self:createRichByLable(lbl, table.concat(tbl))
        rich:setName(NCPET_SKILL_DESC)
        lbl:setString('')
    end
end

function NCPetBaseInfo:setPetSkillIcon(spr, groupConfig)
    -- 技能图标Common_5
    NCPetController:getInstance():loadPetSkillRes()
    local path = groupConfig.icon
    -- path = 'mochong_skill'-- yanwei Test
    path = path..'.png'
    spr:setSpriteFrame(CCLoadSprite:call("loadResource", path))
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
end

function NCPetBaseInfo:createPetSkillIcon(groupConfig)
    -- 技能图标
    NCPetController:getInstance():loadPetSkillRes()
    local path = groupConfig.icon
    -- path = 'mochong_skill'-- yanwei Test
    path = path..'.png'
    local icon = CCLoadSprite:call("createSprite", path)
    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 90, true)
    return icon
end

function NCPetBaseInfo:setPetSkillExp(ui, petSkillObj)
    -- 设置经验
    local control = NCPetController:getInstance()
    local petModel = control:getPetModel()
    local expInfo = petModel:getPetSkillUpgradeInfo(petSkillObj)
    if ui.lbl then
        ui.lbl:setString(expInfo.cur..'/'..expInfo.need)
    end
    if ui.progress then
        local cur = tonumber(expInfo.cur) or 1
        local need = tonumber(expInfo.need) or 1
        local clip = tolua.cast(ui.progress, "ClippingRectangleNode")
        if clip then
            local rect = clip:getClippingRegion()
            rect.width = ui.width*cur/need
            clip:setClippingRegion(rect)
        end
    end
end

-- 获取技能提升一级的消耗数
function NCPetBaseInfo:getPetSkillUpNeedExpCount(petSkillObj,onceExp)
    local control = NCPetController:getInstance()
    local petModel = control:getPetModel()
    local expInfo = petModel:getPetSkillUpgradeInfo(petSkillObj)
    local count = math.ceil((expInfo.need-expInfo.cur)/onceExp)
    return count
end

return NCPetBaseInfo