
--RaidMapTileType
-- AtlantisBossRaidMonsterTile MONSTER = 2, --小怪2

function createBossSeparation(map, data, playBirthAnim)
   

    local _animationObj = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidBaseTile").new()
    _animationObj:initWithSid( map, data, true,playBirthAnim)
    if _animationObj then
        local p = map:getPointByTile(tonumber(data.x), tonumber(data.y) ,false)
        _animationObj:setPosition( p )
        _animationObj.tag = data.x..data.y
        map.bossNode:addChild(_animationObj)
        -- _animationObj:setAnimation(0, "animation", true)
    end
    
    return _animationObj
end