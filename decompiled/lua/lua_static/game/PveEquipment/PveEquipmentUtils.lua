---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 :  PVE装备工具类  
---------------------------------------------------------------------------------------------
local PveEquipmentUtils = class("PveEquipmentUtils")

---------------------------------------------------------------------------------------------
-- createPveEquipIcon -- 创建pve装备图标函数
---------------------------------------------------------------------------------------------
-- 参数说明：
--      equipId : pve装备的配置id
--      iconSize : 图标的大小
---------------------------------------------------------------------------------------------
function PveEquipmentUtils.createPveEquipIcon( equipId, iconSize ,useTimes)
    equipId = tostring(equipId)
    local iconNode = cc.Node:create()
    local quality = atoi(luaXmlController:getPropByIdGroup('luaxml_pve_equipment', equipId, 'quality'))
    local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", quality))
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
    iconBg:setTag(GOODS_BG_TAG)
    iconNode:addChild(iconBg)

    local iconKuang = luaXmlController:getPropByIdGroup('luaxml_pve_equipment', equipId, 'icon_bg')
    if not string.isNilOrEmpty(iconKuang) then
        iconKuang = iconKuang .. '.png'
        local iconKuangSpr = utils.getSafeSprite(iconKuang, 'icon_headframe_zaobing_global_bronze.png')
        CCCommonUtilsForLua:setSpriteMaxSize(iconKuangSpr, iconSize, true)
        local scale = iconKuangSpr:getScale()
        iconKuangSpr:setScale(scale*1.35)
        iconNode:addChild(iconKuangSpr)
    end

    local iconName = luaXmlController:getPropByIdGroup('luaxml_pve_equipment', equipId, 'icon')
    iconName = iconName .. '.png'
    local iconSpr = utils.getSafeSprite(iconName, 'blankFrame.png')
    CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize - 4, true)
    iconNode:addChild(iconSpr)

    local tagName = luaXmlController:getPropByIdGroup('luaxml_pve_equipment', equipId, 'tag')
    if not string.isNilOrEmpty(tagName) then
        tagName = tagName .. '.png'
        local tagSize = iconSize*0.5
        local offest = iconSize * 0.07
        local tagSpr = utils.getSafeSprite(tagName, 'blankFrame.png')
        CCCommonUtilsForLua:setSpriteMaxSize(tagSpr, tagSize, true)
        iconNode:addChild(tagSpr)
        tagSpr:setPosition(ccp(-(iconSize/2-tagSize/2)-offest,(iconSize/2-tagSize/2)+offest))
    end

    --耐久度
    local durability = luaXmlController:getPropByIdGroup('luaxml_pve_equipment', equipId, 'durability')
    --durability = "10"
    if durability ~= "" then
        durability = tonumber(durability)
        if useTimes then
            durability = math.max(tonumber(durability) - tonumber(useTimes),0)
        end
        local durabilitySize = iconSize*0.5
        local offest = iconSize * 0.07
        local iconDurability = CCLoadSprite:createSprite("PVE_naijiu.png")
        CCCommonUtilsForLua:setSpriteMaxSize(iconDurability, durabilitySize, true)
        iconNode:addChild(iconDurability)
        iconDurability:setPosition(ccp(-(iconSize/2-durabilitySize/2)- offest,-(iconSize/2-durabilitySize/2)-offest))
        local label = cc.Label:createWithSystemFont(durability, "Helvetica", 18, cc.size(0.0, 0))
        iconDurability:addChild(label)
        label:setPosition(cc.p(iconDurability:getContentSize().width/2,iconDurability:getContentSize().height/2))
        label:setColor(durability > 1 and ccc3(255,255,255) or ccc3(255,0,0))
        label:setString(durability)
    end
    return iconNode
end
return PveEquipmentUtils