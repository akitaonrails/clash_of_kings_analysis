local FestivalActivitiesBankController = class("FestivalActivitiesBankController")

-------------------------------- cmd begin --------------------------------

local FestivalActivitiesBankData = class("FestivalActivitiesBankData", LuaCommandBase)
function FestivalActivitiesBankData.create(activityId)
	local ret = FestivalActivitiesBankData.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesBankData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesBankController.getInstance():parseData(tbl, params)
end
-------------------------------- cmd end --------------------------------
local _FestivalActivitiesBankController
function FestivalActivitiesBankController.getInstance()
	if _FestivalActivitiesBankController == nil then
		_FestivalActivitiesBankController = FestivalActivitiesBankController.new()
	end
	return _FestivalActivitiesBankController
end
function FestivalActivitiesBankController:ctor()
	self.m_data = {}
	self.m_deposit={} --已购买产品的信息
end

function FestivalActivitiesBankController:reqData(activityId)
	local cmd = FestivalActivitiesBankData.create(tostring(activityId))
	cmd:send()
end

--获取银行列表数据
function FestivalActivitiesBankController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData and tblData.product then
		return tblData.product
	else
		return {}
	end
end

--解析打开界面的信息
function FestivalActivitiesBankController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
	local tblData = {}
	if tbl.product and type(tbl.product) == "table" then
		table.sort( tbl.product, function (a,b)
			return tonumber(a.time) < tonumber(b.time)
		end )

		local tempTbl = {}
		for i=1,3 do
			table.insert(tempTbl,tbl.product[i])
		end
		tblData["product"] = tempTbl
	else
		tblData["product"] = {}
	end
	self.m_deposit = tbl.deposit --已购买产品

	self.m_data[activityId] = tblData

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
end

function FestivalActivitiesBankController:getRedDotNum(activityId)
	dump("hxq FestivalActivitiesBankController:getRedDotNum")
	local redDotNum = 0
	local getData = self:getData(activityId)
	--已获取到数据
	if #getData > 0 then
		redDotNum = 2
		local now = getTimeStamp()
		for	k,v in pairs(self.m_deposit) do
			local dealTime = tonumber(v.endTime)/1000
			--不可领取
			if dealTime >= now then
				redDotNum = redDotNum - 1
			end
		end
	end
	return redDotNum
end

return FestivalActivitiesBankController
