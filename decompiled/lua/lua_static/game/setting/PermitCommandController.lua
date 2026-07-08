PermitCommandController = class("PermitCommandController")
--------------------------- 消息 Start ---------------------------
local permitCommandInfo = class("permitCommandInfo", LuaCommandBase)
function permitCommandInfo.create()
    Dprint("permitCommandInfo.create ")
    local ret = permitCommandInfo.new()
    ret:initWithName("permitCommandInfo")
    return ret
end

function permitCommandInfo:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("permitCommandInfo:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    --dump(flag, "permitCommandInfo:handleReceive --------------->")
    PermitCommandController:parseInfo(flag)
    return true
end
--------------------------- 消息 End ---------------------------

--------------------------- 消息 Start ---------------------------
local PermitCommandCB = class("PermitCommandCB", LuaCommandBase)
function PermitCommandCB.create(statementid, timeStr, selectType)
    Dprint("PermitCommandCB.create ", statementid, timeStr, selectType)
    local ret = PermitCommandCB.new()
    ret:initWithName("permitCommandCB")
    ret:putParam("statementid", CCString:create(statementid))
    ret:putParam("timeStr", CCString:create(timeStr))
    ret:putParam("selectType", CCInteger:create(selectType))-- 1 同意 2 不同意 3 关闭
    return ret
end


function PermitCommandCB:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("PermitCommandCB:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    return true
end
--------------------------- 消息 End ---------------------------

--------------------------- 隐私协议同意 Start ---------------------------
local PermitDisApproveCMD = class("PermitDisApproveCMD", LuaCommandBase)
function PermitDisApproveCMD.create(permitType)
    Dprint("permitDisApproveCMD.create ", permitType)
    local ret = PermitDisApproveCMD.new()
    ret:initWithName("permitdisapprove")
    ret:putParam("permitType", CCInteger:create(permitType)) -- 1 同意 其他 不同意
    return ret
end

function PermitDisApproveCMD:handleReceive(dict)
    local flag, params = self:parseMsg(dict,true)
    Dprint("PermitDisApproveCMD:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    dump(flag, "----lijinpeng PermitDisApproveCMD:handleReceive flag --------------->")

    PermitCommandController:permitDisApproveBack(flag)
    CCSafeNotificationCenter:postNotification("MsgPermitApproveCommand", flag)
    return true
end
--------------------------- 隐私协议同意 End ---------------------------

function PermitCommandController:ctor()
end

function PermitCommandController:purge()
end

function PermitCommandController:parseInfo( tbl )
    if tbl.send_statement then
        Drequire("game.setting.PermitCommandView"):create(tbl.send_statement)
    end
end

function PermitCommandController:sendCB(statementid, timeStr, selectType)
    local PermitCommandCB = PermitCommandCB.create(statementid, timeStr, selectType)
    PermitCommandCB:send()
end

function PermitCommandController:permitDisApproveBack( tbl )
    -- dump("------lijinpeng permitDisApproveBack")
    if tbl.permit then
        PlayerInfoController:setPermitApprove(tbl.permit)
    end
end

function PermitCommandController:sendPermit(permitType)
    -- dump(permitType,"------lijinpeng sendPermit: ")
    local permitDisApproveCMD = PermitDisApproveCMD.create(permitType)
    permitDisApproveCMD:send()
end

function PermitCommandController:sendInfoCmd(  )
    local permitCommandInfo = permitCommandInfo.create()
    permitCommandInfo:send()
end

return PermitCommandController
