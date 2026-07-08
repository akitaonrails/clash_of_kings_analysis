local MoonCakeController = class("MoonCakeController")

---------------------------主页数据---------------------------
local MakeMoonCakeMainMsg = "mooncake.data" 
local MakeMoonCakeMainCmd = class("MakeMoonCakeMainCmd", LuaCommandBase)
function MakeMoonCakeMainCmd.create(callBack)
    dump("MakeMoonCakeMainCmd.create+++")
    local ret = MakeMoonCakeMainCmd.new()
    ret._callBack = callBack
    ret:initWithName(MakeMoonCakeMainMsg)
    return ret
end

function MakeMoonCakeMainCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    dump(tbl, "MakeMoonCakeMainCmd:handleReceive+++")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

function MoonCakeController:reqMainData()
    local function callBackFunc( tbl )
        dump(tbl,"reqMainData callBackFunc+++",10)
        self:processMakeCakeMainData(tbl)
    end
    dump("reqMainData+++")
    local cmd = MakeMoonCakeMainCmd.create(callBackFunc)
    cmd:send()
end 

function MoonCakeController:processMakeCakeMainData(tbl)
    self.canMakeCakeTimesLeft = tonumber(tbl.today_mooncake_num)
    self.rewardId = tbl.reward_id
    CCSafeNotificationCenter:postNotification(MakeMoonCakeMainMsg)
end


---------------------------制作月饼---------------------------
local MakeMoonCakeMsg = "mooncake.makecake" 
local MakeMoonCakeCmd = class("MakeMoonCakeCmd", LuaCommandBase)
function MakeMoonCakeCmd.create(callBack)
	dump("MakeMoonCakeCmd.create+++")
    local ret = MakeMoonCakeCmd.new()
    ret._callBack = callBack
    ret:initWithName(MakeMoonCakeMsg)
    return ret
end

function MakeMoonCakeCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    dump(tbl, "MakeMoonCakeCmd:handleReceive+++")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

function MoonCakeController:reqMakeCake()
	local function callBackFunc( tbl )
		dump(tbl,"reqMakeCake callBackFunc+++",10)
        self:processCakeData(tbl)
	end
	dump("reqMakeCake+++")
	local cmd = MakeMoonCakeCmd.create(callBackFunc)
	cmd:send()
end 

function MoonCakeController:processCakeData(tbl)
    -- createTableFlyReward(tbl.reward_array)
    GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.reward_array), true)
    self.canMakeCakeTimesLeft = tonumber(tbl.today_mooncake_num)
    CCSafeNotificationCenter:postNotification(MakeMoonCakeMsg)
end

---------------------------往联盟发消息之前---------------------------
local MakeMoonCakeSendHelpMsg = "mooncake.sendhelp" 
local MakeMoonCakeSendHelpCmd = class("MakeMoonCakeSendHelpCmd", LuaCommandBase)
function MakeMoonCakeSendHelpCmd.create(callBack, itemId)
    dump("MakeMoonCakeSendHelpCmd.create+++")
    local ret = MakeMoonCakeSendHelpCmd.new()
    ret._callBack = callBack
    ret.goodsId = itemId
    ret:putParam("itemId", CCString:create(itemId))
    ret:initWithName(MakeMoonCakeSendHelpMsg)
    return ret
end

function MakeMoonCakeSendHelpCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    dump(tbl, "MakeMoonCakeSendHelpCmd:handleReceive+++")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(self.goodsId,tbl.last_ask_time,tbl.uid)
    end
    return true
end

---------------------------从联盟中赠送确认---------------------------
local MoonCakeSendGoodsConfirmMsg = "mooncake.confirm"
local MoonCakeSendGoodsConfirmCmd = class("MoonCakeSendGoodsConfirmCmd", LuaCommandBase)
function MoonCakeSendGoodsConfirmCmd.create(callBack, toUid, time, goodsId)
    dump("MoonCakeSendGoodsConfirmCmd.create+++")
    local ret = MoonCakeSendGoodsConfirmCmd.new()
    ret._callBack = callBack
    ret.toUid = toUid
    ret.time = time
    ret.goodsId = goodsId
    ret:putParam("targetUid", CCString:create(toUid))
    ret:putParam("lastAskTime", CCString:create(time))
    ret:initWithName(MoonCakeSendGoodsConfirmMsg)
    return ret
end

function MoonCakeSendGoodsConfirmCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    dump(tbl, "MoonCakeSendGoodsConfirmCmd:handleReceive+++")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl.user_name,self.toUid, self.time, self.goodsId) --toName,uid,time,giftId
    end
    return true
end

---------------------------从背包赠送确认---------------------------
local MoonCakeSendGoodsConfirmMsg2 = "mooncake.checkGift"
local MoonCakeSendGoodsConfirmCmd2 = class("MoonCakeSendGoodsConfirmCmd2", LuaCommandBase)
function MoonCakeSendGoodsConfirmCmd2.create(callBack,itemId)
    dump("MoonCakeSendGoodsConfirmCmd2.create+++")
    local ret = MoonCakeSendGoodsConfirmCmd2.new()
    ret._callBack = callBack
    ret.itemId = itemId
    ret:initWithName(MoonCakeSendGoodsConfirmMsg2)
    return ret
end

function MoonCakeSendGoodsConfirmCmd2:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    dump(tbl, "MoonCakeSendGoodsConfirmCmd2:handleReceive+++")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl,self.itemId) 
    end
    return true
end


---------------------------------------------------------
local _MoonCakeController_ = _MoonCakeController_ or nil
function MoonCakeController.getInstance()
    if not _MoonCakeController_ then 
        _MoonCakeController_ = MoonCakeController.new()
    end
    return _MoonCakeController_
end

function MoonCakeController:ctor()
    self.rewardId = "252728"
    self.canMakeCakeTimesLeft = 10
    self.maxSendGiftTimes=5
    self.minReqHelpIntervalTime = 6*60
end

function MoonCakeController:initConfigData(dict)
    dump("MoonCakeController:initConfigData+++")
    if not dict then 
        dump("error,dict is empty+++")
        return 
    end
    local params = dict:objectForKey("mid_moon_cake")
    -- dump(params,"mid_moon_cake params+++")
    if params then
        local tbl = dictToLuaTable(params)
        -- dump(tbl, "mid_moon_cake initConfigData+++")
        self.maxSendGiftTimes = tonumber(tbl.k4) --最大赠送次数
        self.minReqHelpIntervalTime = tonumber(tbl.k5)*60 --求助时间间隔
    end
end

function MoonCakeController:isCanMakeMoonCake()
    return self.canMakeCakeTimesLeft > 0
end

--往联盟发求助
function MoonCakeController:reqHelpMakeMoonCake(goodsId)
    -- dump(goodsId,"reqHelpMakeMoonCake+++")
    local function callbackfunc(goodsId,last_ask_time,uid)
        -- MyPrint("req make mooncake callback goodsId,last_ask_time,uid", goodsId, last_ask_time, uid)
        local param = {
        {
            type = 1,
            xmlId = tostring(goodsId),  --第一个参数
        },
        {
            type = 2,
            dialog= "110246",
            textColor = "0:0:255"  --第二个参数
        }
        }
        -- 110246=立即赠送
        -- 4249721=亲爱的盟友们，我缺少制作月饼的材料“{0}”，请帮助我！{1}
        local msgId = uid..";"..last_ask_time..";"..goodsId --消息的唯一id,标识谁在求助
        local chat = Drequire("game.controller.ChatSharedController")
        chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, "4249721", param, "ReqHelpMakeMoonCake", msgId)  
    end 
    
    local cmd = MakeMoonCakeSendHelpCmd.create(callbackfunc, goodsId)
    cmd:send()
end

local function getItemCount( nitemId )
    local tinfo = ToolController:call("getToolInfoForLua", nitemId)
    MyPrint("tinfo ", nitemId, tinfo)
    if nil == tinfo then
        return 0
    end
    MyPrint("tinfo cnt", nitemId, tinfo:call("getCNT"))
    return tinfo:call("getCNT")
end

--联盟中点击赠送先确认
function MoonCakeController:confirmSendGoods(toUid,time,goodsId)
    -- MyPrint("confirmSendGoods toUid,time,goodsId:",toUid,time,goodsId, type(toUid), type(time), type(goodsId) )
    local count = getItemCount(tonumber(goodsId))
    if count == 0 then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249722"))
        return
    end
    local function callbackfunc(toName,uid,time,giftId)
        MyPrint("confirmSendGoods callbackfunc toName,uid,time,giftId:",toName,uid,time,giftId)
        self:openMailWritePopupViewByChatRoom(toName,uid,time,giftId)
    end
    local cmd = MoonCakeSendGoodsConfirmCmd.create(callbackfunc, toUid, time, goodsId)
    cmd:send()
end

function MoonCakeController:openMailWriteByStoreBagView(itemId)
    local function callbackfunc( tbl,itemId )
        local state = tonumber(tbl.state)
        if state == 1 then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("MailWritePopUpView"), "name")
            dict:setObject(CCString:create(name), "param")
            dict:setObject(CCString:create(itemId),"giftId")
            LuaController:call("openPopViewInLua", dict)

            local dict2 = CCDictionary:create()
            dict2:setObject(CCString:create("0"),"type")
            CCSafeNotificationCenter:postNotification("midAutumnDayMakeMooncake.gift", dict2)

            local dict3 = CCDictionary:create()
            local label = getLang("110232",tostring(self.maxSendGiftTimes))
            dict3:setObject(CCString:create(label),"label")
            CCSafeNotificationCenter:postNotification("fourthAnniversary.tips", dict3)
        end
        if state == 0 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("110234"))--您今天已经赠送太多次啦，无法继续赠送
        end
    end

    local cmd = MoonCakeSendGoodsConfirmCmd2.create(callbackfunc,itemId)
    cmd:send()
end

function MoonCakeController:openMailWritePopupViewByChatRoom(toName,uid,time,giftId)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("MailWritePopUpView"), "name")
    dict:setObject(CCString:create(toName), "param")
    dict:setObject(CCString:create(giftId),"giftId") --CC_CMDITOA(self.goodsId)

    local toolInfo = ToolController:call("getToolInfoForLua",tonumber(giftId))
    if toolInfo then
        local toolNum = toolInfo:call("getCNT")
        if toolNum < 1 then
            CCCommonUtilsForLua:call("flyHint","","",getLang("110233"))
            return
        end
    end
    LuaController:call("openPopViewInLua", dict)

    local dict2 = CCDictionary:create()
    dict2:setObject(CCString:create("0"),"type")
    dict2:setObject(CCString:create(uid),"uid")
    dict2:setObject(CCString:create(time),"time")
    CCSafeNotificationCenter:postNotification("midAutumnDayMakeMooncake.gift", dict2)

    local dict3 = CCDictionary:create()
    local label = getLang("110232",tostring(self.maxSendGiftTimes))
    dict3:setObject(CCString:create(label),"label")
    CCSafeNotificationCenter:postNotification("fourthAnniversary.tips", dict3)
end



return MoonCakeController

