local superClass = require("game.activity.BlackFriday2019.BlackFriday2019BasinMgr")
local Christ_2019BasinMgr = class("Christ_2019BasinMgr",superClass)
--[[
]]

local _instance = nil
function Christ_2019BasinMgr.getInstance()
    if _instance == nil then
        _instance = Christ_2019BasinMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function Christ_2019BasinMgr:isOpen(  )
    return require("game.activity.Christ_2019.Christ_2019Mgr").getInstance():isOpen()
end

return Christ_2019BasinMgr