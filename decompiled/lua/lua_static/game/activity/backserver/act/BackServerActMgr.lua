local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Mgr")
local BackServerActMgr = class("BackServerActMgr",superClass)

local SwitchIndex = utils.toNumberEnum({
    {"bp"},
    {"Libao",1},
})

local _instance = nil
function BackServerActMgr.getInstance()
    if _instance == nil then
        _instance = BackServerActMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function BackServerActMgr:getLibaoShowType(  )
    -- return "409"
    return CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57704", "libao_show_type")
end

return BackServerActMgr