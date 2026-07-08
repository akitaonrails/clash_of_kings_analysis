local RoomProtocols = class("RoomProtocols")
local CMD_NAME = {
    ["base"]      = {"pubg.roomBase", "pubgV2.teamBase"},
    ["list"]      = {"pubg.roomList", "pubgV2.teamList"},
    ["info"]      = {"pubg.roomInfo", "pubgV2.teamInfo"},
    ["create"]    = {"pubg.roomCreate", "pubgV2.teamCreate"},
    ["set"]       = {"pubg.roomSet", "pubgV2.teamSet"},
    ["join"]      = {"pubg.roomJoin", "pubgV2.teamJoin"},
    ["quickJoin"] = {"pubg.roomQuickJoin", "pubgV2.teamQuickJoin"},
    ["leave"]     = {"pubg.roomLeave", "pubgV2.teamLeave"},
    ["knock"]     = {"pubg.roomKnock", "pubgV2.teamKnock"},
    ["start"]     = {"pubg.roomStart", "pubgV2.teamStart"},
    ["cancel"]    = {"pubg.roomCancel", "pubgV2.teamCancel"},
    ["chatList"]  = {"pubg.chatList", "pubgV2.teamChatList"},
    ["roomChat"]  = {"pubg.roomChat", "pubgV2.teamChat"},
}
local CMD_IDX = 2

--[[
    -- teamBase|大厅用户基本信息，第一个协议
    * @r|phaseId|string|段位
    * @r|star|int|星级
    * @r|protect|int|保护值
    * @r|protectMax|int|最大保护值
    * @r|maxPhaseId|int|最大段位
    * @r|roomId|int|房间号|可选
    * @r|teamId|int|队伍号|可选
    * @r|seasonId|int|赛季id
    * @r|state|string|赛季状态|FIGHT作战,AWARD奖励,PEACE休战
    * @r|startTime|long|阶段开始时间,-1赛季未初始化
    * @r|duration|long|阶段持续时间
    * @r|endTime|long|赛季结束时间 -1赛季未初始化
]]
local RoomBaseCmd = class("RoomBaseCmd", LuaCommandBase)
function RoomBaseCmd.req()
    local cmd = RoomBaseCmd.new()
    cmd:initWithName(CMD_NAME.base[CMD_IDX])
    cmd:send()
end

function RoomBaseCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    CCSafeNotificationCenter:postNotification("msg.pubg.baseData", params)
    return true
end 

-- 房间或队伍列表
local RoomListCmd = class("RoomListCmd", LuaCommandBase)
function RoomListCmd.req()
    local cmd = RoomListCmd.new()
    cmd:initWithName(CMD_NAME.list[CMD_IDX])
    cmd:send()
end

function RoomListCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    CCSafeNotificationCenter:postNotification("msg.pubg.roomList", params)
    return true
end 

-- 房间或队伍信息
local RoomInfoCmd = class("RoomInfoCmd", LuaCommandBase)
function RoomInfoCmd.req()
    local cmd = RoomInfoCmd.new()
    cmd:initWithName(CMD_NAME.info[CMD_IDX])
    cmd:send()
end

function RoomInfoCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    GameController:call("removeWaitInterface")
    if type(tbl) == 'boolean' then return tbl end

    require("game.Battlefield.room.RoomManager").getInstance():openRoom(tbl)
    return true
end 

-- 创建房间或队伍
local RoomCreateCmd = class("RoomCreateCmd", LuaCommandBase)
function RoomCreateCmd.req(all, tMax, key, mode)
    local cmd = RoomCreateCmd.new()
    cmd:initWithName(CMD_NAME.create[CMD_IDX])
    cmd:putParam("all", CCInteger:create(all))
    cmd:putParam("tMax", CCInteger:create(tMax))
    cmd:putParam("key", CCString:create(key))
    cmd:putParam("auto", CCInteger:create(mode))
    cmd:send()
end

function RoomCreateCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    require("game.Battlefield.room.RoomManager").getInstance():openRoom(tbl)
    return true
end 

-- 房间或队伍设置
local RoomSetCmd = class("RoomSetCmd", LuaCommandBase)
function RoomSetCmd.req(key)
    local cmd = RoomSetCmd.new()
    cmd:initWithName(CMD_NAME.set[CMD_IDX])
    cmd:putParam("key", CCString:create(key))
    cmd:send()
end

function RoomSetCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    LuaController:flyHint("", "", getLang("301023"))    --301023=修改成功
    return true
end 

-- 加入房间或队伍
local RoomJoinCmd = class("RoomJoinCmd", LuaCommandBase)
function RoomJoinCmd.req(id, key)
    local cmd = RoomJoinCmd.new()
    cmd:initWithName(CMD_NAME.join[CMD_IDX])
    cmd:putParam("id", CCInteger:create(atoi(id)))
    cmd:putParam("key", CCString:create(key))
    cmd:send()
end

function RoomJoinCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    GameController:call("removeWaitInterface")
    if type(tbl) == 'boolean' then return tbl end

    require("game.Battlefield.room.RoomManager").getInstance():openRoom(tbl)
    return true
end

-- 快速加入房间或队伍
local QuickJoinCmd = class("QuickJoinCmd", LuaCommandBase)
function QuickJoinCmd.req()
    local cmd = QuickJoinCmd.new()
    cmd:initWithName(CMD_NAME.quickJoin[CMD_IDX])
    cmd:send()
end

function QuickJoinCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    require("game.Battlefield.room.RoomManager").getInstance():openRoom(tbl)
    return true
end

-- 离开房间或队伍
local RoomLeaveCmd = class("RoomLeaveCmd", LuaCommandBase)
function RoomLeaveCmd.req()
    local cmd = RoomLeaveCmd.new()
    cmd:initWithName(CMD_NAME.leave[CMD_IDX])
    cmd:send()
end

function RoomLeaveCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    return true
end

-- 交互位置
local RoomExchangeCmd = class("RoomExchangeCmd", LuaCommandBase)
function RoomExchangeCmd.req(team, pos)
    local cmd = RoomExchangeCmd.new()
    cmd:initWithName("pubg.roomExchange")
    cmd:putParam("team", CCInteger:create(team))
    cmd:putParam("pos", CCInteger:create(pos))
    cmd:send()
end

function RoomExchangeCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    return true
end

-- 移除房间或队伍
local RoomKnockCmd = class("RoomKnockCmd", LuaCommandBase)
function RoomKnockCmd.req(uid)
    local cmd = RoomKnockCmd.new()
    cmd:initWithName(CMD_NAME.knock[CMD_IDX])
    cmd:putParam("uid", CCString:create(uid))
    cmd:send()
end

function RoomKnockCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    LuaController:flyHint("", "", getLang("45000344"))  --45000344=操作成功！
    return true
end

-- 开始游戏
local RoomStartCmd = class("RoomStartCmd", LuaCommandBase)
function RoomStartCmd.req()
    local cmd = RoomStartCmd.new()
    cmd:initWithName(CMD_NAME.start[CMD_IDX])
    cmd:send()
end

function RoomStartCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    return true
end

-- 取消匹配
local RoomCancelCmd = class("RoomCancelCmd", LuaCommandBase)
function RoomCancelCmd.req()
    local cmd = RoomCancelCmd.new()
    cmd:initWithName(CMD_NAME.cancel[CMD_IDX])
    cmd:send()
end

function RoomCancelCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == 'boolean' then return tbl end

    return true
end


-------收发协议--------
function RoomProtocols:reqBaseData()
    RoomBaseCmd.req()
end

function RoomProtocols:reqRoomList()
    RoomListCmd.req()
end

function RoomProtocols:reqRoomInfo()
    RoomInfoCmd.req()
end

function RoomProtocols:createRoom(total, tMax, key, mode)
    RoomCreateCmd.req(total, tMax, key, mode)
end

function RoomProtocols:setRoom(key)
    RoomSetCmd.req(key)
end

function RoomProtocols:joinRoom(id, key)
    RoomJoinCmd.req(id, key)
end

function RoomProtocols:quickJoin()
    QuickJoinCmd.req()
end

function RoomProtocols:leaveRoom()
    RoomLeaveCmd.req()
end

function RoomProtocols:exchangeSolt(team, pos)
    RoomExchangeCmd.req(team, pos)
end

function RoomProtocols:knockPlayer(uid)
    RoomKnockCmd.req(uid)
end

function RoomProtocols:startMatch()
    RoomStartCmd.req()
end

function RoomProtocols:cancelMatch()
    RoomCancelCmd.req()
end

--简易聊天
function RoomProtocols:reqChatList()
    utils.requestServer(CMD_NAME.chatList[CMD_IDX],
    nil, nil,
        function(tbl, params)
            CCSafeNotificationCenter:postNotification("msg.pubg.chatList", params) 
        end)
end

function RoomProtocols:sendChat(msgId)
    utils.requestServer(CMD_NAME.roomChat[CMD_IDX],
    {
        {"msgId", CCString:create(msgId)}
    }, nil,
        function(tbl)
           
        end)
end

return RoomProtocols