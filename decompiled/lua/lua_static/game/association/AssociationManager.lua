local AssociationManager = AssociationManager or {}
local AssociationMap = AssociationMap or {}

function AssociationManager.initAssoConfig(params, dataConfig)
    if params == nil then
        return
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local pDict = params:valueForKey("phoneNumber")
    if (pDict) then
        local phoneNumber = pDict:getCString()
        if (phoneNumber ~= "") then
            MyPrint("associationPhone", phoneNumber)
            playerInfo:setProperty("associationPhone", phoneNumber)
        end
    end

    local eDict = params:valueForKey("email")
    if (eDict) then
        local email = eDict:getCString()
        if (email ~= "") then
            MyPrint("associationEmail", email)
            playerInfo:setProperty("associationEmail", email)
        end
    end

    if dataConfig ~= nil then
        local bindPhoneDataConfig = dataConfig:objectForKey("phone_bind")
        if nil ~= bindPhoneDataConfig then
        	bindPhoneDataConfig = tolua.cast(bindPhoneDataConfig, "CCDictionary")
        	if nil ~= bindPhoneDataConfig then
        		bindPhoneDataConfig = dictToLuaTable(bindPhoneDataConfig)
        		if nil ~= bindPhoneDataConfig then
        			AssociationManager.phoneCodeInterval = tonumber(bindPhoneDataConfig.k5) --手机验证码获取间隔
                    AssociationManager.phoneRewardCost = tostring(bindPhoneDataConfig.k9) --手机关联奖品价值
                    AssociationManager.phoneAssociateLimit = tostring(bindPhoneDataConfig.k10) --手机关联游戏账号上限 
                    MyPrint("AssociationManager.phoneAssociateLimit", AssociationManager.phoneAssociateLimit)

                    local temp = GlobalData:call("shared"):getProperty("phoneChannelWhiteList")
                    if (#temp == 0) then
                        GlobalData:call("shared"):setProperty("phoneChannelWhiteList", string.split(tostring(bindPhoneDataConfig.k1), ";"))
                    end

                    local temp = GlobalData:call("shared"):getProperty("phoneCountryBlackList")
                    if (#temp == 0) then
                        GlobalData:call("shared"):setProperty("phoneCountryBlackList", string.split(tostring(bindPhoneDataConfig.k2), ";"))
                    end
                end
        	end
        end
        
        local bindMailDataConfig = dataConfig:objectForKey("mail_bind")
        if nil ~= bindMailDataConfig then
            bindMailDataConfig = tolua.cast(bindMailDataConfig, "CCDictionary")
            if nil ~= bindMailDataConfig then
                bindMailDataConfig = dictToLuaTable(bindMailDataConfig)
                if nil ~= bindMailDataConfig then
                    AssociationManager.emailk6r = tostring(bindMailDataConfig.k6)
                    AssociationManager.emailk10r = tostring(bindMailDataConfig.k10)

                    AssociationManager.mailAssociateLimit = tostring(bindMailDataConfig.k7) --邮箱关联游戏账号上限
                    AssociationManager.emailCodeInterval = tostring(bindMailDataConfig.k8) --邮箱验证码获取间隔
                    MyPrint("AssociationManager.mailAssociateLimit", AssociationManager.mailAssociateLimit)
                    local temp =  GlobalData:call("shared"):getProperty("emailChannelWhiteList")
                    if (#temp == 0) then
                        GlobalData:call("shared"):setProperty("emailChannelWhiteList", string.split(tostring(bindMailDataConfig.k1), ";"))
                    end

                    local temp = GlobalData:call("shared"):getProperty("emailCountryBlackList")
                    if (#temp == 0) then
                        GlobalData:call("shared"):setProperty("emailCountryBlackList", string.split(tostring(bindMailDataConfig.k2), ";"))
                    end
                end
            end
        end

        local bindRewardDataConfig = dataConfig:objectForKey("bind_reward_disable")
        if nil ~= bindRewardDataConfig then
            bindRewardDataConfig = tolua.cast(bindRewardDataConfig, "CCDictionary")
            if nil ~= bindRewardDataConfig then
                bindRewardDataConfig = dictToLuaTable(bindRewardDataConfig)
                if nil ~= bindRewardDataConfig then
                    AssociationManager.blackChannelList = string.split(tostring(bindRewardDataConfig.k1), ";") --黑名单渠道
                    AssociationManager.blackCountryList = string.split(tostring(bindRewardDataConfig.k2), ";") --黑名单国家
                end
            end
        end
    end
end

function AssociationManager.getPhoneBindLimit()
    return AssociationManager.phoneAssociateLimit or "3"
end

function AssociationManager.getMailBindLimit()
    return AssociationManager.mailAssociateLimit or "3"
end

function AssociationManager.getPhoneCodeInterval()
	return AssociationManager.phoneCodeInterval or 60
end

function AssociationManager.getEmailCodeInterval()  
    return AssociationManager.emailCodeInterval or 60
end

function AssociationManager.setAssociationMap(key, _type)
    --[[下次请求间隔增加1秒 防止服务器冷却时间未到]]
    if (_type == 1) then
        AssociationMap[key] = math.floor(GlobalData:call("getTimeStamp") + AssociationManager.getPhoneCodeInterval()) + 1
    elseif (_type == 2) then
        AssociationMap[key] = math.floor(GlobalData:call("getTimeStamp") + AssociationManager.getEmailCodeInterval()) + 1
    end
end

function AssociationManager.getAssociationMap(key)
    return AssociationMap[key]
end

function AssociationManager.isCodeOutdata(key) 
    if (AssociationMap[key] == nil) then return true end
    local current = math.floor(GlobalData:call("getTimeStamp"))
    return current >= AssociationMap[key]
end

function AssociationManager.getRewardBlackChannelList()
	return AssociationManager.blackChannelList
end

function AssociationManager.getRewardBlackCountryList()
	return AssociationManager.blackCountryList
end

function AssociationManager.getPhoneRewardCost()
    return AssociationManager.phoneRewardCost or "0.99"
end

function AssociationManager.getEmailRewardCost()
    --当 能同时关联手机、邮箱 的情况下，显示K10
    --当 只能关联邮箱的情况下，显示K6
    local phoneOpen = AssociationManager.isPhoneAssoOpen()
    local emailOpen = AssociationManager.isEmailAssoOpen()

    if (phoneOpen and emailOpen) then
        return AssociationManager.emailk10r
    else
        return AssociationManager.emailk6r
    end
end

function AssociationManager.getRewardCost(_type)
    if (_type == 1) then
        return AssociationManager.getPhoneRewardCost()
    else
        return AssociationManager.getEmailRewardCost()
    end
end

function AssociationManager.isRewardShow()
	local showReward = CCCommonUtilsForLua:isFunOpenByKey("bind_reward_open")

	if showReward then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		--注册国家
		local country = playerInfo:call("getRegCountry")
		local channel = GlobalData:call("shared"):getProperty("analyticID")
		MyPrint("country, channel", country, channel)

		for k, v in pairs(AssociationManager.blackCountryList or {}) do
			if (v == country) then return false	end
		end

		for k, v in pairs(AssociationManager.blackChannelList or {}) do
			if (v == channel) then return false end
		end

		return true
	else
		return false
	end
end

function AssociationManager.isPhoneAssoOpen()
    local open = CCCommonUtilsForLua:isFunOpenByKey("phone_bind_open")

    if open then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        --注册国家
        local country = playerInfo:call("getRegCountry")
        local channel = GlobalData:call("shared"):getProperty("analyticID")
        MyPrint("country, channel", country, channel)

        local condtion1 = false
        local condtion2 = true

        local whiteList = GlobalData:call("shared"):getProperty("phoneChannelWhiteList")
        local blackList = GlobalData:call("shared"):getProperty("phoneCountryBlackList")
        for k, v in pairs(whiteList or {}) do
            if (v == channel) then 
                condtion1 = true
                break
            end
        end

        for k, v in pairs(blackList or {}) do
            if (v == country) then 
                condtion2 = false
                break 
            end
        end

        return condtion1 and condtion2
    else
        return false
    end 
end

function AssociationManager.isEmailAssoOpen()
    local open = CCCommonUtilsForLua:isFunOpenByKey("mail_bind_open")

    if open then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        --注册国家
        local country = playerInfo:call("getRegCountry")
        local channel = GlobalData:call("shared"):getProperty("analyticID")
        MyPrint("country, channel", country, channel)

        local condtion1 = false
        local condtion2 = true

        local whiteList = GlobalData:call("shared"):getProperty("emailChannelWhiteList")
        local blackList = GlobalData:call("shared"):getProperty("emailCountryBlackList")
        for k, v in pairs(whiteList or {}) do
            if (v == channel) then 
                condtion1 = true
                break
            end
        end

        for k, v in pairs(blackList or {}) do
            if (v == country) then 
                condtion2 = false
                break 
            end
        end

        return condtion1 and condtion2
    else
        return false
    end 
end

function AssociationManager:getAssoEmailPush(dict)
	-- local dict = tolua.cast(dict, "CCDictionary")
 --    if dict:valueForKey("email") then
 --    	local email = dict:valueForKey("email"):getCString()
 --    	MyPrint("email", email)
 --    	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
 --    	playerInfo:setProperty("associationEmail", email)

 --    	CCCommonUtilsForLua:call("flyHint", "", "", getLang("114059"))
 --    end
end

return AssociationManager
