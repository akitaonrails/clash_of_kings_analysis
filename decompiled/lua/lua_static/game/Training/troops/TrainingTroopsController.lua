--[[
	军团降临限时活动控制类
	2019.1.10	Awen
]]

-- =========================================================
TrainingTroopsController = class("TrainingTroopsController")

local __instance = nil
function TrainingTroopsController.getInstance(  )
	if nil == __instance then
		__instance = TrainingTroopsController.new()
	end
	return __instance	
end

function TrainingTroopsController:ctor(  )
end

-- 处理C++调用
function TrainingTroopsController:fireEventRef( key, dict )
	Dprint('TrainingTroopsController:fireEvenntRef key='..key)
	if key == "openUI" then
		CCLoadSprite:call("loadDynamicResourceByName", "TrainingTroop_face")
		local view = Drequire('game.Training.troops.TrainingTroopsView').create()
		PopupViewController:addPopupInView(view)
	elseif key == "isOpen" then
		if self:isOpen() then
			dict:setObject(CCString:create('1'), "state")
		else
			dict:setObject(CCString:create('0'), "state")
		end
	else

	end
end

-- 是否开启
function TrainingTroopsController:isOpen( )
	if CCCommonUtilsForLua:isFunOpenByKey("time_event_training_troops") then
		local _actId = '57340'
		local obj = ActivityController:call("getActObj", _actId)
		local nowtime = tonumber(GlobalData:call("getWorldTime"))
		if obj then
			local sT = tonumber(obj:getProperty("startTime"))
			local eT = tonumber(obj:getProperty("endTime"))
			if nowtime >= sT  and nowtime < eT then
				local v_lvShow = CCCommonUtilsForLua:getPropByIdGroup('activity_panel', _actId , "lv_show")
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
function TrainingTroopsController:createNpc( )
	return Drequire("game.Training.troops.TrainingTroopsNpc").create()
end

-- 获取npc的坐标和缩放倍数
function TrainingTroopsController:getNpcData( )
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
	return {x=_x, y=_y, scale=_scale, dynamicRes=_dynamicRes}
end

-- 千分位格式化数字
function TrainingTroopsController:getFormatNum( num )
	if num == nil then
		return '0'
	end

	num = tostring(num)
	local _text = ''

	for i=string.len( num ),0,-3 do
		local _index = i - 2
		if _index > 0 then
			-- Dprint("TrainingTroopsRankView:getNumFormat i=", _index, i, string.sub( num, _index, i ))
			if _index == 1 then
				_text = string.sub( num, 1, i ) .. _text
			else				
				_text = ',' .. string.sub( num, _index, i ) .. _text
			end
		else
			-- Dprint("TrainingTroopsRankView:getNumFormat i=", 0, i, string.sub( num, 0, i ))
			_text = string.sub( num, 1, i ) .. _text
		end
	end
	Dprint("TrainingTroopsRankView:getNumFormat", string.len( num ), num, _text)
	return _text
end

-- =========================================================
--[[ * @t| userTrainArmyRank.getTrainArmyInfo|获取积分信息
     * 返回数据:
     * @r|myLocalRankNum|string|我的本服排名
     * @r|myGlobalRankNum|string|我的全服排名
     * @r|maxLocalRank|int|本服榜，最大上榜人数
	 * @r|maxGlobalRank|int|全服榜，最大上榜人数
	 * @r|isOver|int|活动是否在进行中  1,进行中;  0,非进行中
     * @r|singleArmyScore|map   单兵种的积分和奖励情况
     *    @r|box_information|array|奖励信息
     *       @r|has_got|int|奖励领取情况 0-表示未获得 1-表示已领取 2-表示可领取
     *       @r|reward_id|string|奖励宝箱的id  就是training_troops_achievement.xml的reward
     *       @r|target_id|string|奖励配置的id 就是training_troops_achievement.xml的id
     *       @r|target_score|int|需要的积分
     *    @r|total_score|int 该成就奖励类型的最大积分  进度条上的最大分数
     *    @r|process_num|int  当前获得的积分   进度条上的进度
     *    @r|endTime|long|该积分类型，领取奖励的截止时间点(精确到毫秒)
     *    @r|achieveType|int 积分类型  0,全兵种;1,步兵；2，骑兵；3，弓兵；4，车兵    对应training_troops_achievement.xml的type
     * @r|allArmyScore|map   全兵种的积分和奖励情况
     *    @r|box_information|array|奖励信息
     *       @r|has_got|int|奖励领取情况 0-表示未获得 1-表示已领取 2-表示可领取
     *       @r|reward_id|string|奖励宝箱的id  就是training_troops_achievement.xml的reward
     *       @r|target_id|string|奖励配置的id 就是training_troops_achievement.xml的id
     *       @r|target_score|int|需要的积分
     *    @r|total_score|int 该成就奖励类型的最大积分  进度条上的最大分数
     *    @r|process_num|int  当前获得的积分   进度条上的进度
     *    @r|endTime|long|该积分类型，领取奖励的截止时间点(精确到毫秒)
     *  @r|achieveType1|int|步兵积分
     *  @r|achieveType2|int|骑兵积分
     *  @r|achieveType3|int|弓兵积分
     *  @r|achieveType4|int|车兵积分	
 ]]
local TrainingTroopsInfo = class("TrainingTroopsInfo", LuaCommandBase)
function TrainingTroopsInfo.req()
    local ret = TrainingTroopsInfo.new()
    ret:initWithName("userTrainArmyRank.getTrainArmyInfo")
    ret:send()
end

function TrainingTroopsInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    TrainingTroopsController:ackInfo( tbl )
    return true
end

-- 获取信息
function TrainingTroopsController:reqInfo(  )
    Dprint("TrainingTroopsController:reqInfo")
	TrainingTroopsInfo.req()
end

-- 解析信息
function TrainingTroopsController:ackInfo( data )
	dump(data, "TrainingTroopsController:ackInfo")
	self.v_info = data
    CCSafeNotificationCenter:postNotification("TrainingTroopsActiveLayer:updateUI")
end

-- 获取完整信息
function TrainingTroopsController:getInfo(  )
	return self.v_info
end

-- 获取宝箱数据
function TrainingTroopsController:getBoxData( serverData )
	local data = {}
	for k, v in pairs(serverData.box_information) do
		data[#data+1] = {
			reward=v.reward_id, 
			state=v.has_got, 
			target=v.target_score, 
			rewardIndex=v.target_id, 
			curPro=tonumber(serverData.process_num), 
			maxPro=tonumber(serverData.total_score)
		}
	end

	if data and #(data) > 0 then
		table.sort(data, function (a,b)
			return tonumber(a.target) < tonumber(b.target) 
		end)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				local _type = tonumber(serverData.achieveType) or 0
				self:reqReward(_type, data[i].rewardIndex)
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
--[[ * @t| userTrainArmyRank.fetchArmyAward|领取积分成就成就奖励
     * 参数:
     * @r|achieveType|string|积分类型 对应training_troops_achievement.xml的type 0,全兵种;1,步兵；2，骑兵；3，弓兵；4，车兵
     * @r|targetId|string|奖励配置的id 对应training_troops_achievement.xml的id
     * 返回数据:
     * @r|reward|array|领取的奖励道具id
]]
local TrainingTroopsReward = class("TrainingTroopsReward", LuaCommandBase)
function TrainingTroopsReward.req(type, id)
    local ret = TrainingTroopsReward.new()
	ret:initWithName("userTrainArmyRank.fetchArmyAward")
    ret:putParam("achieveType", CCString:create(type))
    ret:putParam("targetId", CCString:create(id))
    ret:send()
end

function TrainingTroopsReward:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    TrainingTroopsController:ackReward( tbl )
    return true
end

-- 请求领取积分成就成就奖励
function TrainingTroopsController:reqReward( type, id )
    Dprint("TrainingTroopsController:reqReward", type, id)
	TrainingTroopsReward.req(type, id)
end

-- 解析领取积分成就成就奖励
function TrainingTroopsController:ackReward( data )
	dump(data, "TrainingTroopsController:ackReward")
	if data.reward then
		local allRewards = {}
		for k, v in pairs(data.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
end
-- =========================================================
--[[ * @t| userTrainArmyRank.getRanking|获取排行
     * 参数:
     * @r|rankType|int| 1,本国排行；2，全服排行
     * @r|pageNo|int| 分页的页号  从0开始, 0,1,2,3,4,5,6......
     * 返回数据:
     * @r|rank|array|排行数据
     *    rank的数据结构:
     *    val|long|  排行榜排序字段
     *    rank|int|排名
     *    serverId|int| 服务器id
     *    uid|string| 玩家id
     *    power|long| 积分
     *    name|string|玩家名
     *    pic|string|玩家头像
     *    picfraId|String| 头像框id
     *    picVer|int| 头像
     *    allianceName|string| 联盟名
     *    allianceShortName|string 联盟简称
     * @r|endTime|long|发奖时间戳(精确到毫秒)
     * @r|myRank|sfsObject|我的排名数据
     *    val|long| 排行榜排序字段
     *    rank|int|排名
     *    serverId|int| 服务器id
     *    uid|string| 玩家id
     *    power|long| 积分
     *    name|string|玩家名
     *    pic|string|玩家头像
     *    picfraId|String| 头像框id
     *    picVer|int| 头像
     *    allianceName|string| 联盟名
     *    allianceShortName|string 联盟简称 
]]
local TrainingTroopsRank = class("TrainingTroopsRank", LuaCommandBase)
function TrainingTroopsRank.req(type, page)
	GameController:call("getInstance"):call("showWaitInterface")
    local ret = TrainingTroopsRank.new()
	ret:initWithName("userTrainArmyRank.getRanking")
    ret:putParam("rankType", CCInteger:create(atoi(type)))
    ret:putParam("pageNo", CCInteger:create(atoi(page)))
    ret:send()
end

function TrainingTroopsRank:handleReceive(dict)
	GameController:call("getInstance"):call("removeWaitInterface")
	local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
		CCSafeNotificationCenter:call("postNotification", "TrainingTroopsRankView:rankDataFail", dict:objectForKey("params"))
		return tbl
    end

	CCSafeNotificationCenter:call("postNotification", "TrainingTroopsRankView:rankDataSuccess", dict:objectForKey("params"))
    return true
end
-- 请求领取积分成就成就奖励
function TrainingTroopsController:reqRank( type, page )
    Dprint("TrainingTroopsController:reqRank", type, page)
	TrainingTroopsRank.req(type, page)
end

function TrainingTroopsController:createBubble()
	-- 头顶气泡
	local bubbleBg = CCLoadSprite:createSprite("but_03.png")
	if bubbleBg then
		bubbleBg:setPosition(cc.p(0, 90))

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

return TrainingTroopsController