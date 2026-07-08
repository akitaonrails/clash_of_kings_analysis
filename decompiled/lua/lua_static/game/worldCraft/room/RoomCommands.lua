local RoomCommands = class("RoomCommands")

------command------
local RoomBaseCmd = class("RoomBaseCmd", LuaCommandBase)
function RoomBaseCmd:create()
    local ret = RoomBaseCmd.new()
    ret:initWithName("worldCraft.roomBase")
	return ret
end

function RoomBaseCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    require("game.worldCraft.room.RoomController").getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("msg.craft.roomBase", params)
    return true
end

local RoomListCmd = class("RoomListCmd", LuaCommandBase)
function RoomListCmd:create(refresh)
    local ret = RoomListCmd.new()
    ret:initWithName("worldCraft.roomList")
    ret:putParam("refresh", CCBool:create(refresh))
	return ret
end

function RoomListCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomListCmd")
    CCSafeNotificationCenter:postNotification("msg.craft.roomList", params)
    return true
end

local RoomSearchCmd = class("RoomSearchCmd", LuaCommandBase)
function RoomSearchCmd:create(roomId)
    local ret = RoomSearchCmd.new()
    ret:initWithName("worldCraft.roomSearch")
    ret:putParam("id", CCString:create(roomId))
	return ret
end

function RoomSearchCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomSearchCmd")
    CCSafeNotificationCenter:postNotification("msg.craft.roomList", params)
    return true
end

local RoomCreateCmd = class("RoomCreateCmd", LuaCommandBase)
function RoomCreateCmd:create(key)
    local ret = RoomCreateCmd.new()
    ret:initWithName("worldCraft.roomCreate")
    -- ret:putParam("phaseId", CCString:create(phaseId))
    ret:putParam("key", CCString:create(key))
	return ret
end

function RoomCreateCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomCreateCmd")
    require("game.worldCraft.room.RoomController").getInstance():enterRoom(tbl)
    return true
end

local RoomSetCmd = class("RoomSetCmd", LuaCommandBase)
function RoomSetCmd:create(key)
    local ret = RoomSetCmd.new()
    ret:initWithName("worldCraft.roomSet")
    -- ret:putParam("id", CCString:create(roomId))
    -- ret:putParam("phaseId", CCString:create(phaseId))
    ret:putParam("key", CCString:create(key))
	return ret
end

function RoomSetCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomSetCmd")
    return true
end

local RoomEnterCmd = class("RoomEnterCmd", LuaCommandBase)
function RoomEnterCmd:create(roomId,  key)
    local ret = RoomEnterCmd.new()
    ret:initWithName("worldCraft.roomEnter")
    ret:putParam("id", CCString:create(roomId))
    ret:putParam("key", CCString:create(key))
	return ret
end

function RoomEnterCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomEnterCmd")
    require("game.worldCraft.room.RoomController").getInstance():enterRoom(tbl)
    return true
end

local RoomEnterOnKeyCmd = class("RoomEnterOnKeyCmd", LuaCommandBase)
function RoomEnterOnKeyCmd:create()
    local ret = RoomEnterOnKeyCmd.new()
    ret:initWithName("worldCraft.roomEnterOneKey")
	return ret
end

function RoomEnterOnKeyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomEnterOnKeyCmd")
    require("game.worldCraft.room.RoomController").getInstance():enterRoom(tbl)
    return true
end

local RoomKnockCmd = class("RoomKnockCmd", LuaCommandBase)
function RoomKnockCmd:create(uid)
    local ret = RoomKnockCmd.new()
    ret:initWithName("worldCraft.roomKnock")
    ret:putParam("uid", CCString:create(uid))
	return ret
end

function RoomKnockCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomKnockCmd")
    return true
end

local RoomPosCmd = class("RoomPosCmd", LuaCommandBase)
function RoomPosCmd:create(camp, pos)
    local ret = RoomPosCmd.new()
    ret:initWithName("worldCraft.roomPos")
    ret:putParam("camp", CCInteger:create(camp))
    ret:putParam("pos", CCInteger:create(pos))
	return ret
end

function RoomPosCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomPosCmd")
    return true
end

local RoomReadyCmd = class("RoomReadyCmd", LuaCommandBase)
function RoomReadyCmd:create(state)
    local ret = RoomReadyCmd.new()
    ret:initWithName("worldCraft.roomReady")
    ret:putParam("state", CCInteger:create(state))
	return ret
end

function RoomReadyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomReadyCmd")
    return true
end

local RoomLeaveCmd = class("RoomLeaveCmd", LuaCommandBase)
function RoomLeaveCmd:create()
    local ret = RoomLeaveCmd.new()
    ret:initWithName("worldCraft.roomLeave")
	return ret
end

function RoomLeaveCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomLeaveCmd")
    return true
end

local RoomStartCmd = class("RoomStartCmd", LuaCommandBase)
function RoomStartCmd:create()
    local ret = RoomStartCmd.new()
    ret:initWithName("worldCraft.roomStart")
	return ret
end

function RoomStartCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RoomStartCmd")
    return true
end

local RoomBattleCmd = class("RoomBattleCmd", LuaCommandBase)
function RoomBattleCmd:create(funMode)
    local ret = RoomBattleCmd.new()
    ret:initWithName("worldCraft.roomBattle")
	return ret
end

function RoomBattleCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then 
        if tbl == true then
    		GameController:call("removeWaitInterface")
    	end
        return tbl 
    end

    -- --dump(tbl, "RoomBattleCmd handleReceive")
    GameController:call("removeWaitInterface")

    SceneController:call("setChangeSceneType", BattleChangeType.Craft)
    GameController:call("crossServerHandler", params, true)

    return true
end

function RoomCommands:reqRoomBase()
    local cmd = RoomBaseCmd:create()
    cmd:send()
end

function RoomCommands:reqRoomList(refresh)
    local cmd = RoomListCmd:create(refresh)
    cmd:send()
end

function RoomCommands:reqRoomSearch(roomId)
    local cmd = RoomSearchCmd:create(roomId)
    cmd:send()
end

function RoomCommands:reqRoomCreate(key)
    key = key or ""

    local cmd = RoomCreateCmd:create(key)
    cmd:send()
end

function RoomCommands:reqRoomSet(key)
    key = key or ""

    local cmd = RoomSetCmd:create(key)
    cmd:send()
end

function RoomCommands:reqRoomEnter(roomId, key)
    key = key or ""

    local cmd = RoomEnterCmd:create(roomId, key)
    cmd:send()
end

function RoomCommands:reqRoomEnterOneKey()
    local cmd = RoomEnterOnKeyCmd:create()
    cmd:send()
end

function RoomCommands:reqRoomKnock(uid)
    local cmd = RoomKnockCmd:create(uid)
    cmd:send()
end

function RoomCommands:reqRoomPos(camp, pos)
    local cmd = RoomPosCmd:create(camp, pos)
    cmd:send()
end

function RoomCommands:reqRoomReady(state)
    local cmd = RoomReadyCmd:create(state)
    cmd:send()
end

function RoomCommands:reqRoomLeave()
    local cmd = RoomLeaveCmd:create()
    cmd:send()
end

function RoomCommands:reqRoomStart()
    local cmd = RoomStartCmd:create()
    cmd:send()
end

function RoomCommands:reqRoomBattle()
    local cmd = RoomBattleCmd:create()
    cmd:send()
end

------command------

return RoomCommands