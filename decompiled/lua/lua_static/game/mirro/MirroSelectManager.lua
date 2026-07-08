MirroSelectManager = MirroSelectManager or {}

MirroSelectType = 
{
    SOLDIER = -2, -- 部队战斗力
    CIVFORTRESS = -1, -- 文明堡垒
    WOOD = 0, -- 木
    STONE = 1, -- 银
    IRON = 2, -- 铁
    FOOD = 3, -- 粮
}

--------------------------- 发送查找请求 Start ---------------------------
local MirroSelectCmd = class("MirroSelectCmd", LuaCommandBase)
function MirroSelectCmd.create(type, itemUUid,typeDialog, cmdName, isNewMirror, itemId)
    local ret = MirroSelectCmd.new()
    cmdName = cmdName or "search.user.byresource"
    ret:initWithName(cmdName)
    ret:putParam("type", CCInteger:create(type))
    ret:putParam("itemUUid", CCString:create(itemUUid))
    ret:putParam("typeName", CCString:create(typeDialog))--按照语言分类“秘银”
    ret:putParam("isNewMirror", CCBool:create(isNewMirror or false))
    if isNewMirror then
        ret:putParam("itemId", CCInteger:create(itemId))
    end
    return ret
end

function MirroSelectCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    --  MyPrint("MirroSelectCmd:handleReceive 111111")
    if cmdname ~= self.name then
        return false
    end

    -- MyPrint("MirroSelectCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        dump("MirroSelectCmd.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local params = dictToLuaTable(params)
    if nil ~= params.errorCode and params.errorCode ~= "" then
        dump(params.errorCode,"MirroSelectCmd.create errorCode...")
        LuaController:flyHint("", "", getLang(params.errorCode))
        CCSafeNotificationCenter:call("postNotification", "mirro_select_close")
        return true
    end
    -- dump(params,"MirroSelectCmd:handleReceive: ")

    -- 211146 老魔镜     36006207 新魔镜
    local isNewMirror = params.infoDic.isNewMirror
    local itemId = isNewMirror and params.infoDic.itemId or 211146
    local toolInfo = ToolController:call("getToolInfoForLua", itemId)
    if toolInfo == nil then
        MyPrint("MirroSelectCmd refresh count fail with itemId "..tostring(itemId))
    else
        local toolNum = toolInfo:call("getCNT")
        toolInfo:call("setCNT", toolNum - 1)
        -- MyPrint("MirroSelectCmd refresh count success with itemId "..tostring(itemId))
        CCSafeNotificationCenter:call("postNotification", "msg.tool.change")
        CCSafeNotificationCenter:call("postNotification", "msg_refreash_tool_data")
    end

    CCSafeNotificationCenter:call("postNotification", "mirro_select_refresh", dict)
    return true
end
--------------------------- 发送查找请求 End ---------------------------

function MirroSelectManager.searchMirro( idType, itemUUid,typeName, isNewMirror, itemId)
    -- MyPrint("MirroSelectManager.searchMirro")
    if type(idType) ~= "number" then
        MyPrint("type error")
        return
    end
    if type(itemUUid) ~= "string" then
        MyPrint("itemUUid error")
        return
    end
    if type(typeName) ~= "string" then
        MyPrint("typeName error")
        return
    end

    -- MyPrint("MirroSelectManager idType: "..idType.."itemUUid: "..itemUUid.."typeName: "..typeName)

    local cmdName = "search.user.byresource"
    -- if idType == MirroSelectType.CIVFORTRESS then
    --     cmdName = "search.civilization.castle"
    -- end

    local MirroSelectCmd = MirroSelectCmd.create(idType, itemUUid,typeName, cmdName, isNewMirror, itemId)
    MirroSelectCmd:send()
end

function MirroSelectManager.getNameBySearchType(searchType)
    local name = "107511"
    if searchType == MirroSelectType.IRON then
        name = "107513"
    elseif searchType == MirroSelectType.FOOD then
        name = "107514"
    elseif searchType == MirroSelectType.STONE then
        name = "107512"
    elseif searchType == MirroSelectType.CIVFORTRESS then
        name = "310001"
    elseif searchType == MirroSelectType.SOLDIER then
        name = "105024" -- 105024=部队战斗力
    end
    return name
end


function MirroSelectManager.getPicBySearchType(searchType)
    local pic = "ui_wood_new.png"
    if searchType == MirroSelectType.IRON then
        pic = "ui_iron_new.png"
    elseif searchType == MirroSelectType.FOOD then
        pic = "ui_food_new.png"
    elseif searchType == MirroSelectType.STONE then
        pic = "ui_stone_new.png"
    elseif searchType == MirroSelectType.CIVFORTRESS then
        pic = "jiejing001.png"
    elseif searchType == MirroSelectType.SOLDIER then
        pic = "ico107009_small_0.png"
    end
    return pic
end

function MirroSelectManager.getUnlockLevelBySearchType(searchType)
    local unlockLevel = MirroSelectManager.woodUnlockLevel
    if searchType == MirroSelectType.IRON then
        unlockLevel = MirroSelectManager.ironUnlockLevel
    elseif searchType == MirroSelectType.FOOD then
        unlockLevel = MirroSelectManager.foodUnlockLevel
    elseif searchType == MirroSelectType.STONE then
        unlockLevel = MirroSelectManager.stoneUnlockLevel
    elseif searchType == MirroSelectType.CIVFORTRESS then
        unlockLevel = 10
    elseif searchType == MirroSelectType.SOLDIER then
        unlockLevel = 0
    end
    return unlockLevel
end

function MirroSelectManager.initMirroConfig(params, dataConfig)
    if params == nil then
        return
    end

    if dataConfig ~= nil then
        local mirroDataConfig = dataConfig:objectForKey("magic_mirror")
        if nil ~= mirroDataConfig then
            mirroDataConfig = tolua.cast(mirroDataConfig, "CCDictionary")
            if nil ~= mirroDataConfig then
                mirroDataConfig = dictToLuaTable(mirroDataConfig)
                if nil ~= mirroDataConfig then
                    MirroSelectManager.mirroMaxUseTime = tonumber(mirroDataConfig.k1) --可使用总次数
                    MirroSelectManager.woodUnlockLevel = tonumber(mirroDataConfig.k2)
                    MirroSelectManager.foodUnlockLevel = tonumber(mirroDataConfig.k3)
                    MirroSelectManager.ironUnlockLevel = tonumber(mirroDataConfig.k4)
                    MirroSelectManager.stoneUnlockLevel = tonumber(mirroDataConfig.k5)
                end
            end
        end
    end

    local mixedInfo = params:objectForKey("mixedInfo")
    if mixedInfo ~= nil then
        mixedInfo = tolua.cast(mixedInfo, "CCDictionary")
        local mirrorFindCount = mixedInfo:objectForKey("mirrorFindCount")
        if nil ~= mirrorFindCount then
            MirroSelectManager.mirroFindCount = mixedInfo:valueForKey("mirrorFindCount"):intValue() --当前已使用次数
        end

        local sendRedPacketLimit = mixedInfo:objectForKey("sendRedPacketLimit")
        if nil ~= sendRedPacketLimit then
            local limit = mixedInfo:valueForKey("sendRedPacketLimit"):intValue() or 0
            PlayerInfoController:setRedPackState(limit)
        end
    end
end

function MirroSelectManager.purge()
    MirroSelectManager.mirroMaxUseTime = nil
    MirroSelectManager.woodUnlockLevel = nil
    MirroSelectManager.foodUnlockLevel = nil
    MirroSelectManager.ironUnlockLevel = nil
    MirroSelectManager.stoneUnlockLevel = nil
    MirroSelectManager.mirroFindCount = nil
end

function MirroSelectManager.getMinUnlockLevel()
    local unlockLevel = MirroSelectManager.woodUnlockLevel
    unlockLevel = math.min(unlockLevel, MirroSelectManager.foodUnlockLevel)
    unlockLevel = math.min(unlockLevel, MirroSelectManager.ironUnlockLevel)
    unlockLevel = math.min(unlockLevel, MirroSelectManager.stoneUnlockLevel)
    return unlockLevel
end

return MirroSelectManager




