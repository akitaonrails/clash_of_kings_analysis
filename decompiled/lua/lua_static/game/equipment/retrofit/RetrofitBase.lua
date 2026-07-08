-- @Author: yanwei
-- @Date: 2022-01-07 18:14:06
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-07 18:14:06
-- 装备特殊改造工具类

local RetrofitBase = class('RetrofitBase')

function RetrofitBase:createEquipIcon(params)
    --[[
        parent 父节点
        uuid equipId or uuid
        widh 宽度
        haveBg 是否有bg
    ]]
    local parent = params.parent
    local uuid = params.uuid
    local width = params.width or 90
    local haveBg = params.haveBg or false
    if not parent then
        parent = cc.Node:create()
    end
    parent:removeAllChildren()
    local _eInfo = EquipmentController:call("getMyEquipInfoByUuid", uuid)
    if (not _eInfo) then
        uuid = tonumber(uuid)
        _eInfo = EquipmentController:call('getEquipInfoById', uuid)
    end
    if not _eInfo then
        return
    end
    if haveBg then
        -- 背景颜色图
        local _eColor = _eInfo:call("getColor")
        local _bgPath = CCCommonUtilsForLua:call("getToolBgByColor", _eColor)
        local _iconBg = CCLoadSprite:createSprite(_bgPath)
        CCCommonUtilsForLua:setSpriteMaxSize(_iconBg, width, true)	
        parent:addChild(_iconBg)
    end
     -- 装备图标
     local _iconPath = CCCommonUtilsForLua:call("getIcon", tostring(_eInfo:call("getEquipId")))
     local _icon = CCLoadSprite:createSprite(_iconPath, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
     CCCommonUtilsForLua:setSpriteMaxSize(_icon, width, true)
     parent:addChild(_icon)
     return parent
end

function RetrofitBase:setStrengthByUuid(lbl, eUuid)
    local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", eUuid)
    if not equipInfo then
        return
    end
    local equipColor = equipInfo:call('getColor')
    local color = EquipmentController:getEquipShowColor(equipColor)
    local strength = equipInfo:call('getStrengthLevel')
    self:setStrength(lbl, strength, color)
end
function RetrofitBase:setStrength(lbl, strength, color)
    -- 强化等级 +10
    lbl:setString('+'..strength)
    lbl:setColor(color)
end

function RetrofitBase:setNameAndStrengthAndLvByUuid(lbl, eUuid)
    local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", eUuid)
    if not equipInfo then
        return
    end
    local equipColor = equipInfo:call('getColor')
    local color = EquipmentController:getEquipShowColor(equipColor)
    local strength = equipInfo:call('getStrengthLevel')
    local name = getLang(equipInfo:call('getName'))
    local level = equipInfo:call('getLevel')
    self:setNameAndStrengthAndLv(lbl, name, strength, level, color)
end

function RetrofitBase:setNameAndStrengthAndLv(lbl, name, strength, lv, color)
    -- 圣天使权杖+2 Lv30
    lbl:setString(table.concat({name, '+', strength, '  Lv', lv}, ''))
    lbl:setColor(color)
end

return RetrofitBase
