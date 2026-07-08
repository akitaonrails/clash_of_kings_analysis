local NewActivityWeekCmd = class("NewActivityWeekCmd", LuaCommandBase)

function NewActivityWeekCmd.create(activityId, notifyKey)
    local ret = NewActivityWeekCmd.new()    
    ret:initWithName("festivalview.data")
    ret:putParam("activityId",CCString:create(activityId))
    ret.notifyKey = notifyKey
    ret:send()
end

function NewActivityWeekCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then return tbl end
    CCSafeNotificationCenter:postNotification(self.notifyKey, params)
    return true
end

return NewActivityWeekCmd