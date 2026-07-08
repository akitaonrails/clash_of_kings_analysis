-- @Author: yanwei
-- @Date: 2022-08-08 17:42:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-08-08 17:42:08
-- 世界地图道具矿
local ResourceItemUnders = class('ResourceItemUnders', cc.Node)

function ResourceItemUnders:ctor(cityIndex)
    -- 创建道具矿
    CCLoadSprite:call("loadDynamicResourceByName", "WorldGift_face")
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    local dataMap = cityInfo:call("getLuaMap") or {}
    local configId = dataMap.configId
    local resourceCfg = CCCommonUtilsForLua:getPropDictByIdGroup('field_resource', configId)

    local pic = resourceCfg.pic..'.png'
    local spr = CCLoadSprite:call("createSprite",pic)
    if spr then
        self:addChild(spr)
    end
end

function AddResourceItemUnders(cityIndex)
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    if nil == cityInfo then
        return nil
    end
    local titleType = WorldCityType.WORLD_RESOURCE_ITEM
    if cityInfo:getProperty("luaType") ~= titleType then 
        dump(cityInfo:getProperty("luaType"),"AddResourceItemUnders is ")
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = ResourceItemUnders:create(cityIndex)
    under:setTag(cityIndex)

    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, cityIndex)

    --[[
     -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBgPic = "name_bg.png" 
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, -50))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)
        
        local nameStr = CCCommonUtilsForLua:getPropByIdGroup('field_gift', configId, 'name')
        if string.isNilOrEmpty(nameStr) then
            nameStr = getLang("112149")
        end
        local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, cityIndex)
        nameLabel:setPosition(pos.x, pos.y - 50)
        ret:addObject(nameLabel)
    end 
    ]]
    return ret
end