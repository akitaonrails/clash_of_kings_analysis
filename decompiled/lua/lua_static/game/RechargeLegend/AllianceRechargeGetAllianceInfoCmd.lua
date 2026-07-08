
--------------------------------------联盟累充排行榜跨服联盟信息-------------------------------------------
local AllianceRechargeGetAllianceInfoCmd = class("AllianceRechargeGetAllianceInfoCmd", LuaCommandBase)
function AllianceRechargeGetAllianceInfoCmd:ctor(sid, aid, callback)
    self.super.ctor(self, "cal.get")
    -- sid 服务器id
    self:putParam("sid", CCInteger:create(sid))
    -- aid 联盟id
    self:putParam("aid", CCString:create(aid))

    self.callback = callback
end

function AllianceRechargeGetAllianceInfoCmd:handleReceive(dict)
    
    local result = self:parseMsg(dict)
    if type(result) == "boolean" then
        return result
    end
    if self.callback then
        self.callback(result)
    end
    return true
end

return AllianceRechargeGetAllianceInfoCmd