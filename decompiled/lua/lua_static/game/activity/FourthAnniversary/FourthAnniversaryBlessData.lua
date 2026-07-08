local FourthAnniversaryBlessData = class("FourthAnniversaryBlessData")
local _instance = nil
-------------------------------Command-------------------------------
--打开页面数据请求
local FourthAnniversaryBlessOpenCmd = class("FourthAnniversaryBlessOpenCmd",LuaCommandBase)

--点击分享请求
local FourthAnniversaryBlessSendCmd = class("FourthAnniversaryBlessSendCmd",LuaCommandBase)

--验证聊天分享状态请求
local FourthAnniversaryBlessConfimCmd = class("FourthAnniversaryBlessConfimCmd",LuaCommandBase)

--点击抽奖
local FourthAnniversaryBlessGoldCmd = class("FourthAnniversaryBlessGoldCmd",LuaCommandBase)

--检查赠送集画条件
local FourthAnniversaryGiftConditionCmd = class("FourthAnniversaryGiftConditionCmd",LuaCommandBase)


function FourthAnniversaryBlessOpenCmd.create()
	local ret = FourthAnniversaryBlessOpenCmd.new()
	ret:initWithName("fouranniversaryloattery.info")
	return ret
end
function FourthAnniversaryBlessOpenCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    Dprint("FourthAnniversaryShare:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end
    FourthAnniversaryBlessData.getInstance():setData(params)
end


function FourthAnniversaryBlessSendCmd.create(goodsId,callBack)
	local ret = FourthAnniversaryBlessSendCmd.new()
	ret:initWithName("fouranniversaryloattery.send")
	ret:putParam("goodsId",CCString:create(goodsId))
	ret._callBack = callBack
	return ret
end
function FourthAnniversaryBlessSendCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    Dprint("FourthAnniversaryBlessSendCmd:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end

    if self._callBack then
    	self._callBack(params)
    end
end


function FourthAnniversaryBlessConfimCmd.create(uid,timeStamp,callBack)
	local ret = FourthAnniversaryBlessConfimCmd.new()
	ret:initWithName("fouranniversaryloattery.confirm")
	--填充数据
	ret:putParam("uid", CCString:create(uid))
	ret:putParam("time",CCString:create(timeStamp))

	ret._callBack = callBack
	return ret
end
function FourthAnniversaryBlessConfimCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    Dprint("FourthAnniversaryBlessConfimCmd:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end

    if self._callBack then
    	self._callBack(params)
    end
end


function FourthAnniversaryBlessGoldCmd.create()
	local ret = FourthAnniversaryBlessGoldCmd.new()
	ret:initWithName("fouranniversaryloattery.lottery")
	return ret
end
function FourthAnniversaryBlessGoldCmd:handleReceive(dict)
--[[	返回参数：
	{
		remainGold	奖池金币数，long
		getGold		本次获得的金币数，int
	}--]]
	local flag, params = self:parseMsg(dict)
    Dprint("FourthAnniversaryBlessGoldCmd:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end
    FourthAnniversaryBlessData.getInstance():refreshData(params)
    FourthAnniversaryBlessData.getInstance():showGetGoldView()
end


function FourthAnniversaryGiftConditionCmd.create()
	local ret = FourthAnniversaryGiftConditionCmd.new()
	ret:initWithName("fouranniversaryloattery.checkGift")
	return ret
end
function FourthAnniversaryGiftConditionCmd:handleReceive(dict)
	local flag, params = self:parseMsg(dict)
    Dprint("FourthAnniversaryGiftConditionCmd:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end
    --如果符合条件
    local dataTbl = dictToLuaTable(params)
    local state = tonumber(dataTbl.state)
    FourthAnniversaryBlessData.getInstance():openMailWriteByStoreBagView(state)
end

-------------------------------Command-------------------------------

function FourthAnniversaryBlessData.getInstance()
	if _instance == nil then
		_instance = FourthAnniversaryBlessData.new();
	end
	return _instance;
end

function FourthAnniversaryBlessData:ctor()
	
	self.m_endTime = 0-- 活动倒计时
	self.m_startTime = -1 -- 活动开始时间
	self.m_lastShareTime = 0 --上次分享的时间
	self.m_itemId = 0 --道具ID
	self.m_remainGold = 0 --奖池剩余金币
	self.lotteryTimes = 0 --抽奖次数
	self.m_getGold = 0 --本次抽奖获得的金币
	self.lotteryTimesLimit = 0 --最多抽奖次数
	self.giftTimesLimit = 0 --每天可赠送的次数上限
	self.sharedTimeCell = 0 --请求帮助的时间间隔,分钟
	self.m_gold = 0
end

function FourthAnniversaryBlessData:viewOpenCommand()
	local cmd = FourthAnniversaryBlessOpenCmd.create()
	cmd:send()
end

function FourthAnniversaryBlessData:shareBlessSendCommand(goodsId,callBack)
	local cmd = FourthAnniversaryBlessSendCmd.create(goodsId,callBack)
	cmd:send()
end

function FourthAnniversaryBlessData:shareBlessConfirmCommand(uid,timeStamp,callBack)
	local cmd = FourthAnniversaryBlessConfimCmd.create(uid,timeStamp,callBack)
	cmd:send()
end


function FourthAnniversaryBlessData:FourthAnniversaryLoattery()
	local cmd = FourthAnniversaryBlessGoldCmd.create()
	cmd:send()
end

function FourthAnniversaryBlessData:refreshData(param)
	local dataTbl = dictToLuaTable(param)
	--[[
		remainGold	奖池金币数，long
		getGold		本次获得的金币数，int
	--]]
	self.m_remainGold = dataTbl.remainGold
	self.m_getGold = dataTbl.getGold
	self.m_gold = dataTbl.gold
	CCSafeNotificationCenter:postNotification("msg.FourthAnniversaryBlessView.refresh")
end

function FourthAnniversaryBlessData:setData(param)
	-- dump(param,"hxq setSharedTime : param is")
	--限制次数
	--上次的分享时间
	  --[[返回参数：
	{
		remainGold		奖池金币数，long
		lotteryTimes	已抽奖次数，int
		lastHelpTime	上次请求帮助时间戳（毫秒），long
	}--]]
	local dataTbl = dictToLuaTable(param)
	self.m_remainGold = tonumber(dataTbl.remainGold)
	self.lotteryTimes = tonumber(dataTbl.lotteryTimes)
	self.m_lastShareTime = tonumber(dataTbl.lastHelpTime)
	CCSafeNotificationCenter:postNotification("msg.FourthAnniversaryBlessView.refresh")
	CCSafeNotificationCenter:postNotification("msg.FourthAnniversarySendMsgView.refresh")
	
end

function FourthAnniversaryBlessData:checkLimitTimes()
	-- body
end

function FourthAnniversaryBlessData:showGetGoldView( )
	local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryShowGoldView"):create(self.m_getGold,self.m_gold)
	PopupViewController:addPopupView(view)
end

function FourthAnniversaryBlessData:initConfig(dataConfig)
    if dataConfig then
		local data = dataConfig:objectForKey('gold_fountain')
		if data then
			if data:objectForKey("k4") then
				self.lotteryTimesLimit = tonumber(data:valueForKey("k4"):getCString())--最多抽奖次数
			end
			if data:objectForKey("k6") then
				self.sharedTimeCell = tonumber(data:valueForKey("k6"):getCString())--求助时间间隔
			end
			if data:objectForKey("k7") then
				self.giftTimesLimit = tonumber(data:valueForKey("k7"):getCString())--每天可赠送的次数上限
			end
		end
	end
end

function FourthAnniversaryBlessData:isActiveOpen()
	--活动id：57292
	local result = false
	if CCCommonUtilsForLua:isFunOpenByKey("gold_fountain") then
		local act = ActivityController:call("getActObj", "57292")	
		if act then
			local time = tonumber(getTimeStamp())
			local endTime = tonumber(act:getProperty("endTime"))
			local startTime = tonumber(act:getProperty("startTime"))
	        if endTime > time and startTime <= time then
	        	result = true
	        end
		end
	end
	return result
end

function FourthAnniversaryBlessData:getActiveStartAndEndTime()
	-- 活动id: 57292
	local startTime = 0
	local endTime = 0
	if CCCommonUtilsForLua:isFunOpenByKey("gold_fountain") then
		local act = ActivityController:call("getActObj", "57292")
		if act then
			startTime = tonumber(act:getProperty("startTime"))
			endTime = tonumber(act:getProperty("endTime"))
		end
	end
	return startTime, endTime
end

--在背包界面打开赠送通道
function FourthAnniversaryBlessData:checkSendGiftCondition(itemId)
	--需要先判断是否符合条件
	--1.在联盟
	--2.次数限制
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local res = playerInfo:call("isInAlliance")
    if res == false then
    	CCCommonUtilsForLua:call("flyHint", "", "", getLang("110227"))
    	return
    end
    self.m_itemId = itemId
    local cmd = FourthAnniversaryGiftConditionCmd.create()
    cmd:send()
    -- self:openMailWriteByStoreBagView(1) 测试通道
end

function FourthAnniversaryBlessData:openMailWriteByStoreBagView(state)
	if state == 1 then
		--打开赠送界面的接口
		--修改界面逻辑
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("MailWritePopUpView"), "name")
	    dict:setObject(CCString:create(name), "param")
	    dict:setObject(CCString:create(tostring(self.m_itemId)),"giftId")
	    LuaController:call("openPopViewInLua", dict)

	    local dict2 = CCDictionary:create()
	    dict2:setObject(CCString:create("0"),"type")
	    CCSafeNotificationCenter:postNotification("fourthAnniversary.gift", dict2)

	    local dict3 = CCDictionary:create()
	    local label = getLang("110232",tostring(self.giftTimesLimit))
	    dict3:setObject(CCString:create(label),"label")
	    CCSafeNotificationCenter:postNotification("fourthAnniversary.tips", dict3)
	end
	if state == 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("110234"))--您今天已经赠送太多次啦，无法继续赠送
	end
end

--从聊天室点击的赠送界面，默认为发起请求者，无法换道具
function FourthAnniversaryBlessData:openMailWritePopupViewByChatRoom(toName,uid,time,giftId)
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
    CCSafeNotificationCenter:postNotification("fourthAnniversary.gift", dict2)

    local dict3 = CCDictionary:create()
    local label = getLang("110232",tostring(self.giftTimesLimit))
    dict3:setObject(CCString:create(label),"label")
    CCSafeNotificationCenter:postNotification("fourthAnniversary.tips", dict3)
end

--优化，玩家物品不足，在聊天室点击求助信息后弹出碎片获取界面
function FourthAnniversaryBlessData:showGetToolView(goodsId)
	if self:isActiveOpen() then
		local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryView"):create(3)
		PopupViewController:addPopupView(view)
		local msgview = Drequire("game.activity.FourthAnniversary.FourthAnniversarySendMsgView"):create(goodsId)
		PopupViewController:addPopupView(msgview)		
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
	end	
end

return FourthAnniversaryBlessData
