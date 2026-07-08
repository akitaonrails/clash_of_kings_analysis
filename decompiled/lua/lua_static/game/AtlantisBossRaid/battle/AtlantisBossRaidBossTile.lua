
--RaidMapTileType BOSS = 3, --boss3


function createBoss(map, data, playBirthAnim) 
    -- local ctl = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance()
    -- local config = RaidSystem.getInstance().RaidMonsterConfig:getConfigById(data.monsterId)
    -- CCLoadSprite:call("loadDynamicResourceByName", config.smallpackname)

    -- local atlasfile = "sk_".. config.skinname ..".atlas"
    -- local jsonfile = data.skinconfig ..".json"
    -- local _animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    
    local _animationObj = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidBaseTile").new()
    _animationObj:initWithSid( map, data, true )
    if _animationObj then
        local p = map:getPointByTile(tonumber(data.x), tonumber(data.y) ,false)
        _animationObj:setPosition( p )
        _animationObj.tag = data.x..data.y
        map.bossNode:addChild(_animationObj)
        -- _animationObj:setAnimation(0, "animation", true)
    end
    return _animationObj
end