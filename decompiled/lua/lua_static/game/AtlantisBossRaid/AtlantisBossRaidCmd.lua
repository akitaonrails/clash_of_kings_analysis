
local AtlantisBossRaidCmd = class("AtlantisBossRaidCmd")

--首页信息
function AtlantisBossRaidCmd:reqRaidInfo(raidId, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#55nq3w
    utils.requestServer( 'newDungeon.data', 
          {{"id",CCString:create(raidId)}}, nil, function ( tbl )
            callback(tbl)
      end )
end

--开启副本
function AtlantisBossRaidCmd:reqOpenRaid(raidId, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#4bqe6p
    utils.requestServer( 'newDungeon.open', 
    {{"id",CCString:create(raidId)}}, nil, function ( tbl )
        callback(tbl)
    end )
end

--副本报名页面
function AtlantisBossRaidCmd:reqJoinInfo(raidId, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#asdv12
    utils.requestServer( 'newDungeon.joinData', 
    {{"id",CCString:create(raidId)}}, nil, function ( tbl )
        callback(tbl)
    end )
end

--加入副本
function AtlantisBossRaidCmd:reqJoin(raidId, role, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#10em1a
    utils.requestServer( 'newDungeon.join', 
    {{"id",CCString:create(raidId)},
    {"position",CCInteger:create(role)}}, nil, function ( tbl )
        callback(tbl)
    end )
end

--开始战斗（进入副本开打）
function AtlantisBossRaidCmd:reqEnterRaid(raidId, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#2txs33
    utils.requestServer( 'newDungeon.fight', 
    {{"id",CCString:create(raidId)}}, nil, function ( tbl )
        callback(tbl)
    end )
end

--退出副本
function AtlantisBossRaidCmd:reqLeave(raidId, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#t0t8f
    utils.requestServer( 'newDungeon.leave', 
    {{"id",CCString:create(raidId)}}, nil, function ( tbl )
        callback(tbl)
    end )
end

--踢出副本
function AtlantisBossRaidCmd:reqKick(raidId, kickUid, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#71ivuv
    utils.requestServer( 'newDungeon.kick', 
    {{"id",CCString:create(raidId)},
    {"kickUid",CCString:create(kickUid)}}, nil, function ( tbl )
        callback(tbl)
    end )
end

function AtlantisBossRaidCmd:reqView(raidId)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#a1i59n
    utils.requestServer( 'newDungeon.view', 
    {{"id",CCString:create(raidId)}}, nil, function ( tbl )
        -- callback(tbl)
    end )
end

function AtlantisBossRaidCmd:reqLeaveView(raidId)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#2elbld
    utils.requestServer( 'newDungeon.leaveView', 
    {{"id",CCString:create(raidId)}}, nil, function ( tbl )
        -- callback(tbl)
    end )
end

--获取全服排行榜数据
-- function AtlantisBossRaidCmd:reqRank(selfid, callback)
--     utils.requestServer( 'syncRank.info', 
--     {{"rankKey",CCString:create("AtlantisDungeon")},
--     {"selfId",CCString:create(selfid)},
--     {"rankType",CCString:create("group")}}, nil, function ( tbl )
--         callback(tbl)
--     end )
-- end

return AtlantisBossRaidCmd