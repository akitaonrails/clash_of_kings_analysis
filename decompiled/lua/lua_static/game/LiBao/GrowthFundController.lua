local GrowthFundController = class("GrowthFundController")


local CMD_growthrefund_reward = "growthrefund.reward"
--------------------------- 拉取初始信息 Start ---------------------------
local getGrowthrefundReward = class("getGrowthrefundReward", LuaCommandBase)
function getGrowthrefundReward.create(m_type, m_level, callBack)
	-- dump("getGrowthrefundReward .create m_type"..tostring(m_type).." m_level:"..tostring(m_level))
	local ret = getGrowthrefundReward.new()
	ret:initWithName(CMD_growthrefund_reward)
	ret:putParam("type", CCInteger:create(tonumber(m_type)))
	ret:putParam("lv", CCInteger:create(tonumber(m_level)))
	ret.callBack = callBack
	return ret
end

function getGrowthrefundReward:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	-- dump(tbl)
	self.callBack(tbl)
	return true
end
--------------------------- 拉取初始信息 End ---------------------------

local growth_fund_type_low = "1"
local growth_fund_type_mid = "2"
local growth_fund_type_high = "3"
-- 176378=冰火双头龙城堡
-- 176379=至尊冰火双头龙城堡
-- 176380=20倍返利，飞速发展不是梦！
-- 176381=30倍返利，超值回馈，海量道具大放送！
-- 176382=50倍返利，终极成长礼！
-- 176383=购买后,城堡升级至指定等级即可获得额外奖励，城堡21-30级方可购买。奖励将通过邮件直接发送给玩家。
-- 176384=购买后,城堡升级至指定等级即可获得额外奖励，城堡荣耀1-荣耀6级方可购买。奖励将通过邮件直接发送给玩家。
-- 176385=城堡升级奖励
-- 176386=尊敬的领主：\n\n   恭喜您，城堡等级达到{0}级，请领取您的城堡升级奖励：
-- 176387=尊敬的领主：\n\n   恭喜您，城堡等级达到{0}级，请领取您的成长基金奖励：
-- 176388=升级城堡，赠送好礼！
-- 176389=达到对应的城堡等级要求，系统将通过邮件的方式将奖励发送给玩家。
-- 176390=中级成长基金
-- 176391=高级成长基金

function GrowthFundController:ctor(id)
   self.getRewardKey = "GrowthFund.getRewardKey"
   self.GrowthFundCanBuy=1     	--可买
   self.GrowthFundCanAccept=2	--可领取
   self.GrowthFundNotShow = 3   --不显示
   self.GrowthFundCanSeeReward=4
   
   self.tblTitleTips = {}
   self.tblTitleTips[growth_fund_type_low]={["title"]=getLang("9401186"), ["tip1"]=getLang("176380"), ["tip2"]=getLang("9401187")}
   self.tblTitleTips[growth_fund_type_mid]={["title"]=getLang("176390"), ["tip1"]=getLang("176381"), ["tip2"]=getLang("176383")}
   self.tblTitleTips[growth_fund_type_high]={["title"]=getLang("176391"), ["tip1"]=getLang("176382"), ["tip2"]=getLang("176384")}
end

function GrowthFundController:purge(id)
	-- self.m_data = nil 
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
function GrowthFundController:initData(dict)
    -- dump("GrowthFundController:initConfigData+++")
	-- dump(dictToLuaTable(dict), "GrowthFundController all dict is: ",10)
	local params = dict:objectForKey("growthFund")
	if not params then 
		-- dump("error, params is nil+++")
		return
	end
	self.m_data = dictToLuaTable(params)
	-- dump( self.m_data, "GrowthFundController:initData+++", 10)
	self.m_data.accepted = ""
	local ftype = self:getCurFundType()
	self.m_data.tblCurTitleTips = self.tblTitleTips[ftype]
end

function GrowthFundController:getTblCurTitleTips()
	if not self.m_data then 
		return nil
	end
	local ftype = self:getCurFundType()
	self.m_data.tblCurTitleTips = self.tblTitleTips[ftype]
	return self.m_data.tblCurTitleTips
end

function GrowthFundController:getSwitchKey()
	if not CCCommonUtilsForLua:isFunOpenByKey("growth_fund_1") then 
		return false
	end
	return CCCommonUtilsForLua:isFunOpenByKey("growth_fund")
end

function GrowthFundController:getCurFundType()
	local ftype = nil
	local mainCityLv = FunBuildController:call("getMainCityLv")
	-- dump(mainCityLv, "GrowthFundController:mainCityLv+++")
	if mainCityLv >= 30 then
		mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
	end
	if mainCityLv <= 20 then
		ftype = growth_fund_type_low
	elseif (mainCityLv >= 21 and mainCityLv <= 30) then
		ftype = growth_fund_type_mid  
	else 
		ftype = growth_fund_type_high 
	end
	-- dump(ftype, "GrowthFundController:getCurFundType+++")
	return ftype
end

function GrowthFundController:updateGoldItemBuyStatus(bBuy)
	-- dump(self.m_data,"GrowthFundController:updateGoldItemBuyStatus+++")
	if self.m_data and self.m_data.packageInfo and #self.m_data.packageInfo >= 3 then
		local ftype = self:getCurFundType()
		-- dump(ftype, "ftype+++")
		for k, item in pairs(self.m_data.packageInfo) do
			if item and item.type == ftype then 
				if bBuy then
					item.isBuy = "1"
				else
					item.isBuy = "0"
				end
				-- dump(item.isBuy,"update buy ok++++")
				break 
			end
		end
	end
end

function GrowthFundController:getExchangeId()
	-- dump("GrowthFundController:getExchangeId+++")
	local exchangeId = "0"
	if self.m_data and self.m_data.packageInfo and #self.m_data.packageInfo >= 3 then
		local ftype = self:getCurFundType()
		-- dump(ftype,"ftype+++")
		for k, item in pairs(self.m_data.packageInfo) do
			if item and item.type == ftype then 
				exchangeId = item.exchangeId
				break
			end
		end
	end
	-- dump(exchangeId,"ExchangeId+++")
	return exchangeId
end

function GrowthFundController:getIsBuy()
	-- dump(self.m_data,"GrowthFundController:getIsBuy+++")
	if self.m_data and self.m_data.packageInfo and #self.m_data.packageInfo >= 3 then
		local ftype = self:getCurFundType()
		for k, item in pairs(self.m_data.packageInfo) do
			if item and item.type == ftype then 
				return item.isBuy == "1"
			end
		end
	end

	if p_ct then
		return false
	else
		return nil
	end
end

function GrowthFundController:getIsBuyForType(ftype)
	-- dump(self.m_data,"GrowthFundController:getIsBuyForType+++")
	if self.m_data and self.m_data.packageInfo and #self.m_data.packageInfo >= 3 then
		for k, item in pairs(self.m_data.packageInfo) do
			if item and item.type == ftype then 
				return item.isBuy == "1"
			end
		end
	end
	return false
end

function GrowthFundController:isCanSeeRewards()
	local isReachMax = false
	local mainCityLv = FunBuildController:call("getMainCityLv")
	-- dump(mainCityLv, "GrowthFundController:mainCityLv+++")
	if mainCityLv >= 30 then
		mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
	end
	-- mainCityLv = 32
	local curCongArr = self:getCurConfArr()
	if curCongArr then 
		if curCongArr[#curCongArr] then
			isReachMax = mainCityLv >= tonumber(curCongArr[#curCongArr].lv) 
		end
	end
	return not isReachMax
end

--是否需要小红点提示
-- 返回值：show,reason
function GrowthFundController:checkEnableState()
    -- dump("GrowthFundController:checkEnableState+++")
	if self:getSwitchKey() and self.m_data then
		local ftype = self:getCurFundType()
		if not self:getIsBuyForType(ftype) then 
			return true, self.GrowthFundCanBuy
		elseif self:isCanSeeRewards() then
			return true, self.GrowthFundCanSeeReward
		end
	end
	-- dump("checkEnableState+++333333")
	return false, self.GrowthFundNotShow
end

function GrowthFundController:getDataInfo()
	-- self.m_data = {
	-- local data = {
	--     ["accepted"] = "",
	--     ["confArr"] = {
	--         {
	--             ["lv"]     = "3",
	--             ["reward"] = {
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200364",
	--                         ["num"] = "3",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200303",
	--                         ["num"] = "4",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200333",
	--                         ["num"] = "4",
	--                     }
	--                 },
	--             },
	--             ["type"]   = "1"
	--         },
	--         {
	--             ["lv"]     = "5",
	--             ["reward"] = {
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200364",
	--                         ["num"] = "3",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200303",
	--                         ["num"] = "6",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200333",
	--                         ["num"] = "6",
	--                     }
	--                 }
	--             },
	--             ["type"]   = "1",
	--         },
	--         {
	--             ["lv"]     = "10",
	--             ["reward"] = {
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200364",
	--                         ["num"] = "4",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200303",
	--                         ["num"] = "7",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200333",
	--                         ["num"] = "7",
	--                     }
	--                 }
	--             },
	--             ["type"]   = "1",
	--         },
	--         {
	--             ["lv"]     = "15",
	--             ["reward"] = {
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200364",
	--                         ["num"] = "5",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200303",
	--                         ["num"] = "8",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200333",
	--                         ["num"] = "8",
	--                     }
	--                 }
	--             },
	--             ["type"]   = "1",
	--         },
	--         {
	--             ["lv"]     = "18",
	--             ["reward"] = {
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200364",
	--                         ["num"] = "5",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200303",
	--                         ["num"] = "9",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200333",
	--                         ["num"] = "9",
	--                     }
	--                 }
	--             },
	--             ["type"]   = "1",
	--         },
	--         {
	--             ["lv"]     = "20",
	--             ["reward"] = {
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200364",
	--                         ["num"] = "5",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200303",
	--                         ["num"] = "9",
	--                     }
	--                 },
	--                 {
	--                     ["type"]  = "7",
	--                     ["value"] = {
	--                         ["id"]  = "200333",
	--                         ["num"] = "9",
	--                     }
	--                 }
	--             },
	--             ["type"]   = "1",
	--         }
	--     },
	--     ["exchangeId"] = "759801",
	--     ["isBuy"]      = "1",
	--     ["accepted"] = "",
	-- }
	-- if self.m_data.isBuy == "1" then
	-- 	self.m_data.isBuy = true
	-- else
	-- 	self.m_data.isBuy = false
	-- end
	return self.m_data
end

function GrowthFundController:getAccepted()
	local accepted = ""
	if not self.m_data then
		return ""
	end 
	local mainCityLv = FunBuildController:call("getMainCityLv")
	if mainCityLv >= 30 then
		mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
	end
	if self.m_data.confArr then 
		for k, item in pairs(self.m_data.confArr) do 
			if item and tonumber(item.lv) < mainCityLv then
				if accepted == "" then 
					accepted = item.lv
				else
					accepted = accepted..","..item.lv
				end
			end
		end
	end
	if self.m_data.confArr1 then 
		for k, item in pairs(self.m_data.confArr1) do 
			if item and tonumber(item.lv) < mainCityLv then
				if accepted == "" then 
					accepted = item.lv
				else
					accepted = accepted..","..item.lv
				end
			end
		end
	end
	if self.m_data.confArr2 then 
		for k, item in pairs(self.m_data.confArr2) do 
			if item and tonumber(item.lv) < mainCityLv then
				if accepted == "" then 
					accepted = item.lv
				else
					accepted = accepted..","..item.lv
				end
			end
		end
	end
	return accepted
end

function GrowthFundController:getCurConfArr()
	local confArr = nil
	-- dump(self.m_data, "GrowthFundController:getCurConfArr+++")
	if self.m_data and self.m_data.packageInfo and #self.m_data.packageInfo >= 3 then
		local ftype = self:getCurFundType()
		-- dump(ftype, "ftype+++")
		if ftype ==  growth_fund_type_low then
			-- dump(ftype, "ftype1+++")
			confArr = self.m_data.confArr
		elseif ftype ==  growth_fund_type_mid then 
			-- dump(ftype, "ftype2+++")
			confArr = self.m_data.confArr1
		else
			-- dump(ftype, "ftype3+++")
			confArr = self.m_data.confArr2
		end
	end
	-- dump(confArr,"confArr+++")
	return confArr
end

function GrowthFundController:setGoldItemBuy()
	self:updateGoldItemBuyStatus(true)
end

function GrowthFundController:getRewardDataCallBack(tbl)
	if tbl.reward then
		createTableFlyReward(tbl.reward)
	end
	if tbl.lv then
		self.m_data.accepted = (self.m_data.accepted or "")..",".. tbl.lv
	end
	CCSafeNotificationCenter:call("postNotification", self.getRewardKey)
end

function GrowthFundController:getRewardData(confArr)
	local function callBack(tbl)
		self:getRewardDataCallBack(tbl)
	end
	local cmd = getGrowthrefundReward.create(confArr.type, confArr.lv, callBack)
	cmd:send()
end

return GrowthFundController

