--[[ 
    装备图标
    Awen    2019.11.19
 ]]
local EquipmentIcon = class("EquipmentIcon")

function EquipmentIcon:create(dict)
    local view = EquipmentIcon.new()
    view:initView(dict:objectForKey("node"), dictToLuaTable(dict:objectForKey("data")))
    return view
end

function EquipmentIcon:createByNodeAndData(node, data)
    local view = EquipmentIcon.new()
    view:initView(node, data)
    return view
end

function EquipmentIcon:initView(node, data)
    if node then
        -- dump(data, 'EquipmentIcon:initView', 10)
        CCLoadSprite:call("loadDynamicResourceByName", "equipment")

        local _eInfo = EquipmentController:call("getMyEquipInfoByUuid", data.eUuid)
        if (not _eInfo) then 
            return
        end
        
        -- 背景颜色图
        local _size = tonumber(data.size) or 90
        local _eColor = _eInfo:call("getColor")
        local _eSite = _eInfo:call("getSite")
        local _bgPath = CCCommonUtilsForLua:call("getToolBgByColor", _eColor)
        local _iconBg = CCLoadSprite:createSprite(_bgPath)
        CCCommonUtilsForLua:setSpriteMaxSize(_iconBg, _size, true)	
        node:addChild(_iconBg)

        local _eStrengthLv = 0
        if _eSite ~= 6 then
            -- 强化特效
            if CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
                _eStrengthLv = _eInfo:call("getStrengthLevel")
                if _eInfo:call("getCanStrength") and _eColor >= 2 and _eStrengthLv >= 7 then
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
                            node:addChild(_particle)
                        end
                    end
                end
                
            end

        end

        -- 装备图标
        local _iconPath = CCCommonUtilsForLua:call("getIcon", tostring(_eInfo:call("getEquipId")))
        local _icon = CCLoadSprite:createSprite(_iconPath, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        CCCommonUtilsForLua:setSpriteMaxSize(_icon, _size, true)	
        node:addChild(_icon)

        -- 图标边框
        if data.board then
            local _iconBoard = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
            CCCommonUtilsForLua:setSpriteMaxSize(_iconBoard, _size, true)	
            node:addChild(_iconBoard)
        end

        if _eSite ~= 6 then
            -- 强化等级
            if _eStrengthLv > 0 and atoi(data.noStrengthLv) == 0 then
                local _strLvPicName = string.format("equipment_strength_%d.png", _eStrengthLv)
                if CCLoadSprite:call("getSF", _strLvPicName) then
                    local _spr = CCLoadSprite:createSprite(_strLvPicName)
                    local _gemPosX = _size / 2 - 10
                    local _gemPosY = _size / 2
                    _spr:setPosition(-_gemPosX, _gemPosY)
                    node:addChild(_spr)
                end
            end

            -- 装备宝石
            if CCCommonUtilsForLua:isFunOpenByKey("gem") then
                CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
                local _posX = _size / 2 - 15
                local _posY = _size / 3
                local _size = _posY + 10
                local _step = _posY - 3

                local holes = data.holes or _eInfo:call("getHoles")
                local gems = data.gems or _eInfo:call("getGems")
                local _data = { holes = holes, gems = gems, x=_posX, y=_posY, size=_size, step=_step, site=_eSite }
                require("game.equipment.gem.EquipmentGemController").getInstance():showEquipGemByData(node, _data)
            end
        end

        -- 名称
        if data.labelName then
            if _eStrengthLv > 0 then
                data.labelName:setString(string.format("%s+%d", getLang(_eInfo:call("getName")), _eStrengthLv))
            else
                data.labelName:setString(getLang(_eInfo:call("getName")))
            end
        end

        -- 等级
        if data.labelLevel then
            data.labelLevel:setString(string.format("Lv.%d", _eInfo:call("getLevel")))
        end

        -- 套装特效
        if data.suit then
            if CCCommonUtilsForLua:call("isFunOpenByKey", "suit") and _eInfo:call("isSuitEquip") then
                local suitPar = "LordSuitO_"
                if _eInfo:call("getColor") == 5 then
                    suitPar = "LordSuitY_"
                end

                for j=0,2 do
                    local particle = ParticleController:call("createParticle", suitPar..tostring(j))
                    particle:setScale(1.2)
                    node:addChild(particle, -1)
                end
            end
        end
        -- 套装宝石
        if _eSite ~= 6 and  data.suitStone then
            local suitStone = data.suitStone
            suitStone.eUuid = data.eUuid
            self:createSuitStone(node, suitStone)
        end
    end
    return true
end

-- 套装宝石
function EquipmentIcon:createSuitStone(parent, data)
    -- eUuid装备uuid  x,y坐标 scale缩放 dir方向 0横向1竖向 layout布局(left左right右top上botton下center中间)
    local eUuid = data.eUuid
    local x = tonumber(data.x or 0)
    local y = tonumber(data.y or 0)
    local scale = tonumber(data.scale or 1)
    local dir = tonumber(data.dir or 0) --0horizon 1vertical
    local layout = data.layout or 'center'
    local haveEquip = true
    local _eInfo = EquipmentController:call("getMyEquipInfoByUuid", eUuid)
    if (not _eInfo) then
        haveEquip = false
        local equipId = data.equipId
        _eInfo = EquipmentController:call('getEquipInfoById', equipId)
    end
    if (not _eInfo) then
        return
    end
    if not _eInfo:call('isSuitEquip') then
        return
    end
    local suitId = {_eInfo:call("getSuitId")}
    if haveEquip then
        suitId = _eInfo:call('getSuitIdsStr')
        suitId = string.split(suitId, '|')
    end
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

function EquipmentIcon:createSuitIcon(icon)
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

return EquipmentIcon