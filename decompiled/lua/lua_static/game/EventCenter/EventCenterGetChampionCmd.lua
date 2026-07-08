--[[
    赛事中心-获取冠军信息协议

    contestCenter.glory 获取哪种赛事哪个赛季的信息
    参数
        type(int)  功能类型，1-巨龙季后赛 2-世界杯
        season(int)  赛季
    返回
        players(array)
            uid(String)    uid
            name(String)  成员名
        allianceName(String)  国家+联盟名，dialogid
        abbr(String)      联盟图标
]]

local EventCenterGetChampionCmd = class("EventCenterGetChampionCmd", LuaCommandBase)


function EventCenterGetChampionCmd.create(type, season)
    local ret = EventCenterGetChampionCmd.new()
    ret:initWithName("contestCenter.glory")

    ret:putParam("type", CCInteger:create(type))
    ret:putParam("season", CCInteger:create(season))

    return ret
end

function EventCenterGetChampionCmd:handleReceive(dict)
    local tbl, paramsDict = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    CCSafeNotificationCenter:call("postNotification", "EventCenterChampionView:refreshView", paramsDict)

    return true
end

return EventCenterGetChampionCmd