
local CMD_SIGNIN_INFO = 'monthlySign.info'
local CMD_SIGNIN_CLAIM = 'monthlySign.sign'
local CMD_SIGNIN_CHEST = 'monthlySign.claimMultiRewards'

--server 请求数据命令
local integrateSignInInfoCmd = class("integrateSignInInfoCmd", LuaCommandBase)
function integrateSignInInfoCmd:ctor (ctl)
	self.super.ctor(self, CMD_SIGNIN_INFO)
	self.ctl = ctl
	MyPrint("integrateSignInInfoCmd new")
end

function integrateSignInInfoCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_SIGNIN_INFO then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: integrateSignInInfoCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: integrateSignInInfoCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	-- CCSafeNotificationCenter:postNotification('MSG_SIGNIN_INFO_RET', params)
	self.ctl.signedDaysReturned = true
	local tbl = dictToLuaTable(params)
	self.ctl:saveCachedSiginInData(tbl)
	self.ctl:refreshFromData(tbl)
	return true
end

-------------------

local integrateSignInClaimCmd = class("integrateSignInClaimCmd", LuaCommandBase)

function integrateSignInClaimCmd:ctor (ctl)
	MyPrint("integrateSignInClaimCmd new")
	self.ctl = ctl
	self.super.ctor(self, CMD_SIGNIN_CLAIM)
	MyPrint("integrateSignInClaimCmd new")
end

function integrateSignInClaimCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_SIGNIN_CLAIM then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: integrateSignInClaimCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: integrateSignInClaimCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	self.ctl:onClaimRet(params)
	return true
end

-------------------

local integrateSignInChestCmd = class("integrateSignInChestCmd", LuaCommandBase)

function integrateSignInChestCmd:ctor (ctl, day)
	MyPrint("integrateSignInChestCmd new", day)
	self.ctl = ctl
	self.super.ctor(self, CMD_SIGNIN_CHEST)
	self:putParam('multiDays', CCInteger:create(day))
end

function integrateSignInChestCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_SIGNIN_CHEST then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: integrateSignInChestCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: integrateSignInChestCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	self.ctl:onChestRet(params)
	return true
end

-------------------

function createCmd (type, ctl, param1)
	if type == 'info' then
		return integrateSignInInfoCmd.new(ctl)
	elseif type == 'claim' then
		return integrateSignInClaimCmd.new(ctl)
	elseif type == 'chest' then
		return integrateSignInChestCmd.new(ctl, param1)
	else
		MyPrint("createCmd Error: not cmdType", type)
	end
end

return createCmd

