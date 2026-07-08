local SevenDayPayController = {}


local PAYMENT_7DayInfo_COMMAND = "sevenday.info"
local PAYMENT_7DayRwd_COMMAND = "sevenday.reward"
local PAYMENT_7DayLookRwd_COMMAND = "sevenday.look.reward"
local PAYMENT_7DayDraw_COMMAND = "sevenday.lucky.draw"
--------------------------- 拉取初始信息 Start ---------------------------
local get7DayInfoCmd = class("get7DayInfoCmd", LuaCommandBase)
function get7DayInfoCmd.create(m_page)
	local ret = get7DayInfoCmd.new()
	ret:initWithName(PAYMENT_7DayInfo_COMMAND)
	ret:putParam("page", CCInteger:create(m_page-1))
	ret.m_page = m_page
	return ret
end

function get7DayInfoCmd:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	dump(tbl)

	if SevenDayPayController.setGoldList then
		SevenDayPayController.setGoldList(self.m_page, tbl)
	end
	return true
end
--------------------------- 拉取初始信息 End ---------------------------

-- --------------------------- 购买信息 Start ---------------------------
local PaySevenDayLookRwdCommand = class("PaySevenDayLookRwdCommand", LuaCommandBase)
function PaySevenDayLookRwdCommand.create(id)
	local ret = PaySevenDayLookRwdCommand.new()
	ret:initWithName(PAYMENT_7DayLookRwd_COMMAND)
	ret:putParam("id", CCString:create(tostring(id)))

	return ret
end

function PaySevenDayLookRwdCommand:handleReceive(dict)
	dump("PaySevenDayLookRwdCommand handleReceive")
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	dump(tbl, "PaySevenDayLookRwdCommand tbl is: ")
	local arrayTbl = {}
	for key, item in pairs(tbl.reward_arr) do
		local tmp = {}
		local itemType = tonumber(item.type)
		if itemType == RewardTypeConfig.R_WOOD then
			tmp.count = tonumber(item.value)
			tmp.desStr = getLang("150827")
			tmp.iconStr = "ui_wood.png";
		elseif itemType == RewardTypeConfig.R_STONE then
			tmp.count = tonumber(item.value)
			tmp.desStr = getLang("150829")
			tmp.iconStr = "ui_stone.png";
		elseif itemType == RewardTypeConfig.R_IRON then
			tmp.count = tonumber(item.value)
			tmp.desStr = getLang("150828")
			tmp.iconStr = "ui_iron.png";
		elseif itemType == RewardTypeConfig.R_FOOD then
			tmp.count = tonumber(item.value)
			tmp.desStr = getLang("150826")
			tmp.iconStr = "ui_food.png";
		elseif itemType == RewardTypeConfig.R_GOLD then
			tmp.count = tonumber(item.value)
			tmp.desStr = getLang("101134")
			tmp.iconStr = "ui_gold.png";
		elseif itemType == RewardTypeConfig.R_GOODS then
			tmp.count = tonumber(item.value.num)
			local itemId = item.value.id
			tmp.desStr = getLang(CCCommonUtilsForLua:getPropById(itemId, "name"))
			tmp.iconStr = CCCommonUtilsForLua:getPropById(itemId, "icon") ..".png"
		end
		local count = tmp.count
		tmp.count = nil
    	local dict = luaTableToDict(tmp)
    	dict:setObject(CCInteger:create(count), "count")
    	dump(dict, "key["..key.. "] dict is: ")
    	arrayTbl[#arrayTbl + 1] = dict
	end
	local arr = luaTableToArray(arrayTbl)
	dump(arr, "aarr is: ")
	local view = ShowItemListView:call("create", arr, "180150")
	PopupViewController:addPopupView(view, false, false)
	return true
end
------------------------- 购买信息 End ---------------------------
--------------------------- 领取信息 Start ---------------------------
local PaySevenDayRwdCommand = class("PaySevenDayRwdCommand", LuaCommandBase)
function PaySevenDayRwdCommand.create(m_page, id)
	local ret = PaySevenDayRwdCommand.new()
	ret:initWithName(PAYMENT_7DayRwd_COMMAND)
	ret:putParam("page", CCInteger:create(m_page-1))
	ret:putParam("id", CCString:create(tostring(id)))
	ret.m_page = m_page
	return ret
end

function PaySevenDayRwdCommand:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	dump(tbl)

	if tbl.reward then
		local rwdArr = luaToArray(tbl.reward)
		PortActController:call("flyReward", rwdArr, true)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
		CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
	end
    local receive_reward = SevenDayPayController.goldList[self.m_page].receive_reward
    receive_reward = receive_reward ..";"..tbl.infoDic.id
    SevenDayPayController.goldList[self.m_page].receive_reward = receive_reward
    SevenDayPayController.get7DayInfoByPage(self.m_page)
	return true
end
--------------------------- 领取信息 End ---------------------------
--------------------------- 拉取初始信息 Start ---------------------------
local PaySevenDayDrawCommand = class("PaySevenDayDrawCommand", LuaCommandBase)
function PaySevenDayDrawCommand.create(m_page)
	local ret = PaySevenDayDrawCommand.new()
	ret:initWithName(PAYMENT_7DayDraw_COMMAND)
	ret:putParam("page", CCInteger:create(m_page-1))
	ret.m_page = m_page
	return ret
end

function PaySevenDayDrawCommand:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		if tbl == true then
			CCSafeNotificationCenter:call("postNotification", "SevenDayDrawReward1")
		end
		return tbl
	end
	dump(tbl, "PaySevenDayDrawCommand is: ", 10)

	SevenDayPayController.drawReward = tbl
	SevenDayPayController.goldList[self.m_page].drawcount = tbl.drawcount

    CCSafeNotificationCenter:call("postNotification", "SevenDayDrawReward")
	return true
end
--------------------------- 拉取初始信息 End ---------------------------



function SevenDayPayController.init()
	SevenDayPayController.goldList = {}
	SevenDayPayController.pageNoticeKey = "SevenDayPayViewData"
	local luckDrawData = CCCommonUtilsForLua:getGroupByKey("luck_draw")
	SevenDayPayController.luckDrawData = {}
	for i, data in pairs(luckDrawData) do
		SevenDayPayController.luckDrawData[data.id] = data
	end
end

function SevenDayPayController.get7DayInfoByPage(m_page, needInit)
	dump("setGoldList get7DayInfoByPage ~~~~~~~~~page is: "..m_page)
	if not needInit and SevenDayPayController.goldList[m_page] then
    	CCSafeNotificationCenter:call("postNotification", SevenDayPayController.pageNoticeKey..m_page)
	else
		local cmd = get7DayInfoCmd.create(m_page)
		cmd:send()
	end
end

function SevenDayPayController.setGoldList(page, data)
	dump("setGoldList ~~~~~~~~~~~~~page is: "..page)
	data.countdown = tonumber(data.countdown)
	data.drawcount = tonumber(data.drawcount)

	for key, reward in pairs(data.luckdrawcofig or {}) do
		if reward.buff and reward.endTime then
			reward.endTime = GlobalDataCtr.changeTime(tonumber(reward.endTime)/1000)
		end
	end
	SevenDayPayController.goldList[page] = data
    CCSafeNotificationCenter:call("postNotification", SevenDayPayController.pageNoticeKey..page)
end

function SevenDayPayController.getDrawReward()
	return SevenDayPayController.drawReward
end
function SevenDayPayController.getGoldList(page)
	return SevenDayPayController.goldList[page]
end

function SevenDayPayController.onExit()
	SevenDayPayController.goldList = nil
	SevenDayPayController.pageNoticeKey = nil
end

function SevenDayPayController.loodReward(id)
	local cmd = PaySevenDayLookRwdCommand.create(id)
	cmd:send()
end

function SevenDayPayController.RwdCommand(page, id)
	local cmd = PaySevenDayRwdCommand.create(page, id)
	cmd:send()
end
function SevenDayPayController.DrawCommand(page)
	dump("SevenDayPayController.DrawCommand ~~~~~~ ")
	local cmd = PaySevenDayDrawCommand.create(page)
	cmd:send()
end

return SevenDayPayController

