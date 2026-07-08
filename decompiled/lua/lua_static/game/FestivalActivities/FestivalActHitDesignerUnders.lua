--打策划活动npc

local FestivalActHitDesignerUnders = class('FestivalActHitDesignerUnders',function() return cc.Layer:create() end)

function FestivalActHitDesignerUnders:ctor(cityInfo,data)  
    local dataMap = cityInfo:call('getLuaMap')
    if dataMap == nil then      
        return nil
    end
    if not data then
         return nil
    end
    local node = cc.Node:create()
    self:addChild(node)
    local scoreName = data.scroreName
    local score = tonumber(dataMap[scoreName] or 0)
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath() .. 'dresource/'
    local json = dpath .. data.json
    local atlas = dpath .. data.atlas
  
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then
        local animationObj = IFSkeletonAnimation:call('create', json, atlas)
        if animationObj then
            local curStage = self:getAnimationStage(score,data.allStage)
            local aniName = data.aniNames[curStage] or ""
            animationObj:setAnimation(0, aniName, true)
            animationObj:setPosition(data.pos)
            animationObj:setScale(data.scale)
            node:addChild(animationObj)
        end
    else
        local spr = CCLoadSprite:createSprite('1706.png')
        node:addChild(spr)
    end
 
end
function FestivalActHitDesignerUnders:getAnimationStage( curScore,allScores )
    if curScore == 0 or #allScores == 0 then
        return 1
    end
    table.sort(allScores,function(a, b)
                            return tonumber(a) > tonumber(b)
                        end
                        )
                    
    for i = 1, #allScores do
        if curScore >= tonumber(allScores[i]) then
            return i
        end
    end
     return 1

end

function addFestivalActHitDesignerUnders(index,luaType,data)
  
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
    local under = FestivalActHitDesignerUnders.new(cityInfo,data)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call('getCityBatchNode'):addChild(under, index)

    return ret
end

return FestivalActHitDesignerUnders
