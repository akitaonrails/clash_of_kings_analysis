--[[ 
    手抓饭控制类
 ]]
local FestivalActivitiesMakexxxController = class("FestivalActivitiesMakexxxController")

---------------------------送蛋糕---------------------------
FestivalActivitiesMakexxxController.SendFestivalGiftMsg = "festivalview.sendgift" 
local SendFestivalGiftCmd = class("SendFestivalGiftCmd", LuaCommandBase)
function SendFestivalGiftCmd.create(activityId, targetUid, giftId, time, callBack)
    -- MyPrint("SendFestivalGiftCmd.create+++",activityId, targetUid, giftId, callBack)
    local ret = SendFestivalGiftCmd.new()
    ret:initWithName(FestivalActivitiesMakexxxController.SendFestivalGiftMsg)
    ret:putParam("giftId", CCString:create(tostring(giftId)))
    ret:putParam("targetUid", CCString:create(tostring(targetUid)))
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    ret:putParam("lastAskTime", CCString:create(tostring(time)))
    ret.activityId = activityId
    ret.giftId = giftId
    ret._callBack = callBack
    return ret
end

function SendFestivalGiftCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl,self.activityId, self.giftId)
    end
    CCCommonUtilsForLua:call("flyHint","","",getLang("110235"))
    return true
end

---------------------------捐献道具---------------------------
FestivalActivitiesMakexxxController.DonateItemMsg = "festivalview.donate" 
local DonateItemCmd = class("DonateItemCmd", LuaCommandBase)    
function DonateItemCmd.create(activityId, itemId, formular,callBack)
    local ret = DonateItemCmd.new()
    ret:initWithName(FestivalActivitiesMakexxxController.DonateItemMsg)
    ret:putParam("itemId", CCString:create(tostring(itemId)))
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    if formular ~= nil then
        ret:putParam("formular", CCString:create(tostring(formular)))
    end
   
    ret.activityId = activityId
    ret._callBack = callBack
    return ret
end

function DonateItemCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl,self.activityId)
    end
    return true
end

---------------------------蛋糕仓库数据---------------------------
FestivalActivitiesMakexxxController.CakeInStoreMsg = "festivalview.data1" 
local CakeInStoreCmd = class("CakeInStoreCmd", LuaCommandBase)
function CakeInStoreCmd.create(activityId, callBack)
    local ret = CakeInStoreCmd.new()
    ret:initWithName(FestivalActivitiesMakexxxController.CakeInStoreMsg)
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    ret.activityId = activityId
    ret._callBack = callBack
    return ret
end

function CakeInStoreCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl,self.activityId)
    end
    return true
end

---------------------------蛋糕奖励数据---------------------------
FestivalActivitiesMakexxxController.CakeRewardMsg = "festivalview.data2" 
local CakeRewardCmd = class("CakeRewardCmd", LuaCommandBase)
function CakeRewardCmd.create(activityId, callBack)
    local ret = CakeRewardCmd.new()
    ret:initWithName(FestivalActivitiesMakexxxController.CakeRewardMsg)
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    ret.activityId = activityId
    ret._callBack = callBack
    return ret
end

function CakeRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl,self.activityId)
    end
    return true
end

---------------------------蛋糕奖获赠记录---------------------------
FestivalActivitiesMakexxxController.CakeRecordMsg = "festivalview.data3" 
local CakeRecordCmd = class("CakeRecordCmd", LuaCommandBase)
function CakeRecordCmd.create(activityId, callBack)
    local ret = CakeRecordCmd.new()
    ret:initWithName(FestivalActivitiesMakexxxController.CakeRecordMsg)
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    ret.activityId = activityId
    ret._callBack = callBack
    return ret
end

function CakeRecordCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl,self.activityId)
    end
    return true
end

---------------------------吃蛋糕---------------------------
FestivalActivitiesMakexxxController.EatCakeMsg = "festivalview.reward" 
local EatCakeCmd = class("EatCakeCmd", LuaCommandBase)
function EatCakeCmd.create(activityId,giftId,useType, callBack)
    -- MyPrint("EatCakeCmd.create+++",activityId,giftId,useType, callBack)
    local ret = EatCakeCmd.new()
    ret:initWithName(FestivalActivitiesMakexxxController.EatCakeMsg)
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    ret:putParam("giftId", CCString:create(tostring(giftId)))
    ret:putParam("useType", CCInteger:create(tonumber(useType)))
    ret.activityId = activityId
    ret._callBack = callBack
    return ret
end

function EatCakeCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl,self.activityId)
    end
    return true
end

---------------------------制作xxx---------------------------
FestivalActivitiesMakexxxController.MakeXXXMsg = "festivalview.reward" 
FestivalActivitiesMakexxxController.MakeXXXMainDataMsg = "festivalview.data" 
local MakexxxCmd = class("MakexxxCmd", LuaCommandBase)
function MakexxxCmd.create(activityId, callBack)
    local ret = MakexxxCmd.new()
    ret:initWithName(FestivalActivitiesMakexxxController.MakeXXXMsg)
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    ret._callBack = callBack
    return ret
end

function MakexxxCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

function FestivalActivitiesMakexxxController:reqMakexxx()
	local function callBackFunc( tbl )
        self:processXXXData(tbl)
	end
	local cmd = MakexxxCmd.create(self.actId, callBackFunc)
	cmd:send()
end 

function FestivalActivitiesMakexxxController:processXXXData(tbl)
    GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.reward_array), true)
    self.m_data[self.actId].canMakexxxTimesLeft = self.m_data[self.actId].canMakexxxTimesLeft - 1
    self:postRedMsg()
    CCSafeNotificationCenter:postNotification(FestivalActivitiesMakexxxController.MakeXXXMsg)
end

---------------------------往联盟发消息之前---------------------------
local MakexxxSendHelpMsg = "festivalview.sendhelp" 
local MakexxxSendHelpCmd = class("MakexxxSendHelpCmd", LuaCommandBase)
function MakexxxSendHelpCmd.create(callBack, activityId, itemId)
    -- MyPrint("MakexxxSendHelpCmd.create+++", activityId, itemId)
    local ret = MakexxxSendHelpCmd.new()
    ret._callBack = callBack
    ret.goodsId = itemId
    ret.actId = activityId
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    ret:putParam("itemId", CCString:create(tostring(itemId)))
    ret:initWithName(MakexxxSendHelpMsg)
    return ret
end

function MakexxxSendHelpCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "MakexxxSendHelpCmd:handleReceive tbl is:")
    if self._callBack then
        self._callBack(self.goodsId,tbl.last_ask_time,tbl.uid, tbl)
    end
    return true
end

---------------------------从联盟中赠送确认---------------------------
local MakexxxSendGoodsConfirmMsg = "festivalview.confirm"
local MakexxxSendGoodsConfirmCmd = class("MakexxxSendGoodsConfirmCmd", LuaCommandBase)
function MakexxxSendGoodsConfirmCmd.create(callBack, toUid, time, goodsId, activityId,sendGiftId)
    -- MyPrint("MakexxxSendGoodsConfirmCmd.create toUid, time, goodsId, activityId, sendGiftId+++",toUid, time, goodsId, activityId, sendGiftId)
    local ret = MakexxxSendGoodsConfirmCmd.new()
    ret._callBack = callBack
    ret.toUid = toUid
    ret.time = time
    ret.goodsId = goodsId
    ret.activityId = activityId
    ret.sendGiftId = sendGiftId
    ret:putParam("targetUid", CCString:create(toUid))
    ret:putParam("lastAskTime", CCString:create(time))
    ret:putParam("activityId", CCString:create(tostring(activityId)))
    if sendGiftId then
        ret:putParam("giftId", CCString:create(tostring(sendGiftId)))
    end
    ret:initWithName(MakexxxSendGoodsConfirmMsg)
    return ret
end

function MakexxxSendGoodsConfirmCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl.user_name,self.toUid, self.time, self.goodsId, self.sendGiftId, self.activityId)
    end
    return true
end

---------------------------从背包赠送确认---------------------------
local MakexxxSendGoodsConfirmMsg2 = "festivalview.checkgift"
local MakexxxSendGoodsConfirmCmd2 = class("MakexxxSendGoodsConfirmCmd2", LuaCommandBase)
function MakexxxSendGoodsConfirmCmd2.create(callBack,itemId, activityId, targetUid, sendGiftId,sendName)
    -- MyPrint("MakexxxSendGoodsConfirmCmd2.create+++", callBack,itemId, activityId, targetUid, sendGiftId)
    local ret = MakexxxSendGoodsConfirmCmd2.new()
    ret._callBack = callBack
    ret:initWithName(MakexxxSendGoodsConfirmMsg2)
    ret.itemId = itemId
    ret.sendGiftId = sendGiftId
    ret.sendName = sendName
    ret.targetUid = targetUid
    ret.activityId = activityId
    ret:putParam("activityId", CCString:create(activityId))
    if sendGiftId then
        ret:putParam("giftId", CCString:create(tostring(sendGiftId)))
    end
    if targetUid then
        ret:putParam("targetUid", CCString:create(tostring(targetUid)))
    end
    return ret
end

function MakexxxSendGoodsConfirmCmd2:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl, self.itemId, self.targetUid, self.sendGiftId, self.activityId, self.sendName) 
    end
    return true
end

----------------------cmd end------------------------------
local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesMakexxxController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesMakexxxController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesMakexxxController:ctor()
	self.m_data = {}
    self.minReqHelpIntervalTime = 5*60
    self.nextSendHelpTime = 0
    self.maxSendGiftTimes = 5
    self.isFirstOpen = true
    self.actId = nil
    self.activityId = "57512"
end

function FestivalActivitiesMakexxxController:initConfigData(dict)
    if dict then 
        local params = dict:objectForKey("mid_moon_cake")
        if params then
            local tbl = dictToLuaTable(params)
            self.maxSendGiftTimes = tonumber(tbl.k4) --最大赠送次数
            self.minReqHelpIntervalTime = tonumber(tbl.k5)*60 --求助时间间隔
        end
    end
end

function FestivalActivitiesMakexxxController:reqData(activityId)
    self:initActId(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId), FestivalActivitiesMakexxxController.getInstance()) --调用通用数据接口
end

function FestivalActivitiesMakexxxController:initActId(activityId)
    if self.actId == nil or self.actId ~= activityId then
        self.actId = tostring(activityId)
        local smallCakeId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para15")
        if smallCakeId ~= "" then
            gtblGoodsId.fakePilaf = smallCakeId
        end
    end
end

function FestivalActivitiesMakexxxController:reqReward(activityId)
end

function FestivalActivitiesMakexxxController:getData(activityId)
    self:initActId(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	end
	return nil
end

-- {
-- "activityId" = "57343"
-- "contentTxt" = "亲爱的朋友，请收下我的礼物，愿我们友谊长存！"
-- "sendGiftId" = "1548143784209"
-- "sendToUid"  = "195339893000680"
-- "time"       = "0"
-- "toName"     = "勇哥fighting"
-- }
function FestivalActivitiesMakexxxController:sendGiftMail( data )
    local function callBackFunc( tbl, activityId,giftId)
        self:processSndGift(tbl, activityId, giftId)
    end
    if data.sendToUid then 
        local cmd = SendFestivalGiftCmd.create(data.activityId, data.sendToUid, data.sendGiftId, data.time, callBackFunc)
        cmd:send()
    end
end

function FestivalActivitiesMakexxxController:processSndGift(tbl, activityId, giftId)
    if tbl.success == "1" then 
       self:reqCakeInStore(activityId)
    end
end

function FestivalActivitiesMakexxxController:reqCakeRewards(activityId)
    local function callBackFunc( tbl, activityId)
        self:processCakeRewards(tbl, activityId)
    end
    -- MyPrint("reqCakeRewards+++", activityId)
    local cmd = CakeRewardCmd.create(activityId, callBackFunc)
    cmd:send()
end

function FestivalActivitiesMakexxxController:reqCakeRecord(activityId)
    local function callBackFunc( tbl, activityId)
        self:processCakeRecord(tbl, activityId)
    end
    -- MyPrint("reqCakeRecord+++", activityId)
    local cmd = CakeRecordCmd.create(activityId, callBackFunc)
    cmd:send()
end

function FestivalActivitiesMakexxxController:processCakeRewards(tbl, activityId)
    local tblData = self:getData(activityId)
    tblData.tblMakingRecords = {}
    if tbl.makeGiftRecordArray then
        for k=#tbl.makeGiftRecordArray,1,-1 do 
            tblData.tblMakingRecords[#tblData.tblMakingRecords+1]=tbl.makeGiftRecordArray[k]
        end
    end
    tblData.basicRwdId = tbl.useReward
    tblData.tblRwdInfos = {}
    tblData.tblScoreRwdIds = string.split(tbl.scoreRewards,";")

    for k,id in pairs(tblData.tblScoreRwdIds) do 
        local rwd = GlobalData:call("getCachedRewardData", id)
        tblData.tblRwdInfos[#tblData.tblRwdInfos+1] = rwd and arrayToLuaTable(rwd) or nil
        GlobalData:call("checkAndRequestRewardData", id)
    end
    local rwd = GlobalData:call("getCachedRewardData", tblData.basicRwdId)
    tblData.tblRwdInfos[#tblData.tblRwdInfos+1] = rwd and arrayToLuaTable(rwd) or nil
    GlobalData:call("checkAndRequestRewardData", tblData.basicRwdId)

    local tblRwdDesc  = {}
    local rwdDes = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tostring(activityId), "para13") --0;5;dialog1|
    local tblDes = string.split(rwdDes,"|")
    for k,v in pairs(tblDes) do 
        tblRwdDesc[#tblRwdDesc+1] = string.split(v, ";")
    end
    local function getRwdDesc( score )
        for k,v in pairs(tblRwdDesc) do 
            local min = tonumber(v[1])
            local max = tonumber(v[2])
            local dialog = v[3]
            if score >= min and score <= max then
                return getLang(dialog) 
            elseif score >= min and max == -1 then 
                return getLang(dialog)
            end
        end
        return ""
    end
    if tblData.tblMakingRecords and #tblData.tblMakingRecords > 0 then 
        for k,v in pairs(tblData.tblMakingRecords) do 
            v.rwdDesc = getRwdDesc(tonumber(v.score))
            local tblTmp = string.split(v.material,"|")
            local tblGoods1 = {}
            for k1,v1 in pairs(tblTmp) do
                local goodsNum = string.split(v1,";")
                tblGoods1[goodsNum[1]] = goodsNum[2]
            end
            local tblGoods2 = {}
            local tools = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tostring(activityId), "para1") --"214548;214549;214550"
            tools = string.split(tools,";")
            for k1,t in pairs(tools) do
                if tblGoods1[t] then 
                    tblGoods2[t] = tblGoods1[t]
                else
                    tblGoods2[t] = "0"
                end
            end
            v.tblGoodsUsed = tblGoods2
        end
    end
    CCSafeNotificationCenter:postNotification(FestivalActivitiesMakexxxController.CakeRewardMsg)
end

function FestivalActivitiesMakexxxController:processCakeRecord(tbl, activityId)
    local tblData = self:getData(activityId)
    tblData.tblReceiveRecords = {}
    if tbl.sendedGiftRecordArray then
        tblData.tblReceiveRecords = tbl.sendedGiftRecordArray
    end
    CCSafeNotificationCenter:postNotification(FestivalActivitiesMakexxxController.CakeRecordMsg)
end

function FestivalActivitiesMakexxxController:reqCakeInStore(activityId)
    local function callBackFunc( tbl, activityId)
        self:processCakeInStore(tbl, activityId)
        if self.tblconfirmSendGoodsParam then 
            self:confirmSendGoods(self.tblconfirmSendGoodsParam.toUid,
                self.tblconfirmSendGoodsParam.time,
                self.tblconfirmSendGoodsParam.goodsId,
                self.tblconfirmSendGoodsParam.actId)
            self.tblconfirmSendGoodsParam = nil
        end
    end
    -- MyPrint("reqCakeInStore+++", activityId)
    local cmd = CakeInStoreCmd.create(activityId, callBackFunc)
    cmd:send()
end

function FestivalActivitiesMakexxxController:processCakeInStore(tbl, activityId)
    local tblData = self:getData(activityId)
    tblData.todayUseCnt = (tbl.todayUseNum or 0)
    tblData.todayUseCntLimit = (tbl.useLimit or 0)
    tblData.tblAllCakes = {}
    tblData.tblChooseCakes = {}
    local giftStorageArray = tbl.giftStorageArray
    if table.isNilOrEmpty(giftStorageArray) then
         CCSafeNotificationCenter:postNotification(FestivalActivitiesMakexxxController.CakeInStoreMsg)
        return
    end
    table.sort( giftStorageArray,function (a,b)
        if atoi(a.score) == atoi(b.score) then 
            return atoi(a.giftId) > atoi(b.giftId)
        end 
        return atoi(a.score) < atoi(b.score)
    end)
    tblData.giftStorageArray = giftStorageArray
    tblData.allCakeCnt = giftStorageArray and #giftStorageArray or 0

    
   
    if giftStorageArray and #giftStorageArray > 0 then
        for k,v in pairs(giftStorageArray) do 
            if v then 
                v.goodsId = gtblGoodsId.fakePilaf
                v.useType = 0
            end
        end
        local tblRow = {}
        local tblRow2 = {}
        tblRow[#tblRow+1] = "+"
        for k,v in pairs(giftStorageArray) do
            tblRow[#tblRow+1] = v
            tblRow2[#tblRow2+1] = v
            if #tblRow == 4 then 
                tblData.tblAllCakes[#tblData.tblAllCakes+1] = tblRow
                tblRow = {}
            end
            if #tblRow2 == 4 then 
                tblData.tblChooseCakes[#tblData.tblChooseCakes+1] = tblRow2
                tblRow2 = {}
            end
        end
        if #tblRow > 0 then 
            tblData.tblAllCakes[#tblData.tblAllCakes+1] = tblRow --获赠和自制
        end
        if #tblRow2 > 0 then 
            tblData.tblChooseCakes[#tblData.tblChooseCakes+1] = tblRow2 
        end
    else
        local tblRow = {}
        tblRow[#tblRow+1] = "+"
        tblData.tblAllCakes[#tblData.tblAllCakes+1] = tblRow
    end
    CCSafeNotificationCenter:postNotification(FestivalActivitiesMakexxxController.CakeInStoreMsg)
    self:postRedMsg()
end

function FestivalActivitiesMakexxxController:getRedDotNum(activityId)
	local redDotNum = 0
    local data = self:getData(activityId) 
	if data then
        if tostring(activityId) == actId_MakeCakesOnWomensDay then 
            return data.myCakeCnt+data.rcvCakeCnt
        elseif tostring(activityId) == "57379" or tostring(activityId) == "57481" or tostring(activityId) == "57512"  then           
            if self.isFirstOpen or (data.todayUseCnt and data.todayUseCntLimit and tonumber(data.todayUseCnt) < tonumber(data.todayUseCntLimit) and tonumber(data.totalCakeCnt) > 0)then             
                redDotNum = 1
            end
            return redDotNum
        -- elseif tostring(activityId) == "57512" then
        --     return require("game.activity.RamadanActivity.FestivalActMakeDumplingsCtr").getInstance():getRedDotNum(activityId)
        end
        local tools = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tostring(activityId), "para1") --"214548;214549;214550"
        if tools then
            local tblTools = string.split(tools, ";")
            local tool1 = getToolCount(tblTools[1])
            local tool2 = getToolCount(tblTools[2])
            local tool3 = getToolCount(tblTools[3])
            redDotNum = math.min(math.min(math.min(tool1,tool2),tool3), data.canMakexxxTimesLeft)
        end
	end
	return redDotNum
end

function FestivalActivitiesMakexxxController:postRedMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.actId), "activityId")
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end 

function FestivalActivitiesMakexxxController:reqSendCake(activityId)
    if self.selectedCakeInfo.useType == 1 then --回赠
        local data = self:getData(activityId)
        local sendGiftId = data.tblMyCakes[1][1].giftId 
        local sendName = self.selectedCakeInfo.senderName
        local sendUid = self.selectedCakeInfo.senderUid
        self:openMailWriteByStoreBagView(gtblGoodsId.fakePilaf, activityId, sendUid, sendGiftId, sendName)--itemId,actId,targetUid,sendGiftId)
    else --把自己的送给别人
        self:openMailWriteByStoreBagView(gtblGoodsId.fakePilaf, activityId, nil, self.selectedCakeInfo.giftId)
    end
end

function FestivalActivitiesMakexxxController:processSendCake(tbl, activityId)
    
end

function FestivalActivitiesMakexxxController:reqEatCake(activityId)
    local function callBackFunc( tbl, activityId)
        -- dump(tbl,"reqEatCake callBackFunc+++",10)
        self:processEatCake(tbl, activityId)
    end
    -- MyPrint("reqEatCake+++", activityId)
    local cmd = EatCakeCmd.create(activityId, self.selectedCakeInfo.giftId, self.selectedCakeInfo.useType, callBackFunc)
    cmd:send()
end

function FestivalActivitiesMakexxxController:delCake(activityId, cakeId)
    local tbl = self:getData(activityId)
    local tmpTbl = {}
    -- MyPrint("param:",activityId, cakeId)
    if tbl.selfGiftStorageArray and #tbl.selfGiftStorageArray > 0 then
        for k,v in pairs(tbl.selfGiftStorageArray) do 
            if v and v.giftId ~= cakeId then 
                tmpTbl[#tmpTbl+1]=v
            end
        end
        tbl.myCakeCnt = #tmpTbl
        tbl.selfGiftStorageArray = tmpTbl
        local tblRow = {}
        for k,v in pairs(tbl.selfGiftStorageArray) do
            tblRow[#tblRow+1] = v
            if #tblRow == 4 then 
                tblData.tblMyCakes[#tblData.tblMyCakes+1] = tblRow
                tblRow = {}
            end
        end
        if #tblRow > 0 then 
            tblData.tblMyCakes[#tblData.tblMyCakes+1] = tblRow --自制
        end
    end
    tmpTbl = {}    
    if tbl.sendedGiftStorageArray and #tbl.sendedGiftStorageArray > 0 then
        for k,v in pairs(tbl.sendedGiftStorageArray) do 
            if v and v.giftId ~= cakeId then 
                tmpTbl[#tmpTbl+1]=v
            end
        end
        tbl.rcvCakeCnt = #tmpTbl
        tbl.sendedGiftStorageArray = tmpTbl
        local tblRow = {}
        for k,v in pairs(tbl.sendedGiftStorageArray) do
            tblRow[#tblRow+1] = v
            if #tblRow == 4 then 
                tblData.tblRcvCakes[#tblData.tblRcvCakes+1] = tblRow
                tblRow = {}
            end
        end
        if #tblRow > 0 then 
            tblData.tblRcvCakes[#tblData.tblRcvCakes+1] = tblRow --获赠
        end
    end
    tbl.totalCakeCnt = tbl.myCakeCnt + tbl.rcvCakeCnt
end

function FestivalActivitiesMakexxxController:processEatCake(tbl, activityId)
    createTableFlyReward(tbl.rewardArray)
    local data = self:getData(activityId)
     data.totalCakeCnt =  data.totalCakeCnt - 1
     data.todayUseCnt =  data.todayUseCnt + 1
    self:postRedMsg()
    CCSafeNotificationCenter:postNotification(FestivalActivitiesMakexxxController.EatCakeMsg)

end

--[[理一理捐献一个蛋糕后的文本提示
getRandomTip：
    若参数有itemId，则会得到策划配置的文本提示，这个提示是在捐献的数量在配置范围内的；
    itemID为空，随机找到一个材料，读取材料配置

getDonateTip：
    这个方法返回的参数捐献某一个道具后和最佳配比进行比较，如果比最佳配比大，则有一定概率提示玩家有点多了。。。
    不知道是为了解决什么问题这个方法现在返回必然不是空的，但是在之前使用该方法的地方都做了判空处理。。。
]]
function FestivalActivitiesMakexxxController:getRandomTip(activityId,itemId)
    local data = self:getData(activityId)
    if data and data.tblAllTools and data.tblRandomTips and data.tblDonated then
        local randNum = math.random(1, 3)
        --兼容旧版本使用
        if itemId == nil then
            itemId = data.tblAllTools[randNum]            
            if self.lastRandomItemId and self.lastRandomItemId == itemId then 
                itemId = data.tblAllTools[(randNum+1)%3+1] --1,3;2,1;3,2
            end
            self.lastRandomItemId = itemId
        end
        
        if itemId and data.tblRandomTips[itemId] and data.tblDonated[itemId] then
            local cnt = data.tblDonated[itemId]
            for k,v in pairs(data.tblRandomTips[itemId]) do
                if v and cnt >= v.min and cnt <= v.max then 
                    return v.dialog                
                end 
            end
        end
    end
    return nil
end

-- 添加材料时提示的话    500018  哎哟，不错哟~
-- 材料加多的话   500019  额，这个加的有点多了吧
function FestivalActivitiesMakexxxController:getDonateTip(activityId, itemId)
    local tip = "500018"
    local data = self:getData(activityId)
    local rateNum = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tostring(activityId), "para5")) or 45    
    if data and data.tblBestTasteToolCnt and data.tblBestTasteToolCnt[itemId] 
        and data.tblDonated and data.tblDonated[itemId] then
        if data.tblDonated[itemId]+1 > data.tblBestTasteToolCnt[itemId] then 
            if math.random(1,100) <= rateNum then 
                tip = "500019"
            end
        end
    end
    return tip
end

function FestivalActivitiesMakexxxController:parseCakeData(tbl, params)
    
end

function FestivalActivitiesMakexxxController:parseRewardData(tbl, params)

end
 -- "FestivalActivitiesMakexxxController:parseData+
 --     "_cok_"                = "727302000027"
 --     "addingTime"           = "1547727360"
 --     "infoDic" = {
 --         "activityId" = "57343"
 --     }
 --     "lessTime"             = "13440739"
 --     "materialProcess"      = "214700;2"
 --     "scoreRewards"         = "253253;253254;253
 --     "sumProcess"           = "30"
 --     "targetMaterial"       = "214702;10|214701;
 --     "todayUseOtherNum"     = "0"
 --     "todayUseSelfNum"      = "0"
 --     "useOtherLimit"        = "10"
 --     "useReward"            = "253253"
 --     "useSelfLimit"         = "10"
 -- }
function FestivalActivitiesMakexxxController:parseData(tbl, params)
    local activityId = tbl.infoDic.activityId
    if not activityId or activityId == "" then
        return
    end
    self:initActId(activityId)
	local tblData = {}
    tblData.rewardId = tbl.reward_id

    tblData.curPro = 0
    tblData.maxPro = tonumber(tbl.sumProcess or 30)
    tblData.totalCakeCnt = tonumber(tbl.giftNum or 0)
    tblData.tasteChangeEndTime = tonumber(tbl.lessTime or 0)/1000  + getTimeStamp()
    
    tblData.tblDonated = {}
    tblData.tblBestTasteToolCnt = {}
    local tools = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para1")
    if tools and tools ~= "" then
        tblData.tblAllTools = string.split(tools,";") --活动道具
        for k,tid in pairs(tblData.tblAllTools) do
            tblData.tblDonated[tid] = 0 --已捐献道具数
        end
    end
    if tbl.materialProcess and tbl.materialProcess ~= "" then
        local tblPairs = string.split(tbl.materialProcess, "|")
        for k, v in pairs(tblPairs) do 
            local tbl = string.split(v, ";")
            tblData.tblDonated[tbl[1]]=tonumber(tbl[2]) 
            tblData.curPro = tblData.curPro + tblData.tblDonated[tbl[1]] 
        end
    end

    if tbl.targetMaterial and tbl.targetMaterial ~= "" then 
        local tblPairs = string.split(tbl.targetMaterial, "|")
        for k, v in pairs(tblPairs) do 
            local tbl = string.split(v, ";")
            tblData.tblBestTasteToolCnt[tbl[1]] = tonumber(tbl[2]) --最佳配比
        end
    end
    
    --配方评分规则
    if tbl.scoreRule then
        tblData.scoreRule =  tbl.scoreRule
    end
    if tbl.sendTimes then
        tblData.sendTimes = tonumber(tbl.sendTimes)
    end
    if tbl.maxSendTimes then
        tblData.maxSendTimes = tonumber(tbl.maxSendTimes)
    end

    if tbl.sendAwardId then
        tblData.sendAwardId = tbl.sendAwardId
    end
    if tbl.sendAwardState then
        tblData.sendAwardState = tonumber(tbl.sendAwardState)
    end--宝箱数据

    self.nextSendHelpTime = (tonumber(tbl.nextSendHelpTime) or 0) / 1000 

    local tblAllData = {}
    local function getMinMaxDialogs( activityId, numParam, dialogParam )
        -- MyPrint("activityId, numParam, dialogParam+++",activityId, numParam, dialogParam)
        local paramsNums = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, numParam) 
        -- MyPrint("paramsNums++",paramsNums)
        local paramsDialogs = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, dialogParam) 
        -- MyPrint("paramsDialogs++",paramsDialogs)
        if (paramsNums and paramsNums == "") or (paramsDialogs and paramsDialogs == "") then 
            return 
        end
        local tblNums = string.split(paramsNums, "|")
        local tblDialogs = string.split(paramsDialogs, "|")
        for k,v in pairs(tblNums) do 
            if k==1 then
                tblAllData[v]={}
             else
                local tblMinMax = string.split(v, ";")
                local tbl = {}
                tbl.min = tonumber(tblMinMax[1])
                tbl.max = tonumber(tblMinMax[2])
                tbl.dialog = tblDialogs[k-1]
                table.insert(tblAllData[tblNums[1]], tbl)
            end
        end
    end 
    getMinMaxDialogs(activityId, "para7","para8") -- para7="214700|0;4|5;10|11;30" para8="500009|500010|500011"
    getMinMaxDialogs(activityId, "para9","para10")
    getMinMaxDialogs(activityId, "para11","para12")
    tblData.tblRandomTips = tblAllData --随机提示语

	self.m_data[activityId] = tblData
	self:postRedMsg()
	CCSafeNotificationCenter:postNotification(FestivalActivitiesMakexxxController.MakeXXXMainDataMsg)
    self:reqCakeInStore(self.actId)
end

function FestivalActivitiesMakexxxController:parseReward(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local reward = params:objectForKey("rewardArray")
	if reward and reward:count() > 0 then
		PortActController:call("flyReward", reward, true)
		local rwdInfo = RewardController:call("retReward", reward)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end
    self:postRedMsg()
end

-- "reqDonateItem callBackFunc+++" = {
--     "_cok_"              = "793324000110"
--     "addingTime"         = "1547793662"
--     "infoDic" = {
--         "activityId" = "57343"
--         "itemId"     = "214700"
--     }
--     "rewardArray" = {
--         1 = {
--             "type"  = "7"
--             "value" = {
--                 "count"      = "166"
--                 "itemId"     = "200303"
--                 "para1"      = "101"
--                 "para2"      = "500000"
--                 "rewardAdd"  = "1"
--                 "useDate"    = "0"
--                 "uuid"       = "988c514f9f0249c28c417618f5a28dda"
--                 "vanishTime" = "0"
--             }
--         }
--     }
--     "sumProcess"         = "30"
-- }
function FestivalActivitiesMakexxxController:processDonateData(tbl, activityId)
    local data = self:getData(activityId)
    data.hasGotCake = false
    data.maxPro = tonumber(tbl.sumProcess or data.maxPro)
    for k,v in pairs(data.tblDonated) do 
        data.tblDonated[k] = 0
    end
    if tbl.newMaterialProcess and tbl.newMaterialProcess ~= "" then
        local tblPairs = string.split(tbl.newMaterialProcess, "|")
        data.curPro = 0
        for k, v in pairs(tblPairs) do 
            local tmp = string.split(v, ";")
            data.tblDonated[tmp[1]]=tonumber(tmp[2]) 
            data.curPro = data.curPro + tonumber(tmp[2]) 
        end
    else
        data.curPro = 0
        data.maxPro = tonumber(tbl.sumProcess) or 30
        data.hasGotCake = true
    end
    if tbl.rewardArray then 
        data.myCakeCnt = data.myCakeCnt + 1
        data.totalCakeCnt = data.totalCakeCnt+1
        data.hasGotCake = true
        data.rewardArray = tbl.rewardArray
    end
    --评分
    if tbl.score then
        data.score = tonumber(tbl.score)
        data.totalCakeCnt = data.totalCakeCnt+1

    end
    CCSafeNotificationCenter:postNotification(FestivalActivitiesMakexxxController.DonateItemMsg)
    self:postRedMsg()
    
    self:reqData(self.actId)

end

function FestivalActivitiesMakexxxController:processDonateData2(tbl, activityId)
    local data = self:getData(activityId)
    data.hasGotCake = false
    data.maxPro = tonumber(tbl.sumProcess or data.maxPro)
    for k,v in pairs(data.tblDonated) do 
        data.tblDonated[k] = 0
    end
    if tbl.newMaterialProcess and tbl.newMaterialProcess ~= "" then
        local tblPairs = string.split(tbl.newMaterialProcess, "|")
        data.curPro = 0
        for k, v in pairs(tblPairs) do 
            local tbl = string.split(v, ";")
            data.tblDonated[tbl[1]]=tonumber(tbl[2]) 
            data.curPro = data.curPro + tonumber(tbl[2]) 
        end
    else
        data.curPro = 0
        data.maxPro = tonumber(tbl.sumProcess) or 30
    end
    if tbl.sumProcess then 
        data.myCakeCnt = data.myCakeCnt + 1
        data.totalCakeCnt = data.totalCakeCnt+1
        data.hasGotCake = true
    end
    CCSafeNotificationCenter:postNotification(FestivalActivitiesMakexxxController.DonateItemMsg)
    self:postRedMsg()
end

function FestivalActivitiesMakexxxController:reqDonateItem(actId, itemId,formular)
    local function callBackFunc( tbl, activityId)
        self:processDonateData(tbl, activityId)
    end
    local function callBackFunc2(tbl, activityId)
        self:processDonateData2(tbl, activityId)
    end
    -- MyPrint("reqDonateItem+++", actId, itemId)
    local cmd = DonateItemCmd.create(actId, itemId, formular,callBackFunc)
    cmd:send()
end

--往联盟发求助
-- params = {goodsId, dialog1, dialog2}
-- dialog1 110246=立即赠送
-- dialog2 4249993=亲爱的盟友们，我缺少制作饺子的材料“{0}”，请帮助我！立即赠送
function FestivalActivitiesMakexxxController:reqHelpMakexxx(params)
    local actId = params.actId or self.actId
    local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    local activityType = tonumber(festivalCtl:getActivityTypeById(actId))
    if activityType ~= 36 and self.nextSendHelpTime > 0 then
        local offTime = self.nextSendHelpTime - getTimeStamp()
        if offTime > 0 then
            YesNoDialog5(getLang("105609"), "", nil, {
                beUpdate = true,
                contentEndTime = self.nextSendHelpTime,
                contentLinkTime = "173295",
                oneBtnOK = true,
            })
            return
        end
    end
    self.makexxxParams = params
    local function callbackfunc(goodsId,last_ask_time,uid, tbl)
        if tbl.nextSendHelpTime then
            self.nextSendHelpTime = (tonumber(tbl.nextSendHelpTime) or 0) / 1000
        end
        -- MyPrint("reqHelpMakexxx callback goodsId,last_ask_time,uid", goodsId, last_ask_time, uid)
       	local param = {{},{}}
       	param[1].type = 1
       	param[1].xmlId = tostring(goodsId)
       	param[2].type = 2
       	param[2].dialog = self.makexxxParams.dialog1
       	param[2].textColor = "0:0:255"
        local msgId = uid..";"..last_ask_time..";"..goodsId..";"..actId --消息的唯一id,标识谁在求助
        local chat = Drequire("game.controller.ChatSharedController")
        chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, self.makexxxParams.dialog2, param, self.makexxxParams.msgKey, msgId)  
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249724"))
    end 
    local cmd = MakexxxSendHelpCmd.create(callbackfunc, actId, params.goodsId)

    cmd:send()
end

--联盟中点击赠送先确认
function FestivalActivitiesMakexxxController:confirmSendGoods(toUid,time,goodsId,actId)
    -- MyPrint("confirmSendGoods toUid,time,goodsId,actId :",toUid,time,goodsId,actId )
    local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    local activityType = tonumber(festivalCtl:getActivityTypeById(actId))
    local count = 0
    local sendGiftId = nil --将要送出的假蛋糕id
    if actId == "57555" then
        count = getToolCount(goodsId)
    else
        local data = self:getData(actId)
        count = data.totalCakeCnt
        if count <= 0 then
            -- MyPrint("count,goodsId2", count,goodsId)
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249722"))
            return
        else
            if not data.giftStorageArray then
                if not self.hasReqCakeInStore then  
                    self.hasReqCakeInStore = true
                    self.tblconfirmSendGoodsParam = {}
                    self.tblconfirmSendGoodsParam.toUid = toUid
                    self.tblconfirmSendGoodsParam.time = time
                    self.tblconfirmSendGoodsParam.goodsId = goodsId
                    self.tblconfirmSendGoodsParam.actId = actId
                    self:reqCakeInStore(actId)
                end
                return 
            end
            sendGiftId = data.giftStorageArray[1].giftId
        end
    end
    
    if count == 0 then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249722"))
        return
    end
    
    local function callbackfunc(toName,uid,time,giftId,sendGiftId,activityId)
        -- MyPrint("confirmSendGoods callbackfunc toName,uid,time,giftId,sendGiftId,activityId:",toName,uid,time,giftId,sendGiftId,activityId)
        self:openMailWritePopupViewByChatRoom(toName,uid,time,giftId,sendGiftId,activityId)
    end
    local cmd = MakexxxSendGoodsConfirmCmd.create(callbackfunc, toUid, time, goodsId, actId, sendGiftId)
    cmd:send()
end

function FestivalActivitiesMakexxxController:canGiveInCrossServer(itemId)
    local canGive = true
    if isCrossServerNow() and 
       (tonumber(itemId) >= 36001959 and tonumber(itemId) <= 36001967) then
        canGive = false
    end
    return canGive
end

function FestivalActivitiesMakexxxController:openMailWriteByStoreBagView(itemId,actId,targetUid,sendGiftId,sendName)
    -- 判断跨服能不能给
    if not self:canGiveInCrossServer(itemId) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
        return 
    end
    -- MyPrint("openMailWriteByStoreBagView+++1", itemId,actId,targetUid,sendGiftId,sendName)
    local function callbackfunc( tbl, itemId1,targetUid,sendGiftId,activityId,sendName)
        -- MyPrint("openMailWriteByStoreBagView callbackfunc+++", tbl, itemId1,targetUid,sendGiftId,activityId)
        local state = tonumber(tbl.state)
        if state == 1 then
            if targetUid then
                --知道赠送人的信息 后直接赠送
                self:sendGiftMail({activityId = activityId,sendToUid = targetUid,contentTxt = getLang("101383"),toName = sendName,sendGiftId = sendGiftId,time = "0"})
                return  
            end
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("MailWritePopUpView"), "name")
            dict:setObject(CCString:create(sendName), "param")
            dict:setObject(CCString:create(tostring(itemId1)),"giftId")
            LuaController:call("openPopViewInLua", dict)

            local dict2 = CCDictionary:create()
            dict2:setObject(CCString:create("0"),"type")
            if itemId1 and itemId1 == gtblGoodsId.fakePilaf then 
                dict2:setObject(CCString:create("1"),"processSndMailInLua")
                dict2:setObject(CCString:create(sendGiftId),"sendGiftId")
                dict2:setObject(CCString:create(activityId),"activityId")
            end
            if targetUid then
                dict2:setObject(CCString:create(targetUid),"uid")
            end
            --赠送活动蛋糕时屏蔽道具选择
            if itemId1 == gtblGoodsId.fakePilaf then
                dict2:setObject(CCString:create("0"),"time")
                local dict3 = CCDictionary:create()
                dict3:setObject(CCString:create(""),"label")
                CCSafeNotificationCenter:postNotification("fourthAnniversary.tips", dict3)
            end
            CCSafeNotificationCenter:postNotification("activityMakexxx.gift", dict2)

            if itemId1 ~= gtblGoodsId.fakePilaf then
                local dict3 = CCDictionary:create()
                local label = getLang("110232",tostring(self.maxSendGiftTimes))
                if activityId == "57455" then 
                    label = ""
                end
                dict3:setObject(CCString:create(label),"label")
                CCSafeNotificationCenter:postNotification("fourthAnniversary.tips", dict3)
            end
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("110234"))--您今天已经赠送太多次啦，无法继续赠送
        end
    end
    if not targetUid then 
        callbackfunc({["state"]=1},itemId,nil,sendGiftId,actId)
        return
    end
    local cmd = MakexxxSendGoodsConfirmCmd2.create(callbackfunc, itemId, actId, targetUid, sendGiftId, sendName)
    cmd:send()
end

function FestivalActivitiesMakexxxController:openMailWritePopupViewByChatRoom(toName,uid,time,giftId,sendGiftId,activityId)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("MailWritePopUpView"), "name")
    dict:setObject(CCString:create(toName), "param")
    dict:setObject(CCString:create(giftId),"giftId")

    if giftId ~= gtblGoodsId.fakePilaf then
        local toolInfo = ToolController:call("getToolInfoForLua",tonumber(giftId))
        if toolInfo then
            local toolNum = toolInfo:call("getCNT")
            if toolNum < 1 then
                if activityId == "57455" then 
                    CCCommonUtilsForLua:call("flyHint","","",getLang("2910536"))
                else
                    CCCommonUtilsForLua:call("flyHint","","",getLang("110233"))
                end
                return
            end
        end
    end
    LuaController:call("openPopViewInLua", dict)

    local dict2 = CCDictionary:create()
    dict2:setObject(CCString:create("0"),"type")
    dict2:setObject(CCString:create(uid),"uid")
    dict2:setObject(CCString:create(time),"time")
    if giftId and giftId == gtblGoodsId.fakePilaf then 
        dict2:setObject(CCString:create("1"),"processSndMailInLua")
        dict2:setObject(CCString:create(sendGiftId),"sendGiftId")
        dict2:setObject(CCString:create(activityId),"activityId")
    end
    CCSafeNotificationCenter:postNotification("activityMakexxx.gift", dict2)

    if giftId ~= gtblGoodsId.fakePilaf then
        local dict3 = CCDictionary:create()
        local label = getLang("110232",tostring(self.maxSendGiftTimes))
        if activityId == "57455" then
            label = ""
        end
        dict3:setObject(CCString:create(label),"label")
        CCSafeNotificationCenter:postNotification("fourthAnniversary.tips", dict3)
    end
end

-- 收到礼物后弹提示
function FestivalActivitiesMakexxxController:processActTips( data )
	if data and data.userName then
		-- 500046={0}给您赠送了一个蛋糕，快去看看吧
        LuaController:flyHint("","",getLang("650056", data.userName))
        if self.actId then
            self:reqCakeInStore(self.actId)
        end
	end
end

--日常入口---------------------------------------
function FestivalActivitiesMakexxxController:getViewKey()
    return "integrateMakexxx"
end

--功能入口是否开启
function FestivalActivitiesMakexxxController:checkOpen()
    if isCrossServerNow() then 
        return false 
    end
    
     CCLoadSprite:call("loadDynamicResourceByName", "Thanksgiving2025_face")
    if isFunOpenByKey("make_dumplings") then
        CCLoadSprite:call("loadDynamicResourceByName", "Thanksgiving2025_face")
    else
        CCLoadSprite:call("loadDynamicResourceByName","makeDumplings_faceNew")
     
    end
    local actId = self.actId or "57512"
    if isFunOpenByKey("make_dumplings") then
        local entrance = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "entrance"))
        if entrance == 1 then
            local act = ActivityController:call("getActObj", actId)
            if act then
                local startTime = act:getProperty("startTime")
                local endTime = act:getProperty("endTime")
                local now = getWorldTime()
                if startTime <= now and now < endTime then
                    return true
                end
            end
        end
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActivitiesMakexxxController:getTipsCount()
    return 0
end

-- 必须实现的函数，创建对应页面
function FestivalActivitiesMakexxxController:createView(viewSize)
    local actId = self.actId or "57512"
    local name =  isFunOpenByKey("make_dumplings_res") and "FestivalActMakeDumplingsLayer" or "FestivalActMakeDumplings2025Layer"
    local view = Drequire("game.activity.RamadanActivity."..name):create(viewSize, actId)
    return view
end

-- 必须实现的函数
function FestivalActivitiesMakexxxController:getObjName()
    --681610=手抓饭
    local name =  isFunOpenByKey("make_dumplings_res") and getLang("681610") or getLang("52665538") 
   return name
end

-- 必须实现的函数
function FestivalActivitiesMakexxxController:getObjIcon()
    local pic = isFunOpenByKey("make_dumplings_res")  and "act57512_icon.png"  or "Thanksgiving2025_icon_huoji.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

function FestivalActivitiesMakexxxController:purge()
    FestivalActivitiesShareInstance = nil
end

return FestivalActivitiesMakexxxController