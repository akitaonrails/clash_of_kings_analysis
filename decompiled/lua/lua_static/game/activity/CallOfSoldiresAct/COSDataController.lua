--众志成城（士兵消耗活动）活动数据控制类
local COSDataController = class("COSDataController")
local _COSDataController = _COSDataController or nil


--------------------------Command BEGIN---------------------------
--[[     
    dragLeader|Object|巨龙领袖
    name|String|名字
    pic|String
    picfraId|String|头像框
    picVer|int|
    abbr|String|联盟简称
    isOver改成isIn
 ]]
 --打开界面请求信息 consumeSoldier.getScoreInfo
local COSKingScoreInfoCmd = class("COSKingScoreInfoCmd",LuaCommandBase)
function COSKingScoreInfoCmd:create()
    local cmd = COSKingScoreInfoCmd.new()
    cmd:initWithName("consumeSoldier.getScoreInfo")
    return cmd
end
function COSKingScoreInfoCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    COSDataController.getInstance():ackInfo(tbl)
    return true
end

-- =========================================================
-- * @t|consumeSoldier.fetchAward|领取积分成就奖励
-- * 参数:
-- * @r|dayNum|int| 活动中的第几天
-- * @r|targetId|string|奖励配置的id 对应fortress_event_achievement.xml的id
-- * 返回数据:
-- * @r|reward|array|领取的奖励道具id
-- =========================================================
local COSTimeLimitedReward = class("COSTimeLimitedReward", LuaCommandBase)
function COSTimeLimitedReward.req(dayNum, id)
	local ret = COSTimeLimitedReward.new()
	ret:initWithName("consumeSoldier.fetchAward")
	ret:putParam("dayNum", CCInteger:create(tonumber(dayNum)))
	ret:putParam("targetId", CCString:create(id))
	ret:send()
end

function COSTimeLimitedReward:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	COSDataController.getInstance():ackReward(tbl)
	return true
end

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
 local RankActInfoCMD = class("RankActInfoCMD", LuaCommandBase)
 function RankActInfoCMD.req()
    local ret = RankActInfoCMD.new()
    --TODO hxq fixme!!!
    ret:initWithName("")
    --  ret:send()
 end
 
 function RankActInfoCMD:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    COSDataController:ackInfo( tbl )
    return true
 end

--活动结束后有效时间内启用新版国王的援助
local COSKIngRewadCommand = class("COSKIngRewadCommand",LuaCommandBase)
function COSKIngRewadCommand:create()
    local cmd = COSKIngRewadCommand.new()
    cmd:initWithName("compensate.detail")
    return cmd
end
function COSKIngRewadCommand:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- CCSafeNotificationCenter:postNotification("compensate.detail",params)
    COSDataController.getInstance():ackKingRwdData(params)
    return true
end

--领取国王的奖励
local COSKIngGetRwdCommand = class("COSKIngGetRwdCommand",LuaCommandBase)
function COSKIngGetRwdCommand:create(uuid)
    local cmd = COSKIngGetRwdCommand.new()
    cmd:initWithName("compensate.claim")
    cmd:putParam("uuid",CCString:create(uuid))
    return cmd
end
function COSKIngGetRwdCommand:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if tbl.compensateCount then
        local t = GlobalData:call("shared")
        t:setProperty("KingCompensateCount", tonumber(tbl.compensateCount))
    end
    -- dump(tbl,"hxq COSKIngGetRwdCommand:handleReceive tbl is ")

    local function updateResByType(type,value)        
        local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
        local add_value = value - resourceInfo:getProperty(type)
        resourceInfo:setProperty(type,value)
        return add_value
    end

    local resMatchTbl = {
        wood_bind = "lWood_bind",
        food_bind = "lFood_bind",
        iron_bind = "lIron_bind",
        stone_bind = "lStone_bind",        
    }

    if tbl.reward then
        local reward = tbl.reward
        --同步资源
        if reward.goods then
            for k,v in pairs(reward.goods) do
                local itemId = v.itemId
                local count = v.count
                local uuid = v.uuid
                ToolController:call("addTool", tonumber(itemId), tonumber(count),uuid)                
            end        
        end

        local updateRes = false
        local retArr = CCArray:create()        
        for k,v in pairs(reward) do
            local type = resMatchTbl[k] or ""
            if type ~= "" then
                local goods_type = string.split(k,"_")[1] or ""
                local value = tonumber(v) or 0
                local add_value = updateResByType(type,value)
                if goods_type ~= "" and add_value > 0 then
                    updateRes = true
                    retArr:addObject(CCString:create(goods_type))
                    retArr:addObject(CCInteger:create(add_value))
                end
            end
        end
        if updateRes then
            CCSafeNotificationCenter:postNotification(MSG_CITY_RESOURCES_UPDATE)
        end
        GCMRewardController:call("flyReward", retArr)                      
    end
    --下一次领奖信息同步
    if tbl.nextReward then        
        CCSafeNotificationCenter:postNotification("compensate.detail",params:objectForKey("nextReward"))
    else        
        CCSafeNotificationCenter:postNotification("compensate.detail")            
    end
    CCSafeNotificationCenter:postNotification("compensate.claim")
    CCSafeNotificationCenter:postNotification("push.battle.compensate")
    CCSafeNotificationCenter:postNotification("msg.COSKingRewardView.closeView")
    return true
end

--捐兵协议
local COSSendDonateSoldirCmd = class("COSSendDonateSoldirCmd",LuaCommandBase)
function COSSendDonateSoldirCmd.req(armyList)
    local ret = COSSendDonateSoldirCmd.new()
    ret:initWithName("consumeSoldier.march")
    ret:putParam("army",CCString:create(armyList))
    ret:send()
end

function COSSendDonateSoldirCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    local armyInfo = tbl.armyInfo or {}
	-- dump(armyInfo,"hxq armyInfo is ")
	if #armyInfo > 0 then
		local _armylist = GlobalData:call("shared"):getProperty("armyList") 
		for k,v in pairs(armyInfo) do
			local _armyInfo = _armylist[v.armyId]
			if _armyInfo then
				_armyInfo:setProperty("free", tonumber(v.num))
			end
		end
    end
    return true
end


--获取玩家兵列表
--consumeSoldier.userSoliderList
local COSDonateSoldireInfoCmd = class("COSDonateSoldireInfoCmd",LuaCommandBase)
function COSDonateSoldireInfoCmd.req()
    local ret = COSDonateSoldireInfoCmd.new()
    ret:initWithName("consumeSoldier.userSoliderList")
    ret:send()
end

function COSDonateSoldireInfoCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    COSDataController.getInstance():ackSoldireInfo(params)
    return true
end

--consumeSoldier.inKingSeat 进入王座视野
--consumeSoldier.outKingSeat 离开王座视野
local COSViewInThroneCmd = class("COSViewInThroneCmd",LuaCommandBase)
function COSViewInThroneCmd.req(type)
    local ret = COSViewInThroneCmd.new()
    if type == 1 then
        ret:initWithName("consumeSoldier.inKingSeat")
    elseif type == 0 then
        ret:initWithName("consumeSoldier.outKingSeat")
    end
    ret.type = type
    ret:send()
end
function COSViewInThroneCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end    
    if self.type == 1 and tbl.s then        
        COSDataController.getInstance().serverScoreNum = tonumber(tbl.s) or 0
    end
    return true
end

--consumeSoldier.getRank 获取玩家排行
local COSGetPlayerRankCmd = class("COSGetPlayerRankCmd", LuaCommandBase)
function COSGetPlayerRankCmd.req(type, page)
	GameController:call("getInstance"):call("showWaitInterface")
    local ret = COSGetPlayerRankCmd.new()
	ret:initWithName("consumeSoldier.getRank")
    ret:putParam("rankType", CCInteger:create(type))--rankType|int| 1,本国排行；2，全服排行
    ret:putParam("pageNo", CCInteger:create(page))--pageNo|int| 分页的页号  从0开始, 0,1,2,3,4,5,6.....
    ret:send()
end

function COSGetPlayerRankCmd:handleReceive(dict)
	GameController:call("getInstance"):call("removeWaitInterface")
	local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
		COSDataController.getInstance():ackPlayerRankData(dict:objectForKey("params"))
		return tbl
    end
    COSDataController.getInstance():ackPlayerRankData(dict:objectForKey("params"))
    COSDataController.getInstance():setTopOneLoardInfo(dict:objectForKey("params"))
    return true
end

--consumeSoldier.kingdomRank 获取服务器排行
local COSGetServerRankCmd = class("COSGetServerRankCmd", LuaCommandBase)
function COSGetServerRankCmd.req(page)
	GameController:call("getInstance"):call("showWaitInterface")
    local ret = COSGetServerRankCmd.new()
	ret:initWithName("consumeSoldier.kingdomRank")
    ret:putParam("pageNo", CCInteger:create(page))--pageNo|int| 分页的页号  从0开始, 0,1,2,3,4,5,6.....
    ret:send()
end

function COSGetServerRankCmd:handleReceive(dict)
	GameController:call("getInstance"):call("removeWaitInterface")
	local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
		CCSafeNotificationCenter:call("postNotification", "RankActCountryRankListCell.rankDataFail", dict:objectForKey("params"))
		return tbl
    end
    COSDataController.getInstance():setTopOneLoardInfo(dict:objectForKey("params"))
	COSDataController.getInstance():ackServerRankData(dict:objectForKey("params"))
    return true
end

local COSFinishMarchQueueCmd = class("COSFinishMarchQueueCmd",LuaCommandBase)
function COSFinishMarchQueueCmd.req(uuid)
    local ret = COSGetServerRankCmd.new()
	ret:initWithName("consumeSoldier.marchArrive")
    ret:putParam("marchUuid", CCString:create(uuid))
    ret:send()
end
function COSFinishMarchQueueCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    local armyInfo = tbl.armyInfo or {}
	if #armyInfo > 0 then
		local _armylist = GlobalData:call("shared"):getProperty("armyList") 
		for k,v in pairs(armyInfo) do
			local _armyInfo = _armylist[v.armyId]
			if _armyInfo then
				_armyInfo:setProperty("free", tonumber(v.march))
			end
		end
    end
    return true
end

--召回士兵
local COSCallBackSoldierCmd = class("COSCallBackSoldierCmd",LuaCommandBase)
function COSCallBackSoldierCmd.req()
    local ret = COSCallBackSoldierCmd.new()
	ret:initWithName("consumeSoldier.callBack")
    ret:send()
end
function COSCallBackSoldierCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        CCSafeNotificationCenter:postNotification("msg.COSDonateSoldier.close")
        return tbl
    end

	local armyInfo = tbl.addArmy or {}
	-- armyId|string|兵种id
	-- armyNum|int|兵种数量
    -- dump(armyInfo,"hxq armyInfo is ")
    local totalArmy = 0
	if #armyInfo > 0 then
		local _armylist = GlobalData:call("shared"):getProperty("armyList") 
		for k,v in pairs(armyInfo) do
			local _armyInfo = _armylist[v.armyId]
            if _armyInfo then
                local currentNum = _armyInfo:getProperty("free") or 0
				_armyInfo:setProperty("free", tonumber(v.armyNum)+currentNum)
            end
            totalArmy = totalArmy + tonumber(v.armyNum)
		end
    end
    CCSafeNotificationCenter:postNotification("msg.COSDonateSoldier.callback",CCString:create(tostring(totalArmy)))
    return true
end
--------------------Command END----------------------------

function COSDataController:ctor ()
    self.startTime = 0
    self.endTime = 0
    self.delayShowTime = 0
    self.pushLimit = 0 --不在推送范围内
    self.myLocalRankNum = 0 --我的本服排名
    self.myGlobalRankNum = 0  --我的全服排名
    self.maxLocalRank = 0 --本服榜，最大上榜人数
    self.maxGlobalRank= 0 --全服榜，最大上榜人数
    self.isOver = 0 --活动是否在进行中  1,进行中;  0,非进行中
    self.LeaderInfo = {} --本服排行第一头像信息
    self.TopOneLeader = {} --全服排行第一头像信息
    self.myScoreNum = 0 --我的活动总积分
    self.serverScoreNum = 0 --本服活动积分
    self.isInThroneView = false

    self.RankActDataController = require("game.CommonPopup.RankActComponent.RankActDataController").getInstance()
    self.RankActDataController.actId = "57370"
    self:initInfo()
    self.NpcPosition = nil

    -- XEvtTimer:off("CityNpcClicked")
    -- XEvtTimer:on("CityNpcClicked", function(actId)
    --     if tonumber(actId) == tonumber(self.RankActDataController.actId ) then
    --         self:fireEventRef("openUIInCity")
    --     end
    -- end)
end

function COSDataController.getInstance ()
	if not _COSDataController then
		_COSDataController = COSDataController.new()
	end
	return _COSDataController
end

function COSDataController:initConfigData(dict, dataConfig)
    if dataConfig then
        local data = dataConfig:objectForKey('consume_soldier_defend_setting')            
        if data then                
            self.startTime = tonumber(data:valueForKey("k1"):getCString())
            self.endTime = tonumber(data:valueForKey("k2"):getCString())
            self.delayShowTime = tonumber(data:valueForKey("k3"):getCString())
        end
    end

    local leaderInfo = dict:objectForKey("dragLeader")
    if leaderInfo then
        leaderInfo = tolua.cast(leaderInfo,"CCDictionary")        
        if leaderInfo then
            local data = dictToLuaTable(leaderInfo)                     
            self.LeaderInfo.name = data.name or ""
            self.LeaderInfo.abbr = data.abbr or ""
            self.LeaderInfo.pic = data.pic or ""
            self.LeaderInfo.picVer = data.picVer or ""
            self.LeaderInfo.picfraId = data.picfraId or ""
            self.LeaderInfo.uid = data.uid or ""            
            CCSafeNotificationCenter:call("postNotification", "msg.COSRankActNpc.refresh")
        end
    end
end

--处理后端推送
--士兵数量，积分变化
function COSDataController:getPushData(dict)    
    local data = dictToLuaTable(dict)
    --通知地图表现  msg.COSDataChange.refreshView
    CCSafeNotificationCenter:call("postNotification", "msg.COSDataChange.refreshView", dict)
end

function COSDataController:fireEventRef(key, dict)
	Dprint("COSDataController:fireEvenntRef key=" .. key)
	if key == "openUIInCity" then		
		local view = Drequire("game.activity.CallOfSoldiresAct.COSMainView"):create(0)
        PopupViewController:addPopupInView(view)
    elseif key == "openUIInWorld" then
        local view = Drequire("game.activity.CallOfSoldiresAct.COSMainView"):create(1)
        PopupViewController:addPopupInView(view)
	elseif key == "isOpen" then
		if self:isOpen() then
			dict:setObject(CCString:create("1"), "state")
		else
			dict:setObject(CCString:create("0"), "state")
        end	
    elseif key == "march" then
        local view = Drequire("game.activity.CallOfSoldiresAct.COSDonateSoldireTipsView"):create()
        PopupViewController:addPopupView(view)
	end
end

function COSDataController:isOpen(isDelay)    
    if CCCommonUtilsForLua:isFunOpenByKey("consume_soldier_defend") then
		local _actId = '57370'
		local obj = ActivityController:call("getActObj", _actId)
		local nowtime = getTimeStamp()*1000
        if obj then
            if isDelay then
                if nowtime >= self.startTime and nowtime < self.endTime + self.delayShowTime*3600*1000 then
                    return true 
                end
            else
                if nowtime >= self.startTime and nowtime < self.endTime then
                    return true 
                end
            end
		end
	end
	return false
end

-- 创建NPC
function COSDataController:createNpc()    
	return Drequire("game.activity.CallOfSoldiresAct.COSRankActNpc").create(self.RankActDataController.actId)
end

-- 获取npc的坐标和缩放倍数
function COSDataController:getNpcData()
	local _x = -100
	local _y = -100

	local _raceType = CCCommonUtilsForLua:call("RACETYPE")
	local _pos = nil
	if _raceType == RACE_TYPE_LONG_YI then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600003", "npc_position_longyi")
	elseif _raceType == RACE_TYPE_WEI_JING then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600003", "npc_position_weijing")
	elseif _raceType == RACE_TYPE_DA_HE then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600003", "npc_position_dahe")
	elseif _raceType == RACE_TYPE_HUA_XIA then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600003", "npc_position_huaxia")
    elseif _raceType == RACE_TYPE_ARAB then
		_pos = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600003", "npc_position_arab") 
	end

	if _pos then
		local _xy = string.split(_pos, ",")
		_x = tonumber(_xy[1]) or 0
		_y = tonumber(_xy[2]) or 0
    end
    self.NpcPosition = ccp(_x,_y)

	local _xmlScale = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600003", "scale")
	local _scale = tonumber(_xmlScale) or 1

	local _xmlDynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup", "time_event_npc", "20600003", "dynamicRes")
	local _dynamicRes = _xmlDynamicRes or "COSAct_face"
	return {x = _x, y = _y, scale = _scale, dynamicRes = _dynamicRes}
end

--向服务器请求信息
function COSDataController:reqData()

end
-- 解析信息
function COSDataController:ackInfo(data)	
	self.v_info = data    
    self:processData()
end

-- 获取完整信息
function COSDataController:getInfo()
	return self.v_info
end

--数据整理，传递给RankActDataController
function COSDataController:processData()  
    self.myLocalRankNum = tonumber(self.v_info.myLocalRankNum) or self.myLocalRankNum --我的本服排名
    self.myGlobalRankNum = tonumber(self.v_info.myGlobalRankNum) or self.myGlobalRankNum  --我的全服排名
    self.myScoreNum = tonumber(self.v_info.allScore.process_num) or self.myScoreNum 
    self.isOver = tonumber(self.v_info.isIn) or 0 --活动是否在进行中  1,进行中;  0,非进行中
    self.RankActDataController.isOver = self.isOver
    self.LeaderInfo = self.v_info.dragLeader --本服排行第一玩家信息
    CCSafeNotificationCenter:call("postNotification", "msg.COSRankActNpc.refresh")
    self.maxGlobalRank = tonumber(self.v_info.maxGlobalRank) or self.maxGlobalRank
    self.maxLocalRank = tonumber(self.v_info.maxLocalRank) or self.maxLocalRank
    --活动积分
    local totalScoreData = {}
    --积分获取列表
    local methodData = {}

    -- 当前奖励列表
    local _singleReward = self:getBoxData(self.v_info.singleScore)   
    -- 全部奖励列表
    local _allReward = self:getBoxData(self.v_info.allScore)
    totalScoreData = {
        param1 = _singleReward, 
        param2 = _allReward, 
        param3 = self.v_info.singleScore.endTime or 0, 
        param4 = self.v_info.allScore.endTime or 0,
        param5 = self.v_info.singleScore.process_num or 0,
        param6 = self.v_info.allScore.process_num or 0,
    }
    self.RankActDataController:setDataByKey("totalScoreData",totalScoreData)

    local methodSprs = {
        [1] = "ico107009_small.png",
        [2] = "ico107109_small.png",
        [3] = "ico107209_small.png",
        [4] = "ico107309_small.png",
    }
    local methodNames = {
        [1] = "182163",
        [2] = "182164",
        [3] = "182165",
        [4] = "182166",
    }
    local methodBtnLabels = {
        [1] = "182167",
        [2] = "182167",
        [3] = "182167",
        [4] = "182167",
    }
    local methodBtnDesc = {
        [1] = "182092",
        [2] = "182092",
        [3] = "182092",
        [4] = "182092",
    }
    local methodScore = {
        [1] = tonumber(self.v_info.scoreType1) or 0,
        [2] = tonumber(self.v_info.scoreType2) or 0,
        [3] = tonumber(self.v_info.scoreType3) or 0,
        [4] = tonumber(self.v_info.scoreType4) or 0,
    }
    local boss_index = 721197 --捐兵塔
    local methodBtnJump = {
        [1] = {go_type = 11, targetId = boss_index},
        [2] = {go_type = 11, targetId = boss_index},
        [3] = {go_type = 11, targetId = boss_index},
        [4] = {go_type = 11, targetId = boss_index},
    }
    methodData = {
        param1 = methodSprs,
        param2 = methodNames,
        param3 = methodScore,
        param4 = methodBtnLabels,    
        param5 = methodBtnDesc,
        param6 = methodBtnJump     
    }
    self.RankActDataController:setDataByKey("methodData",methodData)

    --整理完毕，通知刷新界面
    CCSafeNotificationCenter:call("postNotification", "msg.COSMainView.refreshView")    
end

--读取和整理XML表数据
function COSDataController:initInfo()
    -- self.SoldirePositionTbl = CCCommonUtilsForLua:getGroupByKey("Aormation_Arms_Array")
end

function COSDataController:sendPushLimitInfo(dict)
    local data  = dictToLuaTable(dict)
    -- dump(data,"hxq data form world map is ")
    local distance = data.distance or nil
    local inView = false
    if distance then
        inView = distance < 8 and true or false        
    end

    --进入视野
    if inView then
        --未通知后端
        if not self.isInThroneView then
            COSViewInThroneCmd.req(1)
            self.isInThroneView = true
        end
    else
        --脱离视野,本地有记录
        if self.isInThroneView then
            COSViewInThroneCmd.req(0)
            self.isInThroneView = false --重置
        end
    end


end


--获取巨龙领袖的信息
function COSDataController:reqDragonLeaderInfo()
    local cmd = COSKingScoreInfoCmd:create()
    cmd:send()
end

--请求国王的援助信息
function COSDataController:reqKingRwdData()
    local cmd = COSKIngRewadCommand:create()
    cmd:send()
end

function COSDataController:ackKingRwdData(params)
    local data = dictToLuaTable(params)
    if data.dragLeader then
        local view = Drequire("game.activity.CallOfSoldiresAct.COSKingRewardView"):create(params)
        PopupViewController:addPopupView(view)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("KingRewardPopUpView"), "name")
        LuaController:call("openPopViewInLua", dict)
    end
end

function COSDataController:sendGetKingRwdCMD(uuid)
    local cmd = COSKIngGetRwdCommand:create(uuid)
    cmd:send()
end

-- 获取宝箱数据
function COSDataController:getBoxData(serverData)
	local data = {}
	for k, v in pairs(serverData.box_information or {}) do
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
-- 请求领取积分成就成就奖励
function COSDataController:reqReward(dayNum, id)
	Dprint("hxq COSDataController:reqReward", dayNum, id)
	COSTimeLimitedReward.req(dayNum, id)
end

-- 解析领取积分成就成就奖励
function COSDataController:ackReward(data)
	-- dump(data, "COSDataController:ackReward")
	if data.reward then
		local allRewards = {}
		for k, v in pairs(data.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
end

--获取部队详情
function COSDataController:reqSoldireInfo()
    COSDonateSoldireInfoCmd.req()
end
function COSDataController:ackSoldireInfo(params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl,"hxq concontroller ackSoldireInfo is ")    
    CCSafeNotificationCenter:call("postNotification", "msg.COSDonateSoldireInfoView.refreshView", params)
end

--获取玩家排行榜信息
function COSDataController:reqPlayerRankData(type, page)
    self.m_rankType = type
    COSGetPlayerRankCmd.req(type, page)
end
function COSDataController:ackPlayerRankData(dict)
    if self.m_rankType == nil then
        return
    end
    local tbl = dictToLuaTable(dict)
    -- dump(tbl,"hxq COSDataController:ackPlayerRankData is ")

    tbl.maxGlobalRank = self.maxGlobalRank
    tbl.maxLocalRank = self.maxLocalRank
    if self.m_rankType == 2 then        
        self.RankActDataController:setDataByKey("allPlayerRankData",tbl)
    elseif self.m_rankType == 1 then
        self.RankActDataController:setDataByKey("localPlayerRankData",tbl)
    end
end

function COSDataController:setTopOneLoardInfo(dict)
    local tbl = dictToLuaTable(dict)
    self.TopOneLeader = tbl.dragLeader or {}
    --排行第一信息
    local kingHeadData = {}
    kingHeadData = {
        param1 = self.TopOneLeader.name or "",
        param2 = self.TopOneLeader.abbr or "",
        param3 = getLang("182169"),
        param4 = self.TopOneLeader.pic or "",
        param5 = self.TopOneLeader.picVer or "",
        param6 = self.TopOneLeader.picfraId or "",
        param7 = self.TopOneLeader.uid or "",
    }
    self.RankActDataController:setDataByKey("kingHeadData",kingHeadData)
end

--获取服务器排行信息
function COSDataController:reqServerRankData(page)
    COSGetServerRankCmd.req(page)
end
function COSDataController:ackServerRankData(dict)
    local tbl = dictToLuaTable(dict)    
    self.RankActDataController:setDataByKey("allServerRankData",tbl)
end

--捐兵
function COSDataController:sendDonateSoldire(dict)
    local data = dictToLuaTable(dict)
    -- dump(data,"hxq COSDataController:sendDonateSoldire armyList is ")
    local armyList = ""
    for armyId,num in pairs(data or {}) do
        armyList = armyList..armyId..";"..num.."|"
    end
    local len =string.len(armyList)
    if len > 1 then
        armyList = string.sub( armyList, 1,len-1)
        -- dump(armyList,"hxq armyList is ")
        COSSendDonateSoldirCmd.req(armyList)
    end
end

--捐兵到达
function COSDataController:sendQueueFinish(dict)
    local data = dictToLuaTable(dict)
    local uuid = data.uuid
    COSFinishMarchQueueCmd.req(uuid)
end

--士兵召回
function COSDataController:sendCallBackSoldier()
    COSCallBackSoldierCmd.req()
end

function COSDataController:createBubble()
    -- 头顶气泡
    local actId = self.RankActDataController.actId
    local ctl = CityNpcController.getInstance():getNpcInfo(actId)

	local headbg = ctl:getRes() and ctl:getRes().headBg or "BG_zhuangbeikuang_bai.png"
	local leaderHeadNode = cc.Node:create()
	leaderHeadNode:setPosition(ccp(0,150))
	local leaderInfo = ctl:getLeaderInfo()

    local headNode = cc.Node:create()
	local headBG = CCLoadSprite:createSprite(headbg)
	local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")

	headNode:addChild(headBG)
	headNode:addChild(headBG2)
	local headIconSize = 95
	local pos = cc.p(0,0)
	if ctl:getRes() and ctl:getRes().wangguan then
		local wangguan = CCLoadSprite:createSprite(ctl:getRes().wangguan)
		wangguan:setScale(0.4)

		headNode:addChild(wangguan)
		wangguan:setPosition(cc.p(0,78))
		headBG:setScale(0.8)
		headBG2:setScale(0.8)
		headIconSize = 76					
		headNode:setPosition(cc.p(0,-12))
    end

	if leaderInfo and leaderInfo.uid then
		local info_pic      = leaderInfo.pic
		local info_picVer   = tonumber(leaderInfo.picVer)
		local info_uid      = leaderInfo.uid
		local info_picfraId = leaderInfo.picfraId

		local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, headIconSize)
		headNode:addChild(headIcon)
	end

	local BG_LU = CCLoadSprite:createSprite("BG_yingxiongdengji.png")
	local BG_RU = CCLoadSprite:createSprite("BG_yingxiongdengji.png")
	BG_LU:setAnchorPoint(ccp(1,0.5))
	BG_LU:setFlipX(true)
	BG_RU:setAnchorPoint(ccp(0,0.5))
	BG_LU:setPositionY(-35)
	BG_RU:setPositionY(-35)
	headNode:addChild(BG_LU)
	headNode:addChild(BG_RU)
	headNode:setScale(0.85)
	if leaderInfo and leaderInfo.name then
		local label0 = CCLabelIF:call("create1", leaderInfo.name)
		label0:call("setFontSize", 20)
		label0:call("setColor",cc.c3b(236,220,170))
		label0:setPositionY(-35)
		headNode:addChild(label0)
	end


	local BG_L = CCLoadSprite:createSprite("BG_yingxiongdengji.png")
	local BG_R = CCLoadSprite:createSprite("BG_yingxiongdengji.png")				
	BG_L:setAnchorPoint(ccp(1,0.5))
	BG_L:setFlipX(true)
	BG_L:setScaleX(1.5)
	BG_R:setScaleX(1.5)
	BG_R:setAnchorPoint(ccp(0,0.5))
	BG_L:setPositionY(-150)
	BG_R:setPositionY(-150)

	local actDialog = ctl:getNpcTitle() or "182171"
	local label = CCLabelIF:call("create1", getLang(actDialog))
	label:call("setFontSize", 20)
	label:call("setColor",cc.c3b(236,220,170))
	label:setPositionY(-150)
	leaderHeadNode:addChild(BG_L)
	leaderHeadNode:addChild(BG_R)
	leaderHeadNode:addChild(headNode)
    leaderHeadNode:addChild(label)

    return leaderHeadNode, headBG2
end

return COSDataController