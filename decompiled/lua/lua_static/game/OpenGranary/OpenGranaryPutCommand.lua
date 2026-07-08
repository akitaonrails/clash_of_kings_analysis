--[[
    开仓放粮-放置粮仓协议

    worldGranary.put
        param:
            id(int) 点id
            itemId (String) 使用的物品id
        返回：
            x(int) 放置成功后的点x
            y(int)放置成功后的点y
]]

local OpenGranaryController = require("game.OpenGranary.OpenGranaryController")
local OpenGranaryPutCommand = class("OpenGranaryPutCommand", LuaCommandBase)

function OpenGranaryPutCommand.create(index, itemId)
    local ret = OpenGranaryPutCommand.new()
    ret:initWithName("worldGranary.put")

    ret:putParam("id", CCInteger:create(index))
    ret:putParam("itemId", CCString:create(tostring(itemId)))

    return ret
end

function OpenGranaryPutCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    local index = tbl["infoDic"]["id"]
    if index then
        -- 放置成功要发送聊天消息
        OpenGranaryController:sendChatMessage(index)
        CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(index))
    end

    return true
end

return OpenGranaryPutCommand