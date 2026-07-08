--[[
    StrongestLordScoreHistoryCommand
    最强领主活动排行信息-阶段
]]

local StrongestLordScoreHistoryCommand = class("StrongestLordScoreHistoryCommand", LuaCommandBase)

function StrongestLordScoreHistoryCommand.create(params)
    local cmd = StrongestLordScoreHistoryCommand.new()
    cmd:initWithName("score.history")
	return cmd
end

function StrongestLordScoreHistoryCommand:handleReceive(dict)
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    -- dump(params, "-------- StrongestLordScoreHistoryCommand:handleReceive")
    CCSafeNotificationCenter:postNotification("StrongestLordHistoryView:getServerData", luaToDict(params))
	return true
end

return StrongestLordScoreHistoryCommand