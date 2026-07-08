NDaysQuestController = class("NDaysQuestController")
NDaysQuestInfo = class("NDaysQuestInfo")

local NDaysQuestListCommand = class("NDaysQuestListCommand", LuaCommandBase)
local NDaysQuestRewardCommand = class("NDaysQuestRewardCommand", LuaCommandBase)
local NDaysQuestOperateCommand = class("NDaysQuestOperateCommand", LuaCommandBase)

function NDaysQuestListCommand:ctor(  )
	self.super.ctor(self, "target.task.ui")
end

function NDaysQuestListCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "target.task.ui" then
		return false
	end
	MyPrint("NDaysQuestListCommand:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("NDaysQuestListCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	NDaysQuestController.getInstance():endGetData(params)
	return true
end

function NDaysQuestRewardCommand:ctor(  )
	self.super.ctor(self, "target.task.receive")
end

function NDaysQuestRewardCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "target.task.receive" then
		return false
	end
	MyPrint("NDaysQuestRewardCommand:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("NDaysQuestRewardCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	NDaysQuestController.getInstance():endGetRwd(params)
	return true
end

 -- public static final String REQUEST_ID = "target.task.item";
 --    /**
 --     * @t|使用翻倍卡和补签卡
 --     * @p|index|int|天的索引（0-4）
 --     * @p|type|int|类型1:使用加倍卡2:使用补签卡
 --     * @p|itemId|String|物品id
 --     * @p|num|int|使用数量
 --     * @r|rewardDouble|int|加倍次数
 --     * @r|state|bool|补签成功
 --     */

function NDaysQuestOperateCommand:ctor( index, t )
	self.super.ctor(self, "target.task.item")
	self:putParam("type", CCInteger:create(tonumber(t)))
	self:putParam("index", CCInteger:create(index))
	if t == 2 then
		-- 补签卡  ItemSpec  211581
		-- 奖励卡  ItemSpec  211582
		self:putParam("itemId", CCString:create("211581"))
	else
		self:putParam("itemId", CCString:create("211582"))
	end
	self:putParam("num", CCInteger:create(1))
	self.type = t
	self.index = index
end

function NDaysQuestOperateCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "target.task.item" then
		return false
	end
	MyPrint("NDaysQuestOperateCommand:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("NDaysQuestOperateCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end
	params:setObject(CCInteger:create(self.type), "type")
	params:setObject(CCInteger:create(self.index), "index")
	NDaysQuestController.getInstance():endOperateIdxInfo(params)
	return true
end


function NDaysQuestInfo:ctor( dict )
	self.taskId = ""
	self.state = false
	self.nowNum = 0
	self.index = 0
	self.reward = {}
	self.addMulti = 0

	if nil == dict then
		return
	end

	self.nowNum = dict:valueForKey("num"):intValue()
	self.state = dict:valueForKey("state"):boolValue()
	self.taskId = dict:valueForKey("taskid"):getCString()
	self.index = dict:valueForKey("day_type"):intValue()
	self.reward = arrayToLuaTable(dict:objectForKey("reward"))
	self.addMulti = dict:valueForKey("rewardDouble"):intValue()
	
	
end

function NDaysQuestInfo:getTaskId(  )
	return self.taskId
end

function NDaysQuestInfo:getDetail(  )
	local detail = CCCommonUtilsForLua:call("getPropById", self.taskId, "target")
	if self:getDescType() == 0 then
		return getLang(detail)
	elseif self:getDescType() == 1 then
		return getLang(detail, tostring(self:getTargetNum()))
	else
		return ""
	end
end

function NDaysQuestInfo:isComplete(  )
	return self.state
end

function NDaysQuestInfo:getTargetNum(  )
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.taskId, "num"))
end

function NDaysQuestInfo:getNowNum(  )
	return self.nowNum
end

-- 返回 0 ～ 1
function NDaysQuestInfo:getCurPro(  )
	if self:isComplete() then
		return 1
	end
	return math.min(1, math.max(0, self:getNowNum() / math.max(1, self:getTargetNum())))
end

function NDaysQuestInfo:getRwd(  )
	return self.reward
end

function NDaysQuestInfo:getIndex(  )
	return self.index
end

function NDaysQuestInfo:getName(  )
	return getLang(CCCommonUtilsForLua:call("getPropById", self.taskId, "name"))
end

function NDaysQuestInfo:getDesc(  )
	return getLang(CCCommonUtilsForLua:call("getPropById", self.taskId, "desc"))
end

function NDaysQuestInfo:getTarget(  )
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.taskId, "go"))
end

function NDaysQuestInfo:getGoType(  )
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.taskId, "gotype"))
end

function NDaysQuestInfo:getDescType(  )
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.taskId, "desc2"))
end

function NDaysQuestInfo:getIcon(  )
	return CCCommonUtilsForLua:call("getPropById", self.taskId, "icon") .. ".png"
end

function NDaysQuestInfo:getAddMulti(  )
	return self.addMulti
end

local __instance = nil 

function NDaysQuestController:ctor(  )
	self.data = {}
	self.isReceiveRwd = true
	self.day_sum = 0
	self.day_now = 0
end

function NDaysQuestController.getInstance(  )
	if nil == __instance then
		__instance = NDaysQuestController.new()
	end
	return __instance
end

function NDaysQuestController:getDaySum(  )
	return self.day_sum
end

function NDaysQuestController:startGetData(  )
	local cmd = NDaysQuestListCommand.new()
	cmd:send()
end

function NDaysQuestController:endGetData( dict )
	if nil == dict then
		return
	end
	self.isReceiveRwd = dict:valueForKey("receive_mode"):boolValue()
	self.day_sum = dict:valueForKey("day_sum"):intValue()
	self.day_now = dict:valueForKey("day_now"):intValue()
	self.data = {}
	if dict:objectForKey("targetList") then
		local list = dict:objectForKey("targetList")
		local cnt = list:count()
		for i=0,cnt - 1 do
			local item = list:objectAtIndex(i)
			local info = NDaysQuestInfo.new(item)
			self.data[#self.data + 1] = info
		end
	end

	-- 排序
	table.sort(self.data, function ( info1, info2 )
		return info1:getIndex() < info2:getIndex()
	end)

	CCSafeNotificationCenter:call("postNotification", "msg_NDays_endGetData")
end

function NDaysQuestController:startGetRwd(  )
	local cmd = NDaysQuestRewardCommand.new()
	cmd:send()
end

function NDaysQuestController:endGetRwd( dict )
	if nil == dict then
		return
	end

	local arr = dict:objectForKey("rewardlist")
	if nil == arr then
		return
	end
	local reward = CCArray:create()
	local cnt = arr:count()
	if cnt > 0 then
		for i=0,cnt - 1 do
			local dicRef = arr:objectAtIndex(i)
			local arrRef = dicRef:objectForKey("reward")
			if arrRef then
				local cnt1 = arrRef:count()
				for j=0,cnt1 - 1 do
					local dicRef1 = arrRef:objectAtIndex(j)
					reward:addObject(dicRef1)
				end
			end
		end
	end
	
	-- GCMRewardController:call("retReward2", reward)
	if reward:count() > 0 then
		PortActController:call("flyReward", reward, true)
		local rwdInfo = RewardController:call("retReward", reward)
		MyPrint("rwdInfo", rwdInfo)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end
	
	self.isReceiveRwd = dict:valueForKey("receive_mode"):boolValue()
	CCSafeNotificationCenter:call("postNotification", "msg_NDaysQuestController_endGetRwd")
end

function NDaysQuestController:getTodayIndex(  )
	return self.day_now
end

function NDaysQuestController:goActTarget( index )
	local data = self:getDataByIndex(index)
	if nil == data then
		return
	end
	CCCommonUtilsForLua.jumpToTarget(data:getGoType(), data:getTarget())
end

-- index 从0开始
function NDaysQuestController:getDataByIndex( index )
	index = index + 1
	if index < 1 or index > #self.data then
		return nil 
	end
	return self.data[index]
end

local function addReward( data1, data2 )
	if nil == data1 then
		return data2
	end
	if nil == data2 then
		return data1
	end
	local ret = data1
	ret.value.num = math.tonumber(data1.value.num) + math.tonumber(data2.value.num)
	return ret
end

local function multiReward( data, multi )
	data.value.num = data.value.num * multi
	return data
end

-- (sfs_array) reward: 
-- 				(sfs_object)
-- 					(int) type: 7
-- 					(sfs_object) value: 
-- 						(int) num: 60
-- 						(utf_string) id: 200330
					
				
-- 				(sfs_object)
-- 					(int) type: 7
-- 					(sfs_object) value: 
-- 						(int) num: 60
-- 						(utf_string) id: 200300
-- 获取已经领取的奖励 需要遍历
function NDaysQuestController:getAllObtainedRwdData(  )
	MyPrint("NDaysQuestController:getAllObtainedRwdData")
	local mp = {}
	for i=1,#self.data do
		local data = self.data[i]
		if data:isComplete() then
			local addMulti = data:getAddMulti()
			for j=1,#data.reward do
				local rwd = clone(data.reward[j])
				rwd = multiReward(rwd, addMulti + 1)
				local itemId = tonumber(rwd.value.id)
				mp[itemId] = addReward(mp[itemId], rwd)
			end
		end
	end
	dump(mp, "mp")
	local ret = {}
	for k,v in pairs(mp) do
		ret[#ret + 1] = v
	end
	return ret
end

function NDaysQuestController:startOperateIdxInfo( index )
	MyPrint("NDaysQuestController:startOperateIdxInfo ", index)
	local data = self:getDataByIndex(index)
	if nil == data then
		MyPrint("nil data")
		return false
	end
	if index >= self:getTodayIndex() and data:isComplete() == false then
		return false
	end
	local t = 1
	local itemId = 0
-- 补签卡  ItemSpec  211581
-- 奖励卡  ItemSpec  211582
	if data:isComplete() == false then
		-- 此时应该是补签
		itemId = 211581
		t = 2
	else
		-- 加倍
		itemId = 211582
		t = 1
	end
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if nil == tinfo then
		return false
	end
	if tinfo:call("getCNT") < 0 then
		
		return false
	end
	local cmd = NDaysQuestOperateCommand.new(index, t)
	cmd:send()
	return true
end
 -- public static final String REQUEST_ID = "target.task.item";
 --    /**
 --     * @t|使用翻倍卡和补签卡
 --     * @p|index|int|天的索引（0-4）
 --     * @p|type|int|类型1:使用加倍卡2:使用补签卡
 --     * @p|itemId|String|物品id
 --     * @p|num|int|使用数量
 --     * @r|rewardDouble|int|加倍次数
 --     * @r|state|bool|补签成功
 --     */
function NDaysQuestController:endOperateIdxInfo( dict )
	if nil == dict then
		return
	end
	local index = dict:objectForKey("index"):getValue()
	local data = self:getDataByIndex(index)
	if nil == data then
		return
	end
	local state = dict:valueForKey("state"):boolValue()
	local rewardDouble = dict:valueForKey("rewardDouble"):intValue()
	data.state = state
	data.addMulti = rewardDouble
	-- 104908=成功！
	local t = dict:objectForKey("type"):getValue()
	local index = dict:objectForKey("index"):getValue()
	MyPrint("NDaysQuestController:endOperateIdxInfo type ", t)
	if t == 1 then
		-- 152421    翻倍成功！
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("152421"))
	else
		-- 152420    补签成功！
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("152420"))
	end
	-- CCCommonUtilsForLua:call("flyHint", "", "", getLang("104908"))
	CCSafeNotificationCenter:call("postNotification", "msg_NDays_data_operate_back", CCInteger:create(index))
end

function NDaysQuestController:isAllComplete(  )
	for i=1,#self.data do
		local tdata = self.data[i]
		if tdata:isComplete() == false then
			return false
		end
	end
	return true
end

function NDaysQuestController:getUnCompleteIndex(  )
	local ret = {}
	for i=1,#self.data do
		local tdata = self.data[i]
		if tdata:isComplete() == false then
			ret[#ret + 1] = i
		end
	end
	return ret
end

function NDaysQuestController:getAllBuqianIndex(  )
	local ret = {}
	for i=1,#self.data do
		local data = self.data[i]
		if data:isComplete() == false then
			ret[#ret + 1] = data:getIndex()
		end
	end

	return ret
end

function NDaysQuestController.purge(  )
	MyPrint("NDaysQuestController.purge")
	__instance = nil
end
