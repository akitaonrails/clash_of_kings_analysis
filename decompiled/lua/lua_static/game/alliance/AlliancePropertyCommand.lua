--[[
    AlliancePropertyCommand
    联盟属性总览-协议   类似领主军事能力
]]

--[[
    cmd:allianceMillitaryPower 参照命令millitarypower
    params：
        无
    return：
        ISFSObject data
            (ISFSArray) detailId
                ISFSObject
                    (int) moduleId
                    (float) value
]]

local AlliancePropertyCommand = class("AlliancePropertyCommand", LuaCommandBase)

function AlliancePropertyCommand.create()
    local cmd = AlliancePropertyCommand.new()
    cmd:initWithName("allianceMillitaryPower")
	return cmd
end

function AlliancePropertyCommand:handleReceive( dict )
    local params, params_dict = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    CCSafeNotificationCenter:postNotification("AlliancePropertyView:updateView", params_dict:objectForKey("data"))
	return true
end

return AlliancePropertyCommand