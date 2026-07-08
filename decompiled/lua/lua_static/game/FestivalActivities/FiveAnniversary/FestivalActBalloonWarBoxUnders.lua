local FestivalActBalloonWarBoxUnders = class('FestivalActBalloonWarBoxUnders',function() return cc.Layer:create() end)

function FestivalActBalloonWarBoxUnders:ctor(cityInfo)  
    local dataMap = cityInfo:call('getLuaMap')
    if dataMap == nil then      
        return nil
    end

    local node = cc.Node:create()
    self:addChild(node)

    local perc = tonumber(dataMap.perc)
    --local perc = 85
    --local para2= "sk_nangua.atlas|nangua.json|0,0|stage5;stage4;stage3;stage2;stage1;stage0|0.7"
    CCLoadSprite:call("loadDynamicResourceByName", "balloonWar_face")
    local para2 = CCCommonUtilsForLua:call('getPropByIdGroup', 'activity_panel', '57427', 'para2')
    local animationStr = string.split(para2, '|')

    if #animationStr >= 5 then
        local dpath = CCFileUtils:sharedFileUtils():getWritablePath() .. 'dresource/'
        local json = dpath .. animationStr[2]
        local atlas = dpath .. animationStr[1]

        local posStr = string.split(animationStr[3], ',')
        local pos = cc.p(0, 0)
        if #posStr > 1 then
            pos = cc.p(posStr[1], posStr[2])
        end

        if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then
            local animationObj = IFSkeletonAnimation:call('create', json, atlas)
            if animationObj then
                local animation = ''
                --确定状态
                --local para1 = "100;80;60;40;20;0"
                local para1 = CCCommonUtilsForLua:call('getPropByIdGroup', 'activity_panel', '57427', 'para1')
                local stage = string.split(para1, ';')
                ---从大到小排序
                local aniName = string.split(animationStr[4], ';')
                if #stage > 0 and #aniName == #stage then
                    table.sort(
                        stage,
                        function(a, b)
                            return tonumber(a) > tonumber(b)
                        end
                    )

                    for i = 1, #stage do
                        if perc >= tonumber(stage[i]) then
                            if #aniName >= i then
                                animation = aniName[i]
                            end
                            break
                        end
                    end
                end

                -- dump(animation, 'animation-----')
                animationObj:setAnimation(0, animation, true)
                animationObj:setPosition(pos)
                animationObj:setScale(tonumber(animationStr[5]))
                node:addChild(animationObj)
            end
        else
            local spr = CCLoadSprite:createSprite('1706.png')
            node:addChild(spr)
        end
    else
        -- dump('配表错了')
    end
end

function addFestivalActBalloonWarBoxUnders(index)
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
        --dump("dataMap----- nil-----")
        return nil
    end

    if cityInfo:getProperty('luaType') ~= WorldCityType.balloonWarBox then
        -- dump(cityInfo:getProperty('luaType'), 'addFestivalActBalloonWarBoxUnders is ')
        return nil
    end
    local pos = cityInfo:call('GetPositionInMap')
    local ret = CCArray:create()
    local under = FestivalActBalloonWarBoxUnders.new(cityInfo)
    under:setTag(index)
    -- Dprint('pos------', pos.x, pos.y)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call('getCityBatchNode'):addChild(under, index)

    -- 添加文本
    local labelBatch = WorldMapView:call('getUnBatchLabelNode')
    if labelBatch then
        local nameBgPic = 'name_bg.png'
        local nameBg = CCLoadSprite:call('createSprite', nameBgPic)
        nameBg:setPosition(cc.p(0, -50))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)

        local nameStr = getLang('670475', dataMap.name)
        local nameLabel = cc.Label:createWithSystemFont(nameStr, 'Helvetica', 18, cc.size(0.0, 0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 50)
        ret:addObject(nameLabel)
    end
    return ret
end

return FestivalActBalloonWarBoxUnders
