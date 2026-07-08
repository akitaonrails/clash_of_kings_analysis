

local LuckyCatCmd = class("LuckyCatCmd")

function LuckyCatCmd:reqGetData(callback)
    utils.requestServer( 'fortune_cat.data', 
    nil, nil, function ( tbl )
        callback(tbl)
    end )
end

function LuckyCatCmd:reqRaffle(isTen, callback)
    local num = 1
    if isTen then num = 10 end 
    utils.requestServer( 'fortune_cat.draw', 
    {{"num", CCInteger:create(num)}}, nil, function ( tbl )
        dump(tbl)
        callback(tbl)
    end )
end

return LuckyCatCmd
