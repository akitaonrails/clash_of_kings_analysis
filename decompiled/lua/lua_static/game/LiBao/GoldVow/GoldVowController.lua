local GoldVowController = class("GoldVowController")


local CMD_GoldVowWish = "newcomer.wish"
------------------------- 拉取初始信息 Start ---------------------------
local getGoldVowWishCmd = class("getGoldVowWishCmd", LuaCommandBase)
function getGoldVowWishCmd.create(callBack)
	-- dump("getGoldVowWishCmd .create m_type"..tostring(m_type).." m_level:"..tostring(m_level))
	local ret = getGoldVowWishCmd.new()
	ret:initWithName(CMD_GoldVowWish)
	ret.callBack = callBack
	return ret
end

function getGoldVowWishCmd:handleReceive(dict)
	-- dump("11111112getGoldVowWishCmd")
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	-- dump(tbl)
	self.callBack(tbl)
	return true
end
------------------------- 拉取初始信息 End ---------------------------
function GoldVowController:ctor(id)
   self.getWishKey = "GoldVowController.getWishKey"
end

function GoldVowController:purge(id)
	self.m_data = nil
end

function GoldVowController:initData(dict)
	local params = dict:objectForKey("newcomerFountain")
	-- dump( params, "GoldVowController:initData: ", 10)
	if params then
		self.m_data = dictToLuaTable(params)
		self.m_data.remain = tonumber(self.m_data.remain)
		self.m_data.wished = tonumber(self.m_data.wished)
		self.m_data.endTime = tonumber(self.m_data.endTime)/1000
		-- dump( self.m_data, "GoldVowController:initD self.m_data is: ", 10)
	end
end

function GoldVowController:getSwitchKey()
	return CCCommonUtilsForLua:isFunOpenByKey("newcomer_trevi_fountain")
end

function GoldVowController:checkEnableState()
	if self:getSwitchKey() then
		if self.m_data then
			return true
		end
	end
	return false
end

function GoldVowController:getDataInfo()
	-- self.m_data = {
	-- local data = {
	--     ["confArr"] = {
	--         {
	--             ["gold_num"] = "500",
	--             ["lv"]       = "1",
	--             ["percent"]  = "100;130",
	--         },
	--         {
	--             ["gold_num"] = "1000",
	--             ["lv"]       = "2",
	--             ["percent"]  = "100;130",
	--         },
	--         {
	--             ["gold_num"] = "3000",
	--             ["lv"]       = "3",
	--             ["percent"]  = "100;130",
	--         },
	--         {
	--             ["gold_num"] = "5000",
	--             ["lv"]       = "4",
	--             ["percent"]  = "100;130",
	--         },
	--         {
	--             ["gold_num"] = "10000",
	--             ["lv"]       = "5",
	--             ["percent"]  = "100;130",
	--         },
	--     },
	--     ["remain"]  = 5,
	--     ["wished"]  = 0,
	--     ["endTime"] = 1495324800,
	-- }
	return self.m_data
end

function GoldVowController:pushUpdateTipCountMsg()
    -- dump("GoldVowController:pushUpdateTipCountMsg+++")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateGoldVow"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function GoldVowController:getWishDataCallBack(tbl)
	-- dump(tbl,"GoldVowController:getWishDataCallBack+++",10)
	local oldRemain = self.m_data.remain
	local data = self.m_data
	-- data.addGold = tonumber(tbl.addGold)
	local costGold = tonumber(data.confArr[data.wished + 1].gold_num)
	local maxNum = data.remain + data.wished
	data.addGold = tonumber(tbl.addGold)
	if tbl.nextLv == "-1" then
		tbl.nextLv = maxNum
	else
		tbl.nextLv = tonumber(tbl.nextLv)-1
	end
	data.wished = tbl.nextLv
	data.remain = maxNum - tbl.nextLv
	
	local saveKey = "GoldVowRecord_" .. GlobalDataCtr.getUuid()
	local str = cc.UserDefault:getInstance():getStringForKey(saveKey, "")
	if str == "" then
		str = tbl.addGold
	else
		str = str..";"..tbl.addGold
	end
	-- dump(str,"str+++")
	-- dump(saveKey,"saveKey+++")
	cc.UserDefault:getInstance():setStringForKey(saveKey, str)

	GlobalDataCtr.setPlayerGold(tbl.addGold - costGold, false)
	if oldRemain and oldRemain > 0 then 
		self.m_data.remain = oldRemain - 1 
	end
	-- dump(self.m_data,"GoldVowController:getWishDataCallBack2+++",10)
	CCSafeNotificationCenter:call("postNotification", self.getWishKey)
	self:pushUpdateTipCountMsg()
end

function GoldVowController:getWishData()
	local function callBack(tbl)
		self:getWishDataCallBack(tbl)
	end
	local cmd = getGoldVowWishCmd.create(callBack)
	cmd:send()
end


return GoldVowController

