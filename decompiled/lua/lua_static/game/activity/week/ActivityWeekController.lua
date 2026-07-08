-- 【周常活动：控制类】
-- 【2018.1.22 awen】

ActivityWeekController = class("ActivityWeekController")

local _activityWeekController = _activityWeekController or nil

function ActivityWeekController.getInstance ()
	if not _activityWeekController then
		_activityWeekController = ActivityWeekController.new()
	end
	return _activityWeekController
end

function ActivityWeekController:ctor ()
	Dprint('ActivityWeekController:ctor')
	self.v_allItems = nil
	self.v_boxRewardCur = 0
	self.v_boxRewardTarget = 0

	self:getActPages()
end

function ActivityWeekController:purge()
end

-- 获取周常活动项
function ActivityWeekController:getActItems( id )
	Dprint('ActivityWeekController:getActItems ', id)

	if not self.v_allItems then
		self.v_allItems = CCCommonUtilsForLua:getGroupByKey("new_activity_sub")
	end

	local data = {}
	for k,v in pairs(self.v_allItems) do
		if v and tostring(v.activity_id)==id and v.show=='1' then
			data[#data + 1] = v
		end
	end

	function sortByOrder(a,b)
		local isRewardA = tonumber(a.isreward) or 0
		local isRewardB = tonumber(b.isreward) or 0
		if isRewardA == isRewardB then
			local processA = tonumber(a.process) or 0
			local processB = tonumber(b.process) or 0
			local targetA = tonumber(a.target) or 0
			local targetB = tonumber(b.target) or 0
			local isCompA = processA >= targetA
			local isCompB = processB >= targetB
			if isCompA == isCompB then
				return tonumber(a.order) < tonumber(b.order)
			else
				return isCompA
			end
		else
			return isRewardA < isRewardB
		end

        return tonumber(a.order) < tonumber(b.order)
    end

    table.sort( data, sortByOrder )
    self.v_boxRewardCur = 0
    for i=1,#data do
    	local process = tonumber(data[i].process) or 0
    	local target = tonumber(data[i].target) or 1
    	local isreward = tonumber(data[i].isreward) or 0
    	if process >= target and isreward > 0 then
    		self.v_boxRewardCur = self.v_boxRewardCur + 1
    	end
    end

    self.v_boxRewardTarget = #data
    return data
end

-- 接收触发器回调，更新活动进度

--杀戮之王的数据格式，比较特殊---
-- "vars" = {
--     "$new_week_30008309_max" = {
--         "$new_week_30008309_max" = "1"
--         "__next_fresh_time"      = "-1"
--         "__refresh_interval"     = "0"
--         "__refresh_type"         = "0"
--         "__var_type"             = "long"
--     }
--     "$new_week_30008309_process" = {
--         "$new_week_30008309_process" = "0"
--         "__next_fresh_time"          = "1542902400000"
--         "__refresh_interval"         = "7"
--         "__refresh_type"             = "3"
--         "__var_type"                 = "long"
--     }
--     "$new_week_30008309_reward" = {
--         "$new_week_30008309_reward" = "0"
--         "__next_fresh_time"         = "1542902400000"
--         "__refresh_interval"        = "7"
--         "__refresh_type"            = "3"
--         "__var_type"                = "long"
--     }
--     "$new_week_30008309_title" = {
--         "$new_week_30008309_title" = "1"
--         "__next_fresh_time"        = "-1"
--         "__refresh_interval"       = "0"
--         "__refresh_type"           = "0"
--         "__var_type"               = "long"
--     }
function ActivityWeekController:handlePushMessage (params)
	local params = dictToLuaTable(params)
	if not params then
		return
	end

	if self.v_allItems==nil then
		self.v_allItems = CCCommonUtilsForLua:getGroupByKey("new_activity_sub")

		local rewardArr = {}
		for k,v in pairs(self.v_allItems) do
			if v and v.show=='1' and v.show=='1' then
				if v.reward then
					table.insert(rewardArr, v.reward)
				end
			end
		end
		if #rewardArr > 0 then
	        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
	    end
	end

	for k,v in pairs(self.v_allItems) do
		local process = params.vars['$new_week_'..k..'_process']
		if process then
			self.v_allItems[k].process = process
		end
		local target = params.vars['$new_week_'..k..'_max']
		if target then
			self.v_allItems[k].target =  target
		end
		local isreward = params.vars['$new_week_'..k..'_reward']
		if isreward then
			self.v_allItems[k].isreward = isreward
		end

		if type(self.v_allItems[k].process) == "table" then --杀戮之王活动中process，max，reward变成了table
			self.v_allItems[k].next_fresh_time = process["__next_fresh_time"] 
			self.v_allItems[k].process = self.v_allItems[k].process['$new_week_'..k..'_process']
			self.v_allItems[k].isreward = self.v_allItems[k].isreward['$new_week_'..k..'_reward']
			self.v_allItems[k].target = self.v_allItems[k].target['$new_week_'..k..'_max'] 
			local title = params.vars['$new_week_'..k..'_title']
			if title and title['$new_week_'..k..'_title'] then 
				self.v_allItems[k].title = title['$new_week_'..k..'_title']
			end
		end
	end

	-- 设置积分
	for k,v in pairs(self.v_actPages) do
		for kk,vv in pairs(v) do
			Dprint('ActivityWeekController:handlePushMessage'..' $new_week_'..vv.id..'_point')
			local _score = params.vars['$new_week_'..vv.id..'_point']
			if _score then
				vv.score = _score
			end
		end
	end

	CCSafeNotificationCenter:postNotification("activity_week_refresh")
	CCSafeNotificationCenter:postNotification("LordUpView.refresh")
	CCSafeNotificationCenter:postNotification("LordUpRankView.refresh")
end

function ActivityWeekController:getState( itemId )
	Dprint('ActivityWeekController:getState',itemId)
	if self.v_allItems and self.v_allItems[itemId] then
		return self.v_allItems[itemId].process,self.v_allItems[itemId].target,self.v_allItems[itemId].isreward
	end
	return nil
end

-- 打开周常活动主界面
function ActivityWeekController:openUI( id )
	local multiPage = CCCommonUtilsForLua:call("getPropByIdGroup", 'activity_panel', tostring(id), "multi_page")
	Dprint('ActivityWeekController:openUI',id, multiPage)
	multiPage = tonumber(multiPage) or 0
	local view = nil
	if multiPage>0 then		--大于0为多页活动
		view = Drequire("game.activity.week.LordUpView").create(tostring(id))
	else	--不配或为0，则是周常活动
		view = Drequire("game.activity.week.ActivityWeekView").create(tostring(id))
	end

	PopupViewController:addPopupInView(view)
end


function ActivityWeekController:getActPages(  )
	self.v_actPages = {}

	local xmlDataSub = CCCommonUtilsForLua:getGroupByKey("new_activity_sub")
	-- 加载数据
	local xmlDataPage = CCCommonUtilsForLua:getGroupByKey('new_activity_page')
	if xmlDataPage then
		for k,v in pairs(xmlDataPage) do
			if self.v_actPages[v.activity_id]==nil then
				self.v_actPages[v.activity_id] = {}
			end
			local children = {}
			local childrenIds = string.split(v.child,';')
			if childrenIds then
				for i,v in ipairs(childrenIds) do
					table.insert(children, xmlDataSub[v])
				end
				table.sort(children, function ( a,b )
					local orderA = tonumber(a.order) or 0
					local orderB = tonumber(b.order) or 0
					return orderA<orderB
				end)
			end

			table.insert(self.v_actPages[v.activity_id], {id=v.id, name=v.name, desc=v.desc, order=v.order, score=0,children=children,rank_key=v.rank_key, rank_reward=string.split(v.rank_reward,'|')})
		end
	end
	-- 排序
	for k,v in pairs(self.v_actPages) do
		table.sort(v, function ( a,b )
			local orderA = tonumber(a.order) or 0
			local orderB = tonumber(b.order) or 0
			return orderA<orderB
		end)
	end
end

function ActivityWeekController:getCurPage( actId )
	if self.v_actPages then
		return self.v_actPages[actId]
	end
	return nil
end

function ActivityWeekController:getActRank( rankKey )
	Dprint('ActivityWeekController:getActRank', rankKey)
	if self.v_actRank then
		return self.v_actRank[rankKey]
	end
	return nil
end

function ActivityWeekController:reqRank( actId )
	Dprint('ActivityWeekController:reqRank',actId)
	self.v_reqRankActId = tostring(actId)
	Drequire("game.activity.week.ActivityWeekCmd")("cmdActivityRank", actId):send()
end

function ActivityWeekController:ackRank( dict )
	local data = dictToLuaTable(dict)

--     "long_new_week_30008215_process" = {
--         1 = {
--             "allianceName"      = "Ttttttttttt"
--             "allianceShortName" = "Tt4"
--             "name"              = "Bruce1"
--             "pic"               = "g044"
--             "uid"               = "1442011576000001"
--             "value"             = "4"
--         }

	self.v_actRank = {}
	for i,v in ipairs(data.rankInfo) do
		self.v_actRank[v.key] = v.rankMap
	end
	-- dump(self.v_actRank, 'ActivityRankCmd:handleReceive v_actRank')

	-- 获取自己的uid
	local _uid = tostring(GlobalData:call("getPlayerInfo"):getProperty("uid"))
	Dprint('ActivityRankCmd:handleReceive uid',_uid,self.v_reqRankActId)
	for i,v in pairs(self.v_actPages[self.v_reqRankActId]) do
		local _rankKey = v.rank_key
		for ii,vv in ipairs(self.v_actRank[_rankKey]) do
			if _uid==tostring(vv.uid) then
				v.rank = ii
				break
			end
		end
	end
	-- dump(self.v_actPages, 'ActivityRankCmd:handleReceive v_actPages')
	CCSafeNotificationCenter:postNotification("LordUpRankView.refresh")
end

return ActivityWeekController