
--RaidMapTileType T_PLAYER_CITY = 5, --坦克玩家城堡5
--AtlantisBossRaidTCity

function createCity(map, data, playBirthAnim) 
    --dump(data)
    -- if data.citySkin ~= nil then return end
    -- local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", tonumber(data.citySkin.sid))
    -- if not ainfo then return end
    -- local skinName = ainfo:call("getOutCastleConfigName")
    -- local config =  AvatarController:getInstance():getAvatarConfigData(skinName)
    -- local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)

    local avatarShow = Drequire("game.RaidSystem.map.BaseTile").new()
    avatarShow:initWithSid( map, data )
    if avatarShow then
        local p = map:getPointByTile(tonumber(data.x), tonumber(data.y) ,false)
        -- avatarShow:setAnchorPoint(ccp(0, 0))
        -- p.x = p.x + map.tileWidth / 2
        -- p.y = p.y + map.tileHeight / 2
        avatarShow:setPosition( p )
        -- avatarShow:setScale(2)
        avatarShow.tag = data.uid
        map.buildingNode:addChild(avatarShow)
    end
    return avatarShow
end