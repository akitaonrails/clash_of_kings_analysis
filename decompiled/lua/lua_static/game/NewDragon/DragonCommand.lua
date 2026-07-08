function DragonCommandHandler(dict, commandName)
    local tbl = dictToLuaTable(dict)   
    dump(tbl,'DragonCommandHandler')
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= commandName then
        MyPrint("DragonCommand cmdname is nil")
        return 0
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("DragonCommand params is nil")
        return 1
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return 1
    end

    return 2
end

-------------------------------------------- 龙蛋开始孵化协议 --------------------------------------------
DragonStartHatchCommand = class("DragonStartHatchCommand", LuaCommandBase)

function DragonStartHatchCommand:create(uuid)
    local ret = DragonStartHatchCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:initWithName("petdragon.startincubate")
    return ret
end

function DragonStartHatchCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.startincubate")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        ActivityController:call("facebookPostMethod", "dragon_egg")
        return true
    end
end
-------------------------------------------- 龙蛋开始孵化协议 --------------------------------------------

-------------------------------------------- 龙蛋破壳成龙协议 --------------------------------------------
DragonBornCommand = class("DragonBornCommand", LuaCommandBase)

function DragonBornCommand:create(uuid)
    local ret = DragonBornCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:initWithName("petdragon.incubate")
    return ret
end

function DragonBornCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.incubate")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        DragonManager.sortDragonInfo()
        ActivityController:call("facebookPostMethod", "dragon_hatch")
        return true
    end
end
-------------------------------------------- 龙蛋破壳成龙协议 --------------------------------------------

-------------------------------------------- 气泡点击协议 --------------------------------------------
DragonClickIntimacyCommand = class("DragonClickIntimacyCommand", LuaCommandBase)

function DragonClickIntimacyCommand:create(uuid)
    local ret = DragonClickIntimacyCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:initWithName("petdragon.clickbubble")
    return ret
end

function DragonClickIntimacyCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.clickbubble")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        return true
    end
end
-------------------------------------------- 气泡点击协议 --------------------------------------------

-------------------------------------------- 同步龙数据协议 --------------------------------------------
DragonGetInfoCommand = class("DragonGetInfoCommand", LuaCommandBase)

function DragonGetInfoCommand:create(uuid)
    local ret = DragonGetInfoCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:initWithName("petdragon.getinfo")
    return ret
end

function DragonGetInfoCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.getinfo")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        return true
    end
end
-------------------------------------------- 同步龙数据协议 --------------------------------------------

-------------------------------------------- 龙交流协议 --------------------------------------------
DragonCommunicateCommand = class("DragonCommunicateCommand", LuaCommandBase)

function DragonCommunicateCommand:create(uuid,communicateId)
    local ret = DragonCommunicateCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:putParam("communicateId", CCInteger:create(communicateId))
    ret:initWithName("petdragon.communicate")
    return ret
end

function DragonCommunicateCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.communicate")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        return true
    end
end
-------------------------------------------- 龙交流协议 --------------------------------------------

-------------------------------------------- 龙送礼物协议 --------------------------------------------
DragonSendGiftCommand = class("DragonSendGiftCommand", LuaCommandBase)

function DragonSendGiftCommand:create(uuid,goodUuid,count)
    local ret = DragonSendGiftCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:putParam("goodsUuid", CCString:create(goodUuid))
    ret:putParam("useGoodsNum", CCInteger:create(count))
    ret:initWithName("petdragon.sendgift")
    return ret
end

function DragonSendGiftCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.sendgift")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        if params:objectForKey("goodsItemId") then
            local itemId = params:valueForKey("goodsItemId"):getCString()
            local count = tonumber(params:valueForKey("goodsCurrCount"):getCString())
            local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
            if toolInfo ~= nil then
                toolInfo:call("setCNT", count)
            end
        end
        DragonManager.refreshDragonInfo(params)
        return true
    end
end
-------------------------------------------- 龙送礼物协议 --------------------------------------------

-------------------------------------------- 龙游历协议 --------------------------------------------
DragonExploreCommand = class("DragonExploreCommand", LuaCommandBase)

function DragonExploreCommand:create(uuid,type)
    local ret = DragonExploreCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:putParam("travelType", CCInteger:create(type))
    ret:initWithName("petdragon.travel")
    return ret
end

function DragonExploreCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.travel")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        return true
    end
end
-------------------------------------------- 龙游历协议 --------------------------------------------

-------------------------------------------- 龙游历召回协议 --------------------------------------------
DragonExploreCallbackCommand = class("DragonExploreCallbackCommand", LuaCommandBase)

function DragonExploreCallbackCommand:create(uuid)
    local ret = DragonExploreCallbackCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:initWithName("petdragon.travel.stop")
    return ret
end

function DragonExploreCallbackCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.travel.stop")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        return true
    end
end
-------------------------------------------- 龙游历召回协议 --------------------------------------------

-------------------------------------------- 龙游历领奖协议 --------------------------------------------
DragonExploreGetRewardCommand = class("DragonExploreGetRewardCommand", LuaCommandBase)

function DragonExploreGetRewardCommand:create(uuid,share)
    local ret = DragonExploreGetRewardCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:initWithName("petdragon.travel.take.reward")
    ret.m_share = share
    return ret
end

function DragonExploreGetRewardCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.travel.take.reward")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        local uuid = params:valueForKey("uuid"):getCString()
        local reward = params:objectForKey("awardItems")
        local dragonInfo = DragonManager.getDragonInfoByUuid(uuid)
        local shareStr = ""
        if dragonInfo ~= nil and reward ~= nil then
            local goods = reward:objectForKey("goods")
            if goods ~= nil then
                GCMRewardController:call("flyToolReward", goods)
                if self.m_share then
                    local num = goods:count()
                    for i = 0, num - 1, 1 do
                        local item = goods:objectAtIndex(i)
                        local itemId = item:valueForKey("itemId"):getCString()

                        --龙游历奖励高迁碎片添加feed
                        if itemId == "209680" then
                            ActivityController:call("facebookPostMethod", "dragon_adv_teleport")
                        end

                        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
                        if toolInfo ~= nil then
                            local num = tonumber(goods:valueForKey("count"):getCString()) - toolInfo:call("getCNT")
                            if num > 0 then
                                shareStr = shareStr..toolInfo:call("getName").."x"..tostring(num).." "
                            end
                        end
                    end

                    local msg = getLang("164575", CCCommonUtilsForLua:call("getNameById", dragonInfo.baseId), dragonInfo.nickName, shareStr)
                    local dialog = "164575"
                    local msgArr = CCArray:create()
                    msgArr:addObject(CCString:create(CCCommonUtilsForLua:call("getNameById", dragonInfo.baseId)))                    
                    msgArr:addObject(CCString:create(dragonInfo.nickName))
                    msgArr:addObject(CCString:create(shareStr))
                    ChatController:call("sendCountryChat", msg, 2, 1, "", dialog, msgArr)
                end
            end
        end
        GCMRewardController:call("retReward", reward)                    
        return true
    end
end
-------------------------------------------- 龙游历领奖协议 --------------------------------------------

-------------------------------------------- 龙增加经验协议 --------------------------------------------
DragonAddExpCommand = class("DragonAddExpCommand", LuaCommandBase)

function DragonAddExpCommand:create(uuid,gold,count)
    local ret = DragonAddExpCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    local eatExpType = 0 --0 金币 1 资源
    if gold then
        eatExpType = 1
    end
    ret:putParam("eatExpType", CCInteger:create(eatExpType))
    if count > 1 then
        ret:putParam("count", CCInteger:create(count))
    end
    ret:initWithName("petdragon.eat.exp")
    return ret
end

function DragonAddExpCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.eat.exp")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164452"))
        if params:objectForKey("userResource") then
            local userResource = params:objectForKey("userResource")
            if userResource:objectForKey("gold") then
                local gold = tonumber(userResource:valueForKey("gold"):getCString())
                UIComponent:call("updateGold", gold)
            end
            local resourceInfo = GlobalData:getProperty("resourceInfo")
            if resourceInfo then
                resourceInfo:call("setResourceData", userResource)
            end
        end
        DragonManager.refreshDragonInfo(params)
        return true
    end
end
-------------------------------------------- 龙增加经验协议 --------------------------------------------

-------------------------------------------- 龙升级协议 --------------------------------------------
DragonUpgradeCommand = class("DragonUpgradeCommand", LuaCommandBase)

function DragonUpgradeCommand:create(uuid)
    local ret = DragonUpgradeCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:initWithName("petdragon.level.up")
    ret.m_uuid = uuid
    return ret
end

function DragonUpgradeCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.level.up")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        local dragonInfo = DragonManager.getDragonInfoByUuid(self.m_uuid)
        if dragonInfo then
            if dragonInfo.level == 5 then
                ActivityController:call("facebookPostMethod", "dragon_lv5")
            elseif dragonInfo.level == 25 then
                ActivityController:call("facebookPostMethod", "dragon_lv25")
            elseif dragonInfo.level == 35 then
                ActivityController:call("facebookPostMethod", "dragon_lv35")
            end

            local itemId = dragonInfo.itemId
            local cost = CCCommonUtilsForLua:call("getProperty", itemId, "level_item")
            local costTbl = string.split(cost, "|")
            for i=1,#costTbl do
                local itemTbl = string.split(costTbl[i], ";")
                if #itemTbl == 2 then
                    local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemTbl[1]))
                    if toolInfo then
                        local num = toolInfo:call("getCNT") - tonumber(itemTbl[2])
                        num = math.max(num, 0)
                        toolInfo:call("setCNT", num)
                    end
                end
            end
        end
        return true
    end
end
-------------------------------------------- 龙升级协议 --------------------------------------------

-------------------------------------------- 同步所有龙协议 --------------------------------------------
DragonGetAllCommand = class("DragonGetAllCommand", LuaCommandBase)

function DragonGetAllCommand:create(uuid,gold)
    local ret = DragonGetAllCommand.new()
    ret:initWithName("petdragon.get.all")
    return ret
end

function DragonGetAllCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.get.all")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.initDragonInfo(params)
        CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_view")
        return true
    end
end
-------------------------------------------- 同步所有龙协议 --------------------------------------------

-------------------------------------------- 切换激活龙协议 --------------------------------------------
DragonChangeActiveCommand = class("DragonChangeActiveCommand", LuaCommandBase)

function DragonChangeActiveCommand:create(uuid)
    local ret = DragonChangeActiveCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:initWithName("petdragon.change.use.flag")
    return ret
end

function DragonChangeActiveCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.change.use.flag")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.updateActiveDragonInfo(params)
        return true
    end
end
-------------------------------------------- 切换激活龙协议 --------------------------------------------

-------------------------------------------- 龙蛋加速协议 --------------------------------------------
DragonEggSpeedUpCommand = class("DragonEggSpeedUpCommand", LuaCommandBase)

function DragonEggSpeedUpCommand:create(uuid,goodUuid,count)
    local ret = DragonEggSpeedUpCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:putParam("goddsUuid", CCString:create(goodUuid))
    ret:putParam("useGoodsNum", CCInteger:create(count))
    ret:initWithName("petdragon.speed.incubate")
    return ret
end

function DragonEggSpeedUpCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.speed.incubate")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        DragonManager.refreshDragonInfo(params)
        if params:objectForKey("goodsItemId") then
            local itemId = params:valueForKey("goodsItemId"):getCString()
            local count = tonumber(params:valueForKey("goodsCurrCount"):getCString())
            local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
            if toolInfo then
                toolInfo:call("setCNT", count)
            end
        end
        CCSafeNotificationCenter:call("postNotification", "msg_queue_time_update")
        return true
    end
end
-------------------------------------------- 龙蛋加速协议 --------------------------------------------

-------------------------------------------- 龙改名协议 --------------------------------------------
DragonChangeNicknameCommand = class("DragonChangeNicknameCommand", LuaCommandBase)

function DragonChangeNicknameCommand:create(uuid,nickName,share)
    local ret = DragonChangeNicknameCommand.new()
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:putParam("nickName", CCString:create(nickName))
    ret.m_share = share
    if share then
        ret:putParam("share", CCBool:create(share))
    end
    ret:initWithName("petdragon.modify.nickName")
    return ret
end

function DragonChangeNicknameCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.modify.nickName")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        if params:objectForKey("gold") then
            local gold = tonumber(params:valueForKey("gold"):getCString())
            UIComponent:call("updateGold", gold)
        end
        DragonManager.updateDragonNickName(params, self.m_share)
        return true
    end
end
-------------------------------------------- 龙改名协议 --------------------------------------------

-------------------------------------------- 龙改名检查协议 --------------------------------------------
DragonCheckNicknameCommand = class("DragonCheckNicknameCommand", LuaCommandBase)

function DragonCheckNicknameCommand:create(nickName)
    local ret = DragonCheckNicknameCommand.new()
    ret:putParam("nickName", CCString:create(nickName))
    ret:initWithName("petdragon.check.nickName")
    return ret
end

function DragonCheckNicknameCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.check.nickName")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        CCSafeNotificationCenter:call("postNotification", "msg_nickname_checked", params)
        return true
    end
end
-------------------------------------------- 龙改名检查协议 --------------------------------------------

-------------------------------------------- 龙技能升级协议 --------------------------------------------
DragonUpgradeSkillCommand = class("DragonUpgradeSkillCommand", LuaCommandBase)

function DragonUpgradeSkillCommand:create(uuid,marterial)
    local ret = DragonUpgradeSkillCommand.new()
    ret:putParam("uuid", CCString:create(uuid))
    ret.m_marterial = marterial
    local arr = CCArray:create()
    for i=1,#marterial do
        arr:addObject(CCString:create(marterial[i]))
    end
    ret:putParam("materialArr", arr)
    ret:initWithName("petdragon.upgrade.skill")
    return ret
end

function DragonUpgradeSkillCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.upgrade.skill")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164826"))
        for i=1,#self.m_marterial do
            DragonManager.removeDragonSkillInfoByUuid(self.m_marterial[i])
        end
        DragonManager.initDragonSkillInfo(params)
        return true
    end
end
-------------------------------------------- 龙技能升级协议 --------------------------------------------

-------------------------------------------- 龙技能替换协议 --------------------------------------------
DragonChangeSkillCommand = class("DragonChangeSkillCommand", LuaCommandBase)

function DragonChangeSkillCommand:create(uuid,replaceUuid,dragonUuid)
    local ret = DragonChangeSkillCommand.new()
    ret:putParam("uuid", CCString:create(uuid))
    ret:putParam("replaceUuid", CCString:create(replaceUuid))
    ret:putParam("dragonUuid", CCString:create(dragonUuid))
    self.m_dragonUuid = dragonUuid
    ret:initWithName("petdragon.change.skill")
    return ret
end

function DragonChangeSkillCommand:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petdragon.change.skill")
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164825"))
        if params:objectForKey("gold") then
            local gold = tonumber(params:valueForKey("gold"):getCString())
            UIComponent:call("updateGold", gold)
        end
        if params:objectForKey("skillInfo") then
            local skillStr = params:valueForKey("skillInfo"):getCString()
            DragonManager.refreshDragonSkillByUuid(self.m_dragonUuid, skillStr)
        end
        DragonManager.initDragonSkillInfo(params)
        return true
    end
end
-------------------------------------------- 龙技能替换协议 --------------------------------------------

-------------------------------------------- 龙进阶协议[start] ------------------------------------------
DragonAdvancedStageCmd = class("DragonAdvancedStageCmd", LuaCommandBase)
function DragonAdvancedStageCmd.create(uuid,callBack)
    Dprint("DragonAdvancedStageCmd.create+++",uuid)
    local ret = DragonAdvancedStageCmd.new()
    ret.callBack = callBack
    ret:initWithName("petDragon.upgrade")
    ret:putParam("uuid", CCString:create(uuid))
    return ret
end

function DragonAdvancedStageCmd:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petDragon.upgrade")
    Dprint('DragonAdvancedStageCmd:handleReceive',ret)
    if ret == 0 then
        return false
    elseif ret == 1 then
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end

        if self.callBack then
            self.callBack(dictToLuaTable(params) )
        end
        return true
    end
end
-------------------------------------------- 龙进阶协议[end] --------------------------------------------

-------------------------------------------- 龙进阶后老天赋点兑换新天赋点[start] ------------------------------------------
DragonAdvancedStageExchgCmd = class("DragonAdvancedStageExchgCmd", LuaCommandBase)
function DragonAdvancedStageExchgCmd.create(uuid,callBack)
    Dprint("DragonAdvancedStageExchgCmd.create+++",uuid)
    local ret = DragonAdvancedStageExchgCmd.new()
    ret.callBack = callBack
    ret:initWithName("petDragon.exchgPoint4Upgade")
    ret:putParam("uuid", CCString:create(uuid))
    return ret
end

function DragonAdvancedStageExchgCmd:handleReceive(dict)
    local ret = DragonCommandHandler(dict, "petDragon.exchgPoint4Upgade")
    Dprint('DragonAdvancedStageExchgCmd:handleReceive',ret)
    if ret == 0 then
        return false
    elseif ret == 1 then
        if self.callBack then
            self.callBack(nil)
        end
        return true
    elseif ret == 2 then
        local params = dict:objectForKey("params")
        if nil == params then
            return true
        end

        if self.callBack then
            self.callBack(dictToLuaTable(params) )
        end
        return true
    end
end
-------------------------------------------- 龙进阶后老天赋点兑换新天赋点[end] ------------------------------------------

-------------------------------------------- 龙技能加锁解锁[start] ------------------------------------------
NewDragonSkillLockCmd = class("NewDragonSkillLockCmd", LuaCommandBase)
function NewDragonSkillLockCmd.create(type, lockArr)
    local ret = NewDragonSkillLockCmd.new()
    ret:initWithName("petdragon.lock.skill")
    ret:putParam("type", CCInteger:create(type)) --  0:加锁；1:解锁
    local arr = CCArray:create()
    for i=1, #lockArr do
        arr:addObject(CCString:create(lockArr[i]))
    end
    ret:putParam("lockArr", arr)
    return ret
end

function NewDragonSkillLockCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    flag = dictToLuaTable(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    DragonController:call("initDragonSkill", dict:objectForKey("params"))
    return true
end
-------------------------------------------- 龙技能加锁解锁[end] ------------------------------------------

