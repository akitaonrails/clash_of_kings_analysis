--[[
    StrongestLordLastHistoryCommand
    最强领主活动排行信息-历届
]]

local StrongestLordLastHistoryCommand = class("StrongestLordLastHistoryCommand", LuaCommandBase)

function StrongestLordLastHistoryCommand.create(params)
    local cmd = StrongestLordLastHistoryCommand.new()
    cmd:initWithName("score.top.history")
	return cmd
end

function StrongestLordLastHistoryCommand:handleReceive(dict)
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    -- dump(params, "-------- StrongestLordLastHistoryCommand:handleReceive")
    CCSafeNotificationCenter:postNotification("StrongestLordHistoryView:getTopHistoryData", luaToDict(params))
	return true
end

return StrongestLordLastHistoryCommand