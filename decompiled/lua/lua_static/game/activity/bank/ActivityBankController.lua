-- local SACRIFICE_GET = "user.pray.info"
-- local SACRIFICE_BUY = "user.pray"
local ActivityBankController = {}
--------------------------- 拉取初始信息 Start ---------------------------
local ActivityBankGetCmd = class("ActivityBankGetCmd", LuaCommandBase)
function ActivityBankGetCmd.create()
	local ret = ActivityBankGetCmd.new()
	ret:initWithName("invest.open.ui")
	return ret
end

function ActivityBankGetCmd:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	-- "<tbl>" = {
	--     "addingTime"   = "1475134123"
	--     "id_list" = {
	--         1 = "218100"
	--     }
	--     "id_receive"   = "0;0;0;0;0;0;0"
	--     "id_table"     = "218100"
	--     "infoDic" = {
	--     }
	--     "interval_day" = "0"
	-- }
	ActivityBankController.getInfoCallBack(tbl)
	return true
end
--------------------------- 拉取初始信息 End ---------------------------

-- --------------------------- 购买信息 Start ---------------------------
local ActivityBankBuyCmd = class("ActivityBankBuyCmd", LuaCommandBase)
function ActivityBankBuyCmd.create(id)
	local ret = ActivityBankBuyCmd.new()
	ret:initWithName("invest.add")
	ret:putParam("id", CCString:create(tostring(id)))
	return ret
end

function ActivityBankBuyCmd:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	ActivityBankController.getBuyDataCallBack(tbl)

	return true
end
------------------------- 购买信息 End ---------------------------

----------------------------- 领取信息 Start ---------------------------
local ActivityBankRewardCmd = class("ActivityBankRewardCmd", LuaCommandBase)
function ActivityBankRewardCmd.create(pos)
	local ret = ActivityBankRewardCmd.new()
	ret:initWithName("invest.receive")
	ret:putParam("pos", CCInteger:create(pos))
	return ret
end

function ActivityBankRewardCmd:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	ActivityBankController.getRewardDataCallBack(tbl)
	return true
end
------------------------- 领取信息 End ---------------------------

function ActivityBankController.getInfo(callBack)
	ActivityBankController._getInfoCallBack = callBack
	local cmd = ActivityBankGetCmd.create()
	cmd:send()
end

function ActivityBankController.getInfoCallBack(data)
	data.id_table = data.id_list[1]
	ActivityBankController.bankData = data
	if ActivityBankController._getInfoCallBack then
		ActivityBankController._getInfoCallBack(data)
	end
end

function ActivityBankController.clearData()
	ActivityBankController._getInfoCallBack = nil
	ActivityBankController._getBuyDataCallBack = nil
end

function ActivityBankController.buyData(id, callBack)
	ActivityBankController._getBuyDataCallBack = callBack
	local cmd = ActivityBankBuyCmd.create(id)
	cmd:send()
end
function ActivityBankController.getBuyDataCallBack(data)
	ActivityBankController.bankData.id_receive = data.id_receive
	ActivityBankController.bankData.id_table = data.id_table
	ActivityBankController.bankData.interval_day = 0
	
	if ActivityBankController._getBuyDataCallBack then
		ActivityBankController._getBuyDataCallBack(ActivityBankController.bankData)
	end
end

function ActivityBankController.getRewardData(pos, callBack)
	ActivityBankController._getRewardDataCallBack = callBack
	local cmd = ActivityBankRewardCmd.create(pos)
	cmd:send()
end
function ActivityBankController.getRewardDataCallBack(data)
	ActivityBankController.bankData.id_receive = data.id_receive
	ActivityBankController.bankData.id_table = data.id_table
	ActivityBankController.bankData.interval_day = data.interval_day
	ActivityBankController.bankData.gold = data.gold
	
	if ActivityBankController._getRewardDataCallBack then
		ActivityBankController._getRewardDataCallBack(ActivityBankController.bankData)
	end
end

function ActivityBankController.getInvestBankState()
	if not CCCommonUtilsForLua:isFunOpenByKey("bank") then
		return
	end

	local function callBack(data)
		ActivityBankController._getInfoCallBack = nil
		result = false;
		if data.id_table then
			result = true
		end
		callItSelfCallFunc(FunBuildController, "setInvestBankState", result)
		-- local funBuildCtr = FunBuildController:call("getInstance")
		-- funBuildCtr:call("setInvestBankState", result)

	end
	ActivityBankController._getInfoCallBack = callBack
	local cmd = ActivityBankGetCmd.create()
	cmd:send()
end

return ActivityBankController




