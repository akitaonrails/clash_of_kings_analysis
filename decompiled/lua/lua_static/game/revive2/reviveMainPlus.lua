function __G__TRACKBACK__(msg)
    --print("----------------------------------------")
    --print("LUA ERROR: " .. tostring(msg) .. "\n")
    --print(debug.traceback())
    --print("----------------------------------------")
end

collectgarbage("setpause", 100) 
collectgarbage("setstepmul", 5000)

require ("lua_static.initLib")

local luapath = cc.FileUtils:getInstance():getWritablePath() .. "lua"

function createLuaTilerevive(cinfo)

    if cinfo == nil then
        MyPrint(2)
        return nil
    end
    package.loaded["game.revive2.ReviveTilePlus"] = nil
    if checkModule(luapath, "game.revive2.ReviveTilePlus") == false then
        -- return nil
    end

    require("game.revive2.ReviveTilePlus")

    if nil == ReviveTile then
        return nil
    end

    if nil == ReviveTile.create then
        return nil
    end

    return ReviveTile:create(cinfo)
end

function addLuaWorldUnderNoderevive(cinfo, arr)
    -- MyPrint()
    local worldmap = WorldMapView:comFunc("instance",0)

    if worldmap == nil then
        return false
    end

    if cinfo == nil then
        return false
    end

    if checkModule(luapath, "game.revive2.RevivePlus") == false then
        -- return false
    end

    require("game.revive2.RevivePlus")

    if nil == createReviveCity then
        return false
    end

    return createReviveCity(cinfo, arr)
end