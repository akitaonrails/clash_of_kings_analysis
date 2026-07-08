local UserSettingController = {}

function UserSettingController.purge()
    UserSettingController.settingData = nil
    UserSettingController.serverData = nil
end

function UserSettingController.parseData(dict)
    local funcList = dict:objectForKey("funcList")
    if funcList ~= nil then
        local tblfuncList = arrayToLuaTable(funcList)
        UserSettingController.serverData = {}
        for _, data in pairs(tblfuncList) do
            if data.functionName and data.status then
                UserSettingController.serverData[data.functionName] = tonumber(data.status) or 0
            end
        end
        CCSafeNotificationCenter:postNotification("UserSettingController.refreshData")
    end
end

function UserSettingController.getXmlData()
    if UserSettingController.settingData == nil then
        UserSettingController.settingData = {}
        local xml = CCCommonUtilsForLua:getGroupByKey("setting_config")
        for key, data in pairs(xml) do
            UserSettingController.settingData[data.setting_key] = data
        end
    end

    return UserSettingController.settingData
end

local setUserSettingCmd = class("setUserSettingCmd", LuaCommandBase)
function setUserSettingCmd.create(key, value)
    local ret = setUserSettingCmd.new()
    ret:initWithName("user.server.setting")
    ret:putParam("functionName", CCString:create(tostring(key)))
    ret:putParam("status", CCInteger:create(tonumber(value)))
    return ret
end

function setUserSettingCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if tbl.success == "1" then
        local data = tbl.infoDic
        if data.functionName and data.status then
            UserSettingController.serverData[data.functionName] = tonumber(data.status) or 0
        end
        CCSafeNotificationCenter:postNotification("UserSettingController.refreshData")
    end
    return true
end

function UserSettingController.checkByOpen(switchKey)
    UserSettingController.getXmlData()
    local data = UserSettingController.settingData[switchKey]
    if data == nil then
        return false
    else
        if data.function_on and data.function_on ~= "" and not CCCommonUtilsForLua:isFunOpenByKey(data.function_on) then
            return false
        end

        if data.pre_setting_key and data.pre_setting_key ~= "" and not UserSettingController.getUserSettingByKey(data.pre_setting_key) then
            return false
        end

        if data.upServer == "1" then
            if UserSettingController.serverData and UserSettingController.serverData[switchKey] then
                -- 需要同步服务器数据的，必须依赖于服务器数据，才认为成功！
                return true
            else
                return false
            end
        else
            return true
        end
    end
end

function UserSettingController.getUserSettingByKey(switchKey)
    UserSettingController.getXmlData()
    local data = UserSettingController.settingData[switchKey]
    if data == nil then
        return false
    end

    if data.function_on and data.function_on ~= "" and not CCCommonUtilsForLua:isFunOpenByKey(data.function_on) then
        -- 有开关配置，且开关未开，则跳过
        return false
    end
    if data.upServer == "1" then
        if UserSettingController.serverData == nil 
            or UserSettingController.serverData[switchKey] == nil
            then
            -- 服务器数据未返回，返回关闭
            return false
        end

        --【Awen】如果配置vip限制
        if data.vip then
            if GlobalDataCtr.getPlayerVipLevel() < atoi(data.vip) then
                return false
            end
        end

        -- 服务器数据存在，直接返回结果
        return UserSettingController.serverData[switchKey] == 1
    end

    -- 服务器数据不存在，走自己配置
    local result = 0
    local signKey = GlobalDataCtr.getUuid()..data.setting_key
    result = cc.UserDefault:getInstance():getIntegerForKey(signKey, tonumber(data.defult_value) or 0)
    return result == 1
end

-- 是否可以切换设置
function UserSettingController.canSetUserSettingByKey(switchKey)
    if UserSettingController.serverData and UserSettingController.serverData[switchKey] ~= nil then
        local data = UserSettingController.settingData[switchKey]
        --【Awen】如果配置vip限制
        if data and data.vip then
            if GlobalDataCtr.getPlayerVipLevel() < atoi(data.vip) then
                -- 173100=该功能将在您的VIP等级达到{0}后开启\n点击按钮立即前往提高VIP等级！
                local function confirm()
                    local vipView = Drequire("game.Vip.VipDetailView"):create()
                    PopupViewController:addPopupInView(vipView)
                end

                local view = YesNoDialog:show(getLang("173100", data.vip), confirm)
                YesNoDialog:showCancelButton(view)                
                return false
            end
        end
    end
    return true
end

function UserSettingController.setUserSettingByKey(switchKey, value)
    UserSettingController.getXmlData()

    if UserSettingController.serverData and UserSettingController.serverData[switchKey] ~= nil then
        -- 服务器数据存在，直接处理服务器数据
        UserSettingController.serverData[switchKey] = value
        -- TODO告知服务器数据
        local cmd = setUserSettingCmd.create(switchKey, value)
        cmd:send()
        return
    end

    local data = UserSettingController.settingData[switchKey]
    if data then
        local key = GlobalDataCtr.getUuid()..switchKey
        cc.UserDefault:getInstance():setIntegerForKey(key, value)
        if data.notify_native == "1" then
            local dict = CCDictionary:create() 
            dict:setObject(CCString:create("UserSettingNotify"), "name")
            dict:setObject(CCString:create(data.setting_key), "keyName")
            dict:setObject(CCString:create(data.notify_native), "notify_native")
            dict:setObject(CCString:create(tostring(value)), "keyState")
            LuaController:call("getNotifyInLua", dict)
        end
    end
end

function UserSettingController.checkHideInCrossServer(data)
    local isHide = data.hideServerType and atoi(data.hideServerType) == GlobalData:call("shared"):getProperty("serverType")
    return isHide
end


-- function UserSettingController.getUserSettingByKey(switchKey)
--     if UserSettingController.settingData == nil then
--         UserSettingController.settingData = {}
--         local xml = CCCommonUtilsForLua:getGroupByKey("setting_config")
--         for key, data in pairs(xml) do
--             UserSettingController.settingData[data.setting_key] = data
--         end
--     end

--     local result = 0
--     local data = UserSettingController.settingData[switchKey]
--     if data then
--         if data.function_on and data.function_on ~= "" and not CCCommonUtilsForLua:isFunOpenByKey(data.function_on) then
--             -- 有开关配置，且开关未开，则跳过
--         else
--             local signKey = GlobalDataCtr.getUuid()..data.setting_key
--             result = cc.UserDefault:getInstance():getIntegerForKey(signKey, tonumber(data.defult_value) or 0)
--         end
--     end
--     -- dump(result, "UserSettingController.getUserSettingByKey switchKey["..switchKey.."] result is: ")
--     return result == 1
-- end

return UserSettingController
