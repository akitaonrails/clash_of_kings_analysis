--raidmap 中tile 的定义

local R = tostring


local RaidMapTileTabel = {
    -- [R(RaidMapTileType.FREE)] = {
    --     TileCreateFiles = {"game.KingdomMiracle.KingdomMiracleTile"},
	-- 	TileCreateFunc = function (cityIndex) return KingdomMiracleTile:create(cityIndex) end,
	-- 	UnderNodeAddFiles = {"game.KingdomMiracle.KingdomMiracle"},
	-- 	AddUnderNodeFunc = function(cityIndex) return createKingdomMiracleCity(cityIndex) end,
    -- },
    [R(RaidMapTileType.PLAYER_CITY)] = {
        -- TileCreateFiles = {"game.KingdomMiracle.KingdomMiracleTile"},
		-- TileCreateFunc = function (cityIndex) return KingdomMiracleTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.RaidSystem.map.RaidCityTile"},
		AddUnderNodeFunc = function(map, data) return createCity(map, data, playBirthAnim) end,
    },
    [R(RaidMapTileType.MONSTER)] = {
    --     TileCreateFiles = {"game.KingdomMiracle.KingdomMiracleTile"},
	-- 	TileCreateFunc = function (cityIndex) return KingdomMiracleTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.AtlantisBossRaid.battle.AtlantisBossRaidMonsterTile"},
		AddUnderNodeFunc =  function(map, data) return createMonster(map, data, playBirthAnim) end,
    },

    [R(RaidMapTileType.MONSTER_BIG)] = {
        --     TileCreateFiles = {"game.KingdomMiracle.KingdomMiracleTile"},
        -- 	TileCreateFunc = function (cityIndex) return KingdomMiracleTile:create(cityIndex) end,
            UnderNodeAddFiles = {"game.AtlantisBossRaid.battle.AtlantisBossRaidMonsterTile"},
            AddUnderNodeFunc =  function(map, data) return createMonster(map, data, playBirthAnim) end,
    },

    [R(RaidMapTileType.BOSS)] = {
    --     TileCreateFiles = {"game.KingdomMiracle.KingdomMiracleTile"},
	-- 	TileCreateFunc = function (cityIndex) return KingdomMiracleTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.AtlantisBossRaid.battle.AtlantisBossRaidBossTile"},
		AddUnderNodeFunc = function(map, data) return createBoss(map, data, playBirthAnim) end,
    },

    [R(RaidMapTileType.BOSS_SEPARATION)] = {
        --     TileCreateFiles = {"game.KingdomMiracle.KingdomMiracleTile"},
        -- 	TileCreateFunc = function (cityIndex) return KingdomMiracleTile:create(cityIndex) end,
            UnderNodeAddFiles = {"game.AtlantisBossRaid.battle.AtlantisBossRaidMonsterSeparationTile"},
            AddUnderNodeFunc = function(map, data,playBirthAnim) return createBossSeparation(map,data,playBirthAnim) end,
        },


    [R(RaidMapTileType.T_PLAYER_CITY)] = {
    --     TileCreateFiles = {"game.KingdomMiracle.KingdomMiracleTile"},
	-- 	TileCreateFunc = function (cityIndex) return KingdomMiracleTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.AtlantisBossRaid.battle.AtlantisBossRaidTCity"},
		AddUnderNodeFunc = function(map, data) return createCity(map, data, playBirthAnim) end,
    },
    -- [R(RaidMapTileType.T_PLAYER_CITY_RANGE)] = {
    --     TileCreateFiles = {"game.KingdomMiracle.KingdomMiracleTile"},
	-- 	TileCreateFunc = function (cityIndex) return KingdomMiracleTile:create(cityIndex) end,
	-- 	UnderNodeAddFiles = {"game.KingdomMiracle.KingdomMiracle"},
	-- 	AddUnderNodeFunc = function(cityIndex) return createKingdomMiracleCity(cityIndex) end,
    -- }
}

return RaidMapTileTabel