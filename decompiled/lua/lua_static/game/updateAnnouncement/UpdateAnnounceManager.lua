UpdateAnnounceManager = UpdateAnnounceManager or {}

UpdateAnnounceType = 
{
    DragonTower = 1, --龙塔
    HeroTower = 2, --英雄试练
}

--------------------------- 发送查找请求 Start ---------------------------
local UpdateAnnounceCmd = class("UpdateAnnounceCmd", LuaCommandBase)
function UpdateAnnounceCmd.create(announceType, announceId)
    local ret = UpdateAnnounceCmd.new()
    ret:initWithName("add.update.show")
    ret:putParam("type", CCString:create(announceType))
    ret:putParam("content", CCString:create(announceId))
    ret.announceType = announceType
    ret.announceId = announceId
    return ret
end

function UpdateAnnounceCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "add.update.show" then
        return false
    end

    MyPrint("UpdateAnnounceCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local params = dictToLuaTable(params)
    if nil ~= params.errorCode and params.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(params.errorCode))
        return true
    end

    MyPrint("UpdateAnnounceCmd self.announceType is "..tostring(self.announceType))
    MyPrint("UpdateAnnounceCmd self.announceId is "..tostring(self.announceId))
    UpdateAnnounceManager.setShowedAnnounce(self.announceType,self.announceId)

    return true
end
--------------------------- 发送查找请求 End ---------------------------

function UpdateAnnounceManager.ShowAnnounce(announceType, announceId)
    MyPrint("UpdateAnnounceManager.ShowAnnounce")
    if type(announceType) ~= "string" then
        MyPrint("type error")
        return
    end
    if type(announceId) ~= "string" then
        MyPrint("itemId error")
        return
    end

    local UpdateAnnounceCmd = UpdateAnnounceCmd.create(announceType, announceId)
    UpdateAnnounceCmd:send()
end

function UpdateAnnounceManager.initConfig(params)
    MyPrint("UpdateAnnounceManager.initConfig", params)

    if params == nil then
        return
    end

    local showArray = params:objectForKey("showArray")
    MyPrint("UpdateAnnounceManager.initConfig showArray is ", showArray)
    if showArray ~= nil then
        showArray = tolua.cast(showArray, "CCArray")
        if showArray ~= nil then
            showArray = arrayToLuaTable(showArray)
            if showArray ~= nil then
                UpdateAnnounceManager.showedAnnounce = {}
                for i=1,#showArray do
                    local showTbl = showArray[i]
                    if type(showTbl) == "table" then
                        local showAnnounce = tostring(showTbl.content)
                        local showType = tostring(showTbl.type)
                        UpdateAnnounceManager.showedAnnounce[showType] = showAnnounce
                    end                        
                end
            end
        end
    end
end

function UpdateAnnounceManager.purge()
    UpdateAnnounceManager.showedAnnounce = nil
end

function UpdateAnnounceManager.getShowedAnnounceIdByType(announceType)
    if UpdateAnnounceManager.showedAnnounce[announceType] == nil then
        return ""
    end

    return UpdateAnnounceManager.showedAnnounce[announceType]
end

function UpdateAnnounceManager.setShowedAnnounce(announceType,announceId)
    if UpdateAnnounceManager.showedAnnounce[announceType] == nil or UpdateAnnounceManager.showedAnnounce[announceType] == "" then
        UpdateAnnounceManager.showedAnnounce[announceType] = announceId
    else
        UpdateAnnounceManager.showedAnnounce[announceType] = UpdateAnnounceManager.showedAnnounce[announceType]..";"..announceId
    end
end

function UpdateAnnounceManager.haveUnshowAnnounce(params)
    local data = {}
    local announceType = tostring(params.announceType)
    local showedAnnounce = UpdateAnnounceManager.getShowedAnnounceIdByType(announceType)
    local now = LuaController:call("getTimeStamp")

    local announceTotalVec = CCCommonUtilsForLua:getGroupByKey("pve_update")
    if announceTotalVec ~= nil then
        for k,v in pairs(announceTotalVec) do
            if announceType == v.type and string.find(showedAnnounce, k) == nil then
                if CCCommonUtilsForLua:call("checkVersion", tostring(v.version)) then
                    local startTime = tonumber(v.start_time)
                    local endTime = tonumber(v.end_time)
                    if now >= startTime and now <= endTime then
                        MyPrint("UpdateAnnounceManager.haveUnshowAnnounce return true")
                        return true
                    end
                end
            end
        end
    end
    MyPrint("UpdateAnnounceManager.haveUnshowAnnounce return false")
    return false
end

return UpdateAnnounceManager




