--raid map通用网络接口

local RaidMapCmd = class("RaidMapCmd")

function RaidMapCmd:worldGet(raidId, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#7iarme
    ------dump(raidId)
    utils.requestServer( 'newDungeon.worldGet', 
    {{"id",CCString:create(raidId)}}, callback, function ( tbl )
        ----dump("全部点信息")
        ----dump(tbl)
        tbl.__localArg__(tbl)
    end )
end

function RaidMapCmd:worldDetail(raidId, x, y, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#feb87u
    utils.requestServer( 'newDungeon.worldDetail', 
    {{"id",CCString:create(raidId)},
    {"x",CCInteger:create(x)},
    {"y",CCInteger:create(y)}}, nil, function ( tbl )
        callback(tbl)
    end )
end

--玩家移动
function RaidMapCmd:MoveCity(raidId, x, y, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#3uvdpx
    utils.requestServer( 'newDungeon.moveCity', 
    {{"id",CCString:create(raidId)},
    {"x",CCInteger:create(x)},
    {"y",CCInteger:create(y)}}, nil, function ( tbl )
        callback(tbl)
    end )
end

--出征
function RaidMapCmd:march(raidId, x, y, callback)
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#9ph647
    utils.requestServer( 'newDungeon.march', 
    {{"id",CCString:create(raidId)},
    {"x",CCInteger:create(x)},
    {"y",CCInteger:create(y)}}, nil, function ( tbl )
        ------dump(tbl)
        callback(tbl)
    end )
end

return RaidMapCmd