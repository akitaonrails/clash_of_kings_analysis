local superClass = require("game.activity.BlackFriday2019.BlackFriday2019BasinMgr")
local Double12_2019BasinMgr = class("Double12_2019BasinMgr",superClass)
--[[
]]

local _instance = nil
function Double12_2019BasinMgr.getInstance()
    if _instance == nil then
        _instance = Double12_2019BasinMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function Double12_2019BasinMgr:isOpen(  )
    return require("game.activity.Double12_2019.Double12_2019Mgr").getInstance():isOpen()
end

return Double12_2019BasinMgr