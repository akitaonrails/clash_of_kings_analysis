-------------------------------------------- OBReportCommand Start --------------------------------------------
local OB_REPORT_COMMAND = "obreport.list"

local cmdCallBack = nil

local OBReportCommand = class("OBReportCommand", LuaCommandBase)
function OBReportCommand.create(callBack)
    local ret = OBReportCommand.new()
    cmdCallBack = callBack
    ret:initWithName(OB_REPORT_COMMAND)
    return ret
end


function OBReportCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= OB_REPORT_COMMAND then
        return false
    end
    local params = dict:objectForKey("params")
    dump(dictToLuaTable(params), "OBReportCommand:handleReceive")
    if nil == params then
        return true
    end
    params = params:objectForKey("list")
    local battleList = tolua.cast(params, "CCArray")
    local tbl = arrayToLuaTable(battleList)
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    if cmdCallBack ~= nil then
        cmdCallBack(tbl)
        cmdCallBack = nil
    end

    CCSafeNotificationCenter:postNotification("dragonBattle.record", params)

    return true
end

return OBReportCommand
-------------------------------------------- OBReportCommand End --------------------------------------------