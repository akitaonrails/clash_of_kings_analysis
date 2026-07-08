--[[
    开仓放粮-粮仓搬运记录协议
    worldGranary.history
        param:
            id (int) 点id
        返回：
            "tbl" = {
                "_cok_"      = "918538000231"
                "addingTime" = "1578919222"
                "myLord" = (long) 玩家今日已经搬运的负重
                "myLordLimit" = (long) 玩家每天搬运的负重上限
                "histories" = {
                    1 = {
                        "collector" = {
                            "abbr"       = "aaa"
                            "allianceId" = "253b098783f2437ba96c3f3467092f54"
                            "name"       = "樱落恋月"
                            "uid"        = "235786749002009"
                        }
                        "ext_reward" = ""
                        "insertTime" = "1578919125255"
                        "owner" = {
                            "abbr"       = "aaa"
                            "allianceId" = "253b098783f2437ba96c3f3467092f54"
                            "name"       = "樱落恋月"
                            "uid"        = "235786749002009"
                        }
                        "pointId"    = "1419637"
                        "rate"       = "3"
                        "resources"  = "0;250000|1;10000|2;40000|3;250000"
                        "type"       = "0"
                    }
                }
                "infoDic" = {
                    "id" = 1419637
                }
            }
]]

local OpenGranaryHistoryCommand = class("OpenGranaryHistoryCommand", LuaCommandBase)

function OpenGranaryHistoryCommand.create(index)
    local ret = OpenGranaryHistoryCommand.new()
    ret:initWithName("worldGranary.history")
    ret:putParam("id", CCInteger:create(index))
    return ret
end

function OpenGranaryHistoryCommand:handleReceive(dict)
    local tbl, param_dict = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("OpenGranary.refreshHistory", param_dict)
    return true
end

return OpenGranaryHistoryCommand