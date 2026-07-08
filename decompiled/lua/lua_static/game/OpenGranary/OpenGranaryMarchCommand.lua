--[[
    开仓放粮-搬运出征协议
    直接用world.march
]]

local OpenGranaryMarchCommand = class("OpenGranaryMarchCommand", LuaCommandBase)

function OpenGranaryMarchCommand.create(index, marchType)
    local ret = OpenGranaryMarchCommand.new()
    ret:initWithName("world.march")

    ret:putParam("point", CCInteger:create(atoi(index)))
    ret:putParam("type", CCInteger:create(atoi(marchType)))

    local key = index.. "1021" .. ((marchType + 1) * 1000).."wNSc5Mm8YwiOhAab"
    local md5Key = c_calculateMd5(key)
    ret:putParam("marchKey", CCString:create(md5Key))

    return ret
end

function OpenGranaryMarchCommand:handleReceive(dict)
   local tbl = self:parseMsg(dict)

    if type(tbl) == "boolean" then
        return tbl
    end

    return true
end

return OpenGranaryMarchCommand