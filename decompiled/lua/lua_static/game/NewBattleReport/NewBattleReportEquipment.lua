local NewBattleReportEquipment = class("NewBattleReportEquipment", function() return CCNode:create() end)

function NewBattleReportEquipment:create(equipData, callback, setParams)
    local view = NewBattleReportEquipment.new()
    Drequire("game.NewBattleReport.NewBattleReportEquipment_ui"):create(view)
    if view:initView(equipData, callback, setParams) then
        return view
    end
end

function NewBattleReportEquipment:initView(equipData, callback, setParams)
    if not equipData then
        return true
    end
    self.m_controller = require("game.equipment.gem.EquipmentGemController").getInstance()
    self.m_equipData = equipData
    self.m_callback = callback
    local itemId = atoi(equipData.itemId)
    local _info = EquipmentController:call("getInstance"):call("getEquipInfoById", itemId)
    if not _info then
        return true
    end
    local strength_level = atoi(equipData.strength_level)
    local _size = 90
    local _eColor = _info:call("getColor")
    local _eSite = _info:call("getSite")
    local _bgPath = CCCommonUtilsForLua:call("getToolBgByColor", _eColor)
    local _iconBg = CCLoadSprite:createSprite(_bgPath)
    CCCommonUtilsForLua:setSpriteMaxSize(_iconBg, _size, true)	
    self.ui.m_equipNode:addChild(_iconBg)

    local _eStrengthLv = 0
    if _eSite ~= 6 and strength_level then
        -- 强化特效
        if CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
            _eStrengthLv = strength_level
            if _info:call("getCanStrength") and _eColor >= 2 and _eStrengthLv >= 7 then
                local Particle = {
                    [2] = {"zblan_1","zblan_2","zblan_lizi"},
                    [3] = {"zbzi_1","zbzi_2","zbzi_lizi"},
                    [4] = {"zbcheng_1","zbcheng_2","zbcheng_lizi"},
                    [5] = {"zbjin_1","zbjin_2","zbjin_lizi"},
                }
                
                local _rootPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/skinparticle/"
                local _eParticle = {}
                if _eStrengthLv < 10 then
                    table.insert(_eParticle, string.format("%s%s.plist", _rootPath, Particle[_eColor][1]))
                else
                    table.insert(_eParticle, string.format("%s%s.plist", _rootPath, Particle[_eColor][2]))
                    table.insert(_eParticle, string.format("%s%s.plist", _rootPath, Particle[_eColor][3]))
                end

                for _,v in ipairs(_eParticle or {}) do
                    if cc.FileUtils:getInstance():isFileExist(v) then
                        local _particle = ParticleController:call("createParticleForLua", v)
                        self.ui.m_equipNode:addChild(_particle)
                    end
                end
            end
            
        end

    end

    -- 装备图标
    local _iconPath = CCCommonUtilsForLua:call("getIcon", tostring(_info:call("getEquipId")))
    local _icon = CCLoadSprite:createSprite(_iconPath, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    CCCommonUtilsForLua:setSpriteMaxSize(_icon, _size, true)	
    self.ui.m_equipNode:addChild(_icon)

     -- 图标边框
    if true then
        local _iconBoard = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
        CCCommonUtilsForLua:setSpriteMaxSize(_iconBoard, _size, true)	
        self.ui.m_equipNode:addChild(_iconBoard)
    end

    if _eSite ~= 6 then
        -- 强化等级
        if _eStrengthLv > 0 then
            local _strLvPicName = string.format("equipment_strength_%d.png", _eStrengthLv)
            if CCLoadSprite:call("getSF", _strLvPicName) then
                local _spr = CCLoadSprite:createSprite(_strLvPicName)
                local _gemPosX = _size / 2 - 10
                local _gemPosY = _size / 2
                _spr:setPosition(-_gemPosX, _gemPosY)
                self.ui.m_equipNode:addChild(_spr)
            end
        end

        -- 装备宝石
        if CCCommonUtilsForLua:isFunOpenByKey("gem") then
            CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
            local _posX = _size / 2 - 15
            local _posY = _size / 3
            local _size = _posY + 10
            local _step = _posY - 3

            local holes = equipData.holes or _info:call("getHoles")
            local gems = equipData.gemArray or {}
            local _data = { holes = holes, gems = gems, x=_posX, y=_posY, size=_size, step=_step, site=_eSite }
            require("game.equipment.gem.EquipmentGemController").getInstance():showEquipGemByDataByGemData(self.ui.m_equipNode, _data)
        end
    end

    -- 套装特效
    if equipData.suit_id then
        if CCCommonUtilsForLua:call("isFunOpenByKey", "suit") and _info:call("isSuitEquip") then
            local suitPar = "LordSuitO_"
            if _info:call("getColor") == 5 then
                suitPar = "LordSuitY_"
            end

            for j=0,2 do
                local particle = ParticleController:call("createParticle", suitPar..tostring(j))
                particle:setScale(1.2)
                self.ui.m_equipNode:addChild(particle, -1)
            end
        end
    end

    -- -- 套装宝石
    if _eSite ~= 6 and  equipData.suit_id then
        local tempData = {
            x = 0,
            y = -71,
            scale = 0.8,
            -- dir = 1,
            -- layout = 'top',
            suit_id = equipData.suit_id
        }
        self:createSuitStone(self.ui.m_equipNode, tempData)
    end

    -- 名称
    if _eStrengthLv > 0 then
        self.m_nameStr = string.format("%s+%d", getLang(_info:call("getName")), _eStrengthLv)
    else
        self.m_nameStr = getLang(_info:call("getName"))
    end

    -- 等级
    self.m_lvStr = string.format("Lv.%d", _info:call("getLevel"))

    if not setParams then
        return true
    end

    equipData.uuid = "asdadasdadad"
    local addInfo = MyEquipmentInfo:call("create", luaToDict(equipData))

    -- 属性
    local isCanStrength = _info:call('getCanStrength') and isFunOpenByKey("equipment_strengthen")

    local diags = addInfo:getProperty('showDias')
	local extraCount = addInfo:getProperty("extraCount")

    local effectMap = {}
    for i, diag in ipairs(diags) do
        local strengthLevel = 0
        if(isCanStrength) then
            strengthLevel = addInfo:call('getStrengthLevel') 
        end
        local tmpInfo = addInfo:call('getBuffStr', i, strengthLevel);
        local data = {name = getLang(diag), value = tmpInfo}
        if i > extraCount and extraCount > 0 then
            data.color = cc.c3b(66, 156, 224)
        end
        table.insert(effectMap, data)
    end

    if CCCommonUtilsForLua:isFunOpenByKey("gem") then
        local eHole = {}
        local eGems = {}
        eHole = self.m_controller:getEquipHoles(equipData.holes or _info:call("getHoles"))
        eGems = equipData.gemArray or {}
    
        for i = 1, 3 do
            if eHole[i] and eGems[i] then
                local effectStr, _ = self.m_controller:getGemEffectValue(eGems[i], true)
                local effect_dialog = CCCommonUtilsForLua:call("getPropByIdGroup","gem",eGems[i].id,"effect_dialog")
                local icon = CCCommonUtilsForLua:call("getPropByIdGroup","gem",eGems[i].id,"icon")
                table.insert(effectMap, {name = getLang(effect_dialog), value = effectStr, gemIcon = icon})
            end
        end
    end
    -- retrofit
    local retrofitCtr = EquipRetrofitController:getInstance()
    local open = retrofitCtr:isOpenRetrofit()
    open = open and addInfo:call('getRetrofit')
    if open then
        local retrofitModel = retrofitCtr:getRetrofitModel()
        local attributes = retrofitModel:getRetrofitAttributes(addInfo:call('getRetrofitAttrStr'), itemId)

        local tmp  =  {}
        if CCCommonUtilsForLua:isFunOpenByKey("equip_attribute_new") then 
            for i,v in ipairs(attributes) do
                if not tmp[v.id] then 
                    tmp[v.id] = {}
                end 
                table.insert(tmp[v.id], v)
                
            end
            
            for index, value in pairs(tmp) do
                local i =  0 
                for value ,v in ipairs(value) do

                if v.effectId ~= '0' then
                    i = i + 1 
                    local name = nil  
                    if i == 1 then 
                            local str = 'Lv'..v.lv
                        
                            if v.lv >= 10 and v.lv < 100 then
                            str = str .."  "
                            elseif v.lv >= 100 then
                            str = str .."  "
                            else 
                                str = str .." "
                            end
                            name = table.concat({str, getLang(v.effectCfg.desc)}, ' ')
                    else 
                            local str = "        "
                            if v.lv >= 10 and v.lv < 100 then
                            str = str .."   "
                            elseif v.lv >= 100 then
                            str = str .."     "
                            end
                            name = table.concat({str,getLang(v.effectCfg.desc)}, '')
                    end 
                    
                    local value = DataController.LuaEffectController:getEffectFormatStr(v.effectCfg.effect, v.value)
                    local data = {name = name, value = value, }
                    table.insert(effectMap, data)
                end
                end 
                -- body
            end
        else
            for i,v in ipairs(attributes) do
                if v.effectId ~= '0' then
                    local    name = table.concat({'Lv', v.lv, getLang(v.effectCfg.desc)}, '')
                    local value = DataController.LuaEffectController:getEffectFormatStr(v.effectCfg.effect, v.value)
                    local data = {name = name, value = value, }
                    table.insert(effectMap, data)
                end
            end
        end 
    end
    self.m_effectMap = effectMap

    return true
end

-- 套装宝石
function NewBattleReportEquipment:createSuitStone(parent, data)
    -- eUuid装备uuid  x,y坐标 scale缩放 dir方向 0横向1竖向 layout布局(left左right右top上botton下center中间)
    local x = tonumber(data.x or 0)
    local y = tonumber(data.y or 0)
    local scale = tonumber(data.scale or 1)
    local dir = tonumber(data.dir or 0) --0horizon 1vertical
    local layout = data.layout or 'center'

    local suitId = data.suit_id and string.split(data.suit_id, '|') or {}
    local root = cc.Node:create()
    parent:addChild(root)
    root:setPosition(cc.p(x, y))
    root:setScale(scale)
    local stones = {}
    for i,v in ipairs(suitId) do
        local suitInfo = EquipmentController:call('getSuitInfoById', tonumber(v))
        if suitInfo then
            local suitIcon = suitInfo:call('getSuitIcon')
            local n1 = self:createSuitIcon(suitIcon..'.png')
            table.insert(stones, n1)
        end
    end

    -- 适配
    local dir_pos = cc.p(1,0)
    if dir == 1 then
        dir_pos = cc.p(0, 1)
    end
    local start = 0
    local cell_width = 50
    local width = #stones*cell_width
    start = -width/2+cell_width/2
    local start_pos = ccp(0, 0)
    if layout == 'center' then
        start_pos = cc.p(dir_pos.x*start, dir_pos.y*start)
    end
    if layout == 'right' then
        dir_pos.x = -dir_pos.x
        start_pos.x = -start_pos.x
    end
    if layout == 'top' then
        dir_pos.y = -dir_pos.y
        start_pos.y = -start_pos.y
    end
    if layout == 'bottom' or layout == 'right' then
        table.reverse(stones)
    end
    for i,v in ipairs(stones) do
        v:setPositionX(start_pos.x+dir_pos.x*cell_width*(i-1))
        v:setPositionY(start_pos.y+dir_pos.y*cell_width*(i-1))
        root:addChild(v)
    end
end

function NewBattleReportEquipment:createSuitIcon(icon)
    -- 创建套装图标
    local root = cc.Node:create()
    if icon then
        local spr = CCLoadSprite:createSprite(icon)
        spr:setScale(0.5)
        root:addChild(spr)
    else
        local spr = CCLoadSprite:createSprite('Lord_icon_box.png')
        spr:setScale(0.4)
        root:addChild(spr)
        spr = CCLoadSprite:createSprite('jiahao.png')
        spr:setPositionX(-2)
        root:addChild(spr)
    end
    return root
end

function NewBattleReportEquipment:onClickEquipment()
    if self.m_callback then
        self.m_callback(self.m_equipData)
    end
end

return NewBattleReportEquipment