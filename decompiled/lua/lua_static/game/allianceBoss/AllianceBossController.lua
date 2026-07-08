AllianceBossController = class("AllianceBossController")
AllianceBossGroupInfoXMLBase = class("AllianceBossGroupInfoXMLBase")
MyAllianceBossGroupInfo = class("MyAllianceBossGroupInfo", AllianceBossGroupInfoXMLBase)
AllianceBossInfoXMLBase = class("AllianceBossInfoXMLBase")
MyAllianceBossInfo = class("MyAllianceBossInfo", AllianceBossInfoXMLBase)


function showAllianceBossReward( bossId)
	-- body
	-- MyPrint("AllianceBossController:showAllianceBossReward")
	if "" == bossId then
		bossId = AllianceBossController.getInstance():getAliveBossId()
	end
	-- Dprint("cjy bossId ", bossId)
	if not bossId or "" == bossId then
		return
	end
	local info = AllianceBossController.getInstance():getMyAllianceBossInfoById(bossId)
	if nil == info then
		return
	end

	local rewardIds = info:getRewardId()
	-- MyPrint("2 rewardId ", rewardIds)

	local rewardIdTbl = string.split(rewardIds, ";")
	local nilRewardTbl = {}
	local rewardContentTbl = {}
	if rewardIdTbl and #rewardIdTbl >= 2 then
		for k,v in pairs(rewardIdTbl) do
			local arr = GlobalData:call("getCachedRewardData", v)
			if nil == arr then
				table.insert(nilRewardTbl, v)
			else
				table.insert(rewardContentTbl, arrayToLuaTable(arr))
			end
		end
	end
	if nilRewardTbl and #nilRewardTbl > 0 then
		GlobalData:call("shared"):call("requestMultiRewardData", nilRewardTbl)
	elseif rewardContentTbl and #rewardContentTbl > 0 then
		local showTbl = {}
		local tempTbl = {}
		

		if CCCommonUtilsForLua:isFunOpenByKey("alliance_boss_new") then
			showTbl[1] = {}
			showTbl[2] = {}
			local tempTbl = {}
			tempTbl["type"] = 1000
			tempTbl["label"] = getLang("107059") --107059=奖励
			table.insert(showTbl[1], tempTbl)
			for a,b in pairs(rewardContentTbl[1]) do
				table.insert(showTbl[1], b)
			end
			local tempTbl = {}
			tempTbl["type"] = 1000
			tempTbl["label"] = getLang("134025") --134025=额外奖励
			table.insert(showTbl[1], tempTbl)
			for a,b in pairs(rewardContentTbl[3]) do
				table.insert(showTbl[1], b)
			end
			local tempTbl = {}
			tempTbl["type"] = 1000
			tempTbl["label"] = getLang("107059") --107059=奖励
			table.insert(showTbl[2], tempTbl)
			for a,b in pairs(rewardContentTbl[2]) do
				table.insert(showTbl[2], b)
			end
			local tempTbl = {}
			tempTbl["type"] = 1000
			tempTbl["label"] = getLang("134025") --134025=额外奖励
			table.insert(showTbl[2], tempTbl)
			for a,b in pairs(rewardContentTbl[4]) do
				table.insert(showTbl[2], b)
			end
			dump(showTbl, "sdfsfrertrt")
			local view = Drequire("game.allianceBoss.AllianceBossRewardView"):create(showTbl)
			PopupViewController:call("addPopupView", view)
		else
			tempTbl["type"] = 1000
			tempTbl["label"] = getLang("103845")
			table.insert(showTbl, tempTbl)
			for i=1,#rewardContentTbl do
				for a,b in pairs(rewardContentTbl[i]) do
					table.insert(showTbl, b)
				end
				if i == 1 then
					local tempTbl = {}
					tempTbl["type"] = 1000
					tempTbl["label"] = getLang("103846")
					table.insert(showTbl, tempTbl)
				end
			end
			require("game.CommonPopup.RewardShowView_v2")
			local view = RewardShowView_v2.create(showTbl, getLang("138108"))
			PopupViewController:call("addPopupView", view)
		end
	end
end

function checkAllianceBossState( checkType )
	if not CCCommonUtilsForLua:isFunOpenByKey("alliance_boss_ui") then
		-- Dprint("cjycjy 1111")
		return 0
	end
	local groupData = AllianceBossController.getInstance():getAllBossGroupIds()
	if not groupData or #groupData <= 0 then
		-- Dprint("cjycjy 22222")
		return 0
	end
	for i,curGroupId in ipairs(groupData) do
		local info = AllianceBossController.getInstance():getMyGroupInfoById(curGroupId)
		if nil ~= info then
			local curBossData = info:getAllBossIds()
			
			-- dump(curBossData, "curBossDatacurBossDatacurBossData")
			for k,v in pairs(curBossData) do
				local tempBossId = v
				local tempIdx = tonumber(k)

				-- MyPrint("AllianceBossCell:setData ", tempBossId)
				local info = AllianceBossController.getInstance():getMyAllianceBossInfoById(tempBossId)
				local groupInfo = info:getMyGroupInfo()
				local activeId = AllianceBossController.getInstance():getAliveBossId()
				local putCntToday = AllianceBossController.getInstance().putCntToday
				local maxPutCnt = AllianceBossController.getInstance():getCanPutCountOneDay()
				local maxCanPutLevel = groupInfo:getCurrentMaxCanPutLevel()
				local level = info:getLevel()
				local needItemCnt = info:getCostItemCnt()
				local nowItemCnt = AllianceBossController.getInstance().donateItemNum
				local myRank = GlobalData:call("getPlayerInfo"):getProperty("allianceInfo"):getProperty("rank")
				local minRank = AllianceBossController.getInstance():getPutMinAllianceRank()
				-- MyPrint("lastputtime ", AllianceBossController.getInstance().lastPutBossEndTime)
				-- MyPrint("activeId ", activeId)
				-- MyPrint("putCntToday ", putCntToday)
				-- MyPrint("maxPutCnt ", maxPutCnt)
				-- MyPrint("maxCanPutLevel ", maxCanPutLevel)
				-- MyPrint("level ", level)
				-- MyPrint("needItemCnt ", needItemCnt)
				-- MyPrint("nowItemCnt ", nowItemCnt)
				-- MyPrint("myRank ", myRank)
				-- MyPrint("minRank ", minRank)

				if groupInfo:isOpenToday() then
					if activeId == tempBossId then
						-- MyPrint("checkOpenToday 1")
						-- Dprint("cjycjy 333")
						return 2
					else
						if level > maxCanPutLevel then
							-- 等级太高
							-- MyPrint("checkOpenToday 2")
						else
							if tempIdx == 1 and putCntToday == 0 then
								-- MyPrint("checkOpenToday 3")
								-- Dprint("cjycjy 4444")
								if checkType and checkType == 1 then
									return 1
								end
							end
							if nowItemCnt < needItemCnt then
								-- 碎片数量不足
								-- MyPrint("checkOpenToday 4")
							else
								if putCntToday >= maxPutCnt then
									-- 本日次数已用尽
									-- MyPrint("checkOpenToday 5")
								else
									-- MyPrint("checkOpenToday 6")
									-- Dprint("cjycjy 5555")
									if checkType and checkType == 1 then
										return 1
									end
								end
							end
						end
					end
				else
					if activeId == tempBossId then
						-- MyPrint("checkOpenToday 7")
						-- Dprint("cjycjy 666")
						return 2
					else
						-- MyPrint("checkOpenToday 8")
					end
				end
			end
		end
	end
	-- Dprint("cjycjy 7777")
	return 0
end
function AllianceBossGroupInfoXMLBase:ctor( id )
	-- body
	self.id = id
end

function AllianceBossGroupInfoXMLBase:getIconStr(  )
	-- body
	return CCCommonUtilsForLua:call("getPropById", self.id, "icon") .. ".png"
end

function AllianceBossGroupInfoXMLBase:getName(  )
	-- body
	return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "name"))
end

function AllianceBossGroupInfoXMLBase:getDescription(  )
	-- body
	return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "desc"))
end

function AllianceBossGroupInfoXMLBase:getMaxLevel(  )
	-- body
	local bosses = self:getAllBossIds()
	return #bosses
end
-- key是等级
function AllianceBossGroupInfoXMLBase:getAllBossIds(  )
	-- body
	local ret = {}
	local strs = CCCommonUtilsForLua:call("getPropById", self.id, "bossid")
	if strs == "" then
		return ret
	end
	ret = string.split(strs, ";")
	return ret
end

function AllianceBossGroupInfoXMLBase:isOpenToday(  )
	-- body
	-- local today = CCCommonUtilsForLua:call("getWeekDay", GlobalData:call("getTimeStamp"))
	local today = AllianceBossController.getInstance().curWeekDay
	today = tostring(today)
	-- MyPrint("today is ", today)
	-- MyPrint("openday ", CCCommonUtilsForLua:call("getPropById", self.id, "openday"))
	return string.find(CCCommonUtilsForLua:call("getPropById", self.id, "openday"), today) ~= nil
end

function AllianceBossGroupInfoXMLBase:getAllianceBossInfoByLevel( level )
	-- body
	local allIds = self:getAllBossIds()
	if level <= 0 or level > #allIds then
		return nil
	end
	return AllianceBossInfoXMLBase.new(allIds[level])
end

-- 返回表（数组） 表示周几开  值从0到6
function AllianceBossGroupInfoXMLBase:getOpenWeekDays(  )
	-- body
	local ret = {}
	local strs = CCCommonUtilsForLua:call("getPropById", self.id, "openday")
	if strs == "" then
		return ret
	end
	strs = string.split(strs, ";")
	for i,v in ipairs(strs) do
		ret[#ret + 1] = math.tonumber(v)
	end
	return ret
end

function MyAllianceBossGroupInfo:ctor( id )
	-- body
	self.super.ctor(self, id)
	self.curCanPutLevel = 1
end

function MyAllianceBossGroupInfo:getCurrentMaxCanPutLevel(  )
	return self.curCanPutLevel
end

function MyAllianceBossGroupInfo:updateFromServer( para )
	-- body
	if nil == para then
		return
	end
	self.curCanPutLevel = para:intValue()
	MyPrint("self.curCanPutLevel ", self.curCanPutLevel)
end


function AllianceBossInfoXMLBase:ctor( id )
	-- body
	self.id = id
end

function AllianceBossInfoXMLBase:getPicStr(  )
	-- body
	return CCCommonUtilsForLua:call("getPropById", self.id, "pic") .. ".png"
end

function AllianceBossInfoXMLBase:getName(  )
	-- body
	return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "name"))
end

function AllianceBossInfoXMLBase:getDescription(  )
	-- body
	return getLang(CCCommonUtilsForLua:call("getPropById", self.id, "desc"))
end

function AllianceBossInfoXMLBase:getLevel(  )
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "level"))
end
-- 2910523    <c ffffffff>简单
-- 2910524    普通
-- 2910525    困难
-- 2910526    精英
-- 2910527    地狱
-- 2910528    噩梦
local ttt = 
{
	[1] = "2910523",
	[2] = "2910524",
	[3] = "2910525",
	[4] = "2910526",
	[5] = "2910527",
	[6] = "2910528",
}
function AllianceBossInfoXMLBase:getLevelDescriptionStrIncludeColor(  )
	local level = self:getLevel()
	local dia = ttt[level]
	if nil == dia then
		return ""
	end
	return getLang(dia)
end

-- 2910529    简单
-- 2910530    普通
-- 2910531    困难
-- 2910532    精英
-- 2910533    地狱
-- 2910534    噩梦

local ttt1 = 
{
	[1] = "2910529",
	[2] = "2910530",
	[3] = "2910531",
	[4] = "2910532",
	[5] = "2910533",
	[6] = "2910534",
}
function AllianceBossInfoXMLBase:getLevelDescriptionStr(  )
	local level = self:getLevel()
	local dia = ttt1[level]
	if nil == dia then
		return ""
	end
	return getLang(dia)
end

function AllianceBossInfoXMLBase:getGroupId(  )
	-- body
	local ret = CCCommonUtilsForLua:call("getPropById", self.id, "groupid")
	-- MyPrint("AllianceBossInfoXMLBase:getGroupId ", ret)
	return ret
end

function AllianceBossInfoXMLBase:getMaxHp(  )
	-- body
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "maxhp"))
end

function AllianceBossInfoXMLBase:getCostItemCnt(  )
	return math.tonumber(CCCommonUtilsForLua:call("getPropById", self.id, "score"))
end

function AllianceBossInfoXMLBase:getMonsterModelId(  )
	-- body
	return CCCommonUtilsForLua:call("getPropById", self.id, "monsterId")
end

function AllianceBossInfoXMLBase:getRewardId(  )
	local rewardStr = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", self.id, "rewards")
	local killRewardStr = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", self.id, "kill_reward")
	local rewardAddStr = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", self.id, "rewards_add")
	local killRewardAddStr = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", self.id, "kill_reward_add")
    if CCCommonUtilsForLua:isFunOpenByKey("alliance_boss_new") then
        return rewardStr .. ";" .. killRewardStr .. ";" .. rewardAddStr .. ";" .. killRewardAddStr -- 攻打奖励 + 击杀奖励
    else
        return rewardStr .. ";" .. killRewardStr
    end
end

function MyAllianceBossInfo:ctor( id )
	-- body
	self.super.ctor(self, id)
end

function MyAllianceBossInfo:getMyGroupInfo(  )
	-- body
	return AllianceBossController.getInstance():getMyGroupInfoById(self:getGroupId())
end

function MyAllianceBossInfo:isAliveInWorld(  )
	-- body
	return self.id == AllianceBossController.getInstance():getAliveBossId()
end

-- @t| REQUEST_ENTER = "enter";// 获取信息
--  * @p|groupId|string|boss的组类型 1深渊海龙，2深渊冰龙，3深渊天狗
--  * @r|itemNum|int|当前的道具数量
--  * @r|openLevel|int|当前开启的难度等级
--  *
--  * @t| REQUEST_DONATE = "donate";// 捐献道具
--  * @p|count|int|道具的数量
--  * @r|reward|ISFSArray|捐献道具获得的奖励
--  *
--  * @t| REQUEST_OPEN = "openBoss";// 打开Boss
--  * @p|groupId|string|boss的类型，共三种：1深渊海龙，2深渊冰龙，3深渊天狗
--  * @p|level|int|boss的等级：1、2、3、4
--  * @p|pointId|int|位置id
--  *
--  * @t| REQUEST_GET_RANK = "getRank";// 获取排行榜
--  * @p|groupId|string|boss的类型，共三种：1深渊海龙，2深渊冰龙，3深渊天狗
--  * @r|ranks|ISFSArray|排行榜，每一项是一个level的Boss排行
--  *      @r|ranks|ISFSArray|一个level的Boss排行
--  *           @r|rank|int|排行
--  *           @r|name|UtfString|联盟名称
--  *           @r|time|long|用时
--  *
--  * @t| REQUEST_BOSS_INFO = "bossInfo";// 查看Boss信息
--  * @p|uid|UtfString|boss的id（也是对应联盟的id，一个联盟同时只能放置一个boss）
--  * @r|maxHp|int|最大血量
--  * @r|hp|int|当前血量
--  * @r|endTime|long|结束时间
--  * @r|attack|int|攻击力

-- allianceBoss

local AllianceBossEnterCmd = class("AllianceBossEnterCmd", LuaCommandBase)
local AllianceBossDonateCmd = class("AllianceBossDonateCmd", LuaCommandBase)
local AllianceBossOpenBossCmd = class("AllianceBossOpenBossCmd", LuaCommandBase)
local AllianceBossGetRankCmd = class("AllianceBossGetRankCmd", LuaCommandBase)
local AllianceBossCallAttackCmd = class("AllianceBossCallAttackCmd", LuaCommandBase)

function AllianceBossEnterCmd:ctor(  )
	self.super.ctor(self, "allianceBoss.enter")
end

function AllianceBossEnterCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "allianceBoss.enter" then
		return false
	end
	MyPrint("AllianceBossEnterCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("AllianceBossEnterCmd:handleReceive errorCode .. " .. errorCode)
		-- CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end


	AllianceBossController.getInstance():endBossEnter(params)
	return true
end

function AllianceBossDonateCmd:ctor( count )
	self.super.ctor(self, "allianceBoss.donate")
	self:putParam("count", CCInteger:create(count))
end

function AllianceBossDonateCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "allianceBoss.donate" then
		return false
	end
	MyPrint("AllianceBossDonateCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("AllianceBossDonateCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	AllianceBossController.getInstance():endBossDonate(params)
	return true
end

function AllianceBossOpenBossCmd:ctor( groupId, level, index )
	-- body
	MyPrint("AllianceBossOpenBossCmd:ctor ", groupId, level, index)
	self.super.ctor(self, "allianceBoss.openBoss")
	self:putParam("groupId", CCString:create(groupId))
	self:putParam("level", CCInteger:create(level))
	self:putParam("pointId", CCInteger:create(index))
	self.groupId = groupId
	self.level = level
	self.pointId = index

end

function AllianceBossOpenBossCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "allianceBoss.openBoss" then
		return false
	end
	MyPrint("AllianceBossOpenBossCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("AllianceBossOpenBossCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	params:setObject(CCInteger:create(self.pointId), "pointId")
	local point = WorldController:call("getPointByIndex", self.pointId)
	AllianceBossController.getInstance():endOpenBoss(params)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local myRank = GlobalData:call("getPlayerInfo"):getProperty("allianceInfo"):getProperty("rank")
	local userName = playerInfo:getProperty("name")
	local param = {
        {
            type = 0,
            text = "R"..tostring(myRank).."-"..userName,
            -- textColor = "0:0:255"
        },
        {
            type = 0,
            text= "(X:"..tostring(point.x)..", Y:"..tostring(point.y)..")",
            textColor = "0:0:255",
        }
    }

    local chat = require("game.controller.ChatSharedController")
    chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, "2910576", param, "setAllianceBoss", "\""..tostring(self.pointId).."\"")
	--cjy 延迟处理消息请求
	local function getBossInfo( dt )
		AllianceBossController.getInstance():startGetGroupInfo()
	end
	AllianceBossController.schedulerID = cc.Director:getInstance():getScheduler():scheduleScriptFunc(getBossInfo, 1, false)
	return true
end

function AllianceBossGetRankCmd:ctor(  )
	-- body
	self.super.ctor(self, "allianceBoss.getRank")
	--self:putParam("groupId", CCString:create(groupId))
end

function AllianceBossGetRankCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "allianceBoss.getRank" then
		return false
	end
	MyPrint("XYLUA:AllianceBossGetRankCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("AllianceBossGetRankCmd:handleReceive ... errorCode .. " .. errorCode)
		-- CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	AllianceBossController.getInstance():endGetRank(params)
	return true
end

---联盟boss攻击提醒  协议
function AllianceBossCallAttackCmd.create()
    local ret = AllianceBossCallAttackCmd.new()
    ret:initWithName("allianceBoss.callattack")
    -- dump("AllianceBossCallAttackCmd----allianceBoss.callattack---")   
    return ret
end

function AllianceBossCallAttackCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
 
    if (type(flag) == "boolean") then
        return flag
    end  

    AllianceBossController.getInstance():callAttackCmdCallback(params)  

   

  
    return true
end

-- function HighTechResearchByGoldCmd:ctor( scienceid )
-- 	self.super.ctor(self, "sagatower.enter")
-- 	self:putParam("scienceid", CCInteger:create(tonumber(scienceid)))
-- end

-- function HighTechResearchByGoldCmd:handleReceive( dict )
-- 	local cmdname = dict:valueForKey("cmd"):getCString()
-- 	if cmdname ~= "sagatower.research_by_gold" then
-- 		return false
-- 	end
-- 	MyPrint("HighTechResearchByGoldCmd:handleReceive")
-- 	local params = dict:objectForKey("params")
-- 	if nil == params then
-- 		return true
-- 	end
-- 	if params:objectForKey("errorCode") ~= nil then
-- 		local errorCode = params:valueForKey("errorCode"):getCString()
-- 		MyPrint("HighTechResearchByGoldCmd:handleReceive ... errorCode .. " .. errorCode)
-- 		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
-- 		return true
-- 	end

-- 	HighTechController.getInstance():endResearchHighTechByGold(params)
-- 	return true
-- end


function AllianceBossController:ctor(  )
	-- body

    --add by sxy
    self.rankOriginalData=nil
	self.data = {}

	local total = CCCommonUtilsForLua:getGroupByKey("alliance_boss_control")
	for k,v in pairs(total) do
		if CCCommonUtilsForLua:isFunOpenByKey("alliance_boss_new") then
			if v.flag == "1" then
				self.data[k] = MyAllianceBossGroupInfo.new(k)
			end
		else
			if v.flag ~= "1" then
				self.data[k] = MyAllianceBossGroupInfo.new(k)
			end
		end
	end

	self.donateItemNum = 0
	self.lastPutBossId = 0
	self.lastPutBossPositionIndex = 0
	self.lastPutBossEndTime = 0
	self.putCntToday = 0
	self.curWeekDay = 0
	--self.callAttackLeftTime = -1
end

local _instance = nil

function AllianceBossController.purge(  )
	_instance = nil
end

function AllianceBossController.getInstance(  )
	-- body
	if nil == _instance then
		_instance = AllianceBossController.new()
	end
	return _instance
end

function AllianceBossController:getCanPutCountOneDay(  )
	return GlobalData:call("shared"):getProperty("m_maxCallBossCntPerDay")
end

function AllianceBossController:getPutMinAllianceRank(  )
	-- body
	if CCCommonUtilsForLua:isFunOpenByKey("alliance_boss_new") then
		return GlobalData:call("shared"):getProperty("m_minAllianceRankCallBossNew")
	else
		return GlobalData:call("shared"):getProperty("m_minAllianceRankCallBoss")
	end
end

function AllianceBossController:getDonateItemId(  )
	-- body
	return GlobalData:call("shared"):getProperty("m_allianceBossDonateItemId")
end

function AllianceBossController:startGetGroupInfo(  )
	-- body
	Dprint("AllianceBossController:startGetGroupInfo")
	if self.schedulerID then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.schedulerID)
	end
	local cmd = AllianceBossEnterCmd.new()
	cmd:send()
end

function AllianceBossController:refreshBossStatus(params, bossState)
	Dprint("AllianceBossController:refreshBossStatus ", bossState)
	if tonumber(bossState) == 1 then -- 开启
		self.lastPutBossId = params.bossId
		self.lastPutBossPositionIndex = tonumber(params.pointId)
		self.lastPutBossEndTime = tonumber(params.endTime) / 1000
	elseif tonumber(bossState) == 2 then -- 死亡
		local activeId = AllianceBossController.getInstance():getAliveBossId()
	    if activeId == params.bossId then
			self.lastPutBossId = ""
		end
	end
end

function AllianceBossController:endBossEnter( dict )
	-- body
	MyPrint("AllianceBossController:endBossEnter ", dict)
	if nil == dict then
		return
	end

	-- * @t| REQUEST_ENTER = "enter";// 获取信息
 -- * @r|itemNum|int|当前的道具数量
 -- * @r|openLevel|ISFSObject|所有boss的类型当前开启的难度等级:groupId(UtfString)-level(int)
 -- * @r|bossId|UtfString|当前放置的boss的Id，若未放置，则不传
 -- * @r|pointId|int|当前放置的boss的位置：0为未放置，若未放置，则不传
 -- * @r|endTime|long|消失时间，若未放置，则不传

 	self.lastPutBossId = dict:valueForKey("bossId"):getCString()
 	self.lastPutBossPositionIndex = dict:valueForKey("pointId"):intValue()
 	self.lastPutBossEndTime = dict:valueForKey("endTime"):intValue()
 	self.putCntToday = dict:valueForKey("todayCount"):intValue()
 	local openLevel = dict:objectForKey("openLevel")
 	if openLevel then
	 	for k,v in pairs(self.data) do
	 		v:updateFromServer(openLevel:objectForKey(k))
	 	end
	 end
	self.curWeekDay = dict:valueForKey("week"):intValue()
	self.donateItemNum = dict:valueForKey("itemNum"):intValue()
	self:dumpSelf()

	 self.BOSSPoint = WorldController:call("getPointByIndex", self.lastPutBossPositionIndex)
	--dump(dictToLuaTable(dict),"callAttackLeftTime----dict----")
	if dict:objectForKey("callAttack") then
		self.callAttackLeftTime = dict:valueForKey("callAttack"):doubleValue()/1000 - getTimeStamp()
		if self.callAttackLeftTime < 0 then
			self.callAttackLeftTime = 0
		end	
	else
		--没有可挑战的boss
		self.callAttackLeftTime = nil

	end

	

	--dump(self.callAttackLeftTime,"callAttackLeftTime-----endBossEnter---")
	CCSafeNotificationCenter:call("postNotification", "notify_allianceboss_groupinfo_back")
end

function AllianceBossController:dumpSelf(  )
	-- body
	MyPrint("AllianceBossController:dumpSelf")
	MyPrint("self.lastPutBossId ", self.lastPutBossId)
	MyPrint("self.lastPutBossPositionIndex ", self.lastPutBossPositionIndex)
	MyPrint("self.lastPutBossId ", self.lastPutBossId)
	MyPrint("self.donateItemNum ", self.donateItemNum)
	MyPrint("self.putCntToday ", self.putCntToday)
	MyPrint("self.curWeekDay ", self.curWeekDay)
	dump(self.data, "self.data")
end
---请求攻击boss 提醒
function AllianceBossController:requestCallAttack()
	--  联盟等级 >=4  才能发送提醒 
	dump("onClickAttackTipBtn-------1111")

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if playerInfo then
	   	local allianceInfo = playerInfo:getProperty("allianceInfo")
	    local rank = allianceInfo:getProperty("rank")
	    if rank >= 4 then
	    	local cmd = AllianceBossCallAttackCmd.create()
	         cmd:send()

	    else
	    	CCCommonUtilsForLua:call("flyText", getLang("2910579"))    	

	    end   

   end
	
end

function AllianceBossController:callAttackCmdCallback(dict)
	local data = dictToLuaTable(dict)
	--dump(data,"callAttackCmdCallback-----")

	if data.callAttack then
		self.callAttackLeftTime =  data.callAttack/1000 - getTimeStamp()
	end

	--Dprint("AllianceBossController.callAttackCmdCallback---",getWorldTime(),getTimeStamp(),data.callAttack,self.callAttackLeftTime)
	if self.callAttackLeftTime < 0  then
		self.callAttackLeftTime = 0
	end

	if  data.suc then
		if tonumber(data.suc) == 1 then
			--发送提醒成功
			--发送聊天
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			local userName = playerInfo:getProperty("name")
            local param = {
                {
                    type = 0,
                    text = userName,
                    -- textColor = "0:0:255"
                },
                {
                    type = 0,
                    text= "(X:"..tostring(self.BOSSPoint.x)..", Y:"..tostring(self.BOSSPoint.y)..")",
                    textColor = "0:0:255",
                },
                {
                    type = 0,
                    text = string.format("%.1f", self.callAttackLeftTime/3600)
                }
            }

            local chat = require("game.controller.ChatSharedController")
            chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, "2910577", param, "setAllianceBoss", "\""..tostring(self.lastPutBossPositionIndex).."\"")
        end		
	else
		--攻击提醒失败
		CCCommonUtilsForLua:call("flyText", getLang("2910580")) 

	end

	 CCSafeNotificationCenter:postNotification("MSG_AllianceBossCallAttackCmd",data)
    
    
end


function AllianceBossController:startBossDonate( count )
	-- body
	local cmd = AllianceBossDonateCmd.new(count)
	cmd:send()
end

function AllianceBossController:endBossDonate( dict )
	-- body
	if nil == dict then
		return
	end

	local reward = dict:objectForKey("reward")
	if reward and reward:count() > 0 then
		PortActController:call("flyReward", reward, true)
		local rwdInfo = RewardController:call("retReward", reward)
		MyPrint("rwdInfo", rwdInfo)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end

	self.donateItemNum = dict:valueForKey("itemNum"):intValue()

	CCSafeNotificationCenter:call("postNotification", "allianceboss_donate_back")
end

function AllianceBossController:startOpenBoss( bossId, index )
	-- body
	MyPrint("AllianceBossController:startOpenBoss ", bossId, index)
	local bossInfo = AllianceBossInfoXMLBase.new(bossId)

	local cmd = AllianceBossOpenBossCmd.new(bossInfo:getGroupId(), bossInfo:getLevel(), index)
	cmd:send()
end

 


function AllianceBossController:endOpenBoss( dict )
	-- body
	MyPrint("AllianceBossController:endOpenBoss ", dict)
	if nil == dict then
		return
	end
	CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
end

function AllianceBossController:startGetRank( )
	MyPrint("XYLUA:startGetRank")
	local cmd = AllianceBossGetRankCmd.new( )
	 
	cmd:send()
end


function AllianceBossController:bossId2Lev( bossid )
	local x = CCCommonUtilsForLua:call("getPropById", bossid, "level")
	local retLev = tonumber(x)
	if retLev == 0 then
		MyPrint("XYLUA_ERROR:xml bossid not level data",bossid)
	end
	return retLev
end

function AllianceBossController:bossLev2String( lev )
 
	local x = ttt1[lev]
	 
	if x == nil then
		MyPrint("XYLUA_ERROR:bossLev2String not  find",lev)
		return ""
	end

	return getLang(x)
end

function AllianceBossController:getRankData( groupid, isLocal)-- 1本地 2全服
	-- by sxy lua no continue

	if self.rankOriginalData == nil then
		return nil
	end

	local  isHasData = 0
	-- key = 难度级别
	local  ret = { [1]=nil, [2]=nil, [3]=nil, [4]=nil, [5]=nil }

	for kGroupId,vBossDataMap in pairs(self.rankOriginalData) do

		if type(vBossDataMap) ~= "string" then

			if groupid == kGroupId then

				for kBossId,vLocalGlobalDataMap in pairs(vBossDataMap) do

					
					local soryArray = {}
					local isHasRank = 0
					for kLocalGlobal, vRankDataArray in pairs(vLocalGlobalDataMap) do
						--MyPrint("XYLUALOCAL:",kLocalGlobal,isLocal )
						if isLocal == tonumber(kLocalGlobal) then
							--MyPrint("XYLUALOCAL1:",kLocalGlobal,isLocal )
							--dump(vRankDataArray, "XYLUALOCASArray")
							for kRank, vData in pairs(vRankDataArray) do
								soryArray[ tonumber(vData.rank) ] = vData
								isHasData = 1
								isHasRank = 1
								
							end
						end

					end
					
					if isHasRank == 1 then
						ret[ self:bossId2Lev(kBossId) ] = soryArray
					end
				end
			end

		end
	end

	if isHasData == 0 then
		return nil
	end
	
	--展开为数组返回
	local retArray = {}

	for kLev,vRank in ipairs(ret) do  
		if vRank ~= nil then

        	retArray[#retArray+1]  = { ["type"]="title", ["data"] = kLev }
        	for kRank,vData in ipairs(vRank) do 
        		retArray[#retArray+1]  = { ["type"]="data", ["data"] = vData }
        	end

        end
	end 


	return retArray

end
-- map(key:groupId,value:map(key:bossId,value:map(key:1本服2全服,value:array)))
--  *           @r|rank|int|排行
--  *           @r|leaderName|int|盟主名
--  *           @r|icon|UtfString|icon
--  *           @r|abbr|UtfString|联盟简称
--  *           @r|name|UtfString|联盟名称
--  *           @r|time|long|用时
function AllianceBossController:endGetRank( dict )
	-- body
	MyPrint("XYLUA:endGetRank begin")
	if nil == dict then
		return
	end

 

	local isPostMessage = 0
	if self.rankOriginalData  == nil then
		isPostMessage=1
	end
	self.rankOriginalData = dictToLuaTable(dict);
	
	
	MyPrint("XYLUA:endGetRank end")
	--self.rankOriginalData:retain()

	--post message
	if isPostMessage==1 then
		CCSafeNotificationCenter:call("postNotification", "allianceBoss_rank_flush")
	end
end

function AllianceBossController:getMyGroupInfoById( groupId )
	-- body
	return self.data[groupId]
end

function AllianceBossController:getAllBossGroupIds(  )
	-- body
	local ret = {}
	for k,v in pairs(self.data) do
		ret[#ret + 1] = k
	end
	return ret
end

function AllianceBossController:getAliveBossId(  )
	-- body
	local now = GlobalData:call("getTimeStamp")
	if now >= self.lastPutBossEndTime then
		return ""
	end
	if 0 >= self.lastPutBossPositionIndex then
		return ""
	end
	return self.lastPutBossId
end

function AllianceBossController:getMyAllianceBossInfoById( id )
	-- body
	return MyAllianceBossInfo.new(id)
end

function AllianceBossController:getAliveBossPosition(  )
	return WorldController:call("getPointByIndex", tonumber(self.lastPutBossPositionIndex))
end

function AllianceBossController:getAliveBossWorldIndex(  )
	-- body
	return self.lastPutBossPositionIndex
end

function AllianceBossController:getAliveBossDisappearTime(  )
	-- body
	return self.lastPutBossEndTime
end

function AllianceBossController:getCurBossGroupIcon(  )
	local cityInfo = WorldController:call("getCityInfoByIndex", self.lastPutBossPositionIndex)
	local monsterId = ""
    if nil ~= cityInfo then
        local fieldMonsterInfo = cityInfo:call("getFieldMonsterInfo")
	    dump(fieldMonsterInfo, "fieldMonsterInfofieldMonsterInfo")
	    monsterId = fieldMonsterInfo:getProperty('monsterId')
	else
		monsterId = AllianceBossController.getInstance():getAliveBossId()
    end
    if "" == monsterId then
	    return nil
    end 
    local curGroupId = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", monsterId, "groupid")
	local icon = ""
	if curGroupId ~= "" then
		--boss icon 名字
		icon = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss_control", curGroupId, "icon") .. ".png"
	end
	Dprint("cjycurGroupId " , curGroupId, icon)
	return icon
end

function AllianceBossController:getCurBossEndTime(  )
	local cityInfo = WorldController:call("getCityInfoByIndex", self.lastPutBossPositionIndex)
    if nil == cityInfo then
        Dprint("AllianceBossController nil == cityInfo")
        return 0
    end
    
    local endTime = cityInfo:getProperty('endTime')
    local leftTime = endTime - GlobalData:call("getTimeStamp")
    Dprint("leftTime", endTime, leftTime)
    return CC_SECTOA(leftTime)
end

function AllianceBossController:getCurBossHP(  )
	local cityInfo = WorldController:call("getCityInfoByIndex", self.lastPutBossPositionIndex)
    if nil == cityInfo then
        Dprint("AllianceBossController nil == cityInfo")
        -- 未获取到联盟boss信息
        return -1
    end

    local fieldMonsterInfo = cityInfo:call("getFieldMonsterInfo")
    dump(fieldMonsterInfo, "fieldMonsterInfofieldMonsterInfo")

    local monsterId = fieldMonsterInfo:getProperty('monsterId')
    if "" == monsterId then
    	return -1
    end

    local currentHp = fieldMonsterInfo:getProperty('currentHp')
    if currentHp <= 0 then
    	return 0
    end

    local totalHp = fieldMonsterInfo:getProperty('totalHp')
    totalHp = math.max(totalHp, 1)
    local proHp = currentHp / totalHp * 100
    Dprint("getCurBossHPgetCurBossHP ", currentHp, totalHp, proHp)
    -- return math.floor(proHp)
    return proHp
end
