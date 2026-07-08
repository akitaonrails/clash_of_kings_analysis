---------------------------初始化消息-------------------------------
BalanceInitCmd = class("BalanceInitCmd", LuaCommandBase)

function BalanceInitCmd:create(callback, ptype)
	MyPrint("BalanceInitCmd:create")
    local ret = BalanceInitCmd.new()
	ret:initWithName("balance.init")
    if nil == ptype then
        ptype = 0
    end
    ret:putParam("type", CCInteger:create(ptype))
    ret.m_funcSucc = callback
    return ret
end

function BalanceInitCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict, false)
    Dprint("BalanceInitCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        if (self.m_funcFail) then
            self.m_funcFail(nil)
        end
        return flag
    end

    if self.m_funcSucc ~= nil then
        self.m_funcSucc(flag)
    end
    return true
end


---------------------------投入消息-------------------------------
BalanceInputCmd = class("BalanceInputCmd", LuaCommandBase)

function BalanceInputCmd:create(type, value, callback)
	MyPrint("BalanceInputCmd:create")
	local ret = BalanceInputCmd.new()
    ret:initWithName("balance.input")
	ret:putParam("type", CCInteger:create(type))
	ret:putParam("value", CCInteger:create(value))
    ret.m_funcSucc = callback
    return ret
end

function BalanceInputCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        if (self.m_funcFail) then
            self.m_funcFail(nil)
        end
        return flag
    end

    self.m_funcSucc(flag, params)
    return true
end

---------------------------支取消息-------------------------------
BalanceDrawCmd = class("BalanceDrawCmd", LuaCommandBase)

function BalanceDrawCmd:create(type, value, callback)
	MyPrint("BalanceDrawCmd:create")
    local ret = BalanceDrawCmd.new()
	ret:initWithName("balance.draw")
	ret:putParam("type", CCInteger:create(type))
	ret:putParam("value", CCInteger:create(value))
    ret.m_funcSucc = callback
    return ret
end

function BalanceDrawCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    Dprint("BalanceDrawCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        if (self.m_funcFail) then
            self.m_funcFail(nil)
        end
        return flag
    end

    self.m_funcSucc(flag, params)
    return true
end

---------------------------记录消息-------------------------------
BalanceHistoryCmd = class("BalanceHistoryCmd", LuaCommandBase)

function BalanceHistoryCmd:create(callback)
	MyPrint("BalanceHistoryCmd:create")
    local ret = BalanceHistoryCmd.new()
	ret:initWithName("balance.history")
    ret.m_funcSucc = callback
    return ret
end

function BalanceHistoryCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    Dprint("BalanceHistoryCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        if (self.m_funcFail) then
            self.m_funcFail(nil)
        end
        return flag
    end

    self.m_funcSucc(flag)
    return true
end