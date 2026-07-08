-------------------------------------------- OBReportDetailCommand Start --------------------------------------------
local OB_REPORT_DETAIL_COMMAND = "obreport.detail"

local cmdCallBack = nil

local OBReportDetailCommand = class("OBReportCommand", LuaCommandBase)
function OBReportDetailCommand.create(callBack)
    local ret = OBReportDetailCommand.new()
    cmdCallBack = callBack
    ret:initWithName(OB_REPORT_DETAIL_COMMAND)
    return ret
end


function OBReportDetailCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end

    if self.uid then
        params:setObject(CCString:create(self.uid), "u")
    end
    if self.mailId then
        params:setObject(CCString:create(self.mailId), "u")
    end

    if cmdCallBack ~= nil then
        cmdCallBack(params)
        cmdCallBack = nil
    end

    CCSafeNotificationCenter:postNotification("dragonBattle.mail", params)

    return true
end

return OBReportDetailCommand

--------------------------------- OBReportDetailCommand END ------