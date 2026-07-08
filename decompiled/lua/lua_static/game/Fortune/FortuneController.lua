local FortuneController = class("FortuneController")

local fortuneInstance = nil

local PrayType2Dialog = 
{
    --许愿池
    ["0"] = "4510225",
    --联盟宝藏(暂未开发)
    ["1"] = "134000",
}


local ParyType = 
{
    --许愿池
    WishingPool = 0,
    
}

---------------------cmd start---------------------
local GetPrayDataCmd = class("GetPrayDataCmd", LuaCommandBase)
function GetPrayDataCmd:create()
    local ret = GetPrayDataCmd.new()
    ret:initWithName("fortune.getPrayView")
	return ret
end

function GetPrayDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	-- Dprint("GetPrayDataCmd:handleReceive | parse tbl=", tbl)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "GetPrayDataCmd handleReceive")
    if CCCommonUtilsForLua:isFunOpenByKey("new_fortune_view") then
        FortuneController.getInstance():parseDataNew(tbl)
    else
        FortuneController.getInstance():parseData(tbl)
    end
    return true
end

local Pray4OtherCmd = class("Pray4OtherCmd", LuaCommandBase)
function Pray4OtherCmd:create(uid, prayType,subType)
    local ret = Pray4OtherCmd.new()
    ret:initWithName("fortune.pray")
    ret:putParam("bePrayUid", CCString:create(uid))
    ret:putParam("type", CCInteger:create(prayType))
    if subType ~= nil then
       ret:putParam("subType", CCString:create(subType))
    end    
	return ret
end

function Pray4OtherCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	-- Dprint("Pray4OtherCmd:handleReceive | parse tbl=", tbl)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "Pray4OtherCmd handleReceive")
    if CCCommonUtilsForLua:isFunOpenByKey("new_fortune_view") then
        FortuneController.getInstance():parseDataNew(tbl)
    else
        FortuneController.getInstance():parseData(tbl)
    end
    return true
end

function Pray4OtherCmd:errorCallBack(tbl)
    --返回以下错误码 将玩家从列表移除 
    --5602002=您的盟友正处于跨服状态，无法对他的许愿池进行祝福。
    --5602007=您的盟友，今天已经许愿超过50次，无法再进行祝福。
    --5602009=您要祝福的领主与您不是同一联盟或已经离开联盟，无法祝福
    
    LuaController:flyHint("", "", getLang(tbl.errorCode))

    if tbl.errorCode == "5602002" or tbl.errorCode == "5602007" or tbl.errorCode == "5602009" then
        if tbl.infoDic and tbl.infoDic.bePrayUid and tbl.infoDic.type then
            FortuneController.getInstance():eraseData(tbl.infoDic.bePrayUid, tbl.infoDic.type)
        end
    end
end

---------------------cmd finish---------------------

function FortuneController.getInstance()
    if not fortuneInstance then
        fortuneInstance = FortuneController.new()
    end

    return fortuneInstance
end

function FortuneController:ctor()
    self.fortune = -1
    self.maxColor = -1
    self.leftPrayCount = 0
    self.prayLogArray = {}
    self.prayUserArray = {}
    self.prayUserMap = {}

    -- 许愿池
    self.prayUserArrayForWishing = {}
    self.prayUserMapForWishing = {}
    -- 联盟宝藏
    self.prayUserArrayForTreasure = {}
    self.prayUserMapForTreasure = {}
end

function FortuneController:initData(dict)
    if not dict then return end
	local params = dict:objectForKey("fortuneObj")
    if params then
        local tbl = dictToLuaTable(params)
        -- dump(tbl, "FortuneController:initData")
		self.fortune = atoi(tbl.fortune)
	end
end

function FortuneController:reqFortuneData()
    local reqCmd = GetPrayDataCmd:create()
    reqCmd:send()
end

function FortuneController:pray4Other(uid, prayType,subType)
    --5602001=您加入联盟未满24小时，不能对其他盟友进行祝福。
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	local worldTime = GlobalData:call("shared"):call("getWorldTime")
	local joinTime = allianceInfo:getProperty("joinTime")
	local passTime = worldTime - joinTime
	local secondsPerDay = 24 * 60 * 60
	if passTime < secondsPerDay then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("5602001"))
		return
    end

    if tonumber(prayType) == ParyType.WishingPool then
        --5602010=您的许愿池等级未达到条件，无法为盟友祝福。
        local buildId = FunBuildController:call("getMaxLvBuildByType", 428000)
        if not (buildId > 0) then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("5602010"))
            return
        end
    end
    

    --5602005=领主大人，您的祝福次数已用尽，无法再进行祝福。
    if self.leftPrayCount < 1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("5602005"))
		return
    end

    --5602008=已达最大品质，无法再进行祝福
    local key = tostring(uid) .. "-" .. tostring(prayType)
    if subType then
        key = subType
    end

    if CCCommonUtilsForLua:isFunOpenByKey("new_fortune_view") then
        if tonumber(prayType) == ParyType.WishingPool then -- 许愿池
            if self.prayUserMapForWishing[key] then
                local nowColor = self.prayUserMapForWishing[key].color
                if atoi(nowColor) >= atoi(self.maxColor) then
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("5602008"))
                    return 
                end
            end
        else -- 联盟宝藏
            if self.prayUserMapForTreasure[key] then
                local nowColor = self.prayUserMapForTreasure[key].color
                if atoi(nowColor) >= atoi(self.maxColor) then
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("5602008"))
                    return 
                end
            end
        end
    else
        if self.prayUserMap[key] then
            local nowColor = self.prayUserMap[key].color
            if atoi(nowColor) >= atoi(self.maxColor) then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("5602008"))
                return 
            end
        end
    end

    local reqCmd = Pray4OtherCmd:create(tostring(uid), atoi(prayType),subType)
    reqCmd:send()
end

function FortuneController:parseData(data)
    if data.leftPrayCount then 
        self.leftPrayCount = atoi(data.leftPrayCount)
        self:notifyUpdateCount()
    end

    if data.prayLogArray then
        self.prayLogArray = data.prayLogArray
        self:notifyUpdateLog()
    end

    if data.maxColor then
        self.maxColor = atoi(data.maxColor)
    end

    if data.prayUserArray then
        self.prayUserArray = {}
        self.prayUserMap = {}

        local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")

        --拆开前排序 提升效率
        local function sortByRank(m1, m2)
            if m1 and m2 then
                if m1.uid == uid then
                    return true
                elseif m2.uid == uid then
                    return false
                else
                    if atoi(m1.isReturn) ~= atoi(m2.isReturn) then
                        return atoi(m2.isReturn) < atoi(m1.isReturn)
                    else
                        return atoi(m2.rank) < atoi(m1.rank)
                    end
                end
            else
                return true
            end
        end
        table.sort(data.prayUserArray, sortByRank)

        for _, prayData in ipairs(data.prayUserArray) do
            for _, sParyData in ipairs(prayData.typeArray) do
                local uData = {}
                for k, v in pairs(prayData) do 
                    if k ~= "typeArray" then
                        uData[k] = v
                    end
                end

                for k, v in pairs(sParyData) do                    
                    uData[k] = v
                   
                end
              
                table.insert(self.prayUserArray, uData)

                if uData.uid and uData.type then
                    local key = tostring(uData.uid) .. "-" .. tostring(uData.type)
                    if uData.subType then
                        key = uData.subType
                    end
                    self.prayUserMap[key] = uData
                end
            end
            prayData.typeArray = nil
        end
        self:notifyUpdatePray()
    end

    --祝福成功音效
    if data.playAudio then
        if data.playAudio == "1" then
            SoundController:call("playEffects", "ui_loteryrwd")
        end
    end
end

function FortuneController:parseDataNew(data)
    if data.leftPrayCount then 
        self.leftPrayCount = atoi(data.leftPrayCount)
        self:notifyUpdateCount()
    end

    if data.prayLogArray then
        self.prayLogArray = data.prayLogArray
        self:notifyUpdateLog()
    end

    if data.maxColor then
        self.maxColor = atoi(data.maxColor)
    end

    if data.cdTime then
        self.cdTime = atoi(data.cdTime)/1000
    end

    if data.prayUserArray then
        -- 许愿池
        self.prayUserArrayForWishing = {}
        self.prayUserMapForWishing = {}
        -- 联盟宝藏
        self.prayUserArrayForTreasure = {}
        self.prayUserMapForTreasure = {}

        local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")

        for _, prayData in ipairs(data.prayUserArray) do
            for _, sParyData in ipairs(prayData.typeArray) do
                local uData = {}
                for k, v in pairs(prayData) do 
                    if k ~= "typeArray" then
                        uData[k] = v
                    end
                end

                for k, v in pairs(sParyData) do                    
                    uData[k] = v
                end

                uData["isColorLimit"] = atoi(uData.color) >= atoi(self.maxColor)
                uData["isCountLimit"] = atoi(uData.bePrayCount) >= atoi(uData.maxCount)
                uData["canPray"] = not (uData["isColorLimit"] or uData["isCountLimit"])
              
                if uData.type == "0" then
                    table.insert(self.prayUserArrayForWishing, uData)
                else
                    table.insert(self.prayUserArrayForTreasure, uData)
                end

                if uData.uid and uData.type then
                    local key = tostring(uData.uid) .. "-" .. tostring(uData.type)
                    if uData.subType then
                        key = uData.subType
                    end
                    if uData.type == "0" then
                        self.prayUserMapForWishing[key] = uData
                    else
                        self.prayUserMapForTreasure[key] = uData
                    end
                end
            end
            prayData.typeArray = nil
        end

        -- 玩家自己的祝福->可点击的盟友祝福->已到达最大品质的祝福->次数已满的祝福    可点击的盟友祝福内优先显示运势品质低的。
        local function sortByRank(m1, m2)
            if m1 and m2 then
                local isSelf1 = m1.uid == uid
                local isSelf2 = m2.uid == uid
                if isSelf1 and isSelf2 then
                    -- 同一玩家的数据也要排序
                    if m1.canPray and m2.canPray then
                        return atoi(m1.color) < atoi(m2.color)
                    elseif m1.canPray then
                        return true
                    elseif m2.canPray then
                        return false
                    else -- (not m1.canPray and not m1.canPray)
                        if m1.isColorLimit then
                            return true
                        elseif m2.isColorLimit then
                            return false
                        else
                            return false
                        end
                    end
                elseif isSelf1 then
                    return true
                elseif isSelf2 then
                    return false
                elseif atoi(m1.isReturn) ~= atoi(m2.isReturn) then
                    return atoi(m2.isReturn) < atoi(m1.isReturn)
                elseif m1.canPray and m2.canPray then
                    return atoi(m1.color) < atoi(m2.color)
                elseif m1.canPray then
                    return true
                elseif m2.canPray then
                    return false
                else -- (not m1.canPray and not m1.canPray)
                    if m1.isColorLimit then
                        return true
                    elseif m2.isColorLimit then
                        return false
                    else
                        return m1.uid < m2.uid
                    end
                end
            else
                return true
            end
        end
        table.sort(self.prayUserArrayForWishing, sortByRank)
        table.sort(self.prayUserArrayForTreasure, sortByRank)
        
        self:notifyUpdatePray()
        self:notifyUpdateTime()
    end

    --祝福成功音效
    if data.playAudio then
        if data.playAudio == "1" then
            SoundController:call("playEffects", "ui_loteryrwd")
        end
    end
end

function FortuneController:parsePushData(data)
    if data.uid and data.type then
        local key = tostring(data.uid) .. "-" .. tostring(data.type)
        if data.subType then
            key = data.subType
        end

        if CCCommonUtilsForLua:isFunOpenByKey("new_fortune_view") then
            if tonumber(data.type) == ParyType.WishingPool then -- 许愿池
                if self.prayUserMapForWishing[key] then
                    self.prayUserMapForWishing[key].bePrayCount = data.bePrayCount
                    if data.color then
                        self.prayUserMapForWishing[key].color = data.color
                    end
                    if data.multiple then
                        self.prayUserMapForWishing[key].multiple = data.multiple
                    end
                    self:notifyUpdatePray()
                end
            else -- 联盟宝藏
                if self.prayUserMapForTreasure[key] then
                    self.prayUserMapForTreasure[key].bePrayCount = data.bePrayCount
                    if data.color then
                        self.prayUserMapForTreasure[key].color = data.color
                    end
                    if data.multiple then
                        self.prayUserMapForTreasure[key].multiple = data.multiple
                    end
                    self:notifyUpdatePray()
                end
            end
        else
            if self.prayUserMap[key] then
                self.prayUserMap[key].bePrayCount = data.bePrayCount
                if data.color then
                    self.prayUserMap[key].color = data.color
                end
                if data.multiple then
                    self.prayUserMap[key].multiple = data.multiple
                end
                self:notifyUpdatePray()
            end
        end
    end

    if data.prayLogObj then
        table.insert(self.prayLogArray, 1, data.prayLogObj)
        self:notifyUpdateLog()
        if CCCommonUtilsForLua:isFunOpenByKey("new_fortune_view") then
            self:notifyChatShareNew(data.prayLogObj)
        else
            self:notifyChatShare(data.prayLogObj)
        end
    end
end

function FortuneController:eraseData(uid, prayType)
    if CCCommonUtilsForLua:isFunOpenByKey("new_fortune_view") then
        if tonumber(prayType) == ParyType.WishingPool then -- 许愿池
            self:removeElementFromMap(self.prayUserMapForWishing, uid, prayType)
        else -- 联盟宝藏
            self:removeElementFromMap(self.prayUserMapForTreasure, uid, prayType)
        end
    else
        local eIndex = -1
        for index, prayData in ipairs(self.prayUserArray) do
            if prayData.uid == uid and atoi(prayData.type) == atoi(prayType) then
                eIndex = index
                break
            end
        end
    
        if eIndex > 0 then table.remove(self.prayUserArray, eIndex) end
    
        local key = tostring(uid) .. "-" .. tostring(prayType)
        self.prayUserMap[key] = nil
    end

    self:notifyUpdatePray()
end

function FortuneController:removeElementFromMap(dataMap, uid, prayType)
    local eIndex = -1

    for index, prayData in ipairs(dataMap) do
        if prayData.uid == uid then
            eIndex = index
            break
        end
    end

    if eIndex > 0 then table.remove(dataMap, eIndex) end

    local key = tostring(uid) .. "-" .. tostring(prayType)
    dataMap[key] = nil
end

function FortuneController:notifyUpdatePray()
    CCSafeNotificationCenter:postNotification("FortuneMainView:updatePray")
end

function FortuneController:notifyUpdateLog()
    CCSafeNotificationCenter:postNotification("FortuneMainView:updateLog")
end

function FortuneController:notifyUpdateCount()
    CCSafeNotificationCenter:postNotification("FortuneMainView:updateCount")
end

function FortuneController:notifyUpdateTime()
    CCSafeNotificationCenter:postNotification("FortuneMainView:updateTime")
end

--紫色发聊天
local notifyThreshold = 3
function FortuneController:notifyChatShare(log)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local name = playerInfo:getProperty("name")
    --谁提升的谁分享
    if log.strPara1 == name and atoi(log.intPara2) ~= atoi(log.intPara3) and atoi(log.intPara3) >= notifyThreshold then
        local dialogId = "5602012"
        local colorDialog = getColorDialogByQuality(atoi(log.intPara3) + 1)
        local color1 = getRGBByQuality(atoi(log.intPara2) + 1)
        local colorStr1 = color1.r .. ":" .. color1.g .. ":" .. color1.b
        local color2 = getRGBByQuality(atoi(log.intPara3) + 1)
        local colorStr2 = color2.r .. ":" .. color2.g .. ":" .. color2.b
        local param = {
            {
                type = 0,
                text = log.strPara2,
            },
            {
                type = 2,
                dialog = self:getPrayName(log.type),
                textColor = colorStr1,
            },
            {
                type = 2,
                dialog = colorDialog,
                textColor = colorStr2,
            }
        }

        local uid = playerInfo:getProperty("uid")
        local chat = require("game.controller.ChatSharedController")
        chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, dialogId, param, "FortuneChatShare", log.type)
    end
end

function FortuneController:notifyChatAskHelp(name)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local mineUid = playerInfo:getProperty("uid")
 
    local dialogId = "5602037"
    
    local param = {
        {
            type = 0,
            text = name,
        },
        {
            type = 0,
            text = name,
        }
    }

    local uid = playerInfo:getProperty("uid")
    local chat = require("game.controller.ChatSharedController")
    chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, dialogId, param, "FortuneChatAskHelp", mineUid)

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("102521"))
end

function FortuneController:touchShareMsg(specUid)
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        return
    end

    local view = Drequire("game.Fortune.FortuneMainView"):create(specUid)
    if view then
        PopupViewController:addPopupInView(view)
    end 
end

function FortuneController:getPrayName(prayType)
    return PrayType2Dialog[tostring(prayType)] or ""
end

function FortuneController:getFortuneProp(fortune, key)
    if not self.fortuneMap then
        self.fortuneMap = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("fortune")
        for k, v in pairs(xmlData or {}) do
            if v.userFortune then
                self.fortuneMap[tostring(v.userFortune)] = v
            end
        end
    end

    return self.fortuneMap[tostring(fortune)] and self.fortuneMap[tostring(fortune)][key] or ""
end

function FortuneController:getFortuneToday(receiver)
    if receiver and self.fortune > -1 then
        receiver:setObject(CCString:create(tostring(self.fortune)), "fortune")
    end
end

function FortuneController:getJumpMap()
    local jumpStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "fortune", "k1")
    local solts = splitString(jumpStr, "|")
    self.jumpMap = {}
    for _, solt in ipairs(solts) do
        local data = splitString(solt, ";")
        if #data > 1 then
            self.jumpMap[data[1]] = {data[2], data[3]}
        end
    end
    return self.jumpMap
end

function FortuneController:getJumpData(prayType)
    if not self.jumpMap then
        self.jumpMap = self:getJumpMap()
    end

    if self.jumpMap[tostring(prayType)] then
        return atoi(self.jumpMap[tostring(prayType)][1]), self.jumpMap[tostring(prayType)][2]
    end
end

function FortuneController:jumpToTarget(prayType)
    local goType, goItemId = self:getJumpData(prayType)
    if goType then
        CCCommonUtilsForLua.jumpToTarget( goType, goItemId)
    end
end

function FortuneController:openExplain(fortune)
    local mine = true
    if fortune then
        mine = false
    else
        fortune = atoi(self.fortune)
    end
    
    local btns =
    {
        {
            title = "5602023",
            image = "BTN_huanganniu.png",
            size = cc.size(210, 56),
            cb = function()
                local view = Drequire("game.Fortune.FortuneMainView"):create()
                if view then
                    PopupViewController:addPopupInView(view)
                end
            end
        }
    }

    local params = {}
    params.btns = btns

    local final = "<s 18><c b8ac84ff>"
    local color = "<c " .. getHexRgbaByQuality(fortune + 1) .. ">"
    local param = getLang(self:getFortuneProp(fortune, "name")) .. "<c b8ac84ff>"
    final = final .. getLang("5602022", color .. param)
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(final, params)
	PopupViewController:addPopupView(view)
end
function FortuneController:getAllianceBoxColor(color)
    if color == 0 then
        return cc.c3b(234, 223, 210) --白
    elseif color == 1 then
        return cc.c3b(107, 153, 26) --绿
    elseif color == 2 then
        return cc.c3b(33, 122, 179) --蓝
    elseif color == 3 then
        return cc.c3b(153, 82, 201) --紫
    elseif color == 4 then
        return cc.c3b(179, 102, 33) --cheng
    elseif color == 5 then 
        return cc.c3b(219, 176, 58) --jin
    elseif color == 6 then 
        return cc.c3b(255, 0, 0)
    else
        return cc.c3b(255,255,255)
    end
end
function FortuneController:purge()
    fortuneInstance = nil
end

function FortuneController:getAllianceBoxHexColor(color)
    if color == 0 then
        return "ffffff"
    elseif color == 1 then
        return "84e9aa"
    elseif color == 2 then
        return "3da4c6"
    elseif color == 3 then
        return "9c64ae"
    elseif color == 4 then
        return "d07c44"
    elseif color == 5 then 
        return "ffeb1e"
    elseif color == 6 then 
        return "ff0000"
    else
        return "ffffff"
    end
end

function FortuneController:sendChatMessage(itemId, nameStr, color)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") then
        local dialog = "102519" -- 102519=我正在挖掘{0}，请协助我开启该宝藏

        local mineUid = playerInfo:getProperty("uid")
        local myAllianceId = playerInfo:call("getAllianceId")
        
        local param = 
        {
            key = "FortuneHelp",
            uid = mineUid,
            itemId = itemId,
            nameStr = nameStr,
        }
        --回调参数
        local json = require("CommonLib.dkjson")
        local paramStr = json.encode(param)
    
        local tData = {
            channelType = 1,
            channelId = myAllianceId,
            content = dialog,
            post = 39,
            extra = 
            {
                sourceType = 1,
                isShowHorn = 0,
                isSelfCanClick = 1,
                recordClickStatu = 0,
                bubbleImageName = "https://asset.cok.chat/100001/image/bubble/godgift/chat_bubble_god_gift_{isSelfMessage}_normal_v1.9.png",
                
                contentInfo = 
                {
                    contentType = 2,
                    textColor = "#b5602d",
                    clickInfo =
                    {
                        jumpType = 1,
                        param = paramStr,
                    },
                    replaceWords = 
                    {
                        {
                            content = nameStr,
                            contentType = 1,
                            color = color,
                            underlineColor = color,
                            clickInfo =
                            {
                                jumpType = 1,
                                param = paramStr,
                            },
                        },
                    }
                }
            }
        }
    
        require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681118"))
    else
        CCCommonUtilsForLua:call("flyText", getLang("111138"));
    end
end

--2019新版聊天消息回调
function FortuneController:handleClickMessage(pData)
    local shareKey = pData.key
    local itemId = pData.itemId
    local uid = pData.uid
    if shareKey and itemId then
        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        else
            local view = Drequire("game.Fortune.FortuneMainView"):create("", 1)  -- FORTUNE_TYPE.AllianceTreasure
            if view then
                PopupViewController:addPopupInView(view)
            end
        end
    end
end

--紫色发聊天
function FortuneController:notifyChatShareNew(log)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local name = playerInfo:getProperty("name")
    if log.strPara1 == name and atoi(log.intPara2) ~= atoi(log.intPara3) and atoi(log.intPara3) >= notifyThreshold then
        local dialog = "5602012" -- {0}，我把你的{1}刷成了{2}，赶快去看看吧！

        local mineUid = playerInfo:getProperty("uid")
        local myAllianceId = playerInfo:call("getAllianceId")
        
        local colorDialog = getColorDialogByQuality(atoi(log.intPara3) + 1)
        local color1 = "#"..self:getAllianceBoxHexColor(atoi(log.intPara2))
        local color2 = "#"..self:getAllianceBoxHexColor(atoi(log.intPara3))

        local param = 
        {
            key = "FortuneNotifyChatShareNew",
            uid = mineUid,
            type = atoi(log.type),
        }
        --回调参数
        local json = require("CommonLib.dkjson")
        local paramStr = json.encode(param)
    
        local tData = {
            channelType = 1,
            channelId = myAllianceId,
            content = dialog,
            post = 39,
            extra = 
            {
                sourceType = 1,
                isShowHorn = 0,
                isSelfCanClick = 1,
                recordClickStatu = 0,
                bubbleImageName = "https://asset.cok.chat/100001/image/bubble/godgift/chat_bubble_god_gift_{isSelfMessage}_normal_v1.9.png",
                
                contentInfo = 
                {
                    contentType = 2,
                    textColor = "#b5602d",
                    clickInfo =
                    {
                        jumpType = 1,
                        param = paramStr,
                    },
                    replaceWords = 
                    {
                        {
                            content = log.strPara2,
                            contentType = 1,
                            -- color = color,
                            -- underlineColor = color,
                            clickInfo =
                            {
                                jumpType = 1,
                                param = paramStr,
                            },
                        },
                        {
                            content = getLang(self:getPrayName(log.type)),
                            contentType = 1,
                            color = color1,
                            underlineColor = color1,
                            clickInfo =
                            {
                                jumpType = 1,
                                param = paramStr,
                            },
                        },
                        {
                            content = getLang(colorDialog),
                            contentType = 1,
                            color = color2,
                            underlineColor = color2,
                            clickInfo =
                            {
                                jumpType = 1,
                                param = paramStr,
                            },
                        },
                    }
                }
            }
        }
    
        require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681118"))
    end
end

--2019新版聊天消息回调
function FortuneController:handleClickShareMessage(pData)
    local shareKey = pData.key
    local type = atoi(pData.type)
    local uid = pData.uid
    if shareKey and type then
        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        else
            local view = Drequire("game.Fortune.FortuneMainView"):create("", type)  -- FORTUNE_TYPE
            if view then
                PopupViewController:addPopupInView(view)
            end
        end
    end
end

return FortuneController