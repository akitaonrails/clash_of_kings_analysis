FestivalFlopCardController = FestivalFlopCardController or {}
local FestivalFlopCardController = class("FestivalFlopCardController")
local DailyActivityManager = require("game.dailyActivity.DailyActivityManager")

--------------------------- 获取信息 Start ---------------------------
local FlopCardInfoCmd = class("FlopCardInfoCmd", LuaCommandBase)
local FLOP_CARD_INFO = "flopcard.info"
function FlopCardInfoCmd.create()
    local ret = FlopCardInfoCmd.new()
    ret:initWithName(FLOP_CARD_INFO)
    return ret
end

function FlopCardInfoCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= FLOP_CARD_INFO then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)

    if tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    FestivalFlopCardController:parseFlopCardInfo(tbl)

    CCSafeNotificationCenter:postNotification(FLOP_CARD_INFO)

    return true
end
--------------------------- 获取信息 End ---------------------------

--------------------------- 刷新 Start ---------------------------
local FlopCardRefreshCmd = class("FlopCardRefreshCmd", LuaCommandBase)
local FLOP_CARD_REFRESH = "flopcard.refresh"
function FlopCardRefreshCmd.create()
    -- dump("FlopCardRefreshCmd.create+++")
    local ret = FlopCardRefreshCmd.new()
    ret:initWithName(FLOP_CARD_REFRESH)
    return ret
end

function FlopCardRefreshCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= FLOP_CARD_REFRESH then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "FlopCardRefreshCmd.handleReceive+++", 10)

    if tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    FestivalFlopCardController:parseFlopCardInfo(tbl)

    CCSafeNotificationCenter:postNotification(FLOP_CARD_REFRESH)

    return true
end
--------------------------- 刷新 End ---------------------------

--------------------------- 抽奖 Start ---------------------------
local FlopCardDrawCmd = class("FlopCardDrawCmd", LuaCommandBase)
local FLOP_CARD_DRAW = "flopcard.draw"
function FlopCardDrawCmd.create(idx)
    local ret = FlopCardDrawCmd.new()
    ret:initWithName(FLOP_CARD_DRAW)
    ret:putParam("pos", CCInteger:create(tonumber(idx)))
    return ret
end

function FlopCardDrawCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= FLOP_CARD_DRAW then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)

    if tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    FestivalFlopCardController:parseFlopCardInfo(tbl)

    CCSafeNotificationCenter:postNotification(FLOP_CARD_DRAW)

    return true
end
--------------------------- 抽奖 End ---------------------------



---------------------------一键翻牌 ---------------------------
local FlopAllCardCmd = class("FlopAllCardCmd", LuaCommandBase)
local FLOP_CARD_DRAW_ALL = "flopcard.autodraw"
function FlopAllCardCmd.create()
    local ret = FlopAllCardCmd.new()
    ret:initWithName(FLOP_CARD_DRAW_ALL)
    return ret
end

function FlopAllCardCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= FLOP_CARD_DRAW_ALL then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)

    if tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    FestivalFlopCardController:parseFlopCardInfo(tbl)
    CCSafeNotificationCenter:postNotification(FLOP_CARD_DRAW_ALL)
    return true
end


-----------------------------------------------------------------
function FestivalFlopCardController:ctor()
    self.m_flopCardInfo = {}
    self.m_flopV1Key = "FlopAutoV1"
end

function FestivalFlopCardController:getConfigData()
    if self.itemListTbl == nil then
        local itemListStr = DailyActivityManager.flop_libao
        local itemId = DailyActivityManager.flop_itemId
        local tbl = {}
        local tmp = string.split(itemListStr, "|")
        for _, str in pairs(tmp) do
            if str ~= "" then 
                local tmp1 = string.split(str, ";") -- {gold_8;700}
                local data = tbl[tmp1[1]] or {}
                data[#data + 1] = {
                    type = 0,
                    itemId = itemId,
                    num = tonumber(tmp1[2]) or 0,
                }
                tbl[tmp1[1]] = data
            end
        end
        self.itemListTbl = tbl
    end
    return self.itemListTbl
end

function FestivalFlopCardController:getFunctionOn()
    if UiCompoentControoller.checkHasInitData() then
        if self.functionOnKeys == nil then
            self.functionOnKeys = CCCommonUtilsForLua:isFunOpenByKey("flop_card")
        end
        return self.functionOnKeys
    else
        return CCCommonUtilsForLua:isFunOpenByKey("flop_card")
    end
end

function FestivalFlopCardController:getActExtraItemData(goldKey)
    if not self:getFunctionOn()  then
        return nil
    end

    local getActObj = ActivityController:call("getActObj", "57275")
    if not getActObj then return nil end

    local endTime = tonumber(getActObj:getProperty("endTime"))
    if endTime > 0 and getWorldTime() <= endTime then
        local data = self:getConfigData()
        if table_is_empty(data) then
            return nil
        end

        return data[goldKey]
    end
    return nil
end

function FestivalFlopCardController:parseFlopCardInfo(tbl)
    self.m_flopCardInfo = tbl
    -- dump(self.m_flopCardInfo , "FestivalFlopCardController:parseFlopCardInfo", 10)
end

function FestivalFlopCardController:isNoOneFloped( )
    -- dump(self.m_flopCardInfo, "FestivalFlopCardController:isNoOneFloped+++",10)
    local isNoOneFloped = true  
    if self.m_flopCardInfo.lotteryInfo then 
        for k,v in pairs(self.m_flopCardInfo.lotteryInfo) do 
            if tonumber(v.posState) > 0 then 
                isNoOneFloped = false
                break
            end
        end
    end
    return isNoOneFloped
end

function FestivalFlopCardController:getFlopStared( )
    return self.bIsFlopStared --是否已开始翻牌
end

function FestivalFlopCardController:setFlopStared( stared )
    self.bIsFlopStared = stared
end

function FestivalFlopCardController:isActOver( )
    local actOver = true
    local getActObj = ActivityController:call("getActObj", "57275")
    if getActObj then 
        local endTime = tonumber(getActObj:getProperty("endTime")) 
        if endTime > 0 and getWorldTime() < endTime then
            actOver = false
        end
    end
    return actOver
end

function FestivalFlopCardController:reqOpenAllCards( )
    local cmd = FlopAllCardCmd.create()
    cmd:send()
end

function FestivalFlopCardController:isFlopFinish( )
    local isFinish = true
    for k,v in pairs(self.m_flopCardInfo.lotteryInfo) do
        if tonumber(v.posState) == 0 then
            isFinish = false
            break
        end
    end
    return isFinish
end

function FestivalFlopCardController:getNowShowCardsNum(  )
    local cardsNum = 0
    for k,v in pairs(self.m_flopCardInfo.lotteryInfo) do
        if tonumber(v.posState) > 0 then
            cardsNum = cardsNum + 1
        end
    end
    return cardsNum
end

function FestivalFlopCardController:getNextCardLimit(  )
    return DailyActivityManager.flop_nextCard_limit
end

function FestivalFlopCardController:getAllGroupRate()
    local refreshRate = DailyActivityManager.flop_refrsh_rate
    local tempTbl = string.split(refreshRate, "|")
    local allRate = 0
    local rateTbl = {}
    for k,v in pairs(tempTbl) do
        local tempTbl2 = string.split(v, ";")
        allRate = allRate + tonumber(tempTbl2[2])
        rateTbl[k] = tempTbl2[2]
    end
    if allRate <= 0 then
        return 0
    end
    local showResult = ""
    local nowNum = 0
    local tempRate = 0
    for i=1,#tempTbl do
        nowNum = nowNum + 1
        if #tempTbl - nowNum <= 0 then
            break
        end
        local showrate = tonumber(rateTbl[i]) * 100 / allRate
        showrate = string.format('%.2f',showrate)
        tempRate = tempRate + tonumber(showrate)
        showResult = showResult .. tostring(showrate) .. "%/"
    end
    local leftRate = 100 - tempRate
    showResult = showResult .. string.format('%.2f',leftRate) .. "%"
    return showResult
end

function FestivalFlopCardController:getFlopCardInfo(  )
    local infoCmd = FlopCardInfoCmd.create()
    infoCmd:send()
end

function FestivalFlopCardController:refreshFlopCardInfo(  )
    local refrshCmd = FlopCardRefreshCmd.create()
    refrshCmd:send()
end

function FestivalFlopCardController:drawFlopCard( idx )
    local drawCmd = FlopCardDrawCmd.create(idx)
    drawCmd:send()
end

function FestivalFlopCardController:getTodayNotShowKey(  )
    return "FFlopCard"
end

function FestivalFlopCardController:getTodayAutoFlopKey(  )
    return "FFlopAuto"
end

function FestivalFlopCardController:isOptimizationV1(  )
    if UiCompoentControoller.checkHasInitData() then
        if self.functionOnKeys == nil then
            self.functionOnKeys = CCCommonUtilsForLua:isFunOpenByKey("flop_card_key")
        end
        return self.functionOnKeys
    else
        return CCCommonUtilsForLua:isFunOpenByKey("flop_card_key")
    end
end

function FestivalFlopCardController:accessFlopV1( var )
    self.m_flopV1Key = self.m_flopV1Key or "FlopAutoV1"
    return utils.accessLocal(self.m_flopV1Key,var,'0')
end

function FestivalFlopCardController:getAutoFlopCoinThres(  )
    return 60000
end

return FestivalFlopCardController
