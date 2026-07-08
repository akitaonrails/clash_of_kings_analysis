myRequire("game.recall.RecallCmd")


RecallController = class("RecallController")

local _instance = nil

function RecallController.getInstance(  )
	if nil == _instance then
		_instance = RecallController.new()
	end
	return _instance
end

function RecallController:ctor(  )
	self.endTime = 0
	self.lastRwdTime = 0
	self.receiveNums = 7
	self.data = nil

	self.taskData = {}
	self.isSpecialTask = false
	self.beRecallOpen = false;
end

function RecallController.purge(  )
	_instance = nil
	DataController.TimeEventController:removeTimeListener("recallEndTime")
end

function RecallController:initServerData( dict )
	if nil == dict then
		return
	end

	if dict:objectForKey("RegRec_endTime") then
		self.endTime = dict:valueForKey("RegRec_endTime"):doubleValue() / 1000
		if dict:objectForKey("RegRec_lastReceiveTime") then
			self.lastRwdTime = dict:valueForKey("RegRec_lastReceiveTime"):doubleValue() / 1000
			self.receiveNums = 0
			self:startGetData()
		end
		self:setRecallState()
		local function callBack()
			self:setRecallState()
		end
		DataController.TimeEventController:addTimeListener({
				key = "recallEndTime",
				time = self.endTime,
				_callBack = callBack,
			})
	end
end

function RecallController:setRecallState()
	local now = GlobalData:call("getTimeStamp")
	self.beRecallOpen = self.endTime > now
	CLuckdayController.getInstance():call("setRecallBeOpen", self.beRecallOpen)
end

function RecallController:isRecallOpen(  )
	return self.beRecallOpen
end

function RecallController:isCanRwdToday(  )
	if self:isRecallOpen() == false then
		return false
	end

	if self.receiveNums >= 7 then
		return false
	end

	if ActivityController:call("checkIsToday", self.lastRwdTime) == true then
		return false
	end

	return true

end

function RecallController:getRwdDataByDay( day )
	if nil == self.data or nil == day then
		return nil 
	end

	if day <= 0 or day > #self.data then
		return nil
	end

	return self.data[day]

end

function RecallController:startGetData(  )
	local cmd = RecallDataCmd.new()
	cmd:send()
end

function RecallController:endGetData( dict )
	if nil == dict then
		return
	end

	if dict:objectForKey("reward") then
		self.data = arrayToLuaTable(dict:objectForKey("reward"))
	end
	if dict:objectForKey("receive_num") then
		self.receiveNums = dict:valueForKey("receive_num"):intValue()
	end

	CCSafeNotificationCenter:call("postNotification", "msg_recall_data_back")
end

function RecallController:startRwd(  )
	if self:isCanRwdToday() == false then
		return
	end
	local cmd = RecallRwdCmd.new()
	cmd:send()
	CCCommonUtilsForLua:call("addEventToFaceBook", "recall_reward")
end

function RecallController:endRwd( dict )
	if nil == dict then
		return
	end

	local arr = dict:objectForKey("reward")
	if nil ~= arr then
		PortActController:call("flyReward", arr, true)
		local rwdInfo = RewardController:call("retReward", arr)
		MyPrint("rwdInfo", rwdInfo)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
		self.receiveNums = self.receiveNums + 1
		CCCommonUtilsForLua:call("recallShareWeiBo")
	end

	self.lastRwdTime = GlobalData:call("getTimeStamp")

	CCSafeNotificationCenter:call("postNotification", "msg_recall_rwd_end")
end

function RecallController:startGetTaskData(  )
	MyPrint("startGetTaskData")
	myRequire("game.recall.RecallCmd")
	local cmd = RecallTaskDataCmd.new()
	cmd:send()
end

   -- public static final String REQUEST_ID = "recall.task.ui";

   --  /**
   --   * @t|请求目标任务界面
   --   * @r|receive_mode|putBool|最后的大奖true已领取
   --   * @r|opentime|putLong|如果没有该字段说明是普通用户，非地区
   --   * @r|targetList|ISFSArray|筛选出来的任务id
   --   * @r|以下为上面数组中的字段
   --   * @r|receive|bool|是否已领取奖励true已领取
   --   * @r|day_sum|int|总天数
   --   * @r|day_now|int|当前第几天
   --   * @r|exchangeid|int|exchange表格购买礼包id
   --   * @r|reward|ISFSArray|reward数据信息
   --   * @r|num|int|数量
   --   * @r|target_num|int|目标数量
   --   * @r|state|bool|是否完成
   --   * @r|day_type|int|当前是第几天任务
   --   * @r|taskid|String|任务ID

function RecallController:endGetTaskData( dict )
	MyPrint("RecallController:endGetTaskData", dict)

	-- (bool) receive_mode: 0
	-- (long) opentime: 0
	-- (sfs_array) targetList: 
	-- 	(sfs_object)
	-- 		(utf_string) taskid: 6020001
	-- 		(int) num: 0
	-- 		(bool) state: 0
	-- 		(int) target_num: 27000
	-- 		(bool) receive: 0
	-- 		(sfs_array) reward: 
	-- 			(sfs_object)
	-- 				(int) type: 7
	-- 				(sfs_object) value: 
	-- 					(int) num: 10
	-- 					(utf_string) id: 200330
					
				
	-- 			(sfs_object)
	-- 				(int) type: 7
	-- 				(sfs_object) value: 
	-- 					(int) num: 10
	-- 					(utf_string) id: 200300

	local data = dictToLuaTable(dict)
	self.isSpecialTask = false
	if data.opentime ~= nil and tonumber(data.opentime) > 0 then
		self.isSpecialTask = true
	end

	self.taskData = data.targetList or {}
	CCSafeNotificationCenter:call("postNotification", "msg_recall_task_data_back")
end

-- public static final String REQUEST_ID = "recall.task.receive";
--     /**
--      * @t|请求领取活动结束奖励
--      * @p|id|String|领取任务的奖励
--      * @r|reward|putSFSObject|奖励信息
--      * 召回玩家多余给的
--      * @r|status|putUtfString|statusId
--      * @r|receive_reward|ISFSArray|奖励的详细信息
--      */

function RecallController:startRwdTask( id )
	myRequire("game.recall.RecallCmd", id)
	local cmd = RecallTaskRwdCmd.new(id)
	cmd:send()
end

function RecallController:endRwdTask( dict )
	MyPrint("RecallController:endRwdTask", dict)
	if nil == dict then
		return
	end

	local id = dict:valueForKey("id"):getCString()
	local data = self:getTaskDataById(id)
	if nil == data then
		return
	end

	data.receive = "1"

	local arr = CCArray:create()

	local arr1 = dict:objectForKey("reward")
	if nil ~= arr1 then
		arr:addObjectsFromArray(arr1)
	end
	local arr2 = dict:objectForKey("receive_reward")
	if nil ~= arr2 then
		arr:addObjectsFromArray(arr2)
	end
	if arr:count() > 0 then
		PortActController:call("flyReward", arr, true)
	 	local rwdInfo = RewardController:call("retReward", arr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end

	CCSafeNotificationCenter:call("postNotification", "msg_recall_task_rwd_back")
end

function RecallController:getTaskCnt(  )
	return #self.taskData
end

function RecallController:getTaskDataById( id )
	for i=1,#self.taskData do
		if self.taskData[i].taskid == id then
			return self.taskData[i]
		end
	end

	return nil
end

function RecallController:getSortedTaskIds()
	local ret = {}
	for i=1,#self.taskData do
		ret[#ret + 1] = self.taskData[i].taskid
	end

	local function sort(a,b)
		local data1 = self:getTaskDataById(a)
		local data2 = self:getTaskDataById(b)

		if tonumber(data1.receive) == 0 and tonumber(data2.receive) == 1 then
			return true
		else
			return false
		end
  	end
  	table.sort(ret, sort)

  	return ret
end

-- 获取完成的task的个数 以领取奖励为准
function RecallController:getReceiveTaskCnt(  )
	local ret = 0
	for i = 1, #self.taskData do
		local data = self.taskData[i]
		if tonumber(data.receive) ~= 0 then
			dump(data, "data.receive not 0 !!!!")
			ret = ret + 1
		end
	end

	return ret
end

-- 获取领取buff所需要完成的任务个数
function RecallController:getTaskNeedFinishCntToGetBuff(  )
	local ret = CCCommonUtilsForLua:call("getPropById", "57150", "gear1")
	if ret == "" then
		ret = 0
	end
	return tonumber(ret)
end
