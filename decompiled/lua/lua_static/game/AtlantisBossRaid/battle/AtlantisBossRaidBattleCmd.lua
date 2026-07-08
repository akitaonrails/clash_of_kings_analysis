

local AtlantisBossRaidBattleCmd = class("AtlantisBossRaidBattleCmd")

--副本基础信息
function AtlantisBossRaidBattleCmd:reqBattleInfo(raidId, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#bqeehr
    utils.requestServer( 'newDungeon.fightInfo', 
    {{"id",CCString:create(raidId)}}, callback, function ( tbl )
        -- --dump("副本基础信息")
        -- --dump(tbl)
        -- --dump(tbl.bossArray[1].skillArray)
        tbl.__localArg__(tbl)
    end )
end

function AtlantisBossRaidBattleCmd:reqLeaveFight(raidId, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#ftcw5t
    utils.requestServer( 'newDungeon.leaveFight', 
    {{"id",CCString:create(raidId)}}, callback, function ( tbl )
        -- ----dump("退出战斗",tbl)
        tbl.__localArg__(tbl)
    end )
end

return AtlantisBossRaidBattleCmd