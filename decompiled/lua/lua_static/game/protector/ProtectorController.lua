ProtectorController = class("ProtectorController")
ProtectorInfo = class("ProtectorInfo")
ProtectorBuffInfo = class("ProtectorBuffInfo")





function ProtectorBuffInfo:ctor( id, idx )
	self.m_id = id
	self.m_idx = idx
end

function ProtectorBuffInfo:getShowDialog(  )
	local dialogs = CCCommonUtilsForLua:call("getPropById", self.m_id, "k5")
	dialogs = string.split(dialogs, ";")
	if self.m_idx > #dialogs or self.m_idx <= 0 then
		return ""
	end
	return getLang(dialogs[self.m_idx])
end

-- k6
-- 显示加号还是减号
-- 0：显示加号
-- 1：显示减号

-- k7
-- 是否显示百分号
-- 0：不显示百分号
-- 1：显示百分号
function ProtectorBuffInfo:getEffValueStr(  )
	local signs = CCCommonUtilsForLua:call("getPropById", self.m_id, "k6")
	local formats = CCCommonUtilsForLua:call("getPropById", self.m_id, "k7")
	local values = CCCommonUtilsForLua:call("getPropById", self.m_id, "k8")

	signs = string.split(signs, ";")
	formats = string.split(formats, ";")
	values = string.split(values, ";")

	if #signs ~= #formats or #signs ~= #values then
		return ""
	end

	if self.m_idx > #formats or self.m_idx <= 0 then
		return ""
	end

	local ret = ""
	if signs[self.m_idx] == "0" then
		ret = ret .. "+"
	else
		ret = ret .. "-"
	end

	ret = ret .. values[self.m_idx]

	if formats[self.m_idx] == "1" then
		ret = ret .. "%"
	end

	return ret
end







function ProtectorInfo.create( id )
	local ret = ProtectorInfo.new(id)
	if ret:getMonsterId() == "" or ret:getMonsterId() == nil or ret:getRange() == 0 then
		ret = nil
	end
	return ret
end

function ProtectorInfo:ctor( id )
	self.m_id = id
end

function ProtectorInfo:getId(  )
	return self.m_id
end

function ProtectorInfo:getMonsterId(  )
	return CCCommonUtilsForLua:call("getPropById", self.m_id, "k1")
end

function ProtectorInfo:getMonsterInfo(  )
	return WorldController:call("getMonsterInfoById", self:getMonsterId())
end

-- 守护范围
function ProtectorInfo:getRange(  )
	local range = CCCommonUtilsForLua:call("getPropById", self.m_id, "k2")
	if range == "" then
		range = "0"
	end
	range = tonumber(range)

	return range
end

-- 存在时间 返回秒
function ProtectorInfo:getExistTime(  )
	local time = CCCommonUtilsForLua:call("getPropById", self.m_id, "k3")
	if time == "" then
		time = "0"
	end
	time = tonumber(time)
	time = 60 * time
	return time
end

-- 发奖时间间隔 返回秒
function ProtectorInfo:getRwdInterval(  )
	local time = CCCommonUtilsForLua:call("getPropById", self.m_id, "k4")
	if time == "" then
		time = "0"
	end
	time = tonumber(time)
	time = 60 * time
	return time
end

function ProtectorInfo:getBuffCnt(  )
	local dialogs = CCCommonUtilsForLua:call("getPropById", self.m_id, "k5")
	dialogs = string.split(dialogs, ";")
	return #dialogs
end

-- 作用info
function ProtectorInfo:getBuffInfoByIdx( idx )
	if idx > self:getBuffCnt() or idx <= 0 then
		return nil
	end

	return ProtectorBuffInfo.new(self.m_id, idx)
end

-- 获取放置成本 资源
function ProtectorInfo:getPlaceResourceCondition(  )
	local ret = {}

	local res = CCCommonUtilsForLua:call("getPropById", self.m_id, "k9")

	if res == "" then
		return ret
	end

	res = string.split(res, "|")
	for i,v in ipairs(res) do
		v = string.split(v, ";")
		if #v == 2 then
			ret[tonumber(v[1])] = tonumber(v[2])
		end
	end

	return ret
end

-- 获取放置的道具condition
function ProtectorInfo:getPlaceGoodsCondition(  )
	local ret = {}

	local goods = CCCommonUtilsForLua:call("getPropById", self.m_id, "k10")
	if goods == "" then
		return ret
	end

	goods = string.split(goods, "|")
	for i,v in ipairs(goods) do
		v = string.split(v, ";")
		if #v == 2 then
			ret[tonumber(v[1])] = tonumber(v[2])
		end
	end	

	return ret
end

function ProtectorInfo:getPlaceCostGoldCnt(  )
	local cost = CCCommonUtilsForLua:call("getPropById", self.m_id, "k11")

	if cost == "" then
		return 0
	end

	return tonumber(cost)
end

function ProtectorInfo:getName(  )
	local info = WorldController:call("getMonsterInfoById", self:getMonsterId())
	if info ~= nil then
		return info:call("getName")
	end
	return ""
end












local __instance = nil

function ProtectorController.getInstance(  )
	if nil == __instance then
		__instance = ProtectorController.new()
	end

	return __instance
end

function ProtectorController:ctor(  )
	
end

function ProtectorController:getProtectorInfoById( defensorId )
	return ProtectorInfo.create(defensorId)
end

