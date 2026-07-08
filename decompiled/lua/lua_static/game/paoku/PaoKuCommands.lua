local PaoKuCommands = class("PaoKuCommands")

local ParkourGameDataCmd = class("ParkourGameDataCmd", LuaCommandBase)
function ParkourGameDataCmd:send2Server(activityId)
    local cmd = ParkourGameDataCmd.new()
    cmd:initWithName("parkourGame.data")
    cmd:putParam("activityId", CCString:create(activityId))
    cmd:send()
end

function ParkourGameDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.paoku.PaoKuController").getInstance():handleReqData(tbl)
    return true
end

local ParkourGameRewardCmd = class("ParkourGameRewardCmd", LuaCommandBase)
function ParkourGameRewardCmd:send2Server(activityId, levelId)
    local cmd = ParkourGameRewardCmd.new()
    cmd:initWithName("parkourGame.reward")
    cmd:putParam("activityId", CCString:create(activityId))
    cmd:putParam("levelId", CCString:create(levelId))
    cmd:send()
end

function ParkourGameRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.paoku.PaoKuController").getInstance():handleReqReward(tbl)
    return true
end

function PaoKuCommands:reqData(activityId)
    ParkourGameDataCmd:send2Server(activityId)
end

function PaoKuCommands:reqReward(activityId, levelId)
    ParkourGameRewardCmd:send2Server(activityId, levelId)
end

return PaoKuCommands