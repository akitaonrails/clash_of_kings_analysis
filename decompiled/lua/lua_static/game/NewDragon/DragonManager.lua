-- 龙交互管理器
DragonManager = DragonManager or {}
DragonManager.dragonEffMap = {}     --驻守龙作用号
require("game.NewDragon.DragonConst")
require("game.NewDragon.DragonCommand")
-------------------------------------------------------------------------------------------------------
-- DragonSkillInfo数据结构
-- uuid                 唯一标识
-- skillId              配置ID
-- level                等级
-- exp                  经验
-- totalExp             总经验
-- ownerId              使用者
-- index                所在栏位
-- state                状态
-- lock                 加锁状态（1为加锁，0为没加锁）

-- DragonInfo数据结构
-- itemId               配置ID
-- baseId               基础ID
-- uuid                 唯一标识
-- dragonState          状态
-- friendly             友好度
-- leftClickBubbleTimes 当天剩余气泡点击次数
-- nextClickBubbleTime  下次可点击气泡时间
-- incubateEndTime      孵化结束时间
-- useFlag              激活标识
-- exp                  经验
-- power                战斗力
-- inMarch              出征标识
-- nickName             昵称
-- skillInfo            技能(用|分隔)
-- commInfo             交流信息
-- {commType = endTime;}交流类型|结束时间
-- exploreState         游历状态
-- exploreType          游历类型(共4种类型 每种类型对应不同的游历时间)
-- exploreEndTime       游历结束时间
-- exploreReward        游历奖励
-- order                排序
-- obtain               拥有标识
-- skill8EndTime        技能8的结束时间

local DragonState = {
    Dragon_UnActive = 0, -- 未激活
    Dragon_Hatching = 1, -- 孵化中
    Dragon_Hatched  = 2,  -- 孵化完成
    Dragon_Normal   = 3,   -- 正常状态
};
function DragonManager.createDragonInfo(params)
    local info = {}
    info.itemId = ""
    if params:objectForKey("itemId") then
        info.itemId = params:valueForKey("itemId"):getCString()
    end
    info.uuid = ""
    if params:objectForKey("uuid") then
        info.uuid = params:valueForKey("uuid"):getCString()
    end
    info.dragonState = DragonState.UnActive
    if params:objectForKey("dragonState") then
        info.dragonState = tonumber(params:valueForKey("dragonState"):getCString())
    end
    info.friendly = 0
    if params:objectForKey("friendly") then
        info.friendly = tonumber(params:valueForKey("friendly"):getCString())
    end
    info.leftClickBubbleTimes = 0
    if params:objectForKey("leftClickBubbleTimes") then
        info.leftClickBubbleTimes = tonumber(params:valueForKey("leftClickBubbleTimes"):getCString())
    end
    info.nextClickBubbleTime = 0
    if params:objectForKey("nextClickBubbleTime") then
        info.nextClickBubbleTime = tonumber(params:valueForKey("nextClickBubbleTime"):getCString()) / 1000
    end
    info.skill8EndTime = 0
    if params:objectForKey("skill8EndTime") then
        info.skill8EndTime = tonumber(params:valueForKey("skill8EndTime"):getCString()) / 1000
    end
    info.incubateEndTime = 0
    if params:objectForKey("incubateEndTime") then
        info.incubateEndTime = tonumber(params:valueForKey("incubateEndTime"):getCString()) / 1000
    end
    info.useFlag = 0
    if params:objectForKey("useFlag") then
        info.useFlag = tonumber(params:valueForKey("useFlag"):getCString())
    end
    info.exp = 0
    if params:objectForKey("exp") then
        info.exp = tonumber(params:valueForKey("exp"):getCString())
    end
    info.power = 0
    if params:objectForKey("power") then
        info.power = tonumber(params:valueForKey("power"):getCString())
    end
    info.inMarch = 0
    if params:objectForKey("inMarch") then
        info.inMarch = tonumber(params:valueForKey("inMarch"):getCString())
    end
    info.nickName = ""
    if params:objectForKey("nickName") then
        info.nickName = params:valueForKey("nickName"):getCString()
    end
    info.skillInfo = ""
    if params:objectForKey("skillInfo") then
        info.skillInfo = params:valueForKey("skillInfo"):getCString()
    end
    info.commInfo = {}
    if params:objectForKey("communicateInfo") then
        local communicateInfo = params:objectForKey("communicateInfo")
        if communicateInfo:objectForKey("endTimeArray") then
            local endTimeArray = communicateInfo:objectForKey("endTimeArray")
            endTimeArray = arrayToLuaTable(endTimeArray)
            if endTimeArray ~= nil then
                for i=1,#endTimeArray do
                    if endTimeArray[i].commType ~= nil and endTimeArray[i].endTime ~= nil then
                        local et = tonumber(endTimeArray[i].endTime) / 1000
                        local t = tonumber(endTimeArray[i].commType)
                        info.commInfo[t] = et
                    end
                end
            end
        end
    end

    info.exploreState = DragonExploreState.Resting
    info.exploreType = -1
    info.exploreEndTime = 0
    info.exploreReward = {}
    if params:objectForKey("travelInfo") then
        local travelInfo = params:objectForKey("travelInfo")
        if travelInfo ~= nil then
            if travelInfo:objectForKey("travelState") then
                info.exploreState = tonumber(travelInfo:valueForKey("travelState"):getCString())
            end

            if travelInfo:objectForKey("travelType") then
                info.exploreType = tonumber(travelInfo:valueForKey("travelType"):getCString())
            end

            if travelInfo:objectForKey("travelEndTime") then
                info.exploreEndTime = tonumber(travelInfo:valueForKey("travelEndTime"):getCString()) / 1000
            end

            if travelInfo:objectForKey("rewardItems") then
                local rewardItems = travelInfo:objectForKey("rewardItems")
                if rewardItems ~= nil then
                    rewardItems = arrayToLuaTable(rewardItems)
                    if rewardItems ~= nil then
                        info.exploreReward = rewardItems
                    end
                end
            end
        end
    end
    info.baseId = CCCommonUtilsForLua:call("getPropById", info.itemId, "base_id")
    info.order = tonumber(CCCommonUtilsForLua:call("getPropById", info.baseId, "order"))
    info.obtain = 1
    info.level = tonumber(CCCommonUtilsForLua:call("getPropById", info.itemId, "level"))

    if info.exploreState == DragonExploreState.Rewarding then
        if info.exploreType == 3 then
            ActivityController:call("facebookPostMethod", "dragon_8hr_tour")
        elseif info.exploreType == 4 then
            ActivityController:call("facebookPostMethod", "dragon_12hr_tour")
        end
    end

    if info.dragonState == DragonState.Hatching then
        local now = LuaController:call("getTimeStamp")
        --if info.incubateEndTime - now > 0 then
            --LuaController:call("pushNotice", 167001, info.incubateEndTime - now, getLang("167001"), "0", "6", 22)
        --end
    end
    DragonManager.DragonInfo[info.baseId] = info
    return info
end

function DragonManager.refreshDragonInfo(params)
    DragonManager.createDragonInfo(params)
    DragonManager.initDragonEffect()
    CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_view")
end

function DragonManager.createDragonSkillInfo(params)
    local info = {}
    info.uuid = ""
    if params:objectForKey("uuid") then
        info.uuid = params:valueForKey("uuid"):getCString()
    end
    info.skillId = ""
    if params:objectForKey("skillId") then
        info.skillId = params:valueForKey("skillId"):getCString()
    end
    info.level = 1
    if params:objectForKey("level") then
        info.level = tonumber(params:valueForKey("level"):getCString())
    end
    info.exp = 0
    if params:objectForKey("exp") then
        info.exp = tonumber(params:valueForKey("exp"):getCString())
    end
    info.totalExp = 0
    if params:objectForKey("totalExp") then
        info.totalExp = tonumber(params:valueForKey("totalExp"):getCString())
    end
    info.ownerId = ""
    if params:objectForKey("ownerId") then
        info.ownerId = params:valueForKey("ownerId"):getCString()
    end
    info.index = -1
    if params:objectForKey("index") then
        info.index = tonumber(params:valueForKey("index"):getCString())
    end
    if params:objectForKey("lock") then
        info.lock = tonumber(params:valueForKey("lock"):intValue())
    end
    info.state = DragonSkillState.Idle
    if info.ownerId ~= "" and info.index ~= -1 then
        info.state = DragonSkillState.Using
    end
    DragonManager.DragonSkillInfo[info.uuid] = info
    return info
end

function DragonManager.init(params)
    MyPrint("DragonManager.init", params)

    -- if not CCCommonUtilsForLua:isFunOpenByKey("dragon_lua") then
    --     return
    -- end
    
    if DragonManager.entry == nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        DragonManager.entry = scheduler:scheduleScriptFunc(function() DragonManager.onEnterFrame() end, 1.0, false)
    end

    if DragonManager.DragonInfo == nil then
        DragonManager.DragonInfo = {}
    end

    if DragonManager.DragonSkillInfo == nil then
        DragonManager.DragonSkillInfo = {}
    end

    if DragonManager.DragonEffect == nil then
        DragonManager.DragonEffect = {}
    end

    DragonManager.initDragonConfig(params)
    DragonManager.initDragonInfo(params)
    DragonManager.initDragonSkillInfo(params)
end

function DragonManager.initDragonDataConfig(params)
    if params == nil then
        return
    end

    local dragonDataConfig = params:objectForKey("dragon")
    if nil == dragonDataConfig then
        return
    end

    dragonDataConfig = dictToLuaTable(dragonDataConfig)
    if nil == dragonDataConfig then
        return
    end

    DragonManager.dragonDataConfig = dragonDataConfig
    -- dump(DragonManager.dragonDataConfig, "DragonManager.initDragonDataConfig dump config")  
end

function DragonManager.initDragonConfig(params)
    if params == nil then
        return
    end

    local dataConfig = params:objectForKey("dataConfig")
    if dataConfig == nil then
        return
    end
    
    local dragonDataConfig = dataConfig:objectForKey("dragon_new")
    if nil == dragonDataConfig then
        return
    end

    dragonDataConfig = dictToLuaTable(dragonDataConfig)
    if nil == dragonDataConfig then
        return
    end

    DragonManager.dataConfig = dragonDataConfig
    dump(DragonManager.dataConfig, "DragonManager.initDragonConfig dump config")    
end

function DragonManager.initDragonInfo(params)
    if params == nil then
        MyPrint("DragonManager.initDragonInfo params is nil")
        return
    end

    local dragonArr = params:objectForKey("userPetDragonList")
    if dragonArr == nil then
        MyPrint("DragonManager.initDragonInfo userPetDragonList is nil")
        return
    end

    MyPrint("DragonManager.initDragonInfo start")
    local num = dragonArr:count()
    for i = 0, num - 1, 1 do
        local infoParams = dragonArr:objectAtIndex(i)
        if infoParams ~= nil then
            local dragonInfo = DragonManager.createDragonInfo(infoParams)
            local baseId = dragonInfo.baseId

            local packageName = CCCommonUtilsForLua:call("getPropById", baseId, "package_name")
            local md5 = ""
            if isAndroid() then
                md5 = CCCommonUtilsForLua:call("getPropById", baseId, "androidmd5")
            else
                md5 = CCCommonUtilsForLua:call("getPropById", baseId, "md5")
            end

            DynamicResourceController2:call("initDragonResource", packageName, md5)
        end
    end
    
    local xmlmanager = LocalController:call("DBXMLManager")
    local dict = xmlmanager:call("getGroupByKey", "dragon_base")
    local tempData = dictToLuaTable(dict)
    dump(tempData, "DragonManager.initDragonInfo get all dragonInfo ")
    for k,v in pairs(tempData) do
        local baseId = k
        if CCCommonUtilsForLua:call("isPropOnById", baseId) and DragonManager.DragonInfo[baseId] == nil then
            local dragonInfo = {}
            dragonInfo.baseId = baseId
            local order = tonumber(CCCommonUtilsForLua:call("getPropById", baseId, "order"))
            dragonInfo.order = order
            dragonInfo.obtain = 0

            DragonManager.DragonInfo[baseId] = dragonInfo
        end
    end
    DragonManager.sortDragonInfo()
    dump(DragonManager.DragonInfo, "DragonManager.initDragonInfo dump DragonInfo ")
    CCSafeNotificationCenter:call("postNotification", "msg_dragon_active_changed")
end

function DragonManager.sortDragonInfo()
    local function comp(a,b)
        if a.obtain == b.obtain then
            return a.order > b.order
        else
            return a.obtain > b.obtain
        end
    end
    table.sort( DragonManager.DragonInfo, comp )
end

function DragonManager.initDragonSkillInfo(params)
    if params == nil then
        return
    end

    local dragonSkillArr = params:objectForKey("petdragonSkillList")
    if dragonSkillArr == nil then
        return
    end

    MyPrint("DragonManager.initDragonSkillInfo start")
    local num = dragonSkillArr:count()
    for i = 0, num - 1, 1 do
        local infoParams = dragonSkillArr:objectAtIndex(i)
        if infoParams ~= nil then
            DragonManager.createDragonSkillInfo(infoParams)
        end
    end

    dump(DragonManager.DragonSkillInfo, "DragonManager.initDragonSkillInfo dump DragonSkillInfo ")
    DragonManager.initDragonEffect()
    CCSafeNotificationCenter:call("postNotification", "dragonSkill_refresh_view")
end

function DragonManager.initDragonEffect()
    DragonManager.DragonEffect = {}
    for k,v in pairs(DragonManager.DragonInfo) do
        local useFlag = tonumber(v.useFlag)
        if useFlag == 1 then
            local skillTbl = string.split(v.skillInfo, "|")
            for i=1,#skillTbl do
                if DragonManager.DragonSkillInfo[skillTbl[i]] ~= nil then
                    local skillInfo = DragonManager.DragonSkillInfo[skillTbl[i]]
                    local dragonLevel = tonumber(v.level)
                    local index = tonumber(skillInfo.index)
                    local skillLevelStr = CCCommonUtilsForLua:call("getPropById", v.baseId, "skill_unlock_lv")
                    local skillLevelTbl = string.split(skillLevelStr, "|")
                    local skillUnlockLevel = tonumber(skillLevelTbl[index + 1])
                    local initLevel = tonumber(CCCommonUtilsForLua:call("getPropById", skillInfo.skillId, "init_lv"))
                    if skillUnlockLevel ~= nil and skillUnlockLevel <= dragonLevel then
                        local base = CCCommonUtilsForLua:call("getPropById", skillInfo.skillId, "base")
                        local add = CCCommonUtilsForLua:call("getPropById", skillInfo.skillId, "base_add")
                        local addTbl = string.split(add, "|")
                        local baseTbl = string.split(base, "|")
                        if #addTbl == #baseTbl and #baseTbl > 0 then
                            for j=1,#baseTbl do
                                local effect = string.split(baseTbl[j], ";")
                                if #effect == 2 then
                                    local effectId = tonumber(effect[1])
                                    local baseNum = tonumber(effect[2])
                                    local totalNum = baseNum + tonumber(addTbl[j]) * (tonumber(skillInfo.level) - initLevel)
                                    DragonManager.DragonEffect[effectId] = totalNum
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    dump(DragonManager.DragonEffect, "DragonManager.initDragonEffect dump DragonEffect")
end

function DragonManager.onEnterFrame()
    local dragonInfo = DragonManager.getActiveDragonInfo()
    if dragonInfo == nil then
        return
    end

    local now = LuaController:call("getTimeStamp")
    if dragonInfo.state == DragonState.Hatching then
        local left = dragonInfo.incubateEndTime - now
        if left <= 0 then
            local DragonGetInfoCommand = DragonGetInfoCommand:create(dragonInfo.uuid)
            DragonGetInfoCommand:send()
        end
    elseif dragonInfo.state == DragonState.Normal then
        if dragonInfo.leftClickBubbleTimes > 0 and dragonInfo.nextClickBubbleTime > 0 and dragonInfo.nextClickBubbleTime <= now then
            CCSafeNotificationCenter:call("postNotification", "msg_dragon_show_bubble")
        end
    end
end

function DragonManager.getDragonInfoByUuid(uuid)
    if uuid == "" or table_is_empty(DragonManager.DragonInfo) then
        return nil
    end

    for k,v in pairs(DragonManager.DragonInfo) do
        if v.uuid == uuid then
            return v
        end
    end

    return nil
end

function DragonManager.getDragonInfoByBaseId(baseId)
    return DragonManager.DragonInfo[baseId]
end

function DragonManager.getDragonSkillInfoByUuid(uuid)
    if uuid == "" or table_is_empty(DragonManager.DragonSkillInfo) then
        return nil
    end

    return DragonManager.DragonSkillInfo[uuid]
end

function DragonManager.removeDragonSkillInfoByUuid(uuid)
    if uuid == "" or table_is_empty(DragonManager.DragonSkillInfo) then
        return
    end

    DragonManager.DragonSkillInfo[uuid] = nil
    return
end

function DragonManager.upgradeDragonSkill(uuid, marterial)
    if uuid == "" or table_is_empty(DragonManager.DragonSkillInfo) or table_is_empty(marterial) then
        return
    end

    local DragonUpgradeSkillCommand = DragonUpgradeSkillCommand:create(uuid, marterial)
    DragonUpgradeSkillCommand:send()
end

function DragonManager.replaceDragonSkill(skillUuid, replaceUuid, dragonUuid)
    local skillInfo = DragonManager.getDragonSkillInfoByUuid(skillUuid)
    if skillInfo == nil then
        return
    end

    skillInfo = DragonManager.getDragonSkillInfoByUuid(replaceUuid)
    if skillInfo == nil then
        return
    end

    local DragonChangeSkillCommand = DragonChangeSkillCommand:create(skillUuid, replaceUuid, dragonUuid)
    DragonChangeSkillCommand:send()
end

function DragonManager.updateActiveDragonInfo(params)
    if params == nil then
        return
    end

    local oldUuid = params:valueForKey("oldUseUuid"):getCString()
    local newUuid = params:valueForKey("newUseUuid"):getCString()
    local oldInfo = DragonManager.getDragonInfoByUuid(oldUuid)
    oldInfo.useFlag = 0
    local newInfo = DragonManager.getDragonInfoByUuid(newUuid)
    newInfo.useFlag = 1
    DragonManager.initDragonEffect()
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("164582"))
    CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_view")
    CCSafeNotificationCenter:call("postNotification", "msg_dragon_active_changed")
end

function DragonManager.updateDragonNickName(params,share)
    if params == nil then
        return
    end

    local uuid = params:valueForKey("petDragonUid"):getCString()
    local nickName = params:valueForKey("nickName"):getCString()
    local dragonInfo = DragonManager.getDragonInfoByUuid(uuid)
    if dragonInfo then
        dragonInfo.nickName = nickName
        if share then
            local msg = getLang("164576", CCCommonUtilsForLua:call("getNameById", dragonInfo.baseId), nickName)
            local dialog = "164576"
            local msgArr = CCArray:create()
            msgArr:addObject(CCString:create(CCCommonUtilsForLua:call("getNameById", dragonInfo.baseId)))                    
            msgArr:addObject(CCString:create(nickName))
            ChatController:call("sendCountryChat", msg, 2, 1, "", dialog, msgArr)
        end            
    end
    CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_view")
    CCSafeNotificationCenter:call("postNotification", "msg_nickname_changed")
end

function DragonManager.refreshDragonSkillByUuid(uuid,skillStr)
    local dragonInfo = DragonManager.getDragonInfoByUuid(uuid)
    if dragonInfo then
        dragonInfo.skillInfo = skillStr
    end
    CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_view")
end

function DragonManager.getActiveDragonInfo()
    for k,v in pairs(DragonManager.DragonInfo) do
        if v.useFlag == 1 then
            return v
        end
    end

    return nil
end

function DragonManager.updateDragonInfo()
    local DragonGetAllCommand = DragonGetAllCommand:create()
    DragonGetAllCommand:send()
end

function DragonManager.updateDragonInfoByUuid(uuid)
    if uuid == "" then
        return
    end

    local DragonGetInfoCommand = DragonGetInfoCommand:create(uuid)
    DragonGetInfoCommand:send()
end

function DragonManager.changeActiveDragon(uuid)
    if uuid == "" then
        return
    end

    local DragonChangeActiveCommand = DragonChangeActiveCommand:create(uuid)
    DragonChangeActiveCommand:send()
end

function DragonManager.addNewDragonInfo(params)
    DragonManager.createDragonInfo(params)
    DragonManager.sortDragonInfo()
    dump(DragonManager.DragonInfo, "DragonManager.addNewDragonInfo")
    CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_view")
end

function DragonManager.speedUpDragonEgg(uuid, itemUuid, count)
    if uuid == "" or itemUuid == "" or count == 0 then
        return
    end

    local DragonEggSpeedUpCommand = DragonEggSpeedUpCommand:create(uuid, itemUuid, count)
    DragonEggSpeedUpCommand:send()
end

function DragonManager.handleClickDragon()
    local dragonInfo = DragonManager.getActiveDragonInfo()
    if dragonInfo == nil then
        return
    end

    local dragonState = dragonInfo.dragonState
    if dragonState == DragonState.Hatching then
        local now = LuaController:call("getTimeStamp")
        local left = dragonInfo.incubateEndTime - now
        if left > 0  then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("167000", format_time(left)))
        end
    elseif dragonState == DragonState.Hatched then
        if dragonInfo.clickTimes == 1 then
            local DragonBornCommand = DragonBornCommand:create(dragonInfo.uuid)
            DragonBornCommand:send()
            CCSafeNotificationCenter:call("postNotification", "msg_dragon_borning")
        else
            dragonInfo.clickTimes = 1
            CCSafeNotificationCenter:call("postNotification", "msg_dragon_click_egg")
        end
    elseif dragonState == DragonState.Normal then
        -- 打开龙穴面板
    end
end

function DragonManager.clickDragonBubble()
    local dragonInfo = DragonManager.getActiveDragonInfo()
    if dragonInfo == nil or dragonInfo.leftClickBubbleTimes <= 0 then
        return
    end

    local DragonClickIntimacyCommand = DragonClickIntimacyCommand:create(dragonInfo.uuid)
    DragonClickIntimacyCommand:send()
end

function DragonManager.startHatchingDragon()
    local dragonInfo = DragonManager.getActiveDragonInfo()
    if dragonInfo == nil then
        return
    end

    local DragonStartHatchCommand = DragonStartHatchCommand:create(dragonInfo.uuid)
    DragonStartHatchCommand:send()
end

function DragonManager.dragonHatchingFinish(uuid)
    local dragonInfo = DragonManager.getDragonInfoByUuid(uuid)
    if dragonInfo == nil then
        return
    end

    local DragonBornCommand = DragonBornCommand:create(uuid)
    DragonBornCommand:send()
end

function DragonManager.setDragonMarchState(params)
    local uuid = params:valueForKey("uuid"):getCString()
    local inMarch = tonumber(params:valueForKey("inMarch"):getCString())
    local dragonInfo = DragonManager.getDragonInfoByUuid(uuid)
    if dragonInfo == nil then
        return
    end

    dragonInfo.inMarch = inMarch
end

function DragonManager.getDragonEggJsonAndAtlas(package)
    local json = ""
    local atlas = ""
    if package ~= "" then
        local fileName = "dresource/"..package
        local jsonName = fileName..".json"
        MyPrint("DragonManager.getDragonEggJsonAndAtlas jsonName is "..jsonName)
        local jsonFullPath = cc.FileUtils:getInstance():fullPathForFilename(jsonName)
        MyPrint("DragonManager.getDragonEggJsonAndAtlas jsonFullPath is "..jsonFullPath)
        local atlasName = fileName..".atlas"
        MyPrint("DragonManager.getDragonEggJsonAndAtlas atlasName is "..atlasName)
        local atlasFullPath = cc.FileUtils:getInstance():fullPathForFilename(atlasName)
        MyPrint("DragonManager.getDragonEggJsonAndAtlas atlasFullPath is "..atlasFullPath)
        if DynamicResourceController2:call("checkDynamicResource", package) and
            cc.FileUtils:getInstance():isFileExist(jsonFullPath) and
            cc.FileUtils:getInstance():isFileExist(atlasFullPath) then
            CCLoadSprite:call("loadDynamicResourceByName", package)
            json = jsonFullPath
            atlas = atlasFullPath
        end
    end
    return json, atlas
end

function DragonManager.getDragon3DTexture(package, texture)
    local ret = ""
    if isAndroid() then
        ret = "image3d/neichenglong_alpha.pkm"
    else
        ret = "image3d/neichenglong.pvr"
    end

    if package ~= "" then
        local fileName = "dresource/"
        if isAndroid() then
            fileName = fileName..texture.."_alpha.pkm"
        else
            fileName = fileName..texture..".pvr"
        end
        MyPrint("DragonManager.getDragon3DTexture fileName is "..fileName)
        local fullPath = cc.FileUtils:getInstance():fullPathForFilename(fileName)
        MyPrint("DragonManager.getDragon3DTexture fullPath is "..fullPath)
        if DynamicResourceController2:call("checkDynamicResource", package) and
            cc.FileUtils:getInstance():isFileExist(fullPath) then
            CCLoadSprite:call("loadDynamicResourceByName", texture)
            ret = fullPath
        end
    end
    return ret
end

function DragonManager.getIntimacyTipsFlag(uuid)
    local dragonInfo = DragonManager.getDragonInfoByUuid(uuid)
    if dragonInfo == nil then
        return false
    end
    if dragonInfo.dragonState ~= DragonState.Normal then
        return false
    end

    for i=0,3 do
        local flag = DragonManager.canCommunicate(uuid,i) -- 可以交流
        MyPrint("DragonManager.getIntimacyTipsFlag flag is "..tostring(flag))
        if flag then
            return true
        end
    end

    if dragonInfo.exploreState == DragonExploreState.Rewarding and #dragonInfo.exploreReward > 0 then
        return true --游历可领奖
    end
    return false
end

function DragonManager.canCommunicate(uuid,commType)
    local dragonInfo = DragonManager.getDragonInfoByUuid(uuid)
    if dragonInfo == nil then
        return false
    end

    local commLimit = CCCommonUtilsForLua:call("getPropById", dragonInfo.baseId, "communicate_cond")
    local commLimitTbl = string.split(commLimit, "|")
    local now = LuaController:call("getTimeStamp")
    local friendly = dragonInfo.friendly
    local totalFriendly = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo.itemId, "friendship"))
    local pro = 0
    if totalFriendly > 0 then
        pro = friendly / totalFriendly * 100
    end

    if dragonInfo.commInfo[commType] == nil and pro >= tonumber(commLimitTbl[commType + 1]) then
        return true
    elseif dragonInfo.commInfo[commType] < now and pro >= tonumber(commLimitTbl[commType + 1]) then
        return true
    end
    return false
end

function DragonManager.addIntimacyByType(uuid,commType)
    if uuid == "" then
        return
    end

    local DragonCommunicateCommand = DragonCommunicateCommand:create(uuid, commType)
    DragonCommunicateCommand:send()
end

function DragonManager.addIntimacyByUsingTool(uuid, itemUuid, count)
    if uuid == "" then
        return
    end

    local DragonSendGiftCommand = DragonSendGiftCommand:create(uuid, itemUuid, count)
    DragonSendGiftCommand:send()
end

function DragonManager.sendDragonToExplore(uuid, exploreType)
    if uuid == "" then
        return
    end

    local DragonExploreCommand = DragonExploreCommand:create(uuid, exploreType)
    DragonExploreCommand:send()
end

function DragonManager.callBackDragonFromExplore(uuid)
    if uuid == "" then
        return
    end

    local DragonExploreCallbackCommand = DragonExploreCallbackCommand:create(uuid)
    DragonExploreCallbackCommand:send()
end

function DragonManager.getExploreRewardTipsFlag(uuid)
    local dragonInfo = DragonManager.getDragonInfoByUuid(uuid)
    if dragonInfo == nil then
        return false
    end

    if dragonInfo.exploreState == DragonExploreState.Rewarding and #dragonInfo.exploreReward then
        return true --游历可领奖
    end
    return false
end

function DragonManager.getExploreReward(uuid,share)
    if uuid == "" then
        return
    end

    local DragonExploreGetRewardCommand = DragonExploreGetRewardCommand:create(uuid, share)
    DragonExploreGetRewardCommand:send()
end

function DragonManager.getExploreTimeAndLimit(exploreType)
    local time = -1
    local limit = -1

    if DragonManager.exploreConfig == nil then
        local xmlmanager = LocalController:call("DBXMLManager")
        local dict = xmlmanager:call("getGroupByKey", "dragon_travel")
        DragonManager.exploreConfig = dictToLuaTable(dict)
    end
    for k,v in pairs(DragonManager.exploreConfig) do
        if exploreType == tonumber(v.type) then
            time = tonumber(v.time) / 3600
            limit = tonumber(v.friendship_cond) - CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.ExploreLimit)
            limit = math.max(0, limit)
        end            
    end
    return time, limit
end

function DragonManager.getUpgradeTipsFlag(uuid)
    local dragonInfo = DragonManager.getDragonInfoByUuid(uuid)
    if dragonInfo == nil then
        return
    end

    local totalExp = tonumber(CCCommonUtilsForLua:call("getProperty", dragonInfo.itemId, "exp"))
    if dragonInfo.exp < totalExp then
        return false
    end

    local flag = true
    local cost = CCCommonUtilsForLua:call("getProperty", dragonInfo.itemId, "level_item")
    local costTbl = string.split(cost, "|")
    for i=1,#costTbl do
        local itemTbl = string.split(costTbl[i], ";")
        if #itemTbl == 2 then
            local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemTbl[1]))
            if toolInfo and toolInfo.call("getCNT") < tonumber(itemTbl[2]) then
                flag = false
            else
                flag = false
            end
        else
            flag = false
        end
    end

    if not flag then
        return false
    else
        return true
    end
end

function DragonManager.addDragonExp(uuid,gold,count)
    if uuid == "" then
        return
    end

    local DragonAddExpCommand = DragonAddExpCommand:create(uuid, gold, count)
    DragonAddExpCommand:send()
end

function DragonManager.upgradeDragon(uuid)
    if uuid == "" then
        return
    end

    local DragonUpgradeCommand = DragonUpgradeCommand:create(uuid)
    DragonUpgradeCommand:send()
end

function DragonManager.getFristTargetName(soilderType)
    local ret = getLang("164440")
    if soilderType == SoilderDetailType.Infantry then
        ret = getLang("164440")
    elseif soilderType == SoilderDetailType.Pikeman then
        ret = getLang("164439")
    elseif soilderType == SoilderDetailType.Cavalry then
        ret = getLang("164441")
    elseif soilderType == SoilderDetailType.CavalryArcher then
        ret = getLang("164442")
    elseif soilderType == SoilderDetailType.Archer then
        ret = getLang("164443")
    elseif soilderType == SoilderDetailType.Crossbowman then
        ret = getLang("164444")
    elseif soilderType == SoilderDetailType.Catapult then
        ret = getLang("164445")
    elseif soilderType == SoilderDetailType.BatteringRam then
        ret = getLang("164446")
    end
    return ret
end

function DragonManager.getDragonBuffByEffNum(effectId)
    local ret = 0
    effectId = tostring(effectId)
    if DragonManager.dragonEffMap[effectId] ~= nil then
        ret = DragonManager.dragonEffMap[effectId]
    end
    return ret
end

function DragonManager.dragonChangeNickName(uuid,name,share)
    if uuid == "" then
        return
    end

    local DragonChangeNicknameCommand = DragonChangeNicknameCommand:create(uuid, name, share)
    DragonChangeNicknameCommand:send()
end

function DragonManager.checkDragonNickName(name)
    local DragonCheckNicknameCommand = DragonCheckNicknameCommand:create(name)
    DragonCheckNicknameCommand:send()
end

function DragonManager.getDragonSkillValueByItemId(itemId, skillLevel)
    local initLevel = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "init_lv"))
    local base = CCCommonUtilsForLua:call("getPropById", itemId, "base")
    local add = CCCommonUtilsForLua:call("getPropById", itemId, "base_add")
    local addTbl = string.split(add, "|")
    local baseTbl = string.split(base, "|")
    local skillEffect = 0
    if #addTbl == #baseTbl and #baseTbl > 0 then
        local effect = string.split(baseTbl[1], ";")
        if #effect == 2 then
            local baseNum = tonumber(effect[2])
            local addNum = tonumber(addTbl[1])
            skillEffect = baseNum + addNum * (skillLevel - initLevel)
        end
    end
    return skillEffect
end

function DragonManager.purge()
    -- if not CCCommonUtilsForLua:isFunOpenByKey("dragon_lua") then
    --     return
    -- end
    
    local scheduler = cc.Director:getInstance():getScheduler()
    if DragonManager.entry ~= nil then
        scheduler:unscheduleScriptEntry(DragonManager.entry)
    end

    DragonManager.DragonInfo = nil
    DragonManager.DragonSkillInfo = nil
    DragonManager.DragonEffect = nil
end

-- 【awen】龙进阶
function DragonManager.dragonAdvancedStage( uuid, callback )
    if uuid==nil or uuid=='' then
        return
    end

    local cmd = DragonAdvancedStageCmd.create(uuid, callback)
    cmd:send()
end

-- 【awen】龙进阶后老天赋点兑换新天赋点
function DragonManager.exchgNewTalentPoint( uuid, callback )
    if uuid==nil or uuid=='' then
        return
    end

    local cmd = DragonAdvancedStageExchgCmd.create(uuid, callback)
    cmd:send()
end

function DragonManager.openDragonBag(idx)
    if CCCommonUtilsForLua:isFunOpenByKey('new_dragon_bag_open') then
        local view = Drequire("game.NewDragon.DragonBag.DragonBagNewView"):create(idx)
        PopupViewController:addPopupInView(view)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("DragonBagView"), "name")
        LuaController:call("openPopViewInLua", dict)
    end
end

-- opentype : 1是升级，2是强化
function DragonManager.openDragonSkillUpgrade(params,opentype)
    if CCCommonUtilsForLua:isFunOpenByKey('new_dragon_skill_upgrade') then
        local view = Drequire("game.NewDragon.DragonSkillUpgrade.DragonSkillUpgradeView"):create(params,opentype)
        PopupViewController:call("addPopupInView",view)
    else      
        local view = Drequire("game.NewDragon.NewDragon_V2.DragonSkillUpgradeView_New"):create(params,opentype)
        PopupViewController:call("addPopupView",view)
        
    end
end
function DragonManager.initDragonEffectMapLua()
    DragonManager.dragonEffMap = {}
    local dragonInfo = DragonController:call("getActiveDragonInfo")
    if dragonInfo == nil then
        return
    end
    if dragonInfo:call("getItemId") == "" or dragonInfo:call("getBaseId") == "" then
        return
    end
    local dragonLevel = dragonInfo:call("getLevel")
    local dragonSkill = dragonInfo:call("getSkill")
    local skillTable = string.split(dragonSkill, "|")
    for i,skillUuid in ipairs(skillTable) do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid",skillUuid)
        if skillInfo then
            local index = skillInfo:call("getIndex")
            local unLockLevel = dragonInfo:call("getSkillUnlockLevel", index)
            --永久槽index9是否解锁
            --index7第8个槽位技能是否失效
            local isEffective = true--技能是否生效
            if unLockLevel == -1 or unLockLevel > dragonLevel or skillInfo:call("getType") == 2 then
                isEffective = false
            end
            if index == 7 and dragonInfo:call("getSkill8EndTime") <= getTimeStamp() then
                isEffective = false
            end
            if index == 9 and dragonInfo:call("getSkill9EndTime") == -1 then
                --第10个槽位永久技能槽没解锁
                isEffective = false
            end
            isEffective = isEffective and (dragonInfo:call("getState") == DragonState.Dragon_Normal)
            if isEffective then
                local skillId = skillInfo:call("getItemId")
                local skillLevel = skillInfo:call("getLevel")
               
                local maxLevel = skillInfo:call("getMaxLv")
                local base = CCCommonUtilsForLua:call("getPropById", skillId, "base")
                local add = CCCommonUtilsForLua:call("getPropById",  skillId, "base_add")
                local initLevel = tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "init_lv"))
                local baseTbl = string.split(base, "|")
                local addTbl = string.split(add, "|")
                if not table.isNilOrEmpty(baseTbl) then
                    for j=1,#baseTbl do
                        local effect = string.split(baseTbl[j], ";")
                        if #effect == 2 then
                            local effectId = effect[1]
                            local baseNum = tonumber(effect[2])
                            local addValue = tonumber(addTbl[j]) or  tonumber(addTbl[1]) or 0
                            local totalNum = baseNum +  addValue * (skillLevel - initLevel)
                            if not  DragonManager.dragonEffMap[effectId] then
                                DragonManager.dragonEffMap[effectId] = 0
                            end
                            DragonManager.dragonEffMap[effectId] =  DragonManager.dragonEffMap[effectId] + totalNum
                        end
                    end
                end
                --强化
                if isFunOpenByKey("optimize_dragon_skill_buff") then
                    local strenLevel = skillInfo:call("getStrenLevel")
                    if skillLevel >= maxLevel and strenLevel > 0 then
                        local strenBase = CCCommonUtilsForLua:call("getPropById", skillId, "stren_base")
                        local strenAdd = CCCommonUtilsForLua:call("getPropById",  skillId, "stren_add")
                       
                        local strenBaseTbl = string.split(strenBase, "|") --作用基础值"1061;0.95|1062;0.95"
                        local strenAddTbl = string.split(strenAdd, ";")
                        if not string.isNilOrEmpty(strenBase) and not table.isNilOrEmpty(strenBaseTbl) then
                            for j=1,#strenBaseTbl do
                                local effect = string.split(strenBaseTbl[j], ";")
                                local effectId = effect[1]
                                local baseNum = tonumber(effect[2])
                                if not  DragonManager.dragonEffMap[effectId] then
                                    DragonManager.dragonEffMap[effectId] = 0
                                end
                                DragonManager.dragonEffMap[effectId] =  DragonManager.dragonEffMap[effectId] + baseNum
                                if strenLevel > 1 then
                                    if #strenAddTbl == 1 then
                                        --老配置  stren_add = "2.5|2.5"
                                        local str = string.split(strenAddTbl[1],"|")
                                        DragonManager.dragonEffMap[effectId] =  DragonManager.dragonEffMap[effectId] + tonumber(str[j]) * (strenLevel - 1)
                                    elseif  #strenAddTbl > 1 then
                                        --新配置，stren_add=每级强化提升值 "2.5|2.5;1.5|1.5;1.5|1.5;1.5|1.5"
                                        for strenlv=1,strenLevel -1 do
                                            local str = string.split(strenAddTbl[strenlv],"|")
                                            DragonManager.dragonEffMap[effectId] =  DragonManager.dragonEffMap[effectId] + tonumber(str[j]) or 0
                                        end     
                                
                                    end
                                end
                            end
                        end
                    end

                end
                
            end

        end
    end

   
   
end

function DragonManager.checkCustomTimesOpen()
    return isFunOpenByKey("dragon_skill_custom_strengthen_times")
    -- return true
end

-- 获取英雄品质背景图
function DragonManager.getDragonColorBgById(baseId, isCircle)
    local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", baseId, "color"))
    local pic = isCircle and Dragon_BG_Circle[color+1] or Dragon_BG[color+1]
    return pic
end

return DragonManager
