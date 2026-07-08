local PushSettingCommand = class("PushSettingCommand", LuaCommandBase)

function PushSettingCommand.create(type, status, sound)
    local cmd = PushSettingCommand.new()
    cmd:initWithName("parse.push.set")
    cmd:putParam("type", CCInteger:create(type))
    cmd:putParam("status", CCInteger:create(status))
    cmd:putParam("audio", CCInteger:create(sound))
	return cmd
end

function PushSettingCommand:handleReceive( dict )
    -- dump(dictToLuaTable(dict), "PushSettingCommand dict")
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

	return true
end

return PushSettingCommand