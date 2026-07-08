-- @Author: yanwei
-- @Date: 2022-08-05 16:49:00
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-08-05 16:49:00
-- 地图礼物 形象
local TutorialBossTreasureUnders = class("TutorialBossTreasureUnders", cc.Layer)
local Utils = Drequire('game.formationTrain.utils.Utils')

function TutorialBossTreasureUnders:ctor(cityInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "WorldGift_face")
    local dataMap = cityInfo:call("getLuaMap") or {}
    local node = cc.Node:create()
    self:addChild(node)
    local configId = dataMap.configId
    local giftCfg = CCCommonUtilsForLua:getPropDictByIdGroup('field_gift', configId)
    local atlasname = giftCfg.atlasname
    if not string.isNilOrEmpty(atlasname) then
        --spine
        local skinname = giftCfg.skinname
        local actname = 'dj'
        -- if not DynamicResourceController2:call("checkDynamicResource", smallpackname) then
        --     DynamicResourceController2:call("bringFront", smallpackname)
        --     -- 默认形象
        -- end
        local spine = Utils.createSpine( skinname,actname,atlasname )
        if spine then
            node:addChild(spine)
        else
            skinname = "Spine/World/rm.json";
            atlasname = "World/World_3.atlas";
            spine = IFSkeletonAnimation:call("create", skinname, atlasname)
            if spine then
                spine:setToSetupPose()
                spine:setAnimation(0, "dj", true)
                node:addChild(spine)
            end
        end
    else
        -- pic
        local pic = giftCfg.pic..'.png'
        local spr = CCLoadSprite:call("createSprite",pic)
        if spr then
            node:addChild(spr)
        end
    end
end

function AddWorldGiftUnders( index)
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    local titleType = WorldCityType.WORLD_GIFT
    if cityInfo:getProperty("luaType") ~= titleType then 
        dump(cityInfo:getProperty("luaType"),"AddWorldGiftUnders is ")     
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")  
    local ret = CCArray:create()
    local under = TutorialBossTreasureUnders:create(cityInfo)
    under:setTag(index)

    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    local dataMap = cityInfo:call("getLuaMap") or {}
    local configId = dataMap.configId
    if string.isNilOrEmpty(configId) then
        return
    end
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
        else
            nameStr = getLang(nameStr)
        end
        local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 50)
        ret:addObject(nameLabel)
    end 
    return ret
end

return TutorialBossTreasureUnders