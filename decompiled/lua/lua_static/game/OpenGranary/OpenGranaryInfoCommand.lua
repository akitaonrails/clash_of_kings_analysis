--[[
    开仓放粮-粮仓信息协议
    worldGranary.info
        param:
            id (int) 点id
        返回：
            self_collect_limit          int 最高自己可以收集多少 万分之几
            self_collect                int 自己收集的百分比 万分之几
            self_collect_time           int 自己今天已经收集了多少个粮仓
            self_collect_time_limit     int 最多可以收集多少个粮仓
            all_collect                 int 全部被收集的百分比 万分之几

            startTime   long 开始事件
            endTime     long 结束时间

            myLord      long 玩家今日已经搬运的负重
            myLordLimit long 玩家每天搬运的负重上限

            "resInfo" = {   资源总量情况
                1 = {
                    "maxCount" = "2500000"
                    "resType"  = "0"
                }
                2 = {
                    "maxCount" = "100000"
                    "resType"  = "1"
                }
                3 = {
                    "maxCount" = "400000"
                    "resType"  = "2"
                }
                4 = {
                    "maxCount" = "2500000"
                    "resType"  = "3"
                }
            }
]]
local OpenGranaryController = require("game.OpenGranary.OpenGranaryController")
local OpenGranaryInfoCommand = class("OpenGranaryInfoCommand", LuaCommandBase)

function OpenGranaryInfoCommand.create(index)
    local ret = OpenGranaryInfoCommand.new()
    ret.m_index = index
    ret:initWithName("worldGranary.info")
    ret:putParam("id", CCInteger:create(index))
    return ret
end

function OpenGranaryInfoCommand:handleReceive(dict)
    local tbl, param_dict = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    OpenGranaryController.getInstance():updateGranaryInfo(self.m_index, tbl)
    CCSafeNotificationCenter:postNotification("OpenGranary.refreshView", param_dict)
    return true
end

return OpenGranaryInfoCommand