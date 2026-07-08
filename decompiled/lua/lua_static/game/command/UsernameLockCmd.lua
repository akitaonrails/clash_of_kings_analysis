local Dprint = Dprint

--class
local UsernameLockCmd = class("UsernameLockCmd", LuaCommandBase)

--fields


--functions
function UsernameLockCmd.create(name, dict, callback) --cmd|func
    local ret = UsernameLockCmd.new()
    ret:initWithName(name)
    ret.callback = callback
    local tbl = dictToLuaTable(dict)
    -- local M__REQUEST_ID__H = dict:objectForKey("M__REQUEST_ID__H")
    -- local emailAddr = tostring(dict:objectForKey("emailAddr"))
    -- local M__REQUEST_ID__H = tbl.M__REQUEST_ID__H
    local emailAddr = tbl.emailAddr
    local password = tbl.password
    local password1 = tbl.password1
    local password2 = tbl.password2
    local verifCode = tbl.verifCode
    ret:putParam("password",CCString:create(tostring(password)))
    ret:putParam("password1",CCString:create(tostring(password1)))
    ret:putParam("password2",CCString:create(tostring(password2)))
    ret:putParam("emailAddr",CCString:create(tostring(emailAddr)))
    ret:putParam("verifCode",CCString:create(tostring(verifCode)))
    Dprint("UsernameLockCmd | create")
    return ret
end

function UsernameLockCmd:handleReceive( dict )
    Dprint("UsernameLockCmd: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("UsernameLockCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if self.callback ~= nil then
        self.callback(flag, params)
    end

    return true
end

return UsernameLockCmd
