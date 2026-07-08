ArenaApplyCommand = class("ArenaApplyCommand", LuaCommandBase)
function ArenaApplyCommand:create()
    local ret = ArenaApplyCommand.new()
    ret:initWithName("arena.apply")
    return ret
end
function ArenaApplyCommand:handleReceive(dict)
    MyPrint("ArenaApplyCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    ArenaController.getInstance():endArenaApply(flag)
    return true
end


ArenaEnterCommand = class("ArenaEnterCommand", LuaCommandBase)
function ArenaEnterCommand:create()
    local ret = ArenaEnterCommand.new()
    ret:initWithName("arena.enter")
    return ret
end
function ArenaEnterCommand:handleReceive(dict)
    MyPrint("ArenaEnterCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    ArenaController.getInstance():endArenaEnter(params)
    return true
end


ArenaInfoCommand = class("ArenaInfoCommand", LuaCommandBase)
function ArenaInfoCommand:create()
    local ret = ArenaInfoCommand.new()
    ret:initWithName("arena.info")
    return ret
end
function ArenaInfoCommand:handleReceive(dict)
    MyPrint("ArenaInfoCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    ArenaController.getInstance():endArenaInfo(flag)
    return true
end


ArenaLeaveCommand = class("ArenaLeaveCommand", LuaCommandBase)
function ArenaLeaveCommand:create()
    local ret = ArenaLeaveCommand.new()
    ret:initWithName("arena.leave")
    return ret
end
function ArenaLeaveCommand:handleReceive(dict)
    MyPrint("ArenaLeaveCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    ArenaController.getInstance():endArenaLeave(params)
    return true
end

ArenaTroopCommand = class("ArenaTroopCommand", LuaCommandBase)
function ArenaTroopCommand:create()
    local ret = ArenaTroopCommand.new()
    ret:initWithName("show.arena.army")
    return ret
end
function ArenaTroopCommand:handleReceive(dict)
    MyPrint("ArenaTroopCommand:handleReceive ")
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then 
        return flag
    end
    if self.callback ~= nil then
        self.callback(flag, params)
    end
    ArenaController.getInstance():endArenaTroop(flag)
    return true
end