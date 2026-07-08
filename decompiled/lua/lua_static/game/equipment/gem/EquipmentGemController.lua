--[[ 
    装备宝石：控制类
    2019.11.7   Awen
 ]]
local EquipmentGemController = class("EquipmentGemController")
local instance = instance or nil
local LOG = false

function EquipmentGemController.getInstance()
    if not instance then 
        instance = EquipmentGemController.new() 
    end
    return instance
end

function EquipmentGemController:sortGemData(arr)
    -- 缓存英雄地图，避免重复查询
    if not self.heroMap then
        self.heroMap = {}
    end
    
    -- 获取装备UUID，处理nil情况
    local getEquipUuid = function(obj)
        return obj.equipUuid or ""
    end
    
    -- 条件1：按装备UUID存在性排序
    local condition1 = function(a, b)
        local uuidA = getEquipUuid(a)
        local uuidB = getEquipUuid(b)
        
        if uuidA == "" and uuidB ~= "" then
            return false  -- uuidA为空时排在前面
        elseif uuidA ~= "" and uuidB == "" then
            return true  -- uuidB为空时排在后面
        end
        -- 两者都有或都无时，进入下一层条件
        return nil
    end
    
    -- 条件2：按宝石等级、颜色、ID排序
    local condition2 = function(a, b)
        local levelA = tonumber(a.level) or 0
        local levelB = tonumber(b.level) or 0
        
        if levelA ~= levelB then
            return levelA > levelB  -- 等级高的优先
        end
        
        local colorA = tonumber(a.color) or 0
        local colorB = tonumber(b.color) or 0
        
        if colorA ~= colorB then
            return colorA > colorB  -- 颜色高的优先
        end
        
        local idA = tonumber(a.id) or 0
        local idB = tonumber(b.id) or 0
        return idA > idB  -- ID大的优先
    end
    
    -- 条件3：检查装备是否在英雄身上
    local condition3 = function(a, b)
        local uuidA = getEquipUuid(a)
        local uuidB = getEquipUuid(b)
        
        -- 缓存装备信息查询
        local _einfo1 = self.heroMap[uuidA]
        if not _einfo1 then
            _einfo1 = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidA)
            self.heroMap[uuidA] = _einfo1
        end
        
        local _einfo2 = self.heroMap[uuidB]
        if not _einfo2 then
            _einfo2 = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidB)
            self.heroMap[uuidB] = _einfo2
        end
        
        -- 处理查询失败的情况
        local isOnA = _einfo1 and _einfo1:call("getBeOn") or false
        local isOnB = _einfo2 and _einfo2:call("getBeOn") or false
        
        if isOnA and isOnB then
            return nil  -- 都装备了，进入下一层条件
        elseif isOnA then
            return true  -- a装备了，排在前面
        elseif isOnB then
            return false  -- b装备了，a排在后面
        end
        -- 都没装备，进入下一层条件
        return nil
    end
    
    -- 条件4：按英雄等级和ID排序
    local condition4 = function(a, b)
        local uuidA = getEquipUuid(a)
        local uuidB = getEquipUuid(b)
        
        local _einfo1 = self.heroMap[uuidA] or EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidA)
        local _einfo2 = self.heroMap[uuidB] or EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidB)
        
        local heroId1 = _einfo1 and _einfo1:call("getHeroId") or ""
        local heroId2 = _einfo2 and _einfo2:call("getHeroId") or ""
        
        if heroId1 == "" and heroId2 ~= "" then
            return true  -- heroId1为空排在前面
        elseif heroId1 ~= "" and heroId2 == "" then
            return false  -- heroId2为空排在后面
        elseif heroId1 ~= "" and heroId2 ~= "" then
            if heroId1 == heroId2 then
                return condition2(a, b)  -- 同一英雄，按宝石属性排序
            else
                -- 获取英雄信息并缓存
                local hero1 = HeroManager.getHeroInfoById(heroId1)
                local hero2 = HeroManager.getHeroInfoById(heroId2)
                
                -- 处理英雄信息不存在的情况
                local level1 = tonumber(hero1 and hero1.level) or 0
                local level2 = tonumber(hero2 and hero2.level) or 0
                
                if level1 ~= level2 then
                    return level2 < level1  -- 英雄等级低的排在前面
                end
                
                local id1 = tonumber(hero1 and hero1.id) or 0
                local id2 = tonumber(hero2 and hero2.id) or 0
                return id1 > id2  -- 英雄ID小的排在前面
            end
        end
        -- 都无英雄ID，按宝石属性排序
        return condition2(a, b)
    end
    
    -- 主比较函数
    local compare = function(a, b)
        -- 条件1：UUID存在性
        local result = condition1(a, b)
        if result ~= nil then
            return result
        end
        
        -- 条件3：装备是否在英雄身上
        result = condition3(a, b)
        if result ~= nil then
            return result
        end
        
        -- 条件4：英雄等级和ID
        result = condition4(a, b)
        if result ~= nil then
            return result
        end
        
        -- 最终条件：宝石属性
        return condition2(a, b)
    end
    
    -- 执行排序
    if CCCommonUtilsForLua:isFunOpenByKey("new_gem_sort") then
        table.sort(arr, compare)
    end
end

function EquipmentGemController:fireEventRef(key, dict)
    if LOG then
        Dprint('EquipmentGemController:fireEventRef', key)
    end

    if key == "reqGems" then
        require("game.equipment.gem.EquipmentGemCommand").reqOpenDig(true)

    elseif key == "getGems" then
        if self.Gems == nil then
            require("game.equipment.gem.EquipmentGemCommand").reqOpenDig(true)
        else
            if self.Gems and #self.Gems > 0 then
                local _fliterColor = dict:valueForKey("fliterColor"):getCString()
                local _fliterType = dict:valueForKey("fliterType"):getCString()
                local _fliterSite = dict:valueForKey("fliterSite"):getCString()
                local _fliterGems = self:getAllGems(_fliterColor, _fliterType, _fliterSite)
                if _fliterGems and #_fliterGems > 0 then
                    dict:setObject(luaToArray(_fliterGems), "data")
                end
            end
        end
    elseif key == "getMaxHole" then
        dict:setObject(CCString:create(self:getMaxHole()), "count")
    elseif key == "gem_sort" then
        gNotifierCenter:trigger("gem_sort")
    elseif key == "getGemInfo" then
        local _uuid = dict:valueForKey("uuid"):getCString()
        local _info = self:getGemInfoByUuid(_uuid)
        if _info then
            dict:setObject(CCString:create(_info.id), "id")
            dict:setObject(CCString:create(_info.name), "name")
            dict:setObject(CCString:create(_info.pos), "pos")
            dict:setObject(CCString:create(_info.color), "color")
            dict:setObject(CCString:create(_info.level), "level")
            dict:setObject(CCString:create(_info.max_lv), "maxLv")
            dict:setObject(CCString:create(_info.particle), "particle")
            dict:setObject(CCString:create(_info.particle_num), "particle_num")
            dict:setObject(CCString:create(_info.site), "site")
            dict:setObject(CCString:create(_info.equipUuid or ""), "equipUuid")
            if CCCommonUtilsForLua:isFunOpenByKey("gem_suit") then
                local map = self:getGemSuitConfig()
                dict:setObject(CCString:create(map[tonumber(_info.suit)].pic), "pic")
            end
            local _effect = string.format("%s%s(max:%s)", getLang(_info.effect_dialog), self:getGemEffectValue(_info, true))
            dict:setObject(CCString:create(_effect), "effect")
        end
    elseif key == "openUpgrade" then
        self:openUpgradeView(dictToLuaTable(dict))
    elseif key == "onButtonSuitIfo" then
        self:onButtonSuitIfoView(dictToLuaTable(dict))
    elseif key == "onSort" then
        local  data = dictToLuaTable(dict)
        local  isSort =   self:sortGemData(data.s1,data.s2)

        dict:setObject(CCBool:create(isSort), "isSort")

    elseif key == "openEquipInfo" then
        self:openEquipInfoView(dictToLuaTable(dict))

    elseif key == "openInlay" then
        self:openInlayView(dictToLuaTable(dict))

    elseif key == "addGem" then
        self:addGem(dict)

    elseif key == "addGemArray" then
        self:addGemArray(dict)

    elseif key == "showEquipGem" then
        self:showEquipGem(dict)

    elseif key == "getGemEffect" then
        self:getGemEffect(dict)

    elseif key == "getGemPower" then
        local _gemUuids = dict:valueForKey("gems"):getCString()
        local _power = 0
        for i,v in ipairs(string.split(_gemUuids, ";") or {}) do
            local _info = self:getGemInfoByUuid(v)
            if _info then
                local _prop = self:getLevelProp(_info.type,  self:getExpKey(_info), _info.color, _info.level)
                if _prop then
                    _power = _power + atoi(_prop.power)
                end
            end
        end
        dict:setObject(CCString:create(tostring(_power)), "power")
    elseif key == "isOpen" then
        if self:isOpen() then
            dict:setObject(CCString:create("1"), "state")
        end
    end
end

function EquipmentGemController:initConfig(dict)
    local _item = dict:objectForKey("gem")
    if _item then
        _item = dictToLuaTable(_item)
        if not table.isNilOrEmpty(_item) then
            self.k5_digItemId = _item.k5       --k5=36001877;1 挖掘消耗道具
            self.k6_maxHoleCount = _item.k6    --k6=3 装备最大孔
            self.k7_openHoleItem = _item.k7    --k7=1;36001886;1|1;36001887;1|1;36001888;1 开孔消耗道具
            self.k8_openHoleRate = _item.k8    --k8=100|100|25 开孔概率
            self.k12_notCostColor = _item.k12  --k12=升级时不能被消耗的品质
        end
    end
    _item = dict:objectForKey("gem_refine")
    if _item then
        _item = dictToLuaTable(_item)
        if not table.isNilOrEmpty(_item) then
            self.k5_refineMaxSelect = _item.k5  --k5:一次可选的宝石数量
        end
    end
end

function EquipmentGemController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("gem") then
	    local mainCityLv = FunBuildController:call("getMainCityLv")
        if mainCityLv >= 15 or (self.Gems and #self.Gems > 0) then
            return true
        end
    end

    return false
end

-------------------------------
-- 获取挖掘锄头道具id
function EquipmentGemController:getDigItemid()
    if self.DigItemId then
        return self.DigItemId
    end
    local _param = string.split(self.k5_digItemId or "", ";")
    if _param then
        self.DigItemId = tonumber(_param[1]) or 36001877
    end
    return self.DigItemId
end

-- 获取一个装备最多的开孔数
function EquipmentGemController:getMaxHole()
    return tonumber(self.k6_maxHoleCount) or 3
end

-- 获取开孔道具id
function EquipmentGemController:getOpenHoleItemid()
    if self.OpenHoleItemid then
        return self.OpenHoleItemid
    end

    self.OpenHoleItemid = {}
    for _,v in ipairs(string.split(self.k7_openHoleItem or "", "|") or {}) do
        local _params = string.split(v or "", ";")
        if _params and #_params >= 1 then
            table.insert(self.OpenHoleItemid, _params[1])
        end
    end
    return self.OpenHoleItemid
end

-- 获取开孔概率
function EquipmentGemController:getOpenHoleRate()
    if self.OpenHoldRate then
        return self.OpenHoldRate
    end

    self.OpenHoldRate = string.split(self.k8_openHoleRate or "", "|")
    return self.OpenHoldRate
end

-- 获取升级时不能消耗的宝石品质
function EquipmentGemController:getNotCostColor()
    return tonumber(self.k12_notCostColor) or 5
end

-- 获取装备名称颜色
function EquipmentGemController.getEquipNameColor(quality)
    quality = atoi(quality)
    if 1 == quality then
        return ccc3(86, 255, 134)
    elseif 2 == quality then
        return ccc3(86, 166, 255)
    elseif 3 == quality then
        return ccc3(205, 86, 255)
    elseif 4 == quality then
        return ccc3(255, 158, 64)
    elseif 5 == quality then
        return ccc3(255, 208, 64)
    else
        return ccc3(200, 200, 200)
    end
end

-- 获取宝石信息
function EquipmentGemController:getGemInfoByUuid(uuid)
    if uuid == nil then
        return
    end

    for _,v in ipairs(self.Gems or {}) do
        if v.uuid == uuid then
            return v
        end
    end
end

-- 获取装备孔
function EquipmentGemController:getEquipHoles(eHoles)
    local _data = {}
    for _,v in ipairs(string.split(eHoles, ";") or {}) do
        _data[atoi(v)] = true
    end
    return _data
end

-- 获取装备宝石
function EquipmentGemController:getEquipGems(eGems)
    local _data = {}
    for _,v in ipairs(string.split(eGems, ";") or {}) do
        local _gemInfo = self:getGemInfoByUuid(v)
        if _gemInfo then
            _data[atoi(_gemInfo.pos)] = _gemInfo
        end
    end
    return _data
end

-- 获取宝石属性值
function EquipmentGemController:getGemEffectValue(data, mark, level)
    if data then
        local _value = 0
        local _level = atoi(data.level)
        if level then
            _level = level
        end

        local _effect_value = data.effect_value
        if _effect_value == nil then
            _effect_value = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","gem",data.id,"effect_value"))
        end

        local _effect_value_add = data.effect_value_add
        if _effect_value_add == nil then
            _effect_value_add = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","gem",data.id,"effect_value_add"))
        end

        local _effect_value_type = data.effect_value_type
        if _effect_value_type == nil then
            _effect_value_type = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","gem",data.id,"effect_value_type"))
        end

        local _max_level = data.max_lv
        if _max_level == nil then
            _max_level = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","gem",data.id,"max_lv"))
        end

        if _level <= 1 then           
            _value = _effect_value
        else
            _value = _effect_value + (_level - 1) * _effect_value_add
        end
        local _max_value = _effect_value + (_max_level - 1) * _effect_value_add
        if mark then
            local _effect = data.effect
            if _effect == nil then
                local _effectData = CCCommonUtilsForLua:call("getPropByIdGroup","gem",data.id,"effect")
                _effect = string.split(_effectData or "", ";")[1]
            end

            local format1 = CCCommonUtilsForLua:call("getEffPM", _effect)
            local format2 = CCCommonUtilsForLua:call("getEffFormat", _effect)
            if string.isNilOrEmpty(_effect) then
                format2 = _effect_value_type == "1" and "%" or ""
            end
            return string.format("%s%.2f%s", format1, _value, format2), string.format("%s%.2f%s", format1, _max_value, format2)
        else
            return _value, _max_value
        end
    end
end

-- 获取宝石下一级属性值
function EquipmentGemController:getGemEffectNextLevelValue(data, mark)
    if data then
        local _effect, _ = self:getGemEffectValue(data)
        local _value = _effect + data.effect_value_add
        if mark then
            local format1 = CCCommonUtilsForLua:call("getEffPM", data.effect)
			local format2 = CCCommonUtilsForLua:call("getEffFormat", data.effect)
            return string.format("%s%.2f%s", format1, _value, format2)
        else
            return _value
        end
    end
end

function EquipmentGemController:lazyInitGemLevelCache()
    self.gemLevelCache = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("gem_level")

    for k, v in pairs(xmlData) do
        local key = table.concat({v.type, self:getExpKey(v), v.color, v.level}, "-")
        self.gemLevelCache[key] = v
    end
end

-- 获取等级属性
function EquipmentGemController:getLevelProp(_type, subtype, color, level)
    level = tostring(level)

    if not self.gemLevelCache then
        self:lazyInitGemLevelCache()
    end

    local key = table.concat({_type, subtype, color, level}, "-")
    return self.gemLevelCache[key] or 0
end

-- 宝石加粒子
function EquipmentGemController:addGemIcon(gemInfo, iconNode, nameLabel, levelLabel, noHint, noParticle, touch)
    if gemInfo then
        iconNode:removeAllChildren()
        if noHint then
            if nameLabel then
                local nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(gemInfo.id), "name")
                nameLabel:setString(getLang(nameId))
            end
            local iconPath = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(gemInfo.id), "icon")..".png"
            local iconSpr = CCLoadSprite:call("createSprite", iconPath)
            CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 90, true)
            iconNode:addChild(iconSpr)            
        else
            local itemData = {
                type = RewardTypeConfig.R_EQUIPMENT_GEM,
                value = gemInfo
            }
            if type(touch) == "boolean" then
                LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 94, nameLabel, nil, nil, touch)
            else
                LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 94, nameLabel, nil, nil, true)
            end
            iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
        end

        if nameLabel then
            nameLabel:setColor(self.getEquipNameColor(gemInfo.color))
        end

        --注释掉粒子特效
        -- if gemInfo.particle and not noParticle then
        --     local _count = tonumber(gemInfo.particle_num) or 1
        --     local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
        --     if _count == 1 then
        --         local _plistPath = string.format("%s%s.plist", rootPath, gemInfo.particle)
        --         if cc.FileUtils:getInstance():isFileExist(_plistPath) then
        --             local particle = ParticleController:call("createParticleForLua", _plistPath)
        --             if particle then
        --                 particle:setScale(0.8)
        --                 iconNode:addChild(particle, -1)
        --             end
        --         end
        --     else
        --         for i = 1, _count do
        --             local _plistPath = string.format("%s%s%d.plist", rootPath, gemInfo.particle, i)
        --             if cc.FileUtils:getInstance():isFileExist(_plistPath) then
        --                 local particle = ParticleController:call("createParticleForLua", _plistPath)
        --                 if particle then
        --                     iconNode:addChild(particle, -1)
        --                 end
        --             end
        --         end
        --     end
        -- end

        if levelLabel then
            local _level = tonumber(gemInfo.level) or 1
            levelLabel:setString(string.format("Lv.%d", _level))
        end
    end
end

-- 获取所有宝石
function EquipmentGemController:getAllGems(fliterColor, fliterType, fliterSite)
    if self.Gems then
        local _data = {}
        if fliterSite == nil then
            fliterSite = "all"
        end
        if "all" == fliterColor and "all" == fliterType and "all" == fliterSite then
            _data = self.Gems
        else
            local _colorArray = string.split(fliterColor or "", ";")
            local _colorSize = #_colorArray
            local _typeArray = string.split(fliterType or "", ";")
            local _typeSize = #_typeArray
            local _siteArray = string.split(fliterSite or "", ";")
            for _,v in ipairs(self.Gems or {}) do
                local _color = atoi(v.color) + 1
                local _type = atoi(v.type)
                if ("all" == fliterColor or (_color <= _colorSize and _colorArray[_color] == "1"))
                    and ("all" == fliterType or (_type <= _typeSize and _typeArray[_type] == "1"))
                    and ("all" == fliterSite or self:isContainGem(v, _siteArray))
                then
                    if v.extra then
                        v.extra = nil
                    end
                    v.recommend = false
                    table.insert(_data, v)
                end
            end
        end

        return self:sortAllGems(_data)
    end
end

function EquipmentGemController:sortAllGems(_data)
    table.sort(_data, function(a, b)
        local aPos = atoi(a.pos) > 0
        local bPos = atoi(b.pos) > 0
        if aPos ~= bPos then
            return aPos 
        else
            local aLevel = atoi(a.level)
            local bLevel = atoi(b.level)
            if aLevel ~= bLevel then
                return aLevel > bLevel
            else
                local aColor = atoi(a.color)
                local bColor = atoi(b.color)
                if aColor ~= bColor then
                    return aColor > bColor
                else
                    local aExp = atoi(a.exp)
                    local bExp = atoi(b.exp)
                    if aExp ~= bExp then
                        return aExp > bExp
                    else
                        return atoi(a.id) < atoi(b.id)
                    end
                end
            end
        end
    end)

    for _,v in ipairs(_data or {}) do
        if v.extra then
            v.extra = nil
        end
    end

    return _data
end

function EquipmentGemController:isContainGem(gem, siteArray)
    if gem.sites == nil then
        gem.sites = string.splitNSep(gem.site, ";")
    end

    for i,v in ipairs(siteArray or {}) do
        if v == "1" then
            for _,vv in ipairs(gem.sites or {}) do
                if i - 1 == atoi(vv) then
                    return true
                end
            end
        end
    end
    return false
end

-- 展示装备宝石
function EquipmentGemController:showEquipGem(dict)
    if DynamicResourceController2:call("checkDynamicResource", "EquipmentGem_face") then
        local node = dict:objectForKey("node")
        if node then
            local data = dictToLuaTable(dict:objectForKey("data"))
            local _posX = atoi(data.x)
            local _posY = atoi(data.y)
            local _size = tonumber(data.size) or 10
            local _step = atoi(data.step)
            local _site = data.site
            self:showEquipGemByData(node, {holes=data.holes, gems=data.gems, x=_posX, y=_posY, size=_size, step=_step, site=_site})
        end
    end
end

-- 展示装备宝石
function EquipmentGemController:showEquipGemByData(node, data)
    if data.holes and data.holes ~= "" then
        for i,v in ipairs(string.split(data.holes, ";") or {}) do
            if v ~= "" then
                local _pos = ccp(data.x, data.y - (i - 1) * data.step)
                local _bg = CCLoadSprite:createSprite("bnt_02.png")
                CCCommonUtilsForLua:call('setSpriteMaxSize', _bg, data.size)
                _bg:setPosition(_pos)
                node:addChild(_bg)
            end
        end
    end

    if data.gems and data.gems ~= "" then
        for i,v in ipairs(string.split(data.gems, ";") or {}) do
            local _gemId = nil
            local _gemPos = nil
            local _gemInfo = self:getGemInfoByUuid(v)
            if _gemInfo then
                _gemId = _gemInfo.id
                _gemPos = _gemInfo.pos
            else
                local _list = string.split(v, ",")
                if #_list >= 2 then
                    _gemId = _list[1]
                    _gemPos = _list[2]
                end
            end
            
            if _gemId and _gemPos then
                local _iconName = CCCommonUtilsForLua:call("getIcon", _gemId)
                local _pos = ccp(data.x, data.y - (atoi(_gemPos) - 1) * data.step)
                local _icon = CCLoadSprite:createSprite(_iconName)
                CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, data.size - 5)
                _icon:setPosition(_pos)
                node:addChild(_icon)

                local hint = self:isBetterGemExist(_gemInfo, tonumber(data.site))
                if hint then
                    local redDotPos = ccp(_pos.x + 10, _pos.y + 10)
                    local redDotSprite = CCLoadSprite:call("createSprite", "mail_unread_Icon.png")
                    redDotSprite:setScale(0.35)
                    redDotSprite:setPosition(redDotPos)
                    node:addChild(redDotSprite)
                end
            end
        end
    end
end

function EquipmentGemController:showEquipGemByDataByGemData(node, data)
    if data.holes and data.holes ~= "" then
        for i,v in ipairs(string.split(data.holes, ";") or {}) do
            if v ~= "" then
                local _pos = ccp(data.x, data.y - (i - 1) * data.step)
                local _bg = CCLoadSprite:createSprite("bnt_02.png")
                CCCommonUtilsForLua:call('setSpriteMaxSize', _bg, data.size)
                _bg:setPosition(_pos)
                node:addChild(_bg)
            end
        end
    end

    for i,v in ipairs(data.gems) do
        local _gemId = v.id
        local _gemPos = v.pos
        
        if _gemId and _gemPos then
            local _iconName = CCCommonUtilsForLua:call("getIcon", _gemId)
            local _pos = ccp(data.x, data.y - (atoi(_gemPos) - 1) * data.step)
            local _icon = CCLoadSprite:createSprite(_iconName)
            CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, data.size - 5)
            _icon:setPosition(_pos)
            node:addChild(_icon)
        end
    end
end


-- 推荐宝石map
function EquipmentGemController:refreshRecGemsMap()
    self.RecGemsMap = {}
    for _, gem in ipairs(self.Gems or {}) do
        --未被镶嵌&不是最低品质 进入推荐map
        if atoi(gem.pos) == 0 and atoi(gem.color) > 0 then
            self.RecGemsMap[gem.effect] = self.RecGemsMap[gem.effect] or {}
            table.insert(self.RecGemsMap[gem.effect], gem)
        end
    end
end

-- 是否有更好的宝石
function EquipmentGemController:isBetterGemExist(gemInfo, site)
    if not gemInfo then return false end
    --最大品质不需要推荐
    local gColor = atoi(gemInfo.color)
    if gColor == 5 then return false end

    if self.RecGemsMap and self.RecGemsMap[gemInfo.effect] then
        for _, gem in ipairs(self.RecGemsMap[gemInfo.effect]) do
            for _, value in ipairs(string.split(gem.site or "")) do
                if site == nil or site == atoi(value) then
                    if atoi(gem.color) > gColor then
                        return true
                    end
                end
            end
        end
    end

    return false
end

-- 获得装备宝石属性
function EquipmentGemController:getGemEffect(dict)
    local _gemStr = dict:valueForKey("gems"):getCString()
    if string.len(_gemStr) > 0 then
        dict:setObject(CCString:create(self.k6_maxHoleCount), "maxHole")
        for i,v in ipairs(string.split(_gemStr, ";") or {}) do
            local _info = self:getGemInfoByUuid(v)
            if _info then
                dict:setObject(CCString:create(_info.effect_dialog), string.format("effectLabel%d", i))
                local _effect, _ = self:getGemEffectValue(_info, true)
                dict:setObject(CCString:create(string.format("%s",_effect)), string.format("effectValue%d", i))
                dict:setObject(CCString:create(string.format("%s.png",_info.icon)), string.format("icon%d", i))
            end
        end
    end
end

-- 获得装备宝石属性
function EquipmentGemController:getGemEffectByUuid(gemStr)
    local _data = {}
    if string.len(gemStr) > 0 then
        for i,v in ipairs(string.split(gemStr, ";") or {}) do
            local _info = self:getGemInfoByUuid(v)
            if _info then
                local _effect, _ = self:getGemEffectValue(_info, true)
                table.insert(_data, {dialog=_info.effect_dialog, value=_effect, icon=_info.icon})
            end
        end
    end
    return _data
end

-- 获得消耗宝石兑换的总经验
function EquipmentGemController:getCostExp(gemInfo)
    local _totalExp = 0
    if gemInfo then
        _totalExp = atoi(gemInfo.exp) + atoi(gemInfo.init_exp)
        local _gemLevel = atoi(gemInfo.level) - 1
        if _gemLevel > 0 then
            local _gemProp = CCCommonUtilsForLua:getGroupByKey("gem_level")
            for level = 1, _gemLevel do
                for k,v in pairs(_gemProp or {}) do
                    if gemInfo.type == v.type and gemInfo.expType == v.expType and gemInfo.color == v.color and level == atoi(v.level) then
                        _totalExp = _totalExp + atoi(v.exp)
                        break
                    end
                end
            end
        end
    end
    return _totalExp
end
-------------------------------------------------
-- 打开挖掘界面
function EquipmentGemController:openDigView()
    if CCCommonUtilsForLua:isFunOpenByKey("gem_dig_new") then
        self:openDigNewView()
    else
        self:openDigOldView()
    end
end

function EquipmentGemController:openDigNewView()
    self.DigGems = {}
    self.DropArray = nil
    self.ShowRare = 0
    self.RareId = nil
    self.MallGoods = nil
    self.DataRefine = nil
    local max = CCCommonUtilsForLua:getPropByIdGroup("data_config", "gem_dig_count", "k1")
    max = tonumber(max)
    if not max then
        max = 5
    end
    self.m_excavateData = {
        max = max,
        index = cc.UserDefault:getInstance():getIntegerForKey("gem_excavate_type", 5),
        count = cc.UserDefault:getInstance():getIntegerForKey("gem_excavate_count", 5),
        destory = false
    }
    local view = Drequire("game.equipment.gem.EquipmentGemDigNewView").create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function EquipmentGemController:openDigOldView()
    self.DigGems = {}
    self.DropArray = nil
    self.ShowRare = 0
    self.RareId = nil
    self.MallGoods = nil
    self.DataRefine = nil
    local view = Drequire("game.equipment.gem.EquipmentGemDigView").create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function EquipmentGemController:addExcavateCount(num)
    self.m_excavateData.count = self.m_excavateData.count - num
    if self.m_excavateData.count <= 0 then
        self.m_excavateData.count = self.m_excavateData.count + self.m_excavateData.max
        self.m_excavateData.index =  self.m_excavateData.index - 1
        if self.m_excavateData.index < 1 then
            self.m_excavateData.index = 5
            self.m_excavateData.destory = true
        end
    end
    cc.UserDefault:getInstance():setIntegerForKey("gem_excavate_type", self.m_excavateData.index)
    cc.UserDefault:getInstance():setIntegerForKey("gem_excavate_count", self.m_excavateData.count)
end

-- 处理打开挖掘界面
function EquipmentGemController:ackOpenDig(data)
    if LOG then
        dump(data, 'EquipmentGemController:ackOpenDig', 10)
    end
    self.LeftFreeTimes = data.leftFreeTimes             --剩余的免费挖掘次数
    self.NextRcvTime = ((tonumber(data.nextRcvTime) or 0) / 1000) + 2  --剩余恢复的秒数，若没有该字段，表示免费恢复的挖掘次数已达上限，不传此字段
    self.MaxRcvdTimes = data.maxRcvdTimes               --最大免费恢复次数
    self.LuckyValue = data.luckyValue           --幸运值
    self.MaxLuckyValue = data.maxLuckyValue     --最大幸运值，幸运值从0开始
    self.MaxGemNum = data.maxGemNum      --最大的宝石数
    self.Gems = data.gemArray or {} --宝石列表
    self.RedPoint = data.redPoint   --图鉴红点
    self.ShowRare = data.rare_show  --是否展示最中心那颗宝石
    self.CurTimes = data.curTimes   --当前挖掘次数
    self.NeedTimes = data.needTimes --需要挖掘的次数 也就是进度条上的最大值
    self.NoticeHistoryArray = {}
    if table.isNilOrEmpty(data.noticeHistoryArray) == false then
        for i,v in ipairs(data.noticeHistoryArray or {}) do
            local itemStr = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","gem",v.para[4],"name"))
            local data = {
                name = string.format("[%s]%s", v.para[1], v.para[3]),
                item = string.format("%sx1", itemStr),
                time = atoi(v.para[5]),
                uid = v.para[2]
            }
            table.insert(self.NoticeHistoryArray, data)
        end

        table.sort( self.NoticeHistoryArray, function (a,b)
            return a.time > b.time
        end)
    end

    for i,v in ipairs(self.Gems or {}) do
        self:addXmlData(v)
    end
    -- dump(self.Gems, 'EquipmentGemController:ackOpenDig Gems', 10)
    
    CCSafeNotificationCenter:postNotification("equip.bag.show.des")
    CCSafeNotificationCenter:postNotification("EquipmentGemDigView:refreshView")
    
    self.NoticeArray = {} -- 清空消息，否则会越来越多
    self.curNoticeIdx = 1
    for _,v in ipairs(data.noticeArray or {}) do
        self:addNotice(v)
    end
    if self.NoticeArray and #self.NoticeArray > 0 then
        CCSafeNotificationCenter:postNotification("EquipmentGemDigView:refreshNotice")
    end

    self:refreshRecGemsMap()
end

-- 处理宝石挖掘
function EquipmentGemController:ackDig(data)
    if LOG then
        dump(data, 'EquipmentGemController:ackDig', 10)
    end
    self.DropArray = data.dropArray
    self.DigGems = self.DigGems or {}
    local dropGemInfo = nil
    for i,v in ipairs(self.DropArray or {}) do
        self:addXmlData(v)
        table.insert(self.DigGems, v)
        table.insert(self.Gems, v)
        if i == 1 then
            dropGemInfo = v.id
        else
            dropGemInfo = string.format("%s;%s", dropGemInfo, v.id)
        end
    end

    self:refreshRecGemsMap()

    self.LeftFreeTimes = atoi(data.leftFreeTimes)       --剩余的免费挖掘次数
    self.NextRcvTime = (atoi(data.nextRcvTime) / 1000) + 2 --剩余恢复的秒数，若没有该字段，表示免费恢复的挖掘次数已达上限，不传此字段
    self.IsDestroy = atoi(data.luckyValue) < atoi(self.LuckyValue)
    self.LuckyValue = data.luckyValue           --幸运值
    self.RedPoint = data.redPoint   --图鉴红点
    self.ShowRare = data.rare_show  --是否展示最中心那颗宝石 true展示，false不展示
    self.RareId = data.rareId       --挖到的稀世宝石的id
    self.CurTimes = data.curTimes   --当前挖掘次数
    self.NeedTimes = data.needTimes --需要挖掘的次数 也就是进度条上的最大值
    require("game.controller.LuaAdController").getInstance():setData(data)
    local allRewards = {}
    if not table.isNilOrEmpty(data.rewardArray) then
        for _, v in pairs(data.rewardArray or {}) do
            for _,vv in pairs(v or {}) do
                allRewards[#allRewards + 1] = vv
                table.insert(self.DropArray, vv)
            end
		end
        local rwdArr = luaToArray(allRewards)
        RewardController:call("retReward", rwdArr)
        CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
    end

    -- 更新道具数量
    local dropItemInfo = nil
    if data.itemObj and data.itemObj.itemId then
        local _info = ToolController:call("getToolInfoByIdForLua", tonumber(data.itemObj.itemId))
        if _info then
            _info:call("setCNT", tonumber(data.itemObj.count) or 0)
        end
    end

    if not table.isNilOrEmpty(data.goodsArray) then
        for i, v in ipairs(data.goodsArray) do
            local _info = ToolController:call("getToolInfoByIdForLua", tonumber(v.itemId))
            if _info then
                _info:call("setCNT", tonumber(v.count) or 0)
            end
            table.insert(self.DigGems, v)

            allRewards[#allRewards + 1] = v
            table.insert(self.DropArray, v)
        end
        local rwdArr = luaToArray(allRewards)
        RewardController:call("retReward", rwdArr)
        CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
    end

    CCSafeNotificationCenter:postNotification("EquipmentGemDigView:refreshView")

    if not table.isNilOrEmpty(data.noticeArray) then
        for _,v in ipairs(data.noticeArray or {}) do
            self:addNotice(v)
        end
        if self.NoticeArray and #self.NoticeArray > 0 then
            CCSafeNotificationCenter:postNotification("EquipmentGemDigView:refreshNotice")
        end
    end

    if data.infoDic.isAuto then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(dropGemInfo), "gems")
        if dropItemInfo then
            dict:setObject(CCString:create(dropItemInfo), "items")
        end
        HeroLuckDrawController:openReward( dict, true )
    end
end

-- 添加宝石
function EquipmentGemController:addGem(dict)
    if self.Gems and dict then
        local data = dictToLuaTable(dict)
        self:addXmlData(data)
        table.insert(self.Gems, data)
        self:refreshRecGemsMap()
        CCSafeNotificationCenter:postNotification("EquipmentGemDigView:refreshView")
    end
end

function EquipmentGemController:addGemArray(array)
    if self.Gems and array then
        for _,v in ipairs(arrayToLuaTable(array) or {}) do
            self:addXmlData(v)
            table.insert(self.Gems, v)
        end
        self:refreshRecGemsMap()
        CCSafeNotificationCenter:postNotification("EquipmentGemDigView:refreshView")
    end
end

function EquipmentGemController:addXmlData(data)
    local _dict = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",data.id)
    if _dict then
        local _d = dictToLuaTable(_dict)
        data.type = _d.type
        data.subtype = _d.subtype
        data.color = _d.color
        data.name = _d.name
        data.icon = _d.icon
        data.site = _d.site
        data.init_exp = _d.init_exp
        data.effect = string.split(_d.effect or "", ";")[1]
        data.effect_value = atoi(_d.effect_value)
        data.effect_value_add = atoi(_d.effect_value_add)
        data.effect_dialog = _d.effect_dialog
        data.particle = _d.particle
        data.particle_num = _d.particle_num
        data.max_lv = atoi(_d.max_lv)
        data.rate_display = atoi(_d.rate_display)
        data.refine = _d.refine
        if _d.suit then
            data.suit = _d.suit
        else
            data.suit = "0"
        end

        if not data.pos then
            data.pos = "0"
        end
        
        if CCCommonUtilsForLua:isFunOpenByKey("new_gem_exp") and  _d.expType and _d.expType ~= ""   then
            data.expType = _d.expType 
        else 
            data.expType = _d.subtype 
        end 
       
    end
    
    --统计宝石数量
    self.GemsNums = self.GemsNums or {}
    self.GemsNums[data.id] = self.GemsNums[data.id] or 0
    self.GemsNums[data.id] = self.GemsNums[data.id] +1
end

--根据id返回宝石数量
function EquipmentGemController:getGemsNums(itemid)
    if self.GemsNums and self.GemsNums[itemid] then
        return self.GemsNums[itemid]
    end
    return nil
end

-- 添加公告
function EquipmentGemController:addNotice(data, needInsert)
    local _text = nil
    if data.type == "0" then    -- 稀世宝石出现
        -- 221274=超级喜讯，全服挖掘次数已经突破{0}次，刚刚发现一颗蕴含超强能力的稀世宝石，已经有一大帮人正在赶往矿场！
        _text = getLang("221274", data.longParam1)
    elseif data.type == "1" then    -- 挖掘到稀世宝石
        -- 221275=劲爆消息，经过{0}的不懈努力，终于挖掘到了一颗光彩夺目的稀世宝石。
        _text = getLang("221275", data.strParam1)
    elseif data.type == "2" then    -- 开宝箱
        -- 221276=恭喜{0}运气爆棚，从{1}中开出了{2}，这一定是一个被埋葬千年的传奇宝箱。
        _text = getLang("221276", data.strParam1, CCCommonUtilsForLua:call("getNameById", data.strParam2), CCCommonUtilsForLua:call("getNameById", data.strParam3))
    end
    if _text then
        self.NoticeArray = self.NoticeArray or {}
        if data.type == "0" then
            for _,v in ipairs(self.NoticeArray or {}) do
                if v.type == "0" then
                    v.text = _text
                    return
                end
            end
        end

        if needInsert and CCCommonUtilsForLua:isFunOpenByKey("EquipmentGem_message_new") then
            -- 新消息插队，插入到当前播放消息的下一个
            local index = math.min(self.curNoticeIdx, #self.NoticeArray) + 1
            table.insert(self.NoticeArray, index, {type=data.type, text=_text})
        else
            table.insert(self.NoticeArray, {type=data.type, text=_text})
        end
    end
end
-------------------------------
-- 打开宝石升级界面
function EquipmentGemController:openUpgradeView(data)
    local info = self:getGemInfoByUuid(data.uuid)
    local up_item = CCCommonUtilsForLua:call("getPropByIdGroup","gem", info.id, "up_item")
    if up_item == "" and GlobalDataCtr.checkIsGreenServer() then
        local view = Drequire("game.equipment.gem.EquipmentGemUpgradeView").create(data)
        PopupViewController:addPopupInView(view)
        return
    end
    if CCCommonUtilsForLua:isFunOpenByKey("gem_upgrade_new") then
        local view = Drequire("game.equipment.gem.EquipmentGemUpgradeViewNew"):create(data)
        PopupViewController:addPopupView(view)
    else
        local view = Drequire("game.equipment.gem.EquipmentGemUpgradeView").create(data)
        PopupViewController:addPopupInView(view)
    end
end

-- 宝石镶嵌颗数获得效果UI
function EquipmentGemController:onButtonSuitIfoView(data)

    if  CCCommonUtilsForLua:isFunOpenByKey("new_gem_ui") then 
    end 
    if data.uuid == "" then 
        return 
    end 
    local _info = self:getGemInfoByUuid(data.uuid)
    if not _info then
        return
    end
    local _data = {}
    _data.index = tonumber(_info.suit)
    _data.value = 18

    local tmp = {}
    table.insert(tmp,_data)
    
    local view = Drequire("game.equipment.gem.EquipmentGemBonusView_New"):create(tmp)
    PopupViewController:addPopupView(view)

    -- if CCCommonUtilsForLua:isFunOpenByKey("gem_upgrade_new") then
    --     local view = Drequire("game.equipment.gem.EquipmentGemUpgradeViewNew"):create(data)
    --     PopupViewController:addPopupView(view)
    -- else
    --     local view = Drequire("game.equipment.gem.EquipmentGemUpgradeView").create(data)
    --     PopupViewController:addPopupInView(view)
    -- end
end

-- 处理宝石升级
function EquipmentGemController:ackUpgrade(data)
    if LOG then
        dump(data, 'EquipmentGemController:ackUpgrade', 10)
    end
    for _,v in ipairs(self.Gems or {}) do
        if v.uuid == data.infoDic.gemUuid then
            v.exp = data.exp
            v.level = data.level
            break
        end
    end
    for _,v in pairs(data.infoDic.materialArr or {}) do
        for ii,vv in ipairs(self.Gems or {}) do
            if vv.uuid == v then
                -- Dprint('EquipmentGemController:ackUpgrade b', vv, ii)
                table.remove(self.Gems, ii)
                break
            end
        end
    end

    self:refreshRecGemsMap()
    CCSafeNotificationCenter:postNotification("EquipmentGemUpgradeView:refresh")
end

function EquipmentGemController:ackLock(data)
    if LOG then
        dump(data, 'EquipmentGemController:ackLock', 10)
    end

    local gem = self:getGemInfoByUuid(data.uuid)
    if gem then
        gem.lock = data.lock
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(data.uuid), "uuid")
        dict:setObject(CCInteger:create(data.lock), "lock")
        CCSafeNotificationCenter:postNotification("EquipmentGemCell:refreshLock", dict)
        CCSafeNotificationCenter:postNotification("EquipmentGemRefineCell:refresh", dict)
    end
end

-------------------------------
-- 打开装备详情界面
function EquipmentGemController:openEquipInfoView(data)
    if CCCommonUtilsForLua:isFunOpenByKey("equip_attribute_new") then
        local view = Drequire("game.equipment.gem.EquipmentGemEquipInfoView_v2025"):create(data)
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.equipment.gem.EquipmentGemEquipInfoView"):create(data)
        PopupViewController:addPopupInView(view)    
    end
end

-- 打开镶嵌界面
function EquipmentGemController:openInlayView(data)
    if CCCommonUtilsForLua:isFunOpenByKey("gem_Inlay") then
        local view = Drequire("game.equipment.gem.EquipmentGemInlayNewView").create(data.uuid)
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.equipment.gem.EquipmentGemInlayView").create(data)
        PopupViewController:addPopupInView(view)
    end
end

-- 打开宝石列表界面
function EquipmentGemController:openGemView(data)
    local view = Drequire("game.equipment.gem.EquipmentGemView").create(data)
    PopupViewController:addPopupInView(view)
end

-- 打开更换宝石界面
function EquipmentGemController:openChangeGemView(data)
    local view = Drequire("game.equipment.gem.EquipmentGemChangeView").create(data)
    PopupViewController:addPopupInView(view)
end

-- 处理装备开孔
function EquipmentGemController:ackOpenHole(data)
    if LOG then
        dump(data, 'EquipmentGemController:ackOpenHole', 10)
    end

    if atoi(data.openSuc) > 0 then
        local _einfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", data.infoDic.equipUuid)
        if _einfo == nil then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("221285"))    --221285=打孔失败
            return
        end
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("221284"))    --221284=打孔成功

        local _holes = _einfo:call("getHoles") or ""
        if string.len(_holes) > 0 then
            _holes = _holes .. ";"
        end
        _einfo:call("setHoles", string.format("%s%s", _holes, data.infoDic.pos))
        
        -- 更新道具数量
        if data.itemObj and data.itemObj.itemId then
            local _info = ToolController:call("getToolInfoByIdForLua", tonumber(data.itemObj.itemId))
            if _info then
                _info:call("setCNT", tonumber(data.itemObj.count) or 0)
            end
        end

        CCSafeNotificationCenter:postNotification("EquipmentGemInlayView:refresh")
        CCSafeNotificationCenter:postNotification("EquipmentGemInlayCell:refresh", CCInteger:create(atoi(data.infoDic.pos)))
    else
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("221285"))    --221285=打孔失败
    end
end

function EquipmentGemController:getExpKey(data)
   if CCCommonUtilsForLua:isFunOpenByKey("new_gem_exp") then 
     
    if data.expType and data.expType ~= "" then
        return data.expType
    else
        return data.subtype
    end 
    
   else 
    return data.subtype
   end 

end 
-- 处理装备镶嵌宝石
function EquipmentGemController:ackInlay(data)
    if LOG then
        dump(data, 'EquipmentGemController:ackInlay', 10)
    end
    
    local _einfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", data.infoDic.equipUuid)
	if _einfo == nil then
		return
    end
    
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _power = playerInfo:getProperty("equipPower")

    local _gemArray = string.split(_einfo:call("getGems"), ";")
    -- 将旧宝石恢复
    if data.oldUuid then
        local _gem = self:getGemInfoByUuid(data.oldUuid)
        if _gem then
            _gem.pos = "0"
            _gem.equipUuid = ""
            local _prop = self:getLevelProp(_gem.type, self:getExpKey(_gem), _gem.color, _gem.level)
            if _prop then
                _power = _power - atoi(_prop.power)
            end
        end

        for i = 1, #_gemArray do
            if data.oldUuid == _gemArray[i] then
                _gemArray[i] = data.infoDic.gemUuid
                break
            end
        end
    else
        table.insert(_gemArray, data.infoDic.gemUuid)
    end

    local _gem = self:getGemInfoByUuid(data.infoDic.gemUuid)
    if _gem then
        self:setTakeOffEquip(_gem)
        _gem.pos = data.infoDic.pos
        _gem.equipUuid = data.infoDic.equipUuid
        local _prop = self:getLevelProp(_gem.type,  self:getExpKey(_gem), _gem.color, _gem.level)
        if _prop then
            _power = _power + atoi(_prop.power)
        end
    end

    local _gemStr = ""
    for i,v in ipairs(_gemArray or {}) do
        if v then
            if string.len(_gemStr) == 0 then
                _gemStr = v
            else
                _gemStr = string.format("%s;%s", _gemStr, v)
            end
        end
    end
    Dprint('EquipmentGemController:ackInlay gems', _gemStr)
    _einfo:call("setGems", _gemStr)

    self:refreshRecGemsMap()

    -- 更新总战力值
    playerInfo:setProperty("equipPower", math.max(0, _power))
    UIComponent:call("getInstance"):call("refreshUIComponent")

    if not CCCommonUtilsForLua:isFunOpenByKey("gem_Inlay") then
        PopupViewController:call("goBackPopupView")
    end
    CCSafeNotificationCenter:postNotification("EquipmentGemInlayView:refresh")
end

function EquipmentGemController:setTakeOffEquip(_gem)
end 
function EquipmentGemController:setTakeOffEquip(_gem)
    local old_equip = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", _gem.equipUuid)
    if old_equip then
        local gamArray = string.split(old_equip:call("getGems"), ";")
        local newArray = {}
        for i,v in ipairs(gamArray) do
            if _gem.uuid ~= gamArray[i] then
                table.insert(newArray, v)
            end
        end
        local _gemStr = ""
        for i,v in ipairs(newArray or {}) do
            if v then
                if string.len(_gemStr) == 0 then
                    _gemStr = v
                else
                    _gemStr = string.format("%s;%s", _gemStr, v)
                end
            end
        end
        old_equip:call("setGems", _gemStr)
    end
end

-- 处理装备卸下宝石
function EquipmentGemController:ackTakeOff(data)
    if LOG then
        dump(data, 'EquipmentGemController:ackTakeOff', 10)
    end
    local _einfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", data.infoDic.equipUuid)
	if _einfo == nil then
		return
    end

    -- 更新装备上的宝石
    local _gemStr = ""
    for i,v in ipairs(string.split(_einfo:call("getGems"), ";") or {}) do
        if v ~= data.infoDic.gemUuid then
            if string.len(_gemStr) == 0 then
                _gemStr = v
            else
                _gemStr = string.format("%s;%s", _gemStr, v)
            end
        end
    end
    -- Dprint('EquipmentGemController:ackTakeOff gems', _gemStr)
    _einfo:call("setGems", _gemStr)

    -- 更新本地宝石列表
    local _gem = self:getGemInfoByUuid(data.infoDic.gemUuid)
    if _gem then
        _gem.pos = 0
        _gem.equipUuid = ""

        -- 更新总战力值
        local _prop = self:getLevelProp(_gem.type, self:getExpKey(_gem), _gem.color, _gem.level)
        if _prop then
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local _power = playerInfo:getProperty("equipPower") - atoi(_prop.power)
            playerInfo:setProperty("equipPower", math.max(0, _power))
            UIComponent:call("getInstance"):call("refreshUIComponent")
        end
    end

    self:refreshRecGemsMap()
    CCSafeNotificationCenter:postNotification("EquipmentGemInlayView:refresh")
end

-------------------------------
-- 出现稀有宝石
function EquipmentGemController:onPushRareGemAppear(data)
    if LOG then
        dump(data, 'EquipmentGemController:onPushRareGemAppear', 10)
    end
    
    self:addNotice(data, true)
    CCSafeNotificationCenter:postNotification("EquipmentGemDigView:refreshNotice")
end

-- 稀世宝石消失
function EquipmentGemController:onPushRareGemDisappear(data)
    if LOG then
        dump(data, 'EquipmentGemController:onPushRareGemDisappear', 10)
    end

    for i,v in ipairs(self.NoticeArray or {}) do
        if v.type == "0" then
            table.remove(self.NoticeArray, i)
            break
        end
    end
    CCSafeNotificationCenter:postNotification("EquipmentGemDigView:refreshNotice")
end

------------------------------------------------
-- 宝石图鉴
function EquipmentGemController:ackBook(data)
    self.gemBook = data.book
    if data.group_new then
        self.gemGroupInfo = data.group_new
    end
    if data.quality then
        self.gemQuality = data.quality
    end
    if data.group then
        self.gemGroup = data.group
    end
    if data.red_point then
        self.gemBookRedPoint = data.red_point
    end
    CCSafeNotificationCenter:postNotification("EquipmentGemBuffView2:refreshView")
end

-- 宝石图鉴领奖
function EquipmentGemController:ackBookReward(data)
    if data.reward then
		local allRewards = {}
		for k, v in pairs(data.reward) do
            table.insert(allRewards, v)
		end
		createTableFlyReward(allRewards)
    end

    self.gemGroupInfo[data.infoDic.group_Id] = 2
    CCSafeNotificationCenter:postNotification("EquipmentGemBuffGroupCell:updateBox", CCString:create(data.infoDic.group_Id))
    CCSafeNotificationCenter:postNotification("EquipmentGemBuffView2:refreshRedPoint")
end

function EquipmentGemController:checkGemInBook(gemid)
    if self.gemBook then
        return self.gemBook[gemid] == "1"
    end
    return false
end

function EquipmentGemController:getGemGroupInfo(groupId)
    if table.isNilOrEmpty(self.gemGroupInfo) then
        return -1
    end
    return self.gemGroupInfo[groupId] or -1
end

function EquipmentGemController:getGemBuff()
    return self.gemQuality, self.gemGroup
end

function EquipmentGemController:getQualityRedPoint(quality)
    if table.isNilOrEmpty(self.gemBookRedPoint) then
        return 0
    end

    return atoi(self.gemBookRedPoint[quality])
end

function EquipmentGemController:setQualityRedPoint(quality, value)
    if table.isNilOrEmpty(self.gemBookRedPoint) == false then
        self.gemBookRedPoint[quality] = value
    end
end

function EquipmentGemController:hasQualityRedPoint()
    for k,v in pairs(self.gemBookRedPoint or {}) do
        if atoi(v) > 0 then
            return true
        end
    end

    return false
end

function EquipmentGemController:getDigRateData()
    if self.digRateData == nil then
        self.digRateData = {}
        table.insert(self.digRateData, {title = "221298", isOpen = false, range = {}, data = {}})   --221298=稀世
        table.insert(self.digRateData, {title = "221297", isOpen = false, range = {}, data = {}})   --221297=完美
        table.insert(self.digRateData, {title = "221296", isOpen = false, range = {}, data = {}})   --221296=无瑕
        table.insert(self.digRateData, {title = "221295", isOpen = false, range = {}, data = {}})   --221295=精良
        table.insert(self.digRateData, {title = "221294", isOpen = false, range = {}, data = {}})   --221294=普通
        table.insert(self.digRateData, {title = "221293", isOpen = false, range = {}, data = {}})   --221293=碎裂
        
        local xmlData = CCCommonUtilsForLua:getGroupByKey("gem")
        for _,v in pairs(xmlData or {}) do
            local color = atoi(v.color)
            local rate = string.split(v.rate or "", ";")
            for ii,vv in ipairs(rate) do
                if atoi(vv) > 0 then
                    if nil == self.digRateData[6 - color].data[ii] then
                        self.digRateData[6 - color].data[ii] = {}
                    end
    
                    table.insert(self.digRateData[6 - color].data[ii], {title = v.name, value = vv})
                end
            end
        end
    
        local sum = {0, 0, 0, 0, 0}
        for _,v in ipairs(self.digRateData) do
            for ii,vv in pairs(v.data or {}) do
                for _,vvv in ipairs(vv or {}) do
                    sum[ii] = sum[ii] + vvv.value
                end
            end
        end
        for _,v in ipairs(self.digRateData) do
            for ii,vv in pairs(v.data or {}) do
                for _,vvv in ipairs(vv or {}) do
                    vvv.rateValue = vvv.value / sum[ii] * 100
                    vvv.rate = string.format("%.6f%%", vvv.rateValue)
                end
            end
        end
        for _,v in ipairs(self.digRateData) do
            for ii,vv in pairs(v.data or {}) do
                if nil == v.range[ii] then
                    v.range[ii] = {100, 0}
                end
                for _,vvv in ipairs(vv or {}) do
                    if v.range[ii][1] > vvv.rateValue then
                        v.range[ii][1] = vvv.rateValue
                    end
                    if v.range[ii][2] < vvv.rateValue then
                        v.range[ii][2] = vvv.rateValue
                    end
                end
            end
        end
    end
    return self.digRateData or {}
end

--------------【宝石广告】----------------
function EquipmentGemController:reqAd(videoType)
    utils.requestServer( 'gem.video', {{"videoType", CCInteger:create(videoType)}}, nil, function ( tbl )
        require("game.controller.LuaAdController").getInstance():setData(tbl)
        self.LeftFreeTimes = atoi(tbl.leftFreeTimes)       --剩余的免费挖掘次数
        if tbl.maxRcvdTimes then
            self.MaxRcvdTimes = tbl.maxRcvdTimes           --最大免费恢复次数
        end
        CCSafeNotificationCenter:postNotification("EquipmentGemDigView:refreshView")
    end)
end
--------------【宝石精炼】----------------
local MALL_ID = "124"
function EquipmentGemController:getRefineMaxSelect()
    return tonumber(self.k5_refineMaxSelect) or 50
end

-- 宝石分解
function EquipmentGemController:reqDecompose(uuids)
    utils.requestServer( 'gem.decompose', {{"materialArr", CCString:create(uuids)}}, nil, function ( tbl )
        if tbl and string.isNilOrEmpty(tbl.infoDic.materialArr) == false then
            local gems = string.split(tbl.infoDic.materialArr, ";")
            for _,v in ipairs(gems or {}) do
                for ii,vv in ipairs(self.Gems or {}) do
                    if vv.uuid == v then
                        table.remove(self.Gems, ii)
                        break
                    end
                end
            end
        end
        if tbl.getItems then
            createTableFlyReward(tbl.getItems)
        end

        local dict = CCDictionary:create()
        local items = ""
        for i,v in ipairs(tbl.getItems or {}) do
            if i == 1 then
                items = v.value.itemId
            else
                items = string.join(";", items, v.value.itemId)
            end
        end
        if string.isNilOrEmpty(items) == false then
            dict:setObject(CCString:create(items), "animItems")
        end
        CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:update", dict)
    end)
end

-- 宝石精炼
function EquipmentGemController:reqRefine(gemId, byGemIds)
    self.DataRefine = nil
    utils.requestServer( 'gem.refine', {{"gemId", CCString:create(gemId)}, {"byGemIds", CCString:create(byGemIds)}}, nil, function ( tbl )
        self.DataRefine = tbl
        -- 更新消耗的道具
        if tbl.essenceCost and tbl.essenceCost.itemId and tbl.essenceCost.count then
            local tinfo = ToolController:call("getToolInfoForLua", atoi(tbl.essenceCost.itemId))
            if tinfo then
                tinfo:call("setCNT", atoi(tbl.essenceCost.count))
            end
        end
        -- 获得的宝石
        if tbl.getGem then
            self:addXmlData(tbl.getGem)
            table.insert(self.Gems, tbl.getGem)
            CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:resetFilter")
        end

        if string.isNilOrEmpty(tbl.infoDic.byGemIds) == false then
            for _,v in pairs(string.split(tbl.infoDic.byGemIds, ";") or {}) do
                for ii,vv in ipairs(self.Gems or {}) do
                    if vv.uuid == v then
                        table.remove(self.Gems, ii)
                        break
                    end
                end
            end
        end
        CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:update")
    end)
end

-- 请求粉尘商店数据
function EquipmentGemController:reqMallData()
    utils.requestServer( 'mall.data', {{"mallId", CCString:create(MALL_ID)}}, nil, function ( tbl )
        self.MallGoods = tbl.goodsArray
        self.MallNextCost = tbl.nextCost 
        for _,v in ipairs(self.MallGoods or {}) do
            v.hot = CCCommonUtilsForLua:call("getPropByIdGroup","shopMall_106",v.targetId,"hot")
            v.order = CCCommonUtilsForLua:call("getPropByIdGroup","shopMall_106",v.targetId,"order")
        end
        self:sortMallData()
        CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:update")
    end)
end

-- 请求购买道具
function EquipmentGemController:reqMallBuy(targetId, num)
    utils.requestServer( 'mall.buy', {
        {"mallId", CCString:create(MALL_ID)},
        {"targetId", CCString:create(targetId)},
        {"num", CCInteger:create(num)},
    }, nil, function ( tbl )
        if tbl.currency and tbl.currency.itemId and tbl.currency.count then
            local tinfo = ToolController:call("getToolInfoForLua", atoi(tbl.currency.itemId))
            if tinfo then
                tinfo:call("setCNT", atoi(tbl.currency.count))
            end
        end

        for _,v in ipairs(self.MallGoods or {}) do
            if tbl.infoDic.targetId == v.targetId then
                v.buyCount = tbl.buyCount
                
                if v.itemType == "2" then       -- 装备
                    local equipName = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", v.itemId, "name")
                    local showTip = string.format("%s x%s", getLang(equipName), tbl.infoDic.num)
                    -- 104918=您购买了{0}！
                    CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", v.itemId), "", _lang_1("104918", showTip))

                elseif v.itemType == "3" then   -- 龙技能
                    local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", v.itemId, "name"))
                    CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", v.itemId), "", _lang_1("104918", string.join( ' x ', name, tbl.infoDic.num)))
                
                elseif v.itemType == "4" then   -- 装备宝石
                    if tbl.goodsObj and tbl.goodsObj.gemArr then
                        local gemArr = luaToArray(tbl.goodsObj.gemArr)
                        require("game.equipment.gem.EquipmentGemController").getInstance():addGemArray(gemArr)
                    end
                    local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "gem", v.itemId, "name"))
                    CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", v.itemId), "", _lang_1("104918", string.join( ' x ', name, tbl.infoDic.num)))
                else
                    local info = ToolController:call("getToolInfoByIdForLua", atoi(v.itemId))
                    if info then
                        local showTip = info:call("getName")
                        showTip = showTip .. " x " .. (tbl.goodsObj and (not string.isNilOrEmpty(tbl.goodsObj.addNum)) and tbl.goodsObj.addNum or tbl.infoDic.num)
                        CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", v.itemId), "", _lang_1("104918", showTip))
                    end
                end
                
                CCSafeNotificationCenter:postNotification("EquipmentGemRefineMallCell:refreshProcess")
                break
            end
        end

        CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:update")
    end)
end

-- 请求刷新粉尘商店
function EquipmentGemController:reqMallRefresh()
    utils.requestServer( 'mall.getNewGoods', {{"mallId", CCString:create(MALL_ID)}}, nil, function ( tbl )
        self.MallNextCost = tbl.goldInfo.nextCost

        for _,v in ipairs(tbl.gemRefresh or {}) do
            v.hot = CCCommonUtilsForLua:call("getPropByIdGroup","shopMall_106",v.targetId,"hot")
            v.order = CCCommonUtilsForLua:call("getPropByIdGroup","shopMall_106",v.targetId,"order")
            table.insert(self.MallGoods, v)
        end
        self:sortMallData()
        CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:update")
    end)
end

function EquipmentGemController:sortMallData()
    if table.isNilOrEmpty(self.MallGoods) == false then
        table.sort(self.MallGoods, function(a, b)
            return atoi(a.order) < atoi(b.order) 
        end)
    end
end

function EquipmentGemController:reqUpgradeNew(uuid)
    utils.requestServer('gem.upgradeNew', 
    {{"gemUuid", CCString:create(uuid)}}, nil, function ( tbl, params )
        self:ackUpgrade(tbl)
        CCSafeNotificationCenter:postNotification('equip.bag.show.des')
    end)
end

function EquipmentGemController:getGemSuitList()
    if self.m_gemSuit then
        return self.m_gemSuit
    end
    self.m_gemSuit = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("gem_suit")
    for i, v in pairs(xmlData) do
        local suit = tonumber(v.suit)
        if suit then
            if not self.m_gemSuit[suit] then
                self.m_gemSuit[suit] = {}
            end
            table.insert(self.m_gemSuit[suit], {
                num = tonumber(v.num),
                effect = v.effect
            })
        end
    end
    for i, v in pairs(self.m_gemSuit) do
        table.sort(v, function (a, b)
            return a.num < b.num
        end)
    end
    return self.m_gemSuit
end

function EquipmentGemController:getGemSuitConfig()
    if self.m_gemSuitConfig then
        return self.m_gemSuitConfig
    end
    self.m_gemSuitConfig = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("gem_suit_config")
    for i, v in pairs(xmlData) do
        local suit = tonumber(v.suit)
        self.m_gemSuitConfig[suit] = {
            name = v.name,
            pic = v.pic
        }
    end
    return self.m_gemSuitConfig
end

function EquipmentGemController:getGemSuitUIData(suitData)
    if not suitData then
        return {}
    end
    local data = EquipmentGemController:getGemSuitList()
    local config = EquipmentGemController:getGemSuitConfig()

    local array = {}
    for i, v in ipairs(suitData) do
        local index = 0
        local suit = {}
        if v.index == 0 then
            table.insert(suit, {
                type = 1,
                texture = config[0].pic,
                name = config[0].name,
                num = v.value
            })
            table.insert(suit, {
                type = 4,
                key = "52660709",
                index = index
            })
            table.insert(array, suit)
        else
            local top = {
                type = 1,
                texture = config[v.index].pic,
                name = config[v.index].name,
                num = v.value
            }
            table.insert(suit, top)
            local effect_data = data[v.index]
            for i2, v2 in ipairs(effect_data) do
                local top2 = {
                    type = 2,
                    name = config[v.index].name,
                    num = v2.num,
                    isOn = v2.num <= v.value,
                    index = index
                }
                table.insert(suit, top2)
                index = index + 1
                local tbl = string.split(v2.effect, "|")
                for i3, v3 in ipairs(tbl) do
                    local tbl2 = string.split(v3, ";")
                    local effect = {
                        type = 3,
                        effect = tbl2[1],
                        value = tbl2[2],
                        isOn = v2.num <= v.value,
                        index = index
                    }
                    table.insert(suit, effect)
                    index = index + 1
                end
            end
            table.insert(array, suit)
        end
    end
    return array
end

function EquipmentGemController:getEquipmentGem(uuid, info)
    local _eHole = {}
    local _eGems = {}
    if info then
        _eHole = self:getEquipHoles(info:call("getHoles"))
        _eGems = self:getEquipGems(info:call("getGems"))
    end

    local _data = {}
    local _openHoleItem = self:getOpenHoleItemid()
    local _openHoleRate = self:getOpenHoleRate()
    for i = 1, self:getMaxHole() do
        table.insert(_data, {
            hole = self:getHole(_eHole, i), 
            pos = i, 
            eUuid = uuid,
            itemId = _openHoleItem[i],
            holeRate = _openHoleRate[i],
            gem = _eGems[i],
            site = info:call("getSite"),
        })
    end
    return _data
end

function EquipmentGemController:getHole(list, index)
    if list[index] then
        return 1
    elseif list[index - 1] then
        return 0
    end

    return -1
end

function EquipmentGemController:getEquipmentGemSuit(data)
    local map = {}
    for i,v in pairs(data) do
        for i2, v2 in ipairs(v) do
            local gem = v2.gem
            if gem and gem.suit then
                local suit = tonumber(gem.suit)
                if not map[suit] then
                    map[suit] = 0
                end
                map[suit] = map[suit] + 1
            end
        end
    end
    local gemSuit = {}
    for i, v in pairs(map) do
        table.insert(gemSuit, {index=i, value=v})
    end
    table.sort(gemSuit, function(a, b)
        return a.index > b.index
    end)
    return gemSuit
end

function EquipmentGemController:getEquipmentList(uuid)
    local info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuid)
    local isOn = info:call("getBeOn")
    local heroId = info:call("getHeroId")
    local data = {
        sit = info:call("getSite"),
        equipment = {}
    }
    if heroId and heroId ~= "" then
        for i=0,5 do
            local temp_uuid = EquipmentController:call("FindOnEquipBySite", tonumber(i), tostring(heroId))
            if temp_uuid ~= "" then
                local temp_info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", temp_uuid)
                local temp = {
                    info = temp_info,
                    uuid = temp_uuid
                }
                data.equipment[i+1] = temp
            end
        end
    elseif isOn then
        for i=0,5 do
            local temp_uuid = EquipmentController:call("FindOnEquipBySite", i)
            if temp_uuid ~= "" then
                local temp_info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", temp_uuid)
                local temp = {
                    info = temp_info,
                    uuid = temp_uuid
                }
                data.equipment[i+1] = temp
            end
        end
    else
        local temp_info = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuid)
        local temp = {
            info = temp_info,
            uuid = uuid
        }
        data.equipment[data.sit+1] = temp
    end
    return data
end

function EquipmentGemController:isOnPlayer(uuid)
    for i=0,5 do
        local temp_uuid = EquipmentController:call("FindOnEquipBySite", i)
        if temp_uuid ~= "" and uuid == temp_uuid then
            return true
        end
    end
    return false
end

function EquipmentGemController:getGemSuitDataByHero(heroId)
    local uuid
    for i=0,5 do
        local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(i), tostring(heroId))
        if equipUuid ~= "" then
            uuid = equipUuid
            break
        end
    end
    if not uuid then
        return
    end
    local allGemData = {}
    local data = self:getEquipmentList(uuid)
    for i=1,6 do
        local temp = data.equipment[i]
        if temp then
            local _data = self:getEquipmentGem(temp.uuid, temp.info)
            allGemData[i] = _data
        end
    end
    return self:getEquipmentGemSuit(allGemData)
end

function EquipmentGemController:purge()
    self.Gems = nil
    self.RecGemsMap = nil
    self.DropArray = nil
    self.OpenHoleItemid = nil
    self.OpenHoldRate = nil
    self.gemBook = nil
    self.gemQuality = nil
    self.gemGroup = nil
    self.gemBookRedPoint = nil
    self.MallGoods = nil
    self.DataRefine = nil
end

function EquipmentGemController:setGemInlayNewViewFilterModel(ctrl)
    local data = {
        key = "site",
        getValue = Filter_GetValueType.FromXML,
        compare = Filter_ConditionType.Equal,
        value = {0, 1, 2, 3, 4, 5},
        hide = true,
        tag = 1
    }
    ctrl:addModelByData(data)
end

function EquipmentGemController:setGemRefineNewViewFilterModel(ctrl)
    local data = {
        key = "can_decompose",
        hide = true,
        getValue = Filter_GetValueType.FromXML,
        compare = Filter_ConditionType.Equal,
        value = {0},
    }
    ctrl:addModelByData(data)

    data = {
        key = "pos",
        hide = true,
        getValue = Filter_GetValueType.FromData,
        compare = Filter_ConditionType.Equal,
        value = {0}
    }
    ctrl:addModelByData(data)
end

function EquipmentGemController:openEquipmentGemRefineView(tab)
    if CCCommonUtilsForLua:isFunOpenByKey("gem_decompose_new") then
        local view = Drequire("game.equipment.gem.EquipmentGemRefineNewView"):create()
        PopupViewController:addPopupInView(view)
        if tab then
            view:onOpenTabBtn(tab)
        end
    else
        local view = Drequire("game.equipment.gem.EquipmentGemRefineView"):create()
        PopupViewController:addPopupInView(view)
    end
end

return EquipmentGemController