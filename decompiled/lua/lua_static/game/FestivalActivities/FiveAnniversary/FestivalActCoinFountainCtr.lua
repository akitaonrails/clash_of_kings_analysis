local FestivalActCoinFountainCtr = class("FestivalActCoinFountainCtr")
local _instance = nil
-------------------------------Command-------------------------------
--打开页面数据请求


local FestivalActCoinFountainCmd = class("FestivalActCoinFountainCmd",LuaCommandBase)
function FestivalActCoinFountainCmd.create(actID)
	local ret = FestivalActCoinFountainCmd.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActCoinFountainCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
       return tbl
    end
    FestivalActCoinFountainCtr.getInstance():parseData(tbl)
    return true
end

--抽奖
local FestivalActCoinFountainWishCmd = class("FestivalActCoinFountainWishCmd",LuaCommandBase)
function FestivalActCoinFountainWishCmd.create(actID)
	local ret = FestivalActCoinFountainWishCmd.new()
	ret:initWithName("festivalview.wish")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActCoinFountainWishCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
	 dump(tbl,"FestivalActCoinFountainWishCmd:handleReceive")
    if type(tbl) == "boolean" then
       return tbl
    end
    FestivalActCoinFountainCtr.getInstance():parseWishData(tbl)
    return true
end

--求助
local FestivalActCoinFountainSendHelpCmd = class("FestivalActCoinFountainSendHelpCmd",LuaCommandBase)
function FestivalActCoinFountainSendHelpCmd.create(actID,itemId)
    local ret = FestivalActCoinFountainSendHelpCmd.new()
	ret:initWithName("festivalview.sendhelp")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("itemId", CCString:create(itemId))
	ret:send() 
end
function FestivalActCoinFountainSendHelpCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
       return tbl
    end
    FestivalActCoinFountainCtr.getInstance():parseHelpData(tbl)
    return true
end
--聊天 赠送确认
local FestivalActCoinFountainConfirmCmd = class("FestivalActCoinFountainConfirmCmd",LuaCommandBase)
function FestivalActCoinFountainConfirmCmd.create(actID,targetUid,lastAskTime)
	local ret = FestivalActCoinFountainConfirmCmd.new()
	ret:initWithName("festivalview.confirm")
	ret:putParam("activityId", CCString:create(actID))
	ret:putParam("targetUid", CCString:create(targetUid))
	ret:putParam("lastAskTime", CCString:create(lastAskTime))
	ret:send() 
end
function FestivalActCoinFountainConfirmCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
	 dump(tbl,"FestivalActCoinFountainConfirmCmd:handleReceive")
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActCoinFountainCtr.getInstance():parseConfirmData(tbl)
    return true
end

--背包赠送确认协议
local FestivalActCoinFountainCheckgiftCmd = class("FestivalActCoinFountainCheckgiftCmd",LuaCommandBase)
function FestivalActCoinFountainCheckgiftCmd.create(actID)
	
	local ret = FestivalActCoinFountainCheckgiftCmd.new()
	ret:initWithName("festivalview.checkgift")
	ret:putParam("activityId", CCString:create(actID))
	ret:send() 
end
function FestivalActCoinFountainCheckgiftCmd:handleReceive( dict )
	 local tbl = self:parseMsg(dict)
	 dump(tbl,"FestivalActCoinFountainCheckgiftCmd:handleReceive")
    if type(tbl) == "boolean" then
      
        return tbl
    end
    FestivalActCoinFountainCtr.getInstance():parseCheckGiftData(tbl)
    return true
end

-------------------------------Command-----end--------------------------

function FestivalActCoinFountainCtr.getInstance()
	if _instance == nil then
		_instance = FestivalActCoinFountainCtr.new();
	end
	return _instance;
end

function FestivalActCoinFountainCtr:ctor()
	self.suipianCount = 9
	self.leftCoin =  0
	self.items = {}
	self.leftWishCount = 0 ---总的剩余许愿次数
	self.todayLeftWishCount = 0 --- 今日剩余许愿次数
	self.getCoin = 0 --抽中金币数
	self.laohujiGold = {}
	self.actId =   CCCommonUtilsForLua:getPropByIdGroup("data_config", "CoinFountain_id", "k1") 
	self.actId = 	self.actId == "" and "57555" or self.actId
	self.picType = 0 -- 当前资源类型 0:金币 1:文明结晶
	self.clientDialog = {} -- 文本数组
	
    ---求助倒计时
    local helpLeftTime = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2") 
    self.helpLeftTime = helpLeftTime == "" and 300 or tonumber(helpLeftTime)

	---求助
	self.uid = ""
	self.lastAskTime = 0

	 ---背包赠送
	 self.giftState = 0
     
     self.rewardPoolArr = {}
	 --奖池数据
	 local rewardPool = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1"),"|")
   -- local test = "3333;1|4444;3"
	-- local rewardPool = string.split(test,"|")

	 if #rewardPool > 0 then
	 	for i=1,#rewardPool do
	 	   local str = string.split(rewardPool[i],";")
	 	   if #str > 1 then
	 	   	 local data = {}
	 	   	 data.number = str[1]
	 	   	 data.count = str[2]
	 	   	 table.insert(self.rewardPoolArr,data)

	 	   end
	    end

	 end

	 self:getClientData()
	 
	self.makeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()


end

function FestivalActCoinFountainCtr:reqData(actID)
    FestivalActCoinFountainCmd.create(actID)
end

function FestivalActCoinFountainCtr:reqWish(actID)
	FestivalActCoinFountainWishCmd.create(actID)
	
end

function FestivalActCoinFountainCtr:reqSendHelp(actID,itemId)
    self.makeController:reqHelpMakexxx({goodsId = itemId, dialog1="110246", dialog2="500042", msgKey = Chat_Key_reqHelpMakexxx, actId=self.actId})
	--FestivalActCoinFountainSendHelpCmd.create(actID,itemId)
end
function FestivalActCoinFountainCtr:parseData(tbl)
	self.items = {}
	self.leftCoin = tbl.poolNum == nil and 0 or  tonumber(tbl.poolNum)
	local itemStr= string.split(tbl.needItemStr or {},"|") 
	if #itemStr > 0 then
		for i=1,#itemStr do
			local items = string.split(itemStr[i],";")
			if #items >1 then
					local toolNum = 0
					local toolInfo = ToolController:call("getToolInfoForLua",tonumber(items[1]))
				if toolInfo then
					toolNum = toolInfo:call("getCNT")
				end
				local data = {}
				data.itemId = items[1]
				data.itemNum = toolNum
				data.itemNeedNum = tonumber(items[2])
				table.insert(self.items,data)					
			end
		
		end
    end 
	self.leftWishCount = tbl.canRewardNum == nil and 0 or tonumber(tbl.canRewardNum)
	self.todayLeftWishCount = tbl.todayCanRewardNum == nil and 0 or tonumber(tbl.todayCanRewardNum)
	CCSafeNotificationCenter:postNotification("FestivalActCoinFountainNode_refresh")
end

function FestivalActCoinFountainCtr:getClientData()
	self.picType = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "pic_type")) or 0
	local dialogStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "dialog")
	self.clientDialog = string.split(dialogStr, "|")
end

function FestivalActCoinFountainCtr:parseWishData(tbl)
	dump(tbl,"FestivalActCoinFountainCtr:parseWishData")
    
    self.leftCoin = tbl.poolNum ~= nil and tonumber(tbl.poolNum) or 0
    
    self.laohujiGold = {}

    if tbl.baseGold then
    	local len = string.len(tbl.baseGold)
    	if len < 5 then
    		local minLen = 5 - len
    		for i=1,minLen do
    			table.insert(self.laohujiGold,0)
    		end
    	end
    	for i=1,string.len(tbl.baseGold) do

    		table.insert(self.laohujiGold,string.sub(tbl.baseGold,i,i))
    	end
    end

    if tbl.multiGold then
    	local multiGold = tonumber(tbl.multiGold) or 0
    	table.insert(self.laohujiGold, multiGold)
    end

    ---刷新碎片数量

	for i=1,#self.items do
		local toolInfo = ToolController:call("getToolInfoForLua",tonumber(self.items[i].itemId))
		self.items[i].itemNum =  toolInfo == nil and 0 or toolInfo:call("getCNT")
	end
    
    
    self.leftWishCount = tbl.canRewardNum == nil and 0 or tonumber(tbl.canRewardNum)
	self.todayLeftWishCount = tbl.todayCanRewardNum == nil and 0 or tonumber(tbl.todayCanRewardNum)
	
    if #self.laohujiGold == 6 then
    	 local view = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainlaohuji"):create(self.laohujiGold)
         PopupViewController:call("addPopupView", view)
  

    end 
 
   
	CCSafeNotificationCenter:postNotification("FestivalActCoinFountainNode_refresh")

end

----------------------------------------------
function FestivalActCoinFountainCtr:showGetGoldView( )
	local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryShowGoldView"):create(self.m_getGold,self.m_gold)
	PopupViewController:addPopupView(view)
end

function FestivalActCoinFountainCtr:initConfig(dict)
	Dprint('FestivalActCoinFountainCtr:initConfig')
	if dict == nil then
		return
	end
	local dataConfig = dict:objectForKey("dataConfig")

    if dataConfig then
        dataConfig = tolua.cast(dataConfig, "CCDictionary")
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
	
end



function FestivalActCoinFountainCtr:getActiveStartAndEndTime()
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
function FestivalActCoinFountainCtr:checkSendGiftCondition(itemId)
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

function FestivalActCoinFountainCtr:openMailWriteByStoreBagView(state)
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
		-- local label = getLang("110232",tostring(self.giftTimesLimit))
		local label = ""
	    dict3:setObject(CCString:create(label),"label")
	    CCSafeNotificationCenter:postNotification("fourthAnniversary.tips", dict3)
	end
	if state == 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("110234"))--您今天已经赠送太多次啦，无法继续赠送
	end
end

--从聊天室点击的赠送界面，默认为发起请求者，无法换道具
function FestivalActCoinFountainCtr:openMailWritePopupViewByChatRoom(toName,uid,time,giftId)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("MailWritePopUpView"), "name")
    dict:setObject(CCString:create(toName), "param")
    dict:setObject(CCString:create(giftId),"giftId") --CC_CMDITOA(self.goodsId)

    local toolInfo = ToolController:call("getToolInfoForLua",tonumber(giftId))
    if toolInfo then
    	local toolNum = toolInfo:call("getCNT")
    	if toolNum < 1 then
    		CCCommonUtilsForLua:call("flyHint","","",getLang("2910536"))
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
    -- local label = getLang("110232",tostring(self.giftTimesLimit))
	local label = ""
	dict3:setObject(CCString:create(label),"label")
    CCSafeNotificationCenter:postNotification("fourthAnniversary.tips", dict3)
end

--优化，玩家物品不足，在聊天室点击求助信息后弹出碎片获取界面
function FestivalActCoinFountainCtr:showGetToolView(goodsId)
	if self:isActiveOpen() then
		local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryView"):create(3)
		PopupViewController:addPopupView(view)
		local msgview = Drequire("game.activity.FourthAnniversary.FourthAnniversarySendMsgView"):create(goodsId)
		PopupViewController:addPopupView(msgview)		
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
	end	
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function FestivalActCoinFountainCtr:checkOpen()
    local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "entrance")
	if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey('thanksgiving_gold_fountain') and entrance == '1'
    and ActivityController.getInstance():isActivityOpenWithTime( self.actId) and ActivityConditionSystem.getInstance():checkOpen("BPScore","57555") then 
        return true
    end
    return false
end
  
-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActCoinFountainCtr:getTipsCount()
    return  0
end
  
-- 必须实现的函数，创建对应页面
function FestivalActCoinFountainCtr:createView(viewSize)
    local ccb_ui = "game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainNewNode_ui"
    local view = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainNode"):create(self.actId, ccb_ui, viewSize)
    return view
end
  
-- 必须实现的函数
function FestivalActCoinFountainCtr:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "650304"
    end
    return getLang(nameStr)
end
  
-- 必须实现的函数
function FestivalActCoinFountainCtr:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName","CoinFountain_face")
    local icon = "jinbipenquan_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
	
    return tpic
end



return FestivalActCoinFountainCtr
