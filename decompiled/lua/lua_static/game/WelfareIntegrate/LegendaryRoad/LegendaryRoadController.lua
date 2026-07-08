local LegendaryRoadController = class("LegendaryRoadController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil


-- 新的迁移 复制 FestivalActivitiesMonsterController 如舍弃之前可完全删除 
-------------------------------- cmd begin --------------------------------

local LegendaryRoadReward = class("LegendaryRoadReward", LuaCommandBase)
function LegendaryRoadReward.create(activityId, rwdIndex)
	local ret = LegendaryRoadReward.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("targetId", CCString:create(rwdIndex))
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function LegendaryRoadReward:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	LegendaryRoadController.getInstance():parseReward(tbl, params)
end

-------------------------------- cmd end --------------------------------

local LegendaryRoadControllerInstance = LegendaryRoadControllerInstance or nil
function LegendaryRoadController.getInstance()
	if LegendaryRoadControllerInstance == nil then
		LegendaryRoadControllerInstance = LegendaryRoadController.new()
	end
	return LegendaryRoadControllerInstance
end

function LegendaryRoadController:ctor()
	self.m_data = {}
	self.activityId = "57513"
end

function LegendaryRoadController:reqData(activityId)
    local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")

	-- Dprint("activityId = ",activityId)
	 festivalCmdHelper:reqData(tostring(activityId),self)
	--local cmd = LegendaryRoadReward.create(tostring(activityId))
	--cmd:send()
end

---领取宝箱奖励
function LegendaryRoadController:reqReward(activityId, rwdIndex)
	local cmd = LegendaryRoadReward.create(tostring(activityId), rwdIndex)
	cmd:send()
end

function LegendaryRoadController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function LegendaryRoadController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data then
		for _, v in pairs(data) do
			if type(v) == "table" and v.state == "2" then
				redDotNum = redDotNum + 1
			end
		end
	end
	return redDotNum
end

function LegendaryRoadController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	-- has_got "0" 表示未获得,"1" 表示已领取, "2" 表示可领取
	local maxPro = tonumber(tbl.total_score)
	local curPro = tonumber(tbl.process_num)
	local data = {}
	--当前击杀boss次数
	local killNum = tonumber(tbl.killNum) or 0
	--领奖要求次数
	local targetKillNum = tonumber(tbl.targetKillNum) or 0
	local para4 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  activityId,"para4")
	local cantRwdTips =  getLang( para4 ~= "" and para4 or "681567",targetKillNum)	



	tbl.box_information = tbl.box_information or {}
	for k, v in pairs(tbl.box_information) do
		data[#data+1] = {reward=v.reward_id, state=v.has_got, target=v.target_score, rewardIndex=v.target_id, curPro=curPro, maxPro=maxPro,canReward=killNum >= targetKillNum and "1" or "0",cantRewardTips=cantRwdTips}
	end

	local function sortfunc(a,b)
		return tonumber(a.target) < tonumber(b.target) 
	end

	if data and #(data) > 0 then
		table.sort(data, sortfunc)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				self:reqReward(activityId, data[i].rewardIndex)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	data.allianceBossRwdId = tbl.allianceBossRwdId
	local rwd = GlobalData:call("getCachedRewardData", data.allianceBossRwdId)
	if not rwd then 
        GlobalData:call("checkAndRequestRewardData", data.allianceBossRwdId)
	end
	data.tblAllianceBossRwds = rwd and arrayToLuaTable(rwd) or nil
	data.killNum = killNum
	data.curPro = curPro
	data.maxPro = maxPro
	self.m_data[activityId] = data

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function LegendaryRoadController:parseReward(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	if tbl.reward then
		local allRewards = {}
		for k, v in pairs(tbl.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end

	self:reqData(activityId)
end
function LegendaryRoadController:reqUIData(actId)
	local festivalCtr = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	if festivalCtr:isActivityOpenById(actId) then
		self:reqData(actId)
	end
end


--日常奖励入口需要实现方法
function LegendaryRoadController:getViewKey()
    -- 活动的key
    return "LegendaryRoadController"
end


function LegendaryRoadController:isCrossServerNow( )
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross ~= -1 then
        return true
    end
    return false
end


function LegendaryRoadController:checkOpen()
	
	if self:isCrossServerNow() then
		return false
	end

	local open = ActivityController.getInstance():isOpenWelfareById(self.activityId, 'activity_dart_car')
	if open then
		if not self.m_getData then
			self.m_getData = true
			self:reqData(self.activityId)
		end
	end
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function LegendaryRoadController:getTipsCount()
    -- if self.todayLeftCount > 0 and self.leftGiftCount > 0 and self.codeTime <= 0 then
	-- 	return 1
	-- end
    return 0
end

-- 必须实现的函数，创建对应页面
function LegendaryRoadController:createView(viewSize)

	dump(viewSize,"viewSize")
    local view = Drequire("game.WelfareIntegrate.LegendaryRoad.LegendaryRoadNode"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数
function LegendaryRoadController:getObjName()
    local festival_info =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "festival_info"),"|")
    if #festival_info>=3 then
        return getLang(festival_info[3])
    else
        return ''
    end
end

-- 必须实现的函数

--<ItemSpec id="57513" type="6" opentype="3" festival_info="56|activity_dart_car|681706|101465" desc="681708" help="681708" Advertise_pic="57513_ad1" show="0" hide_in_tower="1" kingdom_event="0" para1="681707" para2="57473" para3="681710;681711;activity_process_rule_desc;57513" para4="681709"  para5="LegendaryRoad_bg.png" picture="LegendaryRoad_Icon.png" DynamicResource="LegendaryRoad_face" entrance="1"/>


function LegendaryRoadController:getObjIcon()

	local resourceName  =   CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId,"para5")

	Dprint("resourceName = ",resourceName)
	local dynamicResource  =(resourceName  and resourceName ~= "")  and resourceName.."_face"  or "LegendaryRoad_face"
	
    CCLoadSprite:call("loadDynamicResourceByName", dynamicResource)
	 --pic =   CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "picture")

	 local pic  = (resourceName  and resourceName ~= "") and resourceName.."_Icon.png" or "LegendaryRoad_Icon.png"

	Dprint("pic = ",pic)
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end

return LegendaryRoadController