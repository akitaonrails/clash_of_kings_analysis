-- @Author: yanwei
-- @Date:   2019-11-25 12:08:40
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-16 14:19:18
require ("utils.utils")
require('game.avatar.AvatarController')
local DarkCivilizationCtr = class('DarkCivilizationCtr')

----------------功能用到的消息---------------
MSG_DARKCIV_UPDATE_PROGRESS = 'msg_darkciv_update_progress' --刷新守城/士兵进度
MSG_DARKCIV_GET_DETAIL = 'msg_darkciv_get_detail'--获得详情
MSG_DARKCIV_GET_REWARD = 'msg_darkciv_get_reward'--获得奖励
MSG_DARKCIV_GET_OCCUPYINFO = 'msg_darkciv_get_occupyInfo'--获得联盟奖励消息
MSG_DARKCIV_GET_LISTINFO = 'msg_darkciv_get_listInfo' --获取名城列表
MSG_DARKCIV_GET_RANK_INFO = 'msg_darkciv_get_rank_info' --杀敌排行榜数据
MSG_DARKCIV_GET_RANK_REWARD_INFO = 'msg_darkciv_get_rank_reward_info' --杀敌排行榜奖励数据
----------------功能用到的消息结束---------------

-------------地图上点详情------------------
--[[
darkCiv.info	地图上点详情
	参数
	pointId(int)	点id
	返回
	（1、2阶段）
	hero(obj)
		id(String)	英雄id
		level(int)	英雄等级
	army(array)
		里面每个obj
		id(String)	士兵id
		honor(int)	荣耀等级（0就不显示荣耀等级）
		num(int)	士兵数量
	（3阶段）
	TODO 看详细界面再定
	（0阶段）
	TODO 看策划设定
]]
local DarkCivDetailCmd = class("DarkCivDetailCmd",LuaCommandBase)
function DarkCivDetailCmd.create(pointId)
	local ret = DarkCivDetailCmd.new()
	ret:initWithName("darkCiv.info")
	pointId = atoi(pointId)
	ret:putParam("pointId", CCInteger:create(pointId))
	ret:send() 
end

function DarkCivDetailCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    DarkCivilizationCtr.getInstance():parseDetail(tbl) 
    return true
end
-------------地图上点详情结束------------------

-------------------地图上点奖励-------------------
--[[
darkCiv.rewardInfo 地图上点奖励
  参数
  pointId(int)  点id
  返回
  occupyReward(String)  占领奖励
  dailyReward(String)    每日奖励
  distributeReward(String)分配奖励
  demolishReward(String)  拆除奖励
  canDistribute(bool)    分配按钮

  remainNum 剩余多少个奖励
  maxNum    最大奖励个数
]]
local DarkCivRewardCmd = class("DarkCivRewardCmd", LuaCommandBase)
function DarkCivRewardCmd.create(pointId)
	local ret = DarkCivRewardCmd.new()
	ret:initWithName("darkCiv.rewardInfo")
	pointId = atoi(pointId)
	ret:putParam("pointId", CCInteger:create(pointId))
	ret:send() 
end

function DarkCivRewardCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    DarkCivilizationCtr.getInstance():parseReward(tbl) 
    return true
end
-------------------地图上点奖励结束-------------------

-------------------联盟中的古迹奖励----------------------------
--[[
联盟中的名城
darkCiv.occupyInfo  
  返回
  pointId(int)
  endTime(long)
  buildingId(String)  名城配置id
  distributeReward(String)分配奖励
  canDistribute(bool)    分配按钮
  remainNum 剩余多少个奖励
  maxNum    最大奖励个数
]]
local DarkCivOccupyInfoCmd = class('DarkCivOccupyInfoCmd', LuaCommandBase)
function DarkCivOccupyInfoCmd.create(  )
	local ret = DarkCivOccupyInfoCmd.new()
	ret:initWithName("darkCiv.occupyInfo")
	ret:send()
end

function DarkCivOccupyInfoCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    DarkCivilizationCtr.getInstance():parseOccupyInfo(tbl) 
    return true
end

function DarkCivOccupyInfoCmd:errorCallBack( tbl )
	-- YesNoDialog:show(getLang(tbl.errorCode))
	DarkCivilizationCtr.getInstance():parseOccupyInfo(tbl) 
end
-------------------联盟中的古迹奖励结束-------------------



-------------------名城列表开始----------------------------
local DarkCivListInfoCmd = class('DarkCivListInfoCmd', LuaCommandBase)
function DarkCivListInfoCmd.create(  )
	local ret = DarkCivListInfoCmd.new()
	ret:initWithName("darkCiv.listInfo")
	ret:send()
end

function DarkCivListInfoCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    DarkCivilizationCtr.getInstance():parseListInfo(tbl) 
    return true
end
-------------------名城列表结束----------------------------

-------------------杀敌排行榜----------------------------
local DarkCivKillRankCmd = class('DarkCivKillRankCmd', LuaCommandBase)
function DarkCivKillRankCmd.create(pointId)
	local ret = DarkCivKillRankCmd.new()
	ret:initWithName("darkCiv.rank")
	ret:putParam("point", CCInteger:create(atoi(pointId)))
	ret:send()
end

function DarkCivKillRankCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    DarkCivilizationCtr.getInstance():parseKillRankInfo(tbl) 
    return true
end
-------------------杀敌排行榜----------------------------

-------------------杀敌排行榜奖励----------------------------
local DarkCivKillRankRewardCmd = class('DarkCivKillRankRewardCmd', LuaCommandBase)
function DarkCivKillRankRewardCmd.create(idx)
	local ret = DarkCivKillRankRewardCmd.new()
	ret:initWithName("darkCiv.rankReward")
	ret.idx = idx
	ret:send()
end

function DarkCivKillRankRewardCmd:handleReceive( dict )
   local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    DarkCivilizationCtr.getInstance():parseKillRankReward(tbl, self.idx) 
    return true
end
-------------------杀敌排行榜奖励----------------------------


local DarkCivIcons = {
    "avatar_zhanshi_GreatWall1_face.png",
    "avatar_zhanshi_Pyramid1_face.png",
    "avatar_zhanshi_Arena1_face.png",
    "avatar_zhanshi_Atlantis_face.png"
}
local darkCivInstance = darkCivInstance or nil
function DarkCivilizationCtr.getInstance( ... )
	-- body
	if darkCivInstance == nil then
		darkCivInstance = DarkCivilizationCtr.new()
	end
	return darkCivInstance
end

function DarkCivilizationCtr.purge( ... )
	-- body
	darkCivInstance = nil
end

function DarkCivilizationCtr:ctor( ... )
	-- body
	self.event = utils.getEventClass():create()
	self.entranceInfo = {startTime = 0, endTime = 0}
end

function DarkCivilizationCtr:getSkinByIndex( cityIndex )
	-- 根据位置获取皮肤
	local avatar = AvatarController:getInstance()
	local skins = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dark_civilization", "k2")
	local poses = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dark_civilization", "k1")

	skins = string.split(skins, '|')
	poses = string.split(poses, '|')
	local index = self:getDirectionByIndex(cityIndex)
	local skin = skins[index]
	return avatar:createNodeByAvatarConfig(skin, -128, -45)
end

function DarkCivilizationCtr:parseCityInfo( cityInfo, cityIndex )
	self.cityMap = cityInfo:call("getLuaMap")
	--联盟id
	self.allianceId = cityInfo:getProperty("allianceId")
	--联盟简称
	self.leagueAsn = cityInfo:getProperty("leagueAsn")
	--唯一下标，与位置对应
	self.cityIndex = tonumber(cityIndex)
end

function DarkCivilizationCtr:getCityProByIndex(key, cityIndex )
	--k4城的名字, k5城的描述
	local direction = self:getDirectionByIndex(cityIndex)
	local pros = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dark_civilization", key)
	pros = string.split(pros, '|')
	return pros[direction] or ''
end

function DarkCivilizationCtr:getDarkCivIcon( cityIndex )
	local direction = self:getDirectionByIndex(cityIndex)
	return DarkCivIcons[direction] or DarkCivIcons[1]
end

function DarkCivilizationCtr:getDirectionByIndex( cityIndex )
	-- 根据城的坐标获取索引
	cityIndex = cityIndex or self.cityIndex
	cityIndex = tonumber(cityIndex)
	local poses = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dark_civilization", "k1")
	poses = string.split(poses, '|')
	-- test yanwei
	local direction = 1
	for i,v in ipairs(poses) do
		local pos = string.split(v, ';')
		if #pos >=2 then
			local _index = WorldController:call("getIndexByPoint", cc.p(pos[1], pos[2]))
			if _index == cityIndex then
				direction = i
				break
			end
		end
	end
	return direction
end

function DarkCivilizationCtr:getStageName( state )
	-- 获取阶段的名字
	state = tonumber(state)
	local strStage = ''
	if state == 1 then
		strStage = getLang('9711820')--9711820=攻打阶段
	elseif state == 2 then
		strStage = getLang('9711821')--9711821=寻宝阶段
	elseif state == 3 then
		strStage = getLang('9711822')--9711822=争夺阶段
	end
	return strStage
end

function DarkCivilizationCtr:getIconConfig()
	return { iconName = "game.darkCivilization.DarkCivNodeIcon", iconType = 4 }
end

function DarkCivilizationCtr:parseEntrance( dict )
	-- 解析名城入口
	local darCivDic = dict:objectForKey("dark_civilization")
	if darCivDic then
		self.entranceInfo = dictToLuaTable(darCivDic)
		local lastUpdateTime = self:checkDarkCivIcon()
		if lastUpdateTime > 0 then
			local function callBack()
				self:checkDarkCivIcon()
			end
			DataController.TimeEventController:addTimeListener({
				key = "DarkCivilizationIconCheck",
				time = lastUpdateTime,
				_callBack = callBack,
			})
		end
	end
end

function DarkCivilizationCtr:checkDarkCivIcon()
	local entranceInfo = self.entranceInfo
	local startTime = tonumber(entranceInfo.startTime or 0)/1000
	local endTime = tonumber(entranceInfo.endTime or 0)/1000
	local nowTime = getTimeStamp()
	-- if nowTime>=startTime and nowTime<=endTime then
	-- 	-- 时间内显示
	-- 	UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
	-- else
	-- 	UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
	-- end

	local lastTime = -1
	if nowTime < startTime then
		lastTime = startTime
	elseif nowTime <= endTime then
		lastTime = endTime
	end

	return lastTime
end

function DarkCivilizationCtr:reqDetail(pointId) 
    DarkCivDetailCmd.create(pointId)
end

function DarkCivilizationCtr:parseDetail( data )
	self.detailData = data
	postNotification(MSG_DARKCIV_GET_DETAIL)
	self.detailData = nil
end

function DarkCivilizationCtr:reqReward(pointId) 
    DarkCivRewardCmd.create(pointId)
end

function DarkCivilizationCtr:parseReward( data )
	local distributeReward = data.distributeReward
	local demolishReward = data.demolishReward
	local occupyReward = data.occupyReward
	local dailyReward = data.dailyReward
	local canDistribute = (tonumber(data.canDistribute) == 1)
	local remainNum = tonumber(data.remainNum) or 0
	local maxNum = tonumber(data.maxNum) or 0
	local all_rewards = {distributeReward, demolishReward, occupyReward, dailyReward}
	local all_rewards_config = {
		{
			rewardId = distributeReward,
			title = getLang("9711741"), -- 联盟分配奖励
            desc = getLang('9711823'), -- 成功占领古迹后，占领联盟盟主可分配
            canDistribute = canDistribute,
            remainNum = remainNum,
            maxNum = maxNum
		},
		{
			rewardId = demolishReward,
			title = getLang("9711743"), -- 拆除城墙个人奖励
            desc = getLang('9711824'), -- 守军消灭后，挖掘古迹宝箱可获得
		},
		{
			rewardId = occupyReward,
			title = getLang("9711744"), -- 占领联盟奖励
            desc = getLang('9711825'), -- 成功占领古迹后，占领联盟成员可获得
		},
		{
			rewardId = dailyReward,
			title = getLang("9711745"), -- 每日奖励
            desc = getLang('9711826'), --成功占领古迹后，每日联盟成员可获得
		}
	}
	local rewards = {}
	local rewardsData = {}
	--筛选有用的
	for i = 1, #all_rewards do
		local rwd = all_rewards[i]
		if rwd then
			rewards[#rewards+1] = rwd
			rewardsData[#rewardsData+1] = all_rewards_config[i]
		end
	end
    local function doRefresh()
        self.rewardData = rewardsData
        postNotification(MSG_DARKCIV_GET_REWARD)
        -- self.rewardData = nil
    end
    XEvtTimer:getMultiReward(rewards, function()
        for i = 1, #rewards do
        	XEvtTimer:getRewardById(rewards[i], function(rwdData)
	            rewardsData[i].rwdData = rwdData
        	end)
        end

        doRefresh()
    end)
end

function DarkCivilizationCtr:reqOccupyInfo(  )
	DarkCivOccupyInfoCmd:create()
end

function DarkCivilizationCtr:parseOccupyInfo( data )
	self.occupyInfo = data
    postNotification(MSG_DARKCIV_GET_OCCUPYINFO)
    self.occupyInfo = nil
end

function DarkCivilizationCtr:reqListInfo(  )
	DarkCivListInfoCmd:create()
	--tets yanwei
end

function DarkCivilizationCtr:parseListInfo( data )
	self.cityListInfo = data or {list = {}}
	postNotification(MSG_DARKCIV_GET_LISTINFO)
	self.cityListInfo = nil
end

function DarkCivilizationCtr:reqKillRankInfo(pointId)
	DarkCivKillRankCmd.create(pointId)
end

function DarkCivilizationCtr:parseKillRankInfo(data)
	self.rankData = {}
	if atoi(data.self.rank) > 0 then
		table.insert(self.rankData, #self.rankData+1, data.self)
	end 
	
	for k=1, #data.rankList do
		table.insert(self.rankData, #self.rankData+1, data.rankList[k])
	end
	postNotification(MSG_DARKCIV_GET_RANK_INFO)
end

function DarkCivilizationCtr:reqKillRankRewardInfo(idx)
	DarkCivKillRankRewardCmd.create(idx)
end

function DarkCivilizationCtr:parseKillRankReward(data, idx)
	local function doRefresh()
		local found = false
		local index = 0
		local rewardTab = {}
		for i = 1, #(data.rewards or {}) do
			local left = atoi(data.rewards[i].min)
			local right = atoi(data.rewards[i].max)
			if not found then
				if left <= idx and idx <= right then
					found = true
					index = #rewardTab
				end
			end

			local titleStr = ""
			if left ~= right then
				titleStr = getLang("221119", tostring(left), tostring(right))
			else
				titleStr = getLang("221121", tostring(left))
			end
			rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
			local rwd = GlobalData:call("getCachedRewardData", data.rewards[i].rewardId)
			local rwdData = arrayToLuaTable(rwd)
			for _, v in pairs(rwdData) do
				rewardTab[#rewardTab + 1] = v
			end
		end
		local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, index, getLang("140041"))
		PopupViewController:call("addPopupView", view)
	end

	local rewards = {}
	for i = 1, #(data.rewards or {}) do
		rewards[#rewards+1] = data.rewards[i].rewardId
	end

	XEvtTimer:getMultiReward(rewards, function()
        for i = 1, #rewards do
        	XEvtTimer:getRewardById(rewards[i], function()
        	end)
        end

        doRefresh()
	end)
end

return DarkCivilizationCtr
