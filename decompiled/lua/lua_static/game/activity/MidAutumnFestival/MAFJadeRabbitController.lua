local MAFJadeRabbitController = class("MAFJadeRabbitController")

-- 请求活动信息
local MAFJadeRabbitGetInfo = class("MAFJadeRabbitGetInfo", LuaCommandBase)
function MAFJadeRabbitGetInfo.create()
	local ret = MAFJadeRabbitGetInfo.new()
	ret:initWithName("midautumnfestival.jaderabbit.getinfo")
	return ret
end

function MAFJadeRabbitGetInfo:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	if type(flag) == "boolean" then
		return flag
	end
	MAFJadeRabbitController.getInstance():setJadeRabbitInfo(params)
end

local MAFJadeRabbitInstance = MAFJadeRabbitInstance or nil
function MAFJadeRabbitController.getInstance()
	if MAFJadeRabbitInstance == nil then
		MAFJadeRabbitInstance = MAFJadeRabbitController.new()
	end
	return MAFJadeRabbitInstance
end

function MAFJadeRabbitController:ctor()
	self.m_state         = 0 -- 玉兔状态, 0-未出现 1-已出现
	self.m_refreshTime   = GlobalDataCtr.getTomorrowTime() -- 玉兔刷新(出现或消失)时间, 距离 1970 年的秒数
	self.m_positionIndex = -1 -- 玉兔出现的坐标
	self.m_rewardId      = "" -- 奖励 id
	-- 配置数据
	self.m_tblRefreshTime = {}
	self.m_durationTime   = 0
end

function MAFJadeRabbitController:initConfigData(dataConfig)
	if not dataConfig then
		return
	end
	local params = dataConfig:objectForKey("midautumnfestival.jaderabbit")
	if params then
		self.m_tblRefreshTime = {}
		local tbl = dictToLuaTable(params)
		local k1 = tbl.k1
		local tblRefreshTime = string.split(k1, '|')
		for _, v in pairs(tblRefreshTime) do
			local pair = string.split(v, ":")
			self.m_tblRefreshTime[#self.m_tblRefreshTime + 1] = tonumber(pair[1]) * 60 * 60 + tonumber(pair[2]) * 60
		end

		self.m_rewardId = tbl.k5

		self.m_durationTime = tbl.k6 * 60

		-- 根据配置更新本地数据
		self:updateJadeRabbitData()
	end
end

function MAFJadeRabbitController:updateJadeRabbitData()
	-- 默认将玉兔状态设置为未出现，并将刷新时间设置为明天
	self.m_state = 0
	self.m_refreshTime = GlobalDataCtr.getTomorrowTime()

	local curTime = GlobalData:call("getTimeStamp")
	local todayTime = GlobalDataCtr.getTomorrowTime() - 24 * 60 * 60
	for _, v in pairs(self.m_tblRefreshTime) do
		if curTime < todayTime + v then
			if self.m_refreshTime > todayTime + v then
				self.m_refreshTime = todayTime + v
			end
		elseif todayTime + v <= curTime and curTime <= todayTime + v + self.m_durationTime then
			self.m_state = 1
			self.m_refreshTime = todayTime + v + self.m_durationTime
			break
		end
	end

	-- 刷新时间小于当前时间，应当是服务器还没有发送明天的时间戳
	-- 因此将玉兔状态设置为未出现，并将刷新时间设置为 1 分钟后
	if self.m_refreshTime < curTime then
		self.m_state = 0
		self.m_refreshTime = curTime + 60
	end

	CCSafeNotificationCenter:postNotification("MSG_MID_AUTUMN_FESTIVAL_JADE_RABBIT")
end

function MAFJadeRabbitController:requestJadeRabbitInfo()
	-- 向服务请求信息前，先更新本地的数据
	self:updateJadeRabbitData()

	local cmd = MAFJadeRabbitGetInfo.create()
	cmd:send()
end

function MAFJadeRabbitController:setJadeRabbitInfo(dict)
	local tbl = dictToLuaTable(dict)

	self.m_positionIndex = -1
	if dict:objectForKey("positionindex") then
		self.m_positionIndex = tonumber(dict:valueForKey("positionindex"):getCString())
	end

	-- 服务器认为玉兔未出现而客户端认为已出现了，应当是两边的时间戳没对上
	-- 因此将玉兔状态设置为未出现，并将刷新时间设置为 1 分钟后
	if self.m_positionIndex < 0 and self.m_state ~= 0 then
		self.m_state = 0
		self.m_refreshTime = GlobalData:call("getTimeStamp") + 60
	end

	CCSafeNotificationCenter:postNotification("MSG_MID_AUTUMN_FESTIVAL_JADE_RABBIT")
end

function MAFJadeRabbitController:getJadeRabbitState()
	return self.m_state
end

function MAFJadeRabbitController:getJadeRabbitRefreshTime()
	return self.m_refreshTime
end

function MAFJadeRabbitController:getJadeRabbitPositionIndex()
	return self.m_positionIndex
end

function MAFJadeRabbitController:getJadeRabbitRewardId()
	return self.m_rewardId
end

function MAFJadeRabbitController:getAddNumAndLeftTime()
	-- 更新本地的数据
	self:updateJadeRabbitData()

	local addNum = 0
	local leftTime = self.m_refreshTime - GlobalData:call("getTimeStamp")
	if self.m_state ~= 0 then
		-- 如果在本次玉兔刷新之后有过拜访记录，则不计算 addNum
		local lastTime = cc.UserDefault:getInstance():getIntegerForKey("last_jade_rabbit_visiting_time", 0)
		if lastTime < self.m_refreshTime - self.m_durationTime then
			addNum = 1
		end
	end
	return addNum, leftTime
end

return MAFJadeRabbitController