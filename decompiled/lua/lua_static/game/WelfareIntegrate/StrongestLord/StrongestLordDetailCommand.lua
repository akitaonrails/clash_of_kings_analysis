--[[
    StrongestLordDetailCommand
    获取玩家在最强领主活动中的信息
]]

local GET_ACTIVITY_DETAIL = "score.info"
local StrongestLordController = require("game.WelfareIntegrate.StrongestLord.StrongestLordController")
local StrongestLordDetailCommand = class("StrongestLordDetailCommand", LuaCommandBase)

function StrongestLordDetailCommand.create(params)
    local cmd = StrongestLordDetailCommand.new()
    cmd:initWithName(GET_ACTIVITY_DETAIL)
	return cmd
end

function StrongestLordDetailCommand:handleReceive(dict)
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    -- dump(params, "-------- StrongestLordDetailCommand:handleReceive")
    local nameStr = _lang(params["name"])
    local eventInfo = ActivityController:call("getInstance"):getProperty("eventInfo")
    if eventInfo then
        if (nameStr and nameStr ~= "") then
            eventInfo:setProperty("currentName", nameStr)
        else
            eventInfo:setProperty("currentName", "")
        end
    end

    StrongestLordController.getInstance():onGetActivityDetail(params)
    CCSafeNotificationCenter:postNotification("activity_cell_refresh") -- ACTIVITY_CELL_REFRESH
    
	return true
end

return StrongestLordDetailCommand