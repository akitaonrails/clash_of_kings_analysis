local CivilizationTimeLimitedController = class("CivilizationTimeLimitedController")

local __instance = nil
function CivilizationTimeLimitedController.getInstance()
	if nil == __instance then
		__instance = CivilizationTimeLimitedController.new()
	end
	return __instance
end

function CivilizationTimeLimitedController:ctor()
end

-- 处理C++调用
function CivilizationTimeLimitedController:fireEventRef(key, dict)
	Dprint("CivilizationTimeLimitedController:fireEvenntRef key=" .. key)
	if key == "openUI" then
		CCLoadSprite:call("loadDynamicResourceByName", "TrainingTroop_face")
		local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedView").create()
		PopupViewController:addPopupInView(view)
	elseif key == "isOpen" then
		if self:isOpen() then
			dict:setObject(CCString:create("1"), "state")
		else
			dict:setObject(CCString:create("0"), "state")
		end
	else
	end
end

-- 是否开启
function CivilizationTimeLimitedController:isOpen()
	if CCCommonUtilsForLua:isFunOpenByKey("time_event_civilization_extend") then
		local obj = ActivityController:call("getActObj", "57359")
		local nowtime = tonumber(GlobalData:call("getWorldTime"))
		if obj then
			local sT = tonumber(obj:getProperty("startTime"))
			local eT = tonumber(obj:getProperty("endTime"))
			if nowtime >= sT and nowtime < eT then
				local v_lvShow = CCCommonUtilsForLua:getPropByIdGroup('activity_panel', "57359" , "lv_show")
				v_lvShow = tonumber(v_lvShow) or 0
				local v_mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
				v_mainCityLv = tonumber(v_mainCityLv) or 0
				return v_mainCityLv > 0 and v_mainCityLv >= v_lvShow
			end
		end
	end
	return false
end

-- 创建NPC
function CivilizationTimeLimitedController:createNpc()
	return Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedNpc").create()
end

-- 获取npc的坐标和缩放倍数
function CivilizationTimeLimitedController:getNpcData()
	local _x = -100
	local _y = -100

	local _raceType = CCCommonUtilsForLua:call("RACETYPE")
	local _pos = nil
	if _raceType == RACE_TYPE_LONG_YI then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600001", "npc_position_longyi")
	elseif _raceType == RACE_TYPE_WEI_JING then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600001", "npc_position_weijing")
	elseif _raceType == RACE_TYPE_DA_HE then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600001", "npc_position_dahe")
	elseif _raceType == RACE_TYPE_HUA_XIA then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600001", "npc_position_huaxia")
    elseif _raceType == RACE_TYPE_ARAB then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600001", "npc_position_arab") 
	end

	if _pos then
		local _xy = string.split(_pos, ",")
		_x = tonumber(_xy[1]) or 0
		_y = tonumber(_xy[2]) or 0
	end

	local _xmlScale = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600001", "scale")
	local _scale = tonumber(_xmlScale) or 1

	local _xmlDynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600001", "dynamicRes")
	local _dynamicRes = _xmlDynamicRes or "TrainingTroop_face"
	return {x = _x, y = _y, scale = _scale, dynamicRes = _dynamicRes}
end

-- 千分位格式化数字
function CivilizationTimeLimitedController:getFormatNum(num)
	if num == nil then
		return "0"
	end

	num = tostring(num)
	local _text = ""

	for i = string.len(num), 0, -3 do
		local _index = i - 2
		if _index > 0 then
			if _index == 1 then
				_text = string.sub(num, 1, i) .. _text
			else
				_text = "," .. string.sub(num, _index, i) .. _text
			end
		else
			_text = string.sub(num, 1, i) .. _text
		end
	end
	Dprint("CivilizationTimeLimitedController:getNumFormat", string.len(num), num, _text)
	return _text
end

-- =========================================================
-- * @t| civilizationScore.getScoreInfo|获取积分信息
-- * 返回数据:
-- * @r|singleScore|map   单日积分的奖励情况
-- *    @r|box_information|array|奖励信息
-- *       @r|has_got|int|奖励领取情况 0-表示未获得 1-表示已领取 2-表示可领取
-- *       @r|reward_id|string|奖励宝箱的id  就是fortress_event_achievement.xml的reward
-- *       @r|target_id|string|奖励配置的id 就是fortress_event_achievement.xml的id
-- *       @r|target_score|int|需要的积分
-- *    @r|total_score|int 该成就奖励类型的最大积分  进度条上的最大分数
-- *    @r|process_num|long  当前获得的积分   进度条上的进度
-- *    @r|endTime|long|该积分类型，领取奖励的截止时间点(精确到毫秒)
-- *    @r|dayNum|int 积分活动中第几天
-- * @r|allScore|map   总积分的奖励情况
-- *    @r|box_information|array|奖励信息
-- *       @r|has_got|int|奖励领取情况 0-表示未获得 1-表示已领取 2-表示可领取
-- *       @r|reward_id|string|奖励宝箱的id  就是fortress_event_achievement.xml的reward
-- *       @r|target_id|string|奖励配置的id 就是fortress_event_achievement.xml的id
-- *       @r|target_score|int|需要的积分
-- *    @r|total_score|int 该成就奖励类型的最大积分  进度条上的最大分数
-- *    @r|process_num|long  当前获得的积分   进度条上的进度
-- *    @r|endTime|long|该积分类型，领取奖励的截止时间点(精确到毫秒)
-- *  @r|isOver|int|活动是否在进行中  1,进行中;  0,非进行中
-- =========================================================
local CivilizationTimeLimitedInfo = class("CivilizationTimeLimitedInfo", LuaCommandBase)
function CivilizationTimeLimitedInfo.req()
	local ret = CivilizationTimeLimitedInfo.new()
	ret:initWithName("civilizationScore.getScoreInfo")
	ret:send()
end

function CivilizationTimeLimitedInfo:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end

	CivilizationTimeLimitedController:ackInfo(tbl)
	return true
end

-- 获取信息
function CivilizationTimeLimitedController:reqInfo()
	Dprint("CivilizationTimeLimitedController:reqInfo")
	CivilizationTimeLimitedInfo.req()
end

-- 解析信息
function CivilizationTimeLimitedController:ackInfo(data)
	dump(data, "CivilizationTimeLimitedController:ackInfo")
	self.v_info = data
	CCSafeNotificationCenter:postNotification("CivilizationTimeLimitedActiveLayer:updateUI")
end

-- 获取完整信息
function CivilizationTimeLimitedController:getInfo()
	return self.v_info
end

-- 获取宝箱数据
function CivilizationTimeLimitedController:getBoxData(serverData)
	local data = {}
	for k, v in pairs(serverData.box_information) do
		data[#data + 1] = {
			reward = v.reward_id,
			state = v.has_got,
			target = v.target_score,
			rewardIndex = v.target_id,
			curPro = tonumber(serverData.process_num),
			maxPro = tonumber(serverData.total_score)
		}
	end

	if data and #(data) > 0 then
		table.sort(
			data,
			function(a, b)
				return tonumber(a.target) < tonumber(b.target)
			end
		)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				local dayNum = tonumber(serverData.dayNum) or 0
				self:reqReward(dayNum, data[i].rewardIndex)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	return data
end
-- =========================================================
-- * @t| civilizationScore.fetchAward|领取积分成就奖励
-- * 参数:
-- * @r|dayNum|int| 活动中的第几天
-- * @r|targetId|string|奖励配置的id 对应fortress_event_achievement.xml的id
-- * 返回数据:
-- * @r|reward|array|领取的奖励道具id
-- =========================================================
local CivilizationTimeLimitedReward = class("CivilizationTimeLimitedReward", LuaCommandBase)
function CivilizationTimeLimitedReward.req(dayNum, id)
	local ret = CivilizationTimeLimitedReward.new()
	ret:initWithName("civilizationScore.fetchAward")
	ret:putParam("dayNum", CCInteger:create(tonumber(dayNum)))
	ret:putParam("targetId", CCString:create(id))
	ret:send()
end

function CivilizationTimeLimitedReward:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end

	CivilizationTimeLimitedController:ackReward(tbl)
	return true
end

-- 请求领取积分成就成就奖励
function CivilizationTimeLimitedController:reqReward(dayNum, id)
	Dprint("CivilizationTimeLimitedController:reqReward", dayNum, id)
	CivilizationTimeLimitedReward.req(dayNum, id)
end

-- 解析领取积分成就成就奖励
function CivilizationTimeLimitedController:ackReward(data)
	dump(data, "CivilizationTimeLimitedController:ackReward")
	if data.reward then
		local allRewards = {}
		for k, v in pairs(data.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
end

function CivilizationTimeLimitedController:createBubble()
	-- 头顶气泡
	local bubbleBg = CCLoadSprite:createSprite("but_03.png")
	if bubbleBg then
		bubbleBg:setPosition(cc.p(0, 60))

		local bubbleIcon = CCLoadSprite:createSprite("icon_trainingTroops.png")
		bubbleIcon:setPosition(cc.p(64, 66))
		bubbleIcon:setScale(0.8)
		bubbleBg:addChild(bubbleIcon)
		bubbleBg:setAnchorPoint(cc.p(0.5, 0))
		bubbleBg:stopAllActions()
		local _rt0 = cc.RotateTo:create(0.01, 0)
		local _rt1 = cc.RotateBy:create(0.1, 15)
		local _rt2 = cc.RotateBy:create(0.1, -30)
		local _rt3 = cc.RotateBy:create(0.1, 22)
		local _rt4 = cc.RotateBy:create(0.1, -14)
		local _rt5 = cc.RotateBy:create(0.1, 7)
		local _dt = cc.DelayTime:create(3)
		local _seq = cc.Sequence:create(_rt0, _rt1, _rt2, _rt3, _rt4, _rt5, _dt)
		bubbleBg:runAction(cc.RepeatForever:create(_seq))
	end

	return bubbleBg, bubbleBg
end

return CivilizationTimeLimitedController
