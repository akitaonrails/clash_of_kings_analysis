--玩家城堡

function createCity(map, data, playBirthAnim) 
    ------dump(data)
    -- if data.citySkin == nil then return end
    -- local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", tonumber(data.citySkin.sid))
    -- if not ainfo then return end
    -- local skinName = ainfo:call("getOutCastleConfigName")
    -- local config =  AvatarController:getInstance():getAvatarConfigData(skinName)
    -- local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
    local avatarShow = Drequire("game.RaidSystem.map.BaseTile").new()
    avatarShow:initWithSid( map, data, true )
    if avatarShow then
         local p = map:getPointByTile(tonumber(data.x), tonumber(data.y) ,false)
         avatarShow:setPosition( p )
         avatarShow.tag = data.uid
         map.buildingNode:addChild(avatarShow)
        map:sortBuildings()
         ----dump(map.buildingNode:getScaleX())
    end
    return avatarShow
end