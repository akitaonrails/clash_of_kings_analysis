RecallDataCmd = class("RecallDataCmd", LuaCommandBase)
RecallRwdCmd = class("RecallRwdCmd", LuaCommandBase)
RecallTaskDataCmd = class("RecallTaskDataCmd", LuaCommandBase)
RecallTaskRwdCmd = class("RecallTaskRwdCmd", LuaCommandBase)

function RecallDataCmd:ctor(  )
	self.super.ctor(self, "region.recall.open.ui")
end

function RecallDataCmd:handleReceive( dict )
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "region.recall.open.ui" then
		return false
	end
	MyPrint("RecallDataCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("RecallDataCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	RecallController.getInstance():endGetData(params)
	return true
end


function RecallRwdCmd:ctor( )
	self.super.ctor(self, "region.recall.receive")
end

function RecallRwdCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "region.recall.receive" then
		return false
	end
	MyPrint("RecallRwdCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("RecallRwdCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end
	RecallController.getInstance():endRwd(params)
	return true
end


    -- public static final String REQUEST_ID = "recall.task.ui";

    -- /**
    --  * @t|请求目标任务界面
    --  * @r|receive_mode|putBool|最后的大奖true已领取
    --  * @r|opentime|putLong|如果没有该字段说明是普通用户，非地区
    --  * @r|targetList|ISFSArray|筛选出来的任务id
    --  * @r|以下为上面数组中的字段
    --  * @r|receive|bool|是否已领取奖励true已领取
    --  * @r|day_sum|int|总天数
    --  * @r|day_now|int|当前第几天
    --  * @r|exchangeid|int|exchange表格购买礼包id
    --  * @r|reward|ISFSArray|reward数据信息
    --  * @r|num|int|数量
    --  * @r|target_num|int|目标数量
    --  * @r|state|bool|是否完成
    --  * @r|day_type|int|当前是第几天任务
    --  * @r|taskid|String|任务ID


function RecallTaskDataCmd:ctor(  )
	MyPrint("RecallTaskDataCmd:ctor")
	self.super.ctor(self, "recall.task.ui")
end

function RecallTaskDataCmd:handleReceive( dict )
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "recall.task.ui" then
		return false
	end
	MyPrint("RecallTaskDataCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("RecallTaskDataCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	RecallController.getInstance():endGetTaskData(params)
	return true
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
function RecallTaskRwdCmd:ctor( id )
	self.super.ctor(self, "recall.task.receive")
	self:putParam("id", CCString:create(tostring(id)))
end

function RecallTaskRwdCmd:handleReceive( dict )
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "recall.task.receive" then
		return false
	end
	MyPrint("RecallTaskRwdCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("RecallTaskRwdCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	RecallController.getInstance():endRwdTask(params)
	return true
end