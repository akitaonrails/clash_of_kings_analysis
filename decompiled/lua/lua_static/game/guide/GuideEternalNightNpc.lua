--[[ 
    引导：永夜城前置龙
    @author: Awen
    @date: 2021-06-07
 ]]

local GuideEternalNightNpc = class('GuideEternalNightNpc',function() return cc.Layer:create() end)

function GuideEternalNightNpc:ctor(dataMap)  
    local name = CCCommonUtilsForLua:call("getPropByIdGroup","worldboss",dataMap.lenId,"name")
    local json = CCCommonUtilsForLua:call("getPropByIdGroup","worldboss",dataMap.lenId,"monster")
    local atlas = CCCommonUtilsForLua:call("getPropByIdGroup","worldboss",dataMap.lenId,"atlas")

    local node = cc.Node:create()
    node:setPositionY(-50)
    self:addChild(node)
    local dpath = cc.FileUtils:getInstance():getWritablePath()
    json = string.format("%sdresource/%s.json", dpath, json)
    atlas = string.format("%sdresource/%s.atlas", dpath, atlas)
  
    if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
        local animationObj = IFSkeletonAnimation:call('create', json, atlas)
        if animationObj then
            animationObj:setScale(1.2)
            animationObj:setAnimation(0, "dj", true)
            node:addChild(animationObj)
        end

        -- 名字
        local y = 80
        local nameSpr = CCLoadSprite:createSprite("name_bg.png")
        nameSpr:setPositionY(y)
        node:addChild(nameSpr)

        local nameLabel = cc.Label:create()
        nameLabel:setSystemFontSize(20)
        nameLabel:setColor(cc.c3b(255, 255, 255))
        nameLabel:setString(getLang(name))
        nameLabel:setPositionY(y)
        node:addChild(nameLabel)

        -- 血条
        y = 40
        local hpBg = CCLoadSprite:createSprite("hp_bg_icon.png")
        hpBg:setPositionY(y)
        node:addChild(hpBg)

        local hpProcess = CCLoadSprite:createSprite("hp_icon.png")
        hpProcess:setAnchorPoint(ccp(0, 0.5))
        hpProcess:setPosition(ccp(-114, y))
        local curHp = atoi(dataMap.curHp)
        local maxHp = math.max(1, atoi(dataMap.maxHp))
        local processHp = curHp / maxHp
        processHp = math.max(0, processHp)
        hpProcess:setScaleX(processHp)
        node:addChild(hpProcess)

        local hpLabel = cc.Label:create()
        hpLabel:setSystemFontSize(20)
        hpLabel:setColor(cc.c3b(255, 255, 255))
        hpLabel:setString(string.format("%.1f%%", processHp * 100))
        hpLabel:setPositionY(y)
        node:addChild(hpLabel)
    end
end

function addGuideEternalNightNpc(index, luaType)
    local world = WorldMapView:call('instance')
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call('getCityInfoByIndex', index)
    if nil == cityInfo then
        return nil
    end

    local dataMap = cityInfo:call('getLuaMap')
    if dataMap == nil then
        return nil
    end

    if cityInfo:getProperty('luaType') ~= luaType then
        return nil
    end

    local pos = cityInfo:call('GetPositionInMap')
    local ret = CCArray:create()
    local under = GuideEternalNightNpc.new(dataMap)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call('getCityBatchNode'):addChild(under, index)

    return ret
end

function clickEternalNightNpc(index)
    WorldController:call("openMarchDeploy", index, 0, 0, MarchMethodType.ANNUA_SEVEN_NAP_MARCH)
end

return GuideEternalNightNpc
