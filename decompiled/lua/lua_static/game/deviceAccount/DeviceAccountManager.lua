local DeviceAccountManager = DeviceAccountManager or {}

function DeviceAccountManager.initConfig(dict)
	
end

function DeviceAccountManager.initDeviceAccountInfo(param)
	--指控
	DeviceAccountManager.accounts = param.accounts
	MyPrint("accounts", #DeviceAccountManager.accounts)
end

function DeviceAccountManager.getDeviceAccountnfo()
	return DeviceAccountManager.accounts or {}
end

function DeviceAccountManager.initCodeInfo(t)
	DeviceAccountManager.code = t.code
	DeviceAccountManager.expireTime = math.floor(tonumber(t.expireTime) / 1000)
end

function DeviceAccountManager.getCodeInfo()
	return DeviceAccountManager.code or "", DeviceAccountManager.expireTime or 0
end

function DeviceAccountManager.switchDeviceAccount(data)
	CCUserDefault:sharedUserDefault():setStringForKey("game_uid", data.gameUid)
	CCUserDefault:sharedUserDefault():setStringForKey("buildcode", data.buildcode)
    CCUserDefault:sharedUserDefault():setStringForKey("account_ip", data.ip)
    CCUserDefault:sharedUserDefault():setIntegerForKey("account_port", data.port)
    CCUserDefault:sharedUserDefault():setStringForKey("account_zone", data.zone)
    CCUserDefault:sharedUserDefault():setStringForKey("account_uuid", data.uuid)
    
    if (CCCommonUtilsForLua:call("getIsUseDES")) then
        DESUserDefault:call("setValueForKey", "buildcode", data.buildcode)
        DESUserDefault:call("setValueForKey", "game_uid", data.gameUid)
        DESUserDefault:call("setValueForKey", "account_uuid", data.uuid)
    end

    CCUserDefault:sharedUserDefault():flush()

    GameController:call("ResetGame")
end

function DeviceAccountManager.purge()
    DeviceAccountManager.accounts = nil
    DeviceAccountManager.code = nil
    DeviceAccountManager.expireTime = nil
end

return DeviceAccountManager