local ActivePropertyCommand = class("ActivePropertyCommand", LuaCommandBase)
function ActivePropertyCommand:create(uuid, extraCount)
    MyPrint("ActivePropertyCommand.create")
    local ret = ActivePropertyCommand.new()
    ret:initWithName("equip.randomProperty.active")
    ret:putParam("uuid", CCString:create(uuid))
    ret.extraCount = extraCount
    return ret
end

function ActivePropertyCommand:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("ActivePropertyCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        if flag then
            CCSafeNotificationCenter:postNotification("equip.rpActive.remove")
        end
        return flag
    end
    
    local nowExtraCount = self.extraCount
    if params:objectForKey("equip") then
    	local data = params:objectForKey("equip")
    	local equipInfo = MyEquipmentInfo:call("create", data)
		EquipmentController:call("addMyEquipmentInfoToList", equipInfo)

		local extraCount = equipInfo:getProperty("extraCount")
		local showDias = equipInfo:getProperty("showDias") 
		nowExtraCount = sizen(showDias) - extraCount
		if nowExtraCount > self.extraCount then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9310044")) --9310044=精雕成功
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9310045")) --9310045=精雕失败
		end
    end
    
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.extraCount), "preExtraCount")
    dict:setObject(CCString:create(nowExtraCount), "curExtraCount")
    CCSafeNotificationCenter:postNotification("equip.rpActive.back", dict)
    CCSafeNotificationCenter:postNotification("equipInfoView.refresh")
end


return ActivePropertyCommand