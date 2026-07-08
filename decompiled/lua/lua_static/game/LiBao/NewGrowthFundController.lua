local NewGrowthFundController = class("NewGrowthFundController")
local _instance = nil

local growth_fund_type_low = 1
local growth_fund_type_mid = 2
local growth_fund_type_high = 3

function NewGrowthFundController:getInstance()
	if _instance == nil then
        _instance = NewGrowthFundController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewGrowthFundController:ctor(id)
end

function NewGrowthFundController:purge(id)
	self.m_data = nil 
	gNotifierCenter:ignore(PAYMENT_COMMAND_RETURN, self.onPayFinishedNotice, self)
end

-- growthFund:{
--   confArr:[
--     {
--       type:int,
--       lv:int,
--       reward:[] 同之前下发奖励配置一样

--     }
--     。。。。。
--   ],
--   exchangeId:string,礼包ID,
--   isBuy:bool  是否购买,
--   accepted:String,多个逗号隔开
-- }
function NewGrowthFundController:initData(dict)
	local params = dict:objectForKey("newGrowthFund")
	-- local params = dict:objectForKey("growthFund")
	if not params then 
		dump("error, params is nil+++")
		return
	end
	self.m_data = dictToLuaTable(params)
	-- dump(self.m_data, "NewGrowthFundController:initData 11111")
	local function getMaxLevel(tbl)
		local lv = 0
		if tbl then
			lv = tonumber(tbl[#tbl].lv) or 0
		end
		return lv
	end
	local maxLevelTbl = {}
	maxLevelTbl[1] = getMaxLevel(self.m_data.confArr)
	maxLevelTbl[2] = getMaxLevel(self.m_data.confArr1)
	maxLevelTbl[3] = getMaxLevel(self.m_data.confArr2)
	self.m_data.maxLevelTbl = maxLevelTbl
	ActivityPageController:onPageRefresh()
	gNotifierCenter:listen(PAYMENT_COMMAND_RETURN, self.onPayFinishedNotice, self)
end

function NewGrowthFundController:onPayGrownFund(index)
	if self.m_data == nil or self.m_data.packageInfo == nil then
		return
	end

	local package = self.m_data.packageInfo[index]
	LuaController:call("callPayment", package.exchangeId)
end

function NewGrowthFundController:onPayFinishedNotice(itemId)
	if self.m_data == nil or self.m_data.packageInfo == nil then
		return
	end
	for idx, packageInfo in pairs(self.m_data.packageInfo) do
		if itemId == packageInfo.exchangeId then
			packageInfo.isBuy = "1"

			gNotifierCenter:trigger(Events.GrowthFundNotice)
			return
		end
	end
end

function NewGrowthFundController:getSwitchKey()
	return CCCommonUtilsForLua:isFunOpenByKey("new_growth_fund")
end

function NewGrowthFundController:checkBeOpen()
	local beOpen = false
	if self:getSwitchKey() and self.m_data and self.m_data.packageInfo then
		local packageInfo = self.m_data.packageInfo
		local maxLevelTbl = self.m_data.maxLevelTbl
		local curLv = FunBuildController:call("getMainCityLv")
		if curLv >= 30 then
			curLv = curLv + FunBuildController:call("getMainCityHonorLv")
		end
		local num = #packageInfo
		for i = num, 1, -1 do
			local package = packageInfo[i]
			if package.isBuy == "1" and curLv >= maxLevelTbl[i] then
				beOpen = false
			else
				return true
			end
		end
	end
	return false
end

function NewGrowthFundController:getDataInfo()
	return self.m_data
end

return NewGrowthFundController

