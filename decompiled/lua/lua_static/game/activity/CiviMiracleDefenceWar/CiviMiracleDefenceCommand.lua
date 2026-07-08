--@Description: 奇迹保卫战请求协议
--@Author: HanXiaoQiang
--@Date: 2019-12-19 11:10:41
--@LastEditTime: 2019-12-19 11:11:38
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceCommand = class("CiviMiracleDefenceCommand",LuaCommandBase)

function CiviMiracleDefenceCommand:create(name, callback)
    local ret = CiviMiracleDefenceCommand.new()
    ret:initWithName(name)
    ret.callback = callback
    return ret
end

function CiviMiracleDefenceCommand:handleReceive( dict )
    local tbl, params = self:parseMsg(dict)
    Dprint("CiviMiracleDefenceCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    if self.callback ~= nil then
        self.callback(tbl, params)
    end
    return true
end

return CiviMiracleDefenceCommand