local AssociateCmd = class("AssociateCmd", LuaCommandBase)

-- type = 1 获取手机验证码
-- type = 2 验证手机码
-- type = 3 发送邮箱地址

local associationManager = require("game.association.AssociationManager") 

function AssociateCmd.create(_type, phoneNumber, code, email, callback, deviceType, errorCallback)
	local ret = AssociateCmd.new()
	
	ret:initWithName("associate.request")
	ret:putParam("type", CCInteger:create(_type))
	if (_type == 1) then
		ret:putParam("phoneNumber", CCString:create(phoneNumber))
	elseif (_type == 2) then
		ret:putParam("phoneNumber", CCString:create(phoneNumber))
		ret:putParam("code", CCString:create(code))
		ret:putParam("deviceType", CCInteger:create(deviceType))
	elseif (_type == 3) then
		ret:putParam("email", CCString:create(email))
	end

  	ret._type = _type
  	ret.callback = callback
  	ret.deviceType = deviceType
  	ret.phoneNumber = phoneNumber
  	ret.email = email
  	ret.errorCallback = errorCallback
  	
  	return ret
end

function AssociateCmd:handleReceive( dict )
	MyPrint("AssociateCmd:handleReceive")

	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "associate.request" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("AssociateCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		if self.errorCallback then self.errorCallback() end
		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "AssociationView:onAssociateRecieve")


	if (self._type == 1) then
		associationManager.setAssociationMap(self.phoneNumber, 1)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("114046"))
	elseif (self._type == 2) then
		--手机关联
		if (self.deviceType == 1) then
			if dict:valueForKey("phoneNumber") then
				local phoneNumber = dict:valueForKey("phoneNumber"):getCString()
				MyPrint("phoneNumber", phoneNumber)
				if (phoneNumber ~= "") then
					local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
					playerInfo:setProperty("associationPhone", phoneNumber)

					CCCommonUtilsForLua:call("flyHint", "", "", getLang("114059"))
				end
			end
		end
		--邮箱关联
		if (self.deviceType == 2) then
			if dict:valueForKey("email") then
				local email = dict:valueForKey("email"):getCString()
				MyPrint("email", email)
				if (email ~= "") then
					local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
					playerInfo:setProperty("associationEmail", email)

					CCCommonUtilsForLua:call("flyHint", "", "", getLang("114059"))
				end
			end
		end
	elseif (self._type == 3) then
		associationManager.setAssociationMap(self.email, 2)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("114053"))
	end
	
	if (self.callback) then self.callback(params) end

	return true
end

return AssociateCmd