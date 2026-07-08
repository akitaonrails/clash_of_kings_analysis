local FestivalActKingdomTransController = class("FestivalActKingdomTransController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

local FestivalActKingdomTransInstance = FestivalActKingdomTransInstance or nil

------------------------------Command---------------------------
--festivalview.rank 获取玩家排行
local KTAPlayerRankCmd = class("KTAPlayerRankCmd", LuaCommandBase)
function KTAPlayerRankCmd.req(activityId, page)
	GameController:call("getInstance"):call("showWaitInterface")
    local ret = KTAPlayerRankCmd.new()
	ret:initWithName("festivalview.rank")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("pageNo", CCInteger:create(page))--pageNo|int| 分页的页号  从0开始, 0,1,2,3,4,5,6.....
    ret:send()
end

function KTAPlayerRankCmd:handleReceive(dict)
	GameController:call("getInstance"):call("removeWaitInterface")
	local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
		FestivalActKingdomTransController.getInstance():ackPlayerRankData(dict:objectForKey("params"))
		return tbl
    end
    FestivalActKingdomTransController.getInstance():ackPlayerRankData(dict:objectForKey("params"))    
    return true
end

--开门协议
local KTAOpenDoorCmd = class("KTAOpenDoorCmd", LuaCommandBase)
function KTAOpenDoorCmd.req(activityId)
	GameController:call("getInstance"):call("showWaitInterface")
    local ret = KTAOpenDoorCmd.new()
	ret:initWithName("festivalview.opendoor")
	ret:putParam("activityId", CCString:create(activityId))
    ret:send()
end

function KTAOpenDoorCmd:handleReceive(dict)
	GameController:call("getInstance"):call("removeWaitInterface")
	local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
		return tbl
    end   
    return true
end
------------------------------Command---------------------------

function FestivalActKingdomTransController.getInstance()
	if FestivalActKingdomTransInstance == nil then
		FestivalActKingdomTransInstance = FestivalActKingdomTransController.new()
	end
	return FestivalActKingdomTransInstance
end

function FestivalActKingdomTransController:ctor()
	self.m_data = {}
	self.totalCurProcess = 0 --当前已完成总进度
	self.totalMaxProcess = 0 --总进度
	self.canOpenDoor = false --开门的玩家身份和时间
	self.missionLimit = true --开门的任务进度条件筛选
	self.showFinishTime = 0 --主UI提示倒计时
	self.showUserName = "" --开门玩家名称
	self.maxGlobalRank = 5000
    self.maxLocalRank = 5000
	self.RankActDataController = require("game.CommonPopup.RankActComponent.RankActDataController").getInstance()	
	self.actID = "57563"
end

function FestivalActKingdomTransController:reqData(activityId)	
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActKingdomTransController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActKingdomTransController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
    if data then
        --TODO
	end
	return redDotNum
end

function FestivalActKingdomTransController:parseData(tbl, params)
	dump(tbl,"hxq FestivalActKingdomTransController tbl is ")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end	
	if not self.m_data[activityId] then
		self.m_data[activityId] = {}
	end
	local tblData = {}
	--王国任务列表
	if tbl.serverTaskArray then
		self.m_data[activityId].serverTaskArray = tbl.serverTaskArray
		self.totalCurProcess = 0 --当前已完成总进度
		self.totalMaxProcess = 0 --总进度
		for k,v in pairs(tbl.serverTaskArray) do
			local total = tonumber(v.limit) or 0
			self.totalMaxProcess = self.totalMaxProcess + total
			local curPro = tonumber(v.process) or 0
			self.totalCurProcess = self.totalCurProcess + curPro
			--当前任务是否已完成
			if curPro < total then
				self.missionLimit = false
			end
		end
	end
	
	--当前任务进度
	if tbl.taskProcess then
		self.m_data[activityId].taskProcess = tbl.taskProcess
	end
	--捐献进度条数据
	if tbl.donateProcessArray then
		self.m_data[activityId].donateProcessArray = tbl.donateProcessArray	
		for k, v in pairs(tbl.donateProcessArray) do
			local curPro = tonumber(v.kingdomExp) or -1
			self.totalCurProcess = self.totalCurProcess + curPro
			local total = tonumber(v.maxExp) or 0
			self.totalMaxProcess = self.totalMaxProcess + total
			if curPro < total then
				self.missionLimit = false
			end
		end
	end
	--玩家是否满足开门的前置条件，时间合适并且是本服第一
	if tbl.canOpenDoor then
		self.canOpenDoor = (tbl.canOpenDoor == "1")
	end
	
	if tbl.openerData then
		local openerData = tbl.openerData
		self.showFinishTime = (tonumber(openerData.showFinishTime) or 0)/1000
		self.userName = openerData.userName or ""
		CCSafeNotificationCenter:postNotification("msg.UiCompoentLuaLayer.addDoorUINode")
	end

	self.rankEndAt = (tonumber(tbl.rankEndTime) or 0) / 1000 or 0
	local actObj = ActivityController:call("getActObj", activityId)
	if actObj then
		self.actEndAt = (tonumber(actObj:getProperty("endTime") or 0) - getWorldTime() + getTimeStamp()) or 0
	else
		self.actEndAt = 0
	end
	CCSafeNotificationCenter:postNotification("msg.KingdomPortalView.refresh")
end

--请求排行榜数据
function FestivalActKingdomTransController:reqPlayerRankData(activityId,pageOn)
	self.RankActDataController.actId = activityId
	KTAPlayerRankCmd.req(activityId,pageOn)
end

--解析排行榜数据
function FestivalActKingdomTransController:ackPlayerRankData(dict)
    local tbl = dictToLuaTable(dict)
    -- dump(tbl,"hxq COSDataController:ackPlayerRankData is ")
    tbl.maxGlobalRank = self.maxGlobalRank
    tbl.maxLocalRank = self.maxLocalRank
    self.RankActDataController:setDataByKey("localPlayerRankData",tbl)
end

--总任务进度
function FestivalActKingdomTransController:getCurProcess()
	return self.totalCurProcess/self.totalMaxProcess
end

--能否开门
function FestivalActKingdomTransController:checkCanOpenDoor()
	if self.canOpenDoor then
		return self.missionLimit
	end
	return false
end

--开门请求
function FestivalActKingdomTransController:openDoor(activityId)
	KTAOpenDoorCmd.req(activityId)
end

--开门推送处理
function FestivalActKingdomTransController:parsePushInfo(dict)
	if dict then
		local data = dictToLuaTable(dict)
		if data.userName then
			self.userName = data.userName
		end
		if data.showFinishTime then
			self.showFinishTime = (tonumber(data.showFinishTime) or 0)/1000
		end
		CCSafeNotificationCenter:postNotification("msg.UiCompoentLuaLayer.addDoorUINode")
		CCSafeNotificationCenter:postNotification("msg.KingdomPortalView.updateState",dict)
	end
end

function FestivalActKingdomTransController:getOpenerName()
	return self.userName
end

function FestivalActKingdomTransController:getShowFinishTime()
	return self.showFinishTime, self.rankEndAt, self.actEndAt
end

return FestivalActKingdomTransController