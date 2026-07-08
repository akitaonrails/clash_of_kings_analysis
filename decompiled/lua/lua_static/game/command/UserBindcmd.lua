UserBindCmd = class("UserBindCmd", LuaCommandBase)

function UserBindCmd.create(tbl)
	MyPrint("UserBindCmd create")
	--dump(tbl, "UserBindCmd")
	local ret = UserBindCmd.new()
	ret:initWithName("user.bind")

	ret.m_googlePlay = tbl.googlePlay
	ret.m_facebook = tbl.facebook
	ret.m_device = tbl.device
	ret.m_mail = tbl.mail
	ret.m_pass = tbl.pass
	ret.m_optType = tbl.optType
	ret.m_preUid = tbl.preUid
	ret.m_preName = tbl.preName
	ret.m_facebookAccountName = tbl.facebookName
	ret.m_googleAccountName = tbl.googlePlayName
	ret.m_bindId = tbl.bindId
	ret.m_bindPf = tbl.bindPf
	ret.m_bindName = tbl.bindName
	ret.m_inputCode = tbl.inputCode
	ret.m_accessToken = tbl.accessToken

	ret:putParam("googlePlay", CCString:create(tbl.googlePlay))
	ret:putParam("facebook", CCString:create(tbl.facebook))
	ret:putParam("deviceId", CCString:create(tbl.device))
	ret:putParam("mail", CCString:create(tbl.mail))
	ret:putParam("pass", CCString:create(tbl.pass))
	ret:putParam("optType", CCInteger:create(tbl.optType))
	ret:putParam("googleAccountName", CCString:create(tbl.googlePlayName))
	ret:putParam("facebookAccountName", CCString:create(tbl.facebookName))
	ret:putParam("bindId", CCString:create(tbl.bindId))
	ret:putParam("bindPf", CCString:create(tbl.bindPf))
	ret:putParam("accessToken", CCString:create(tbl.accessToken))
	ret:putParam("inputCode", CCString:create(tbl.inputCode))

	MyPrint("isIOS", isIOS())
	if isIOS() then
		ret:putParam("pf", CCString:create("AppStore"))
	end

  	return ret
end

function UserBindCmd:handleReceive(dict)
	MyPrint("UserBindCmd:handleReceive")
	local cmdName = dict:valueForKey("cmd"):getCString()
	if (cmdName ~= "user.bind") then
		return false
	end
    CCCommonUtilsForLua:call("addEventToFaceBook", "BindingAccountHandler")
	GameController:call("getInstance"):call("removeWaitInterface")

	local params = dict:objectForKey("params")
	local pStr =  params:valueForKey("errorCode"):getCString()
	MyPrint("UserBindCmd:pStr", pStr)
	if (pStr ~= "") then
		if (pStr == "E100186") then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100186"))
			CCSafeNotificationCenter:call("postNotification", "userBindBack", CCString:create("1"))
			return true
		end

		CCSafeNotificationCenter:call("postNotification", "userBindBack", CCString:create("1"))
		MyPrint("errorCode", pStr)

		local accountName = ""
		if(self.m_facebook ~= "") then
			accountName = getLang("105269")
		elseif (self.m_googlePlay ~= "") then
			accountName = getLang("105270")
			if isIOS() then
				accountName = getLang("113900")
			end
		end

		if (self.m_optType == 1) then
			--绑定失败
			CCCommonUtilsForLua:call("flyText", getLang("105291"))
			self:changeAccountCancelCallback()
		elseif (self.m_optType == 2) then
			if (pStr == "105275") then
				CCCommonUtilsForLua:call("flyText", getLang("105275", accountName))
			elseif (pStr == "E000000") then
				CCCommonUtilsForLua:call("flyText", getLang("E000000"))
			else
				local str = ""
				local name = ""
				local level = ""
				local serverId = ""
				local banReason = ""
				local errorCode = pStr
				local banTime = 0
				local gameUid = ""

				if (params:objectForKey("gameUserName")) then
					name = params:objectForKey("gameUserName"):getCString()
				end				
				if (params:objectForKey("gameUserLevel")) then
					level = params:objectForKey("gameUserLevel"):getCString()
				end
				if (params:objectForKey("serverId")) then
					serverId = params:objectForKey("serverId"):getCString()
				end
				if (params:objectForKey("banReason")) then
					banReason = params:objectForKey("banReason"):getCString()
				end
				if (params:objectForKey("banTime")) then
					local startTimeStamp = params:objectForKey("banTime"):intValue()
					local timeStamp = WorldController:call("getInstance"):call("getTime") / 1000
					banTime = startTimeStamp - timeStamp
				end
				if (params:objectForKey("uid")) then
					gameUid = params:objectForKey("uid"):getCString()
				end
				str = getLang(errorCode)
				str = str .. "\n" .. getLang("E100198", name) .. "\n" .. getLang("E100208", serverId) .. "\n"
				str = str .. getLang("E100209", level) .. "\n" .. getLang("E100210", getLang(banReason))

				if (banTime > 0) then
					GameController:call("getInstance"):call("showBanTimeAlert", str, banTime, banReason, 0, gameUid)
				else
					GameController:call("getInstance"):call("showBanAlert", str, banReason, gameUid)
				end	
			end

			self:changeAccountCancelCallback()
		end
	else
		CCSafeNotificationCenter:call("postNotification", "userBindBack", CCString:create("1"))
		local pGameUid = params:valueForKey("gameUid"):getCString()
		MyPrint("pGameUid", pGameUid)
		if (pGameUid ~= "") then
			--登录的账号 之前绑定过一个游戏账号， 返回改游戏账号数据了
			self.m_buildcode = ""
			if (params:objectForKey("buildcode")) then
				self.m_buildcode = params:objectForKey("buildcode"):getCString()
			end
			self.m_gameUid = pGameUid
			self.m_ip = params:valueForKey("ip"):getCString()
			self.m_port = tonumber(params:valueForKey("port"):getCString())
			self.m_zone = params:valueForKey("zone"):getCString()
			self.m_uuid = params:valueForKey("uuid"):getCString()
			--提示绑定失败
			if (self.m_optType == 1) then
				local platformName = ""
				if (self.m_facebook ~= "") then
					platformName = getLang("4100015")
				elseif (self.m_googlePlay ~= "") then
					platformName = getLang("4100016")
					if isIOS() then
						platformName = getLang("113900")
					end
				else
					if (self.m_bindPf == "weibo") then
						platformName = getLang("4100017")
					elseif (self.m_bindPf == "vk") then
						platformName = getLang("4100018")
					end
				end

				local conflictInfo = getLang("4100012", platformName)
				conflictInfo = conflictInfo .. "\n"
				conflictInfo = conflictInfo .. "          " .. getLang("108755") .. "  "
								.. params:valueForKey("serverId"):getCString() .. "\n"
				conflictInfo = conflictInfo .. "          " .. getLang("105297") .. "  "
								.. params:valueForKey("gameUserName"):getCString() .. "\n"
				conflictInfo = conflictInfo .. "          " .. getLang("105298") .. "  "
								.. params:valueForKey("gameUserLevel"):getCString() .. "\n"
				-- CCCommonUtilsForLua:call("flyText", conflictInfo)
				YesNoDialog:call("showYesDialog", conflictInfo)
				self:changeAccountCancelCallback()
			end
			--切换账号 提示 是否覆盖数据
			if (self.m_optType == 2) then
				local overrideInfo = getLang("105296") .. "\n"
				overrideInfo = overrideInfo .. "          " .. getLang("108755") .. "  "
								.. params:valueForKey("serverId"):getCString() .. "\n"
				overrideInfo = overrideInfo .. "          " .. getLang("105297") .. "  "
								.. params:valueForKey("gameUserName"):getCString() .. "\n"
				overrideInfo = overrideInfo .. "          " .. getLang("105298") .. "  "
								.. params:valueForKey("gameUserLevel"):getCString() .. "\n"
				overrideInfo = overrideInfo .. getLang("105286") .. "\n"
				local function yes()
					self:changeAccountOkCallback()
				end
				local function no()
					self:changeAccountCancelCallback()
				end

				YesNoDialog:show(overrideInfo, yes, 0, false, no)
			end
		else
--          如果是绑定账号，就是绑定成功
--          如果是切换账号，就提示切换失败
			local status = params:valueForKey("status"):intValue()
			MyPrint("status", status)
			--if (status == 0) then status = false end
			if (status > 0) then
				CCUserDefault:sharedUserDefault():setStringForKey("custom_uid", "")
				CCUserDefault:sharedUserDefault():flush()
				if (status == 1) then
					CCCommonUtilsForLua:call("flyText", "email not confirm!")
					CCSafeNotificationCenter:call("postNotification", "UserBindOK")
				elseif (status == 2) then
					CCCommonUtilsForLua:call("flyText", "passsword error!")
					CCSafeNotificationCenter:call("postNotification", "UserBindOK")
				else
					--do nothing
				end
			else
				if (self.m_optType == 1) then
				--绑定成功
					local _fbUid = CCUserDefault:sharedUserDefault():getStringForKey("tmpFaceBook_uid", "")
					local _gpUid = CCUserDefault:sharedUserDefault():getStringForKey("tmpGooglePlay_uid", "")
					if ( (self.m_facebook ~= "" or _fbUid ~= "") and self.m_googlePlay == "" and self.m_bindPf == "" ) then
						if (self.m_facebook ~= "") then
							CCUserDefault:sharedUserDefault():setStringForKey("facebookUserID", self.m_facebook)
							CCUserDefault:sharedUserDefault():flush()
						else
							CCUserDefault:sharedUserDefault():setStringForKey("facebookUserID", _fbUid)
						end

						local fbName = CCUserDefault:sharedUserDefault():getStringForKey("tmpFaceBook_Name", "")
						if (fbName ~= "") then
							CCUserDefault:sharedUserDefault():setStringForKey("FaceBook_Name", fbName)
							CCUserDefault:sharedUserDefault():flush()
						end
					end

					if ( (self.m_googlePlay ~= "" or _gpUid ~= "") and self.m_facebook == "" and self.m_bindPf == "" ) then
						if (self.m_googlePlay ~= "") then
							CCUserDefault:sharedUserDefault():setStringForKey("googlePlayID", self.m_googlePlay)
							CCUserDefault:sharedUserDefault():flush()
						else
							CCUserDefault:sharedUserDefault():setStringForKey("googlePlayID", _gpUid)
							CCUserDefault:sharedUserDefault():flush()
						end

						local gpName = CCUserDefault:sharedUserDefault():getStringForKey("tmpGooglePlayName", "")
						if (gpName ~= "") then
							CCUserDefault:sharedUserDefault():setStringForKey("googlePlayName", gpName)
							CCUserDefault:sharedUserDefault():flush()
						end
					end

					if (self.m_bindPf ~= "") then
						local pf = CCCommonUtilsForLua:call("getBindType", self.m_bindPf)
						local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
						local platFormBindInfo = playerInfo:toTable("m_platFormBindInfo")
						platFormBindInfo = platFormBindInfo["m_platFormBindInfo"]
						dump(platFormBindInfo)
						if (platFormBindInfo and platFormBindInfo[pf]) then
							local info = platFormBindInfo[pf]
							info:setProperty("bindPf", self.m_bindPf)
							info:setProperty("bindId", self.m_bindId)
							info:call("setBindName", self.m_bindName)
						end
					end

					local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
					playerInfo:setProperty("bindFlag", true)
					CCCommonUtilsForLua:call("flyHint", "", "", getLang("105290"))
					CCSafeNotificationCenter:call("postNotification", "UserBindOK")
					--todo shp AppLibHelper
					local eTriggerEventPromotion_CompletedRegist = 5
					AppLibHelper:call("triggerEventPromotionForAdwords", eTriggerEventPromotion_CompletedRegist)	
				else
					YesNoDialog:show(getLang("105299"))
					self:changeAccountCancelCallback()
					
				end
			end
		end
	end
	return true
end

function UserBindCmd:changeAccountOkCallback()
	self:retain()
	local scheduleCallback = function()
		self:onEnterFrame()
	end
	self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(scheduleCallback ,1.0, false))
end

function UserBindCmd:changeAccountSecondOkCallback()
	local fbName = CCUserDefault:sharedUserDefault():getStringForKey("tmpFaceBook_Name", "")
	CCUserDefault:sharedUserDefault():setStringForKey("FaceBook_Name", fbName)
	CCUserDefault:sharedUserDefault():setStringForKey("facebookUserID", self.m_facebook)
	CCUserDefault:sharedUserDefault():setStringForKey("googlePlayID", self.m_googlePlay)
	CCUserDefault:sharedUserDefault():setStringForKey("game_uid", self.m_gameUid)
	CCUserDefault:sharedUserDefault():setStringForKey("buildcode", self.m_buildcode)
	CCUserDefault:sharedUserDefault():setStringForKey("account_ip", self.m_ip)
	CCUserDefault:sharedUserDefault():setStringForKey("account_port", self.m_port)
	CCUserDefault:sharedUserDefault():setStringForKey("account_zone", self.m_zone)
	CCUserDefault:sharedUserDefault():setStringForKey("account_uuid", self.m_uuid)

	if (CCCommonUtilsForLua:call("getIsUseDES")) then
		--todo shp DESUserDefault
		DESUserDefault:call("setValueForKey", "buildcode", self.m_buildcode)
		DESUserDefault:call("setValueForKey", "game_uid", self.m_gameUid)
		DESUserDefault:call("setValueForKey", "account_uuid", self.m_uuid)
	end

	CCUserDefault:sharedUserDefault():flush()
	--to do global function
	CCDeviceForLua:call("cancelNotice", -1)

	require "game.command.UserCleanPostCmd"
	local cmd = UserCleanPostCmd.create()
	cmd:send()

	luaCallChatServiceCocos2dx()

	--todo shp UseNewNet
	--默认为true
	local UseNewNet = true
	if (UseNewNet) then
		GameController:call("getInstance"):call("ResetGame")
	else
		assert(0)
	end
end

function UserBindCmd:changeAccountCancelCallback()
	if (self.m_facebook ~= "") then
		CCSafeNotificationCenter:call("postNotification", "UserBindCancel", CCString:create("fb"))
	elseif (self.m_googlePlay ~= "") then
		CCSafeNotificationCenter:call("postNotification", "UserBindCancel", CCString:create("gp"))
	elseif (self.m_mail ~= "") then
		CCUserDefault:sharedUserDefault():setStringForKey("custom_uid", "")
		CCSafeNotificationCenter:call("postNotification", "UserBindCancel", CCString:create("cu"))
	end
	CCUserDefault:sharedUserDefault():flush()
end

function UserBindCmd:continueAccountOKCallback()
	--取消绑定
	local tbl = {}
	tbl.googlePlay = self.m_googlePlay
	tbl.facebook = self.m_facebook
	tbl.device = ""
	tbl.mail = ""
	tbl.pass = ""
	tbl.optType = 3
	tbl.preUid = ""
	tbl.googlePlayName = ""
	tbl.facebookName = ""
	tbl.preName = ""
	tbl.bindPf = ""
	tbl.bindId = ""
	tbl.bindName = ""
	tbl.inputCode = ""
	tbl.accessToken = ""

	local cmd = UserBindCmd.create(tbl)
	cmd:send()
end

function UserBindCmd:cancelContinueAccountOkCallback()
	self:changeAccountCancelCallback()
end

function UserBindCmd:onEnterFrame(t)
	local function yse()
		self:changeAccountSecondOkCallback()
	end
	local function no()
		self:changeAccountCancelCallback()
	end
	YesNoDialog:show(getLang("105294"), yes, 0, false, no)
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
	self:release()
end
