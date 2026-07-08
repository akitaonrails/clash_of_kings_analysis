--[[
	战场控制类
	2018.6.27	Awen
]]

require("game.Battlefield.BattlefieldCommand")

-- =========================================================
BattlefieldController = class("BattlefieldController")

Battlefield = 
{
	Ancestral = 1,		-- 先祖战场
	Civilization = 2,	-- 文明争霸
}

BattleState = 
{
	None = 0,
	Ready = 1,			-- 准备阶段
	Apply = 2,			-- 可申请匹配
	ApplySuc = 3,		-- 匹配申请成功
	Confirm = 4,		-- 确认
	StartJoin = 5,		-- 开始进战场
	Reject = 6,			-- 拒绝
	Battle = 7,			-- 战斗
	OB = 8,				-- 观战
}

BattlefieldUnitType = 
{
    Percentum = "1", --百分比
    Absolute = "2", --绝对值
}

BattlefieldBossState = 
{
	Appear = "0", --出现
	Dead = "1", --死亡
}

local __instance = nil
function BattlefieldController.getInstance(  )
	if nil == __instance then
		__instance = BattlefieldController.new()
	end
	return __instance	
end

function BattlefieldController:ctor(  )
	self.v_ancestralSetting = {}					-- 先祖战场设置
	self.v_ancestralEffect = nil					-- 先祖战场作用号
	self.v_ancestralBossData = nil					-- 先祖战场boss击杀信息
	self.v_ancestralBossBuff = nil					-- 先祖战场击杀boss作用号
	self.v_ancestralBossSetting = nil				-- 先祖战场boss Setting配置数据
	self.v_ancestralState = 0						-- 先祖战场状态
	self.v_ancestralReviveTime = 0					-- 先祖战场复活时间戳
	self.v_ancestralDeadTime = 0					-- 先祖战场死亡时间戳
	self.v_ancestralLimitCityLv = 0					-- 先祖战场开启等级
	self.v_ancestralMapSize = 0						-- 先祖地图尺寸
	self.v_ancestralTime = 0						-- 倒计时时间
	self.v_ancestralMapFieldCenter = {}				-- 先祖地图每个区域的中心点
	self.v_ancestralMapFieldDiameter = 21			-- 先祖地图每个区域的直径
	self.v_ancestralAvgRank = 0						-- 平均排名
	self.v_ancestralTotalPerson = 20				-- 先祖总人数
	self.v_ancestralCurPerson = 0					-- 先祖当前人数
	self.v_ancestralLoadingTime = 1					-- 先祖loading等待时间
	self.v_ancestralMaxReward = 0					-- 先祖战场每日奖励最大领取上限
	self.v_ancestralEnterCount = 0					-- 先祖战场进战场次数
	self.v_ancestralVote = {}						-- 先祖战场视频流畅度投票
	
	self.v_ancestralArmyLimit = 0					-- 先祖战场士兵上限
	self.v_ancestralBulletLimit = 0					-- 先祖战场炮弹上限
	self.v_ancestralTpLimit = 0						-- 先祖战场高迁上限
	self.v_ancestralEnemyDis = 15					-- 先祖战场敌人多远显示
	self.v_ancestralDeadDuation = 30				-- 先祖战场死亡时间
	self.v_ancestralReviveDuration = 15				-- 先祖战场复活时间
	self.v_ancestralReviveDis = 5					-- 先祖战场队友复活距离
	self.v_ancestralReinforceInterval = 10			-- 先祖战场援军到达间隔
	self.v_ancestralMinMonsterArmy = 100			-- 先祖战场攻打野怪最大兵数
	self.v_ancestralMarchRate1 = 30					-- 先祖战场出兵百分比1
	self.v_ancestralMarchRate2 = 50					-- 先祖战场出兵百分比2

	self.v_ancestralBattleStartTime = 0				-- 先祖战斗开始时间
	self.v_ancestralPeaceEndTime = 0				-- 先祖战斗和平护盾结束时间
	self.v_ancestralBattleEndTime = 0				-- 先祖战斗结束时间
	self.v_ancestralRealBattleStartTime = 0			-- 真正的先祖战斗开始时间

	self.v_ancestralMonsterRefreshK1 = 0 			-- 野怪刷新k1
	self.v_ancestralMonsterRefreshK2 = 0 			-- 野怪刷新k2
	self.v_ancestralMonsterRefreshK3 = 0 			-- 野怪刷新k3
	self.v_ancestralMonsterRefreshK4 = 0 			-- 野怪刷新k4

	self.v_ancestralSelfHp = 0						-- 先祖战场自己的血量
	self.v_ancestralSelfScore = 0					-- 先祖战场自己的积分
	self.v_ancestralSelfKill = 0					-- 先祖战场自己的击杀的城堡
	self.v_ancestralSelfPoint = 0					-- 先祖战场自己在世界里的索引
	-- self.v_ancestralUsers = {}						-- 先祖战场用户列表
	self.v_ancestralUsersHashMap = {}				-- 先祖战场用户哈希表
	self.v_ancestralCoord2UI = {}					-- 点对应城堡UI

	self.v_ancestralFireArea = {}					-- 先祖战场燃烧区域
	self.v_ancestralFireTime = 0					-- 先祖战场燃烧倒计时
	self.v_ancestralFireIndex = 0					-- 先祖战场将要燃烧的索引
	self.v_ancestralTeam = {}						-- 先祖战场队伍数据

	self.v_playerUid = PlayerInfoController:getUid()
	-- self:reqReward()

	self.v_ancestralReinforceTime = 0				-- 低保增援倒计时
	self.v_quickAttackMap = {}						-- 快捷攻击数据

	self.v_ancestralMonsterCnt = 0					-- 野怪数量
end

function BattlefieldController:purge()
	__instance = nil
end

-- 打开界面
function BattlefieldController:openUI( type )
	Dprint('BattlefieldController:openUI', type)
	self:reqReward()
	local view = Drequire('game.Battlefield.BattlefieldView').create(type)
	PopupViewController:addPopupInView(view)	
end
	
-- 下载reward
function BattlefieldController:reqReward(  )
	local _xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_reward")
	if not _xmlData then
		-- print('AncestralTrialRewardView:initView [war_trial_reward is nil]')
		return false
	end
	local _rewardList = {}
	for k,v in pairs(_xmlData) do
		if v.reward then
			table.insert(_rewardList, v.reward)
		end
	end
	if self.v_ancestralVote.reward then
		table.insert(_rewardList, self.v_ancestralVote.reward)
	end
	GlobalData:call("shared"):call("requestMultiRewardData", _rewardList)
end

-- 获取先祖战场积分描述
function BattlefieldController.getAncestralScoreDesc(data)
	-- 描述
	local _text = ''
	local _dialogArray = string.split(data.dialog, '|')
	local _paraArray = string.split(data.para1, '|')
	for i=1,#_dialogArray do
		if i > 1 then
			_text = _text .. ', '
		end
		local _paras = string.split(_paraArray[i], ';')
		local _size = #_paras
		if _size == 1 then
			_text = _text .. getLang(_dialogArray[i], _paras[1])
		elseif _size == 2 then
			_text = _text .. getLang(_dialogArray[i], _paras[1], _paras[2])
		elseif _size == 3 then
			_text = _text .. getLang(_dialogArray[i], _paras[1], _paras[2], _paras[3])
		elseif _size == 4 then
			_text = _text .. getLang(_dialogArray[i], _paras[1], _paras[2], _paras[3], _paras[4])
		else
			_text = _text .. getLang(_dialogArray[i])
		end

	end

	return _text
end

-- 获取地图每个区域的中心点
function BattlefieldController:getMapFieldCenterPoint( areaIndex )
	areaIndex = tonumber(areaIndex) or 0
	if areaIndex >= 0 and areaIndex < #self.v_ancestralMapFieldCenter then
		return self.v_ancestralMapFieldCenter[areaIndex + 1]
	end
end

-- 玩家所在的区域是否即将燃烧
function BattlefieldController:willPlayerAreaBurnning()
	local _centerStr = self:getMapFieldCenterPoint(self.v_ancestralFireIndex)
    if _centerStr then
        local _centerList = string.split( _centerStr, ';' )
        if #_centerList == 2 then
            local _pointX = atoi(_centerList[1])
            local _pointY = atoi(_centerList[2])
    
            local _selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
            local _r = (BattlefieldController.getInstance().v_ancestralMapFieldDiameter - 1) / 2
			if _selfPoint.x >= _pointX - _r and 
				_selfPoint.x <= _pointX + _r and 
				_selfPoint.y >= _pointY - _r and 
				_selfPoint.y <= _pointY + _r then
                return true
			end
		end
	end

	return false
end

-- 获取作用号值
function BattlefieldController:getEffectValuebyNum( num )
	if self.v_ancestralEffect then
		local ret = tonumber(self.v_ancestralEffect[tostring(num)]) or 0
		local bossBuffData = self.v_ancestralBossBuff and self.v_ancestralBossBuff[tostring(num)] or nil
		if bossBuffData then
			local now = GlobalData:call("getTimeStamp")
			if now < atoi(bossBuffData.et) then
				ret = ret + atoi(bossBuffData.v)
			else
				self.v_ancestralBossBuff[tostring(num)] = nil
			end
		end
		return ret
	end
	return 0
end
-- ===========================================================================
--------------------------------
-- 请求战场信息
function BattlefieldController:reqInfo(  )
	Dprint('BattlefieldController:reqInfo')
	BattlefieldReqInfoCmd.req()
end

-- 解析战场信息
function BattlefieldController:ackInfo( data )
	if data and data.ancestrial then
		data = data.ancestrial
		self.v_ancestralState = tonumber(data.state) or 1 --1:BattleState.Ready
		self.v_ancestralTime = math.ceil(tonumber(data.time) / 1000)
		self.v_ancestralAvgRank = data.rank
		
		self.v_ancestralEnterCount = tonumber(data.fightNum) or 0
		self.v_ancestralVote.state = tonumber(data.vote) or 0	--0：未投票，1：已投票
		if self.v_ancestralState == 2 then	--2:BattleState.Apply
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("3200033"))	--3200033=先祖战场已经开启，快来申请匹配，和其他王国领主一起战斗吧。
		end	
		CCSafeNotificationCenter:postNotification("BattlefieldlView:closeGetInfo")
		CCSafeNotificationCenter:postNotification("AncestralTrialView:refresh")
	end
end

--------------------------------
-- 请求战绩
function BattlefieldController:reqAncestralRecord(  )
	Dprint('BattlefieldController:reqAncestralRecord')
	AncestralRecordCmd:req(apply)
end

-- 解析战绩
function BattlefieldController:ackAncestralRecord( dict )
	Dprint('BattlefieldController:ackAncestralRecord')
	if dict then
		CCSafeNotificationCenter:postNotification("AncestralTrialRcordView:refresh", dict)
		CCSafeNotificationCenter:postNotification("AncestralTrialView:showShareBtn", dict)
	end
end

--请求分享战绩数据
function BattlefieldController:reqAncestralShareData(endTime)
	AncestralShareDataCmd:req(endTime)
end
--解析分享战绩记录
function BattlefieldController:ackAncestralShareData(dict)
	if dict then
		CCSafeNotificationCenter:postNotification("AncestralTrialResultShareView:setShareData", dict)
	end
end

--分享战绩
function BattlefieldController:reqAncestralShare( shareId,endTime )
	AncestralShareCmd:req(shareId,endTime)
end
--分享战绩服务器回调
function BattlefieldController:ackAncestralShareBack(dict)
	if dict then
		CCSafeNotificationCenter:postNotification("AncestralTrialResultShareView:shareBack", dict)
	end
end

--请求提交视频流畅度投票
function BattlefieldController:reqAncestralVote( option )
	AncestralVoteCmd:req(option)
end
--解析提交视频流畅度投票
function BattlefieldController:ackAncestralVote( data )
	if data then
		local _result = tonumber(data.result) or 0
        if _result == 1 then --投票成功
            self.v_ancestralVote.state = 1
            -- 3200138=投票成功，感谢您的参与
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("3200138"))
			
            if self.v_ancestralVote.reward then
                PortActController:call("flyReward", GlobalData:call("getCachedRewardData", self.v_ancestralVote.reward), false)
            end
			CCSafeNotificationCenter:postNotification("AncestralTrialVoteView:onClickBtnClose")
		end
	end
end

--------------------------------
-- 请求申请匹配先祖战场
function BattlefieldController:reqAncestralApply(  )
	Dprint('BattlefieldController:reqAncestralApply')
	if DynamicResourceController2:call("checkDynamicResource", "Battlefield_face") then
		AncestralApplyCmd.req()
	else
		--E100091=领主大人，资源下载中，请稍后尝试操作。
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
	end
end

-- 解析申请匹配先祖战场
function BattlefieldController:ackAncestralApply( data )
	if data then
		self.v_ancestralState = tonumber(data.state) or 2 --2:BattleState.Apply
		self.v_ancestralTime = math.ceil(tonumber(data.time) / 1000)
		
		self.v_ancestralTotalPerson = tonumber(data.total) or 20

		CCSafeNotificationCenter:postNotification("AncestralTrialView:refresh")
		-- 弹申请成功
		local view = Drequire('game.Battlefield.AncestralTrialApplyView').create()
		PopupViewController:addPopupView(view)
	end
end

-- 请求申请匹配文明战场
function BattlefieldController:reqAncestralTestApply(  )
	Dprint('BattlefieldController:reqAncestralTestApply')
	if DynamicResourceController2:call("checkDynamicResource", "Battlefield_face") then
		AncestralTestApplyCmd.req()
	else
		--E100091=领主大人，资源下载中，请稍后尝试操作。
		DynamicResourceController2:call("bringFront", "Battlefield_face")
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
	end
end 

--------------------------------
-- 请求确认参战		apply(0同意，1拒绝)
function BattlefieldController:reqAncestralConfirm(apply)
	AncestralConfirmCmd:req(apply)
end

-- 解析确认参战		apply(0同意，1拒绝)
function BattlefieldController:ackAncestralConfirm( data,apply )
	self:ackInfo(data)
	if apply == 0 then
		CCSafeNotificationCenter:postNotification("AncestralTrialGoView:openAncestralLoading")
	end
end

--------------------------------
-- 请求进入先祖战场
function BattlefieldController:reqAncestralEnter(  )
	GameController:call("showWaitInterface")
	AncestralEnterCmd.req()
end

-- 请求进入文明战场
function BattlefieldController:reqAncestralTestEnter(  )
	GameController:call("showWaitInterface")
	AncestralTestEnterCmd.req()
end

-- 解析进入先祖战场
function BattlefieldController:ackAncestralEnter( data )
	if data == nil or data.serverInfo == nil then 
		CCSafeNotificationCenter:postNotification("AncestralTrialGoView:onClose")
		return 
	end

	GameController:call("removeWaitInterface")
	CCSafeNotificationCenter:postNotification("removeAllHint")
	SceneController:call("clearShowBG")

 	local instance = WorldMapView:call("instance")
 	if instance then
 		instance:call("removeCover")
 	end

 	-- 原生界面打开或进程进入onpause后，就不做操作
 	local scene = CCDirector:sharedDirector():getRunningScene()
    if cc.Texture2D:getIsOnPause() == false then
    	local winSize = CCDirector:sharedDirector():getIFWinSize()
        local texture = cc.RenderTexture:create(winSize.width, winSize.height)
        texture:beginWithClear(0, 0, 0, 1.0)
        scene:visit()
        texture:endToLua()
        SceneController:call("setShowBG", texture)
    end

 	local originalGameUid = CCUserDefault:sharedUserDefault():getStringForKey("game_uid", "")
 	local originalPort = CCUserDefault:sharedUserDefault():getIntegerForKey("account_port", 0)
 	local originalServerIp = CCUserDefault:sharedUserDefault():getStringForKey("account_ip", "")
 	local originalServerZone = CCUserDefault:sharedUserDefault():getStringForKey("account_zone", "")
 	local originAccountUuid = CCUserDefault:sharedUserDefault():getStringForKey("account_uuid", "")
 	CCUserDefault:sharedUserDefault():setStringForKey("original_account_ip", originalServerIp)
 	CCUserDefault:sharedUserDefault():setStringForKey("original_account_zone", originalServerZone)
 	CCUserDefault:sharedUserDefault():setIntegerForKey("original_account_port", originalPort)
 	CCUserDefault:sharedUserDefault():setStringForKey("original_account_game_uid", originalGameUid)
 	CCUserDefault:sharedUserDefault():setStringForKey("original_account_uuid", originAccountUuid)
 	CCUserDefault:sharedUserDefault():flush()

 	local serverInfo = data.serverInfo
 	local ip = serverInfo.ip
 	local zone = serverInfo.zone
 	local port = tonumber(serverInfo.port) or 8088
 	local gameUid = data.uid

 	CCUserDefault:sharedUserDefault():setStringForKey("account_ip", ip)
 	CCUserDefault:sharedUserDefault():setStringForKey("account_zone", zone)
 	CCUserDefault:sharedUserDefault():setIntegerForKey("account_port", port)
 	CCUserDefault:sharedUserDefault():setStringForKey("game_uid", gameUid)

 	if (CCCommonUtilsForLua:call("getIsUseDES")) then
        DESUserDefault:call("setValueForKey", "game_uid", gameUid)
	end
	
	SceneController:call("setChangeSceneType", BattleChangeType.Slaughter)
	CCUserDefault:sharedUserDefault():flush()
    GameController:call("ResetGame")	
end

--------------------------------
-- 请求观战
function BattlefieldController:reqAncestralOB()
	AncestralOBCmd.req()
end

-- 解析观战
function BattlefieldController:ackAncestralOB( data )
	self.v_ancestralState = 8 --BattleState.OB
end

--------------------------------
-- 请求将要离开先祖战场
function BattlefieldController:reqAncestralWillLeave()
	AncestralWillLeaveCmd.req()
end

-- 解析将要离开先祖战场
function BattlefieldController:ackAncestralWillLeave( data, force )
	self:pushAncestralResult(data, force)
end

--------------------------------
-- 请求退出先祖战场
function BattlefieldController:reqLeaveAncestral(  )
	Dprint("BattlefieldController:reqLeaveAncestral")
	AncestralLeaveCmd.req()
end

-- 获取免费士兵
function BattlefieldController:getFreeArmy()
	self.v_ancestralReinforceTime = 0
	AncestralGetArmyCmd.req()
end

--快捷聊天(队伍内)
function BattlefieldController:sendChat(msgId)
	utils.requestServer("ancestrial.teamChat",
    {
        {"msgId", CCString:create(msgId)}
    }, nil,
        function(tbl)
           
        end)
end

-- 解析退出先祖战场
function BattlefieldController:ackLeaveAncestral( data )
	if data == nil then return end
	if data.serverInfo == nil then return end

	CCSafeNotificationCenter:postNotification("removeAllHint")

	SceneController:call("clearShowBG")

 	local instance = WorldMapView:call("instance")
 	if instance then
 		instance:call("removeCover")
 	end

 	--原生界面打开或进程进入onpause后，就不做操作
    -- local scene = CCDirector:sharedDirector():getRunningScene()
    -- if cc.Texture2D:getIsOnPause() == false then
    -- 	local winSize = CCDirector:sharedDirector():getIFWinSize()
    --     local texture = cc.RenderTexture:create(winSize.width, winSize.height)
    --     texture:beginWithClear(0, 0, 0, 1.0)
    --     scene:visit()
    --     texture:endToLua()
    --     SceneController:call("setShowBG", texture)
   	-- end


 	local serverInfo = data.serverInfo
 	local ip = serverInfo.ip
 	local zone = serverInfo.zone
 	local port = tonumber(serverInfo.port) or 8088
 	local gameUid = data.uid

 	CCUserDefault:sharedUserDefault():setStringForKey("account_ip", ip)
 	CCUserDefault:sharedUserDefault():setStringForKey("account_zone", zone)
 	CCUserDefault:sharedUserDefault():setIntegerForKey("account_port", port)
 	CCUserDefault:sharedUserDefault():setStringForKey("game_uid", gameUid)

 	if (CCCommonUtilsForLua:call("getIsUseDES")) then
        DESUserDefault:call("setValueForKey", "game_uid", gameUid)
    end
	SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
    CCUserDefault:sharedUserDefault():flush()
    GameController:call("ResetGame")
end
-- ===========================================================================
--------------------------------
--[Push]等待确认参战
function BattlefieldController:pushAncestralWaitConfirm( data )
	self.v_ancestralState = 4 --BattleState.Confirm
	CCSafeNotificationCenter:postNotification("AncestralTrialView:refresh")
	local _dataTime = tonumber(data.time) or 0
	local _time = math.ceil(_dataTime / 1000)
	if _time > 0 then
		local view = Drequire('game.Battlefield.AncestralTrialGoView').create(_time)
		PopupViewController:addPopupView(view)
	end
end

--------------------------------
-- [Push]确认参战人数
function BattlefieldController:pushAncestralConfirmCount( data )
	self.v_ancestralCurPerson = tonumber(data.count) or 0
	if self.v_ancestralCurPerson > self.v_ancestralTotalPerson then
		self.v_ancestralCurPerson = self.v_ancestralTotalPerson
	end
	CCSafeNotificationCenter:postNotification("AncestralTrialLoading:refresh")
end

--------------------------------
-- [Push]等待进入战场
function BattlefieldController:pushAncestralWaitAccess( data )
	self:reqAncestralEnter()
end

--------------------------------
-- [Push]所有人信息
function BattlefieldController:pushAncestralAllInfo( data )
	if data then
		if data.live then
			self.v_ancestralCurPerson = tonumber(data.live) or 0
			if self.v_ancestralCurPerson < 0 then
				self.v_ancestralCurPerson = 0
			end
			CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateLive")
		end
		if data.userinfo then
			-- dump(data.userinfo, "data.userinfo")
			-- self.v_ancestralUsers = data.userinfo
			self:generateUserHashMap(data.userinfo)
			
			local player = self.v_ancestralUsersHashMap[self.v_playerUid]
			if player then
				self.v_ancestralSelfPoint = tonumber(player.point)
				self.v_ancestralSelfHp = player.hp
				self.v_ancestralSelfScore = tonumber(player.score) or 0
				self.v_ancestralSelfKill = player.kill
				if player.state == '0' then
					self.v_ancestralState = 7 --BattleState.Battle
				else 	-- 死亡或OB
					self.v_ancestralState = 8 --BattleState.OB
				end
				self.v_ancestralDeadTime = atoi(player.deadTime) / 1000
				self.v_ancestralReviveTime = atoi(player.reviveTime) / 1000
			end

			self:updateTeam(data.userinfo)

			CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updatePosInMinMap")
		end
	end
end

--------------------------------
-- [Push]更新玩家积分
function BattlefieldController:pushAncestralUserScore( data )
	--屏蔽积分
	if data and data.uid == self.v_playerUid then
		self.v_ancestralSelfScore = tonumber(data.score) or 0
		local _index = tonumber(data.tragetPoint) or -1
		CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateScore", CCInteger:create(_index))
	end
end

--------------------------------
-- [Push]更新玩家血量
function BattlefieldController:pushAncestralUserHp( data )
	if data then
		local _isHpReduce = false -- 是否血量减少
		if data.uid == self.v_playerUid then
			_isHpReduce = atoi(self.v_ancestralSelfHp) > atoi(data.hp)
			self.v_ancestralSelfHp = data.hp
			self.v_ancestralSelfPoint = tonumber(data.point)

			-- local _hp = tonumber(self.v_ancestralSelfHp) or 0
			-- if _hp <= 0 then
			-- 	local dialog = Drequire('game.Battlefield.AncestralTrialAskDialog')
			-- 	local view = dialog.create(T_HP_0)
			-- 	PopupViewController:addPopupView(view)
			-- end
		end

		local player = self.v_ancestralUsersHashMap[data.uid]
		if player then
			_isHpReduce = atoi(player.hp) > atoi(data.hp)
			player.hp = data.hp
			player.point = data.point

			if atoi(player.hp) > 0 then
				player.deadTime = 0
				player.reviveTime = 0
			end

			if player.allianceId == PlayerInfoController:getAllianceId() then
				CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateTeamHp")
			end
		end
		-- dump(self.v_ancestralUsers,"BattlefieldController:pushAncestralUserHp after")
		
		if _isHpReduce and data.point then
			if data.uid == self.v_playerUid then
				CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:showCityFireTip")
			end
			-- CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:playCityFire", CCInteger:create(tonumber(data.point)))
		end

		local ui = self.v_ancestralCoord2UI[data.point]
		if ui then
			ui:refreshHp(data.hp)
		end
	end
end

--------------------------------
-- 【Push】更新玩家击杀数
function BattlefieldController:pushAncestralUserKill( data )
	Dprint("BattlefieldController:pushAncestralUserKill")
	if data then
		if data.uid == self.v_playerUid then
			self.v_ancestralSelfKill = data.kill
			CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateKill")
		end

		local player = self.v_ancestralUsersHashMap[data.uid]
		if player then
			player.kill = data.kill
		end

		local ui = self.v_ancestralCoord2UI[data.point]
		if ui then
			ui:refreshKill(data.kill)
		end
	end
end

-- 【Push】更新玩家复活数据
function BattlefieldController:pushAncestralRevive(data)
	Dprint("BattlefieldController:pushAncestralRevive")
	if data then
		if data.uid == self.v_playerUid then
			self.v_ancestralDeadTime = atoi(data.deadTime) / 1000
			self.v_ancestralReviveTime = atoi(data.reviveTime) / 1000
		end

		local player = self.v_ancestralUsersHashMap[data.uid]
		if player then
			player.deadTime = data.deadTime
			player.reviveTime = data.reviveTime
		end

		local ui = self.v_ancestralCoord2UI[data.point]
		if ui then
			ui:refreshState(data.deadTime, data.reviveTime)
		end

		-- local map = WorldMapView:call("instance")
		-- if map then map:call("rebuildCityToStatus", atoi(data.point), -1) end
	end
end

-- 【Push】玩家是否正在被攻击
function BattlefieldController:pushAncestralBeAttack(data)
	local player = self.v_ancestralUsersHashMap[data.uid]
	if player then
		player.beAttack = data.beAttack
	end
end

-- 【Push】额外提示信息
function BattlefieldController:pushAncestralExtra(data)
	if data.monsterCnt then
		self.v_ancestralMonsterCnt = data.monsterCnt
	end
end

-- 【Push】大炮杀兵提示(不走邮件)
function BattlefieldController:pushAncestralArtillery(data)
	if data.isAtt and data.totalKill then
		local attacker = (data.isAtt == "1")
		local title = attacker and "9490044" or "9490045"
		local dialog = attacker and "52098382" or "52098383"
		local content = getLang(dialog, CC_ITOA_K(atoi(data.totalKill)))

		local dict = CCDictionary:create()
		dict:setObject(CCString:create("4"), "type")
		dict:setObject(CCString:create(getLang(title)), "title")
		dict:setObject(CCString:create(content), "desc")
		CCSafeNotificationCenter:postNotification("UIComponent::showBattleReportTip", dict)
	end
end

--------------------------------
-- [Push]即将燃烧的区域
function BattlefieldController:pushAncestralFireArea( data )
	if data then
		for i,v in ipairs(self.v_ancestralFireArea) do
			if v.area == data.area then
				return
			end
		end
		self.v_ancestralFireTime = math.ceil( tonumber(data.time) / 1000 )
		self.v_ancestralFireIndex = data.area
		table.insert(self.v_ancestralFireArea, data)
		CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:setFireArea")
		CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateBurning")
	end
end

--------------------------------
-- [Push]推送奖励
function BattlefieldController:pushAncestralReward( data )
	-- 变更士兵数量
	if data.army then
		local toast = {}
		local _armylist = GlobalData:call("shared"):getProperty("armyList") 
		local _armyIcon = ""
		
		for k,v in pairs(data.army) do
			local _armyInfo = _armylist[v.armyid]
			if _armyInfo then
				local free = _armyInfo:getProperty("free")
				if atoi(v.num) > free then
					table.insert(toast, {
								["name"] = _armyInfo:call("getName"), 
								["num"] = atoi(v.num) - free
							})
					_armyIcon = _armyInfo:call("getHeadIcon")
				end

				_armyInfo:setProperty("free", tonumber(v.num))
			end
		end

		if #toast > 0 then
			local paraStr = ""
			for _, data in ipairs(toast) do
				paraStr = string.join("", data.name, " x ", CC_CMDITOA(data.num), "	")
			end
			-- LuaController:flyHint("", "", getLang("671656", paraStr))

			local data = {["desc"] = getLang("671656", paraStr), ["icon"] = _armyIcon,}
			self:insertRewardTip(1, data)
		end
	end

	--道具奖励
	if data.itemArray then
		-- createTableFlyReward(data.itemArray, false)
		local rwdArr = luaToArray(data.itemArray)    
		RewardController:call("retReward", rwdArr)

		if data.itemArray[1] and data.itemArray[1].value then
			local itemId = data.itemArray[1].value.itemId
			local tInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
			if tInfo then
				local desc = getLang("671656", tInfo:call("getName"))
				local icon = CCCommonUtilsForLua:call("getIcon", itemId)

				local data = {["desc"] = desc, ["icon"] = icon}
				
				local showAni = true
				if itemId ~= "200002" then showAni = false end
				self:insertRewardTip(2, data, showAni)
			end
		end
	end

	--被掠夺道具
	if data.plunder then
		local itemId = data.plunder.itemId
		local num = data.plunder.num
		local tInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
		if tInfo then
			local paraStr = string.join("", tInfo:call("getName"), " x ", num) 
			local desc = getLang("52098406", paraStr)
			local icon = CCCommonUtilsForLua:call("getIcon", itemId)

			local data = {["desc"] = desc, ["icon"] = icon}
			self:insertRewardTip(6, data, false)
		end
	end

	--血量奖励
	if data.hp then
		local desc = getLang("52098361", data.hp)
		if atoi(data.hp) == 0 then
			--52098421=生命值已满
			desc = getLang("52098421")
		end
		local icon = "health_pubg.png"
		local data = {["desc"] = desc, ["icon"] = icon}
		self:insertRewardTip(5, data)
	end

	-- 变更作用号
	if data.effect then
		if self.v_ancestralEffect == nil then
			self.v_ancestralEffect = {}
		end

		for k, v in pairs(data.effect) do
			self.v_ancestralEffect[v.k] = v.v
		end
		
		CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:refreshBuffList")
		--新版提示
		for k, v in pairs(data.effect) do
			local data = self:getBuffDataByEffect(v.k)
			if data then
				local desc = getLang("671656", getLang(data.name))
				local icon = string.join("", data.icon, ".png")
				local data = {["desc"] = desc, ["icon"] = icon,}
				self:insertRewardTip(3, data)
			end
		end

		-- 设置世界奖励提示语
		if data.id ~= nil then -- 作用号对应的data ID
			if self.v_ancestralEffectTable == nil then
				self.v_ancestralEffectTable = CCCommonUtilsForLua:getGroupByKey("war_trial_world_buff")
			end
			
			local _data = self.v_ancestralEffectTable[tostring(data.id)]
			if _data then
				local dict = CCDictionary:create()
				dict:setObject(CCString:create(getLang('3200063')), "title")	--3200063=世界奖励
				local _dialogIDs = string.split(_data.dialog, ';')
				local _para1s = string.split(_data.para1, ';')
				local _units = string.split(_data.unit, ';')
				local _text = ''
				for i=1, #_dialogIDs do
					if _para1s[i] then
						local _param = _para1s[i]
						if _units and _units[i] == '1' then
							_param = _param .. '%'
						end
						_text = _text .. getLang(_dialogIDs[i], _param)
					else
						_text = _text .. getLang(_dialogIDs[i])
					end
				end
				dict:setObject(CCString:create(_text), "text")
				dict:setObject(CCString:create(_data.color), "color")
				CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:showWorldHint", dict)
			end
		end
	end
end

--------------------------------
-- [Push]击杀信息
function BattlefieldController:pushAncestralKillInfo( data )
	if data then
		self.v_ancestralKillInfo = data
		CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:animKillInfo")
	end
end

--------------------------------
-- [Push]同步point
function BattlefieldController:pushAncestralSynPoint( data )
	if data then
		local player = self.v_ancestralUsersHashMap[data.uid]
		if player then
			player.point = data.point
			
			if self.v_playerUid == data.uid then
				self.v_ancestralSelfPoint = data.point
				CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateBurning")
			end
		end

		CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updatePosInMinMap")
	end
end

--------------------------------
-- [Push]同步当前存活数
function BattlefieldController:pushAncestralSynLive( data )
	if data then
		self.v_ancestralCurPerson = tonumber(data.live) or 0
		if self.v_ancestralCurPerson < 0 then
			self.v_ancestralCurPerson = 0
		end
		CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateLive")
	end
end

--------------------------------
-- [Push]结算
function BattlefieldController:pushAncestralResult( data, force )
	if data then
		PopupViewController:call("removeAllPopupView")
		local _count = 0
		if data.fightNum then
			_count = self.v_ancestralMaxReward - tonumber(data.fightNum)
		end

		if atoi(data.rank) == -1 then
			if force then
				self:reqLeaveAncestral()
			else
				local dialog = Drequire('game.Battlefield.AncestralTrialAskDialog')
				local view = dialog.create(T_HP_0)
				PopupViewController:addPopupView(view)
			end
		else
			local view = Drequire('game.Battlefield.AncestralResultViewNew').new(data)
			PopupViewController:addPopupView(view)
		end
	end
end
-- ===========================================================================

--------------------------------
--获取精英boss buff描述
function BattlefieldController:generateBossBuffText( bossId )
	local buffText = ""

	local buffDes = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", bossId, "buff_des")
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", bossId, "para1")
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", bossId, "para2")
	local unit = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", bossId, "unit")
	local duration = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", bossId, "duration_time")

    local bsolts = splitString(buffDes, "|")
    local p1solts = splitString(para1, "|")
    local p2solts = splitString(para2, "|")
    local usolts = splitString(unit, "|")

    if table.getn(bsolts) == table.getn(p1solts) 
        and table.getn(p1solts) == table.getn(p2solts) 
        and table.getn(p2solts) == table.getn(usolts) then

        for index, des in ipairs(bsolts) do
            local p1 = p1solts[index]
            local p2 = p2solts[index]
            if usolts[index] == BattlefieldUnitType.Percentum then
                p2 = CC_CMDITOA(p2) .. "%"
            elseif usolts[index] == BattlefieldUnitType.Absolute then
                p2 = CC_CMDITOA(p2)
            end
            buffText = buffText .. getLang(des, duration, getLang(p1), p2)
            buffText = buffText .. "\n"
        end       
	end
	return buffText
end
-- ===========================================================================

--------------------------------
-- [Push]boss出现或者击杀推送
function BattlefieldController:pushAncestralBossData( data )
	if data and data.id then
		self.v_ancestralBossData = self.v_ancestralBossData or {}

		local replace = false
		for index, value in ipairs(self.v_ancestralBossData) do
			if data.uid == value.uid then
				self.v_ancestralBossData[index] = data
				replace = true
				break
			end
		end

		if replace == false then
			table.insert(self.v_ancestralBossData, data)
		end
		CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateBtnBuff")

		local monsterId = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", data.id, "monsterId")
		local monsterName = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", monsterId, "name")
		local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", data.id, "icon") .. ".png"

		if data.state == BattlefieldBossState.Appear then
			local tilePos = WorldController:call('getPointByIndex', atoi(data.index))
			local location = "(" .. tilePos.x .. "," .. tilePos.y .. ")"
			local dict = CCDictionary:create()
			dict:setObject(CCString:create("3200144"), "msgId")

			local params = CCDictionary:create()
			local para = CCArray:create()
			para:addObject(CCString:create(data.index))
			params:setObject(para, "para")
			params:setObject(CCString:create("3200144"), "msgId")
			dict:setObject(params, "params");
			
			local _worldTime = GlobalData:call("shared"):call("getWorldTime") 
			_worldTime = _worldTime * 1000
			_worldTime = GlobalData:call("shared"):call("renewTime", _worldTime)

			local _time = _worldTime + 1000 * 60
			--3200144={0}已经进入战场，坐标{1}，快去击败他吧！（{0}对应field_monster表中怪物的名字，坐标{1}服务传过来）
			CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, getLang("3200144", getLang(monsterName), location), FlyHintType.FLY_HINT_SYSTEM, icon, dict)
		elseif data.state == BattlefieldBossState.Dead then
			--3200145={0}消灭了{1}！（{0}服务器传过来玩家的名字，{1}对应field_monster表中怪物的名字）
			--3200146={0}获得了以下属性加成！（{0}服务器传过来玩家的名字）
			--3200143={0}秒内{1}提升{2} （{0}对应 war_trial_boss中的duration_time，{1}对应 war_trial_boss中的para1，是文本，{2}对应 war_trial_boss中的para2，单位对应unit）
			local title = getLang("3200145", data.name, getLang(monsterName))
			local text = getLang("3200146", data.name) .. "\n"
			text = text .. self:generateBossBuffText(data.id)
			Dprint("updateBossData4tip title, text", title, text)
			local dict = CCDictionary:create()
			dict:setObject(CCString:create(title), "title")
			dict:setObject(CCString:create(text), "text")
			CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:showBossHint", dict)
		end
	end
end
-- ===========================================================================

--------------------------------
-- [Push]boss增益推送
function BattlefieldController:pushAncestralBossBuff( data )
	if data then
		self.v_ancestralBossBuff = self.v_ancestralBossBuff or {}

		for index, buff in ipairs(data) do
			self.v_ancestralBossBuff[buff.k] = buff
		end
	end
end
-- ===========================================================================

--获取主UI显示数据
function BattlefieldController:getUIShowData4Boss()
	local showData = {}
	if self.v_ancestralBossData then
		local now = GlobalData:call("getTimeStamp")
		for index, value in ipairs(self.v_ancestralBossData) do
			if now < atoi(value.endTime) then
				table.insert(showData, value)
			end
		end

		local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local _playerUid = _playerInfo:getProperty("uid")
		-- 将自己排在最前面
		table.sort( showData, function( a, b )
			return a.uid == _playerUid
		end )
	end
	return showData
end

--精英怪出现提示
function BattlefieldController:updateBossData4tip()
	if self.v_ancestralBossSetting and self.v_ancestralRealBattleStartTime then
		for i,v in ipairs(self.v_ancestralBossSetting) do
			if v.hint == nil then
				-- 战场里已经经过的时间
				local _pass = GlobalData:call("getTimeStamp") - self.v_ancestralRealBattleStartTime	
				-- 战场里生成精英怪的时间
				local _bornTime = tonumber(v.time) or 0
				if _pass < _bornTime then
					-- 生成精英怪的id和数量
					local _data = string.split(v.data, ';')
					if #_data == 2 then
						local _promptTime = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", _data[1], "promptTime")
						-- 生成精英怪的提示时间点
						local _hintTime = _bornTime - (tonumber(_promptTime) or 0)
						local _diffTime = _pass - _hintTime
						Dprint("BattlefieldController:updateBossData4tip", v.data, _pass, _bornTime, _promptTime, _hintTime, _diffTime)
						if _diffTime >= 0 then
							v.hint = 1
							local _monsterId = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", _data[1], "monsterId")
							local _monsterName = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", _monsterId, "name")
							--3200141={0}秒后，{1}会进入战场
							local _title = getLang("3200141", _bornTime - _pass, _data[2]..'x'..getLang(_monsterName))
							--3200142=消灭{0}，获得强大的属性加成！
							local _text = getLang("3200142", getLang(_monsterName))

							local dict = CCDictionary:create()
							dict:setObject(CCString:create(_title), "title")
							dict:setObject(CCString:create(_text), "text")
							CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:showBossHint", dict)
							break
						end
					end
				else
					v.hint = 1
				end
			end
		end
	end
end

-- 生成玩家hashmap用于同步数据
function BattlefieldController:generateUserHashMap(users)
	self.v_ancestralUsersHashMap = self.v_ancestralUsersHashMap or {}
	-- dump(users, "generateUserHashMap")
	for _, v in ipairs(users or {}) do
		self.v_ancestralUsersHashMap[v.uid] = v
	end
end

-- 处理C++调用
function BattlefieldController:fireEventRef( key, dict )
	-- Dprint('BattlefieldController:fireEvenntRef key='..key)
	if key == "addUI" then
		Dprint('BattlefieldController:fireEvenntRef key='..key)
		local node = dict:objectForKey("node")
		if node then
			local view = Drequire('game.Battlefield.AncestralTrialMainUI'):create()
			node:addChild(view)
		end
	elseif key == "initData" then
		local data = dictToLuaTable(dict)
		-- dump(data, 'BattlefieldController:fireEvenntRef key='..key)
		self.v_ancestralBossSetting = {{},{}}
		
		if data.battle then
			self.v_ancestralTotalPerson = data.battle.total
			self.v_ancestralCurPerson = tonumber(data.battle.live) or 0
			if self.v_ancestralCurPerson < 0 then
				self.v_ancestralCurPerson = 0
			end
			self.v_ancestralRealBattleStartTime = math.ceil(tonumber(data.battle.starttime) / 1000)
			self.v_ancestralBattleStartTime = math.ceil(tonumber(data.battle.starttime) / 1000) - 3
			self.v_ancestralPeaceEndTime = math.ceil(tonumber(data.battle.peacetime) / 1000)
			self.v_ancestralBattleEndTime = math.ceil(tonumber(data.battle.endtime) / 1000)
		end

		if data.war_trial_setting then
			for i,v in ipairs(data.war_trial_setting) do
				if v.name == 'war_trail_help' then
					self.v_ancestralSetting = v
				elseif v.name == 'war_trail_info' then
					self.v_ancestralMapSize = tonumber(v.k1) or 63
					self.v_ancestralLimitCityLv = tonumber(v.k4) or 0
				elseif v.name == 'at_scene' then
					self.v_ancestralMapFieldDiameter = atoi(v.k2) * 2 + 1
					self.v_ancestralMapFieldCenter = string.split(v.k3, '|') or {}
					self.v_ancestralMaxReward = tonumber(v.k6) or 0
				elseif v.name == 'war_trail_vote' then
					self.v_ancestralVote.desc = v.k1
					self.v_ancestralVote.options = string.split(v.k2, ';') or {}
					self.v_ancestralVote.reward = v.k3
				elseif v.name == 'war_elite_boss_client' then
					self.v_ancestralBossSetting[1].data = v.k1
					self.v_ancestralBossSetting[2].data = v.k2
				elseif v.name == 'war_elite_boss_time' then
					self.v_ancestralBossSetting[1].time = v.k1
					self.v_ancestralBossSetting[2].time = v.k2
				elseif v.name == 'war_Initial_value' then
					self.v_ancestralArmyLimit = tonumber(v.k2) or 50000
					self.v_ancestralBulletLimit = tonumber(v.k3) or 10
					self.v_ancestralDeadDuation = tonumber(v.k6) or 30
					self.v_ancestralReviveDis = tonumber(v.k7) or 5
					self.v_ancestralReviveDuration = tonumber(v.k8) or 15

					local slot = splitString(v.k4, "|")
					for _, str in ipairs(slot) do
						local slot1 = splitString(str, ";")
						if #slot1 == 2 and slot1[1] == "200002" then
							self.v_ancestralTpLimit = atoi(slot1[2])
							break
						end
					end
				elseif v.name == 'war_InitialMap_value' then	
					self.v_ancestralEnemyDis = tonumber(v.k1) or 15
					self.v_ancestralReinforceInterval = tonumber(v.k2) or 10
					self.v_ancestralMinMonsterArmy = tonumber(v.k3) or 100
					self.v_ancestralMarchRate1 = tonumber(v.k4) or 30
					self.v_ancestralMarchRate2 = tonumber(v.k5) or 50
				elseif v.name == "war_trail_monster_time" then
					self.v_ancestralMonsterRefreshK1 = atoi(v.k1) + self.v_ancestralRealBattleStartTime
					self.v_ancestralMonsterRefreshK2 = atoi(v.k2) + self.v_ancestralRealBattleStartTime
					self.v_ancestralMonsterRefreshK3 = atoi(v.k3) + self.v_ancestralRealBattleStartTime
					self.v_ancestralMonsterRefreshK4 = atoi(v.k4) + self.v_ancestralRealBattleStartTime
				end
			end
		end
		Dprint("BattlefieldController:fireEvenntRef size=",self.v_ancestralMapSize,self.v_ancestralLimitCityLv,self.v_ancestralMaxReward)

		if data.firearea then
			self.v_ancestralFireArea = data.firearea
		else
			self.v_ancestralFireArea = {}
		end

		if self.v_ancestralEffect == nil then
			self.v_ancestralEffect = {}
		end
		if data.effect then
			for k,v in pairs(data.effect) do
				self.v_ancestralEffect[v.k] = v.v
			end
			CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:refreshBuffList")
		else
			self.v_ancestralEffect = {}
		end

		if data.monster then
			self.v_ancestralBossData = data.monster
		else
			self.v_ancestralBossData = {}
		end

		if data.bossBuff then
			self.v_ancestralBossBuff = {}
			for _, buff in ipairs(data.bossBuff) do
				self.v_ancestralEffect[buff.k] = buff
			end
		end

		-- if not self.v_ancestralBossXmlData then
		-- 	self.v_ancestralBossXmlData = {}

		-- 	local xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_boss")
		-- 	for index, value in ipairs4ScatteredT(xmlData) do
		-- 		table.insert(self.v_ancestralBossXmlData, value)
		-- 	end
		-- end

		self.msgList = data.list or {}
		self.chatRule = {
			showCd = atoi(data.showCd),
			chatCd = atoi(data.chatCd),
			mgr = self,
			notifyKey = "msg.pubg.teamChat",
		}

		if data.user then
			-- dump(data.user, "data.user")
			self:generateUserHashMap(data.user)

			self.v_ancestralSelfHp = 0
			self.v_ancestralSelfScore = 0
			self.v_ancestralSelfKill = 0

			local player = self.v_ancestralUsersHashMap[self.v_playerUid]
			if player then
				self.v_ancestralSelfPoint = tonumber(player.point)
				self.v_ancestralSelfHp = player.hp
				self.v_ancestralSelfScore = tonumber(player.score) or 0
				self.v_ancestralSelfKill = player.kill
				if player.state == '0' then
					self.v_ancestralState = 7 --BattleState.Battle
				else 	-- 死亡或OB
					self.v_ancestralState = 8 --BattleState.OB
				end
				self.v_ancestralDeadTime = atoi(player.deadTime) / 1000
				self.v_ancestralReviveTime = atoi(player.reviveTime) / 1000
			end

			self:updateTeam(data.user)
		end

		if data.extra then self:pushAncestralExtra(data.extra) end

		CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:refresh")
		CCSafeNotificationCenter:postNotification("AncestralTrialScoreCell:refresh")
	elseif key == "getCastleUI" then
		local _uid = dict:valueForKey('uid'):getCString()

		local player = self.v_ancestralUsersHashMap[_uid]
		if player then
			local ui = Drequire("game.Battlefield.CastleUI").new(atoi(player.point), player.allianceId, _uid)
			ui:refreshKill(player.kill)
			ui:refreshHp(player.hp)
			ui:refreshState(player.deadTime, player.reviveTime)
			dict:setObject(ui, "UI")
			dict:setObject(ui.batchNode, "batchNode")
			dict:setObject(ui.unBatchNode, "unBatchNode")
			dict:setObject(CCString:create(player.hp), "HP")

			if _uid == self.v_playerUid and ArmyController:call("getInstance"):call("getTotalArmyMan") == 0 then
				self:showSoilderBtn()
			end
		end
	elseif key == "isOB" then
		-- 开战前准备阶段也认为是观察模式
		local _nowStamp = GlobalData:call("getTimeStamp")
		if  _nowStamp < self.v_ancestralBattleStartTime + 4 then
			dict:setObject(CCString:create('1'), "isOB")
		else
			local _hp = atoi(self.v_ancestralSelfHp)
			--尝试修复点击地格没反应的问题
			if _hp > 0 then return end
			--死亡|复活倒计时视作ob
			if _hp <= 0 or self.v_ancestralState == 8  then	--8:BattleState.OB
				dict:setObject(CCString:create('1'), "isOB")
			end
		end
	elseif key == "isShowWatch" then
		if dict:objectForKey('isShow') then
			local _isShow = dict:valueForKey('isShow'):intValue()
			CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateWatch", CCInteger:create(_isShow))
		end
	elseif key == "showMonsterIntro" then
		local view = Drequire("game.Battlefield.AncestralMonsterIntro").new()
		PopupViewController:addPopupView(view)
	elseif key == "quickAttackMonster" then
		local data = dictToLuaTable(dict)
		self:quickAttackMonster(atoi(data.point))
	else
		
	end
end

local function sortMethod(t1, t2)
	if t1.mark == t1.mark then
		return atoi(t1.state) < atoi(t2.state)
	else
		return t1.mark < t2.mark
	end
end

--更新队伍数据
function BattlefieldController:updateTeam(users)
	local alliUuid = PlayerInfoController:getAllianceId()

	self.v_ancestralTeam = {}
	for _, user in pairs(self.v_ancestralUsersHashMap) do
		if user.allianceId == alliUuid then
			if user.uid == self.v_playerUid then
				user.mark = 1
			else
				user.mark = 0
			end
			table.insert(self.v_ancestralTeam, user)
		end
	end

	if #self.v_ancestralTeam > 1 then
		table.sort(self.v_ancestralTeam, sortMethod)
	end

	CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:updateTeam")
end

--击杀野怪获得大炮
function BattlefieldController:showArtilleryToast(artilleryId, num)
	local _serverType = GlobalData:call("shared"):getProperty("serverType")
	if _serverType == ServerType.SERVER_ANCESTRAL then
		local artilleryData = require("game.artillery.ArtilleryManager").getArtilleryData(artilleryId)
		if sizen(artilleryData) > 0 then
			local add = atoi(num) - atoi(artilleryData.num)
			if add > 0 then
				local paraStr = getLang(artilleryData.name)
				paraStr = string.join("", paraStr, " x ", add)
				-- LuaController:flyHint("", "", getLang("671656", paraStr))
				
				CCLoadSprite:call("loadDynamicResourceByName", "artillery_face")
				local desc = getLang("671656", paraStr)
				local icon = CCCommonUtilsForLua:call("getIcon", artilleryId)
				local data = {["desc"] = desc, ["icon"] = icon}
				self:insertRewardTip(4, data)
			end
		end
	end
end

--获取buff数据
function BattlefieldController:getBuffDataByEffect(num)
	if not self.v_ancestralEffectData then
		self.v_ancestralEffectData = {}

		local xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_buff")
		-- dump(xmlData, "war_trial_buff")
		for k, v in pairs(xmlData) do
			self.v_ancestralEffectData[v.effect] = v
		end
	end

	return self.v_ancestralEffectData[num]
end

--点绑定ui
function BattlefieldController:bindUI(point, ui)
	self.v_ancestralCoord2UI[tostring(point)] = ui
end

--点解绑ui
function BattlefieldController:unbindUI(point)
	self.v_ancestralCoord2UI[tostring(point)] = nil
end

function BattlefieldController:showSoilderBtn()
	local now = getTimeStamp()

	if now > self.v_ancestralReinforceTime then
		self.v_ancestralReinforceTime = now + self.v_ancestralReinforceInterval
	end
end

function BattlefieldController:hideSoilderBtn()
	self.v_ancestralReinforceTime = 0

	-- local cityIndex = WorldController:call("getSelfCityIndex")
	-- local ui = self.v_ancestralCoord2UI[tostring(cityIndex)]
	-- if ui then
	-- 	ui:hideSoilderBtn()
	-- end
end

function BattlefieldController:insertRewardTip(rType, data, showAni)
	if showAni == nil then showAni = true end

	self.rType = rType
	self.rewardData = data
	self.showAni = showAni

	CCSafeNotificationCenter:postNotification("AncestralRewardTip:finish")
	CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:showRewardTip")
end

function BattlefieldController:getRewardTipData()
	return self.rType, self.rewardData, self.showAni
end

function BattlefieldController:addQuickAttackData(uid)
	local tmpBattleInfo = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
	self.v_quickAttackMap[uid] = tmpBattleInfo
end

function BattlefieldController:isQuickDataExist(uid)
	if self.v_quickAttackMap[uid] then
		return true
	else
		return false
	end
end

function BattlefieldController:quickAttack(uid, pointId)
	local maxMarchNum = WorldController:call("getInstance"):call("getMaxMarchCount")
    local nowMarchNum = WorldController:call("getInstance"):call("getCurrentMarchCount") 

	if nowMarchNum >= maxMarchNum then
		LuaController:flyHint("", "", getLang("52098358"))
		return
	end

	TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", {})
    TroopsController:call("getInstance"):setProperty("m_tmpBattleInfos", {})
    TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", {})

	local armyList = GlobalData:call("shared"):getProperty("armyList") 
	local freeMap = {}
	for armyId, armyInfo in pairs(armyList) do
        if armyInfo:getProperty("free") > 0 and armyInfo:getProperty("isArmy") then
			freeMap[armyId] = armyInfo:getProperty("free")
		end
	end

	TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", freeMap)
               
	local total = 0
	local battleInfo = self.v_quickAttackMap[uid]
	for armyId, num in pairs(battleInfo) do
		total = total + atoi(num)
	end

	local freeArr = {}

	local freeTotal = 0
	for armyId, num in pairs(freeMap) do
		freeTotal = freeTotal + atoi(num)
		table.insert(freeArr, {["armyId"] = armyId, ["num"] = num})
	end

	if freeTotal < total then
		LuaController:flyHint("", "", getLang("52098357"))
		return
	end

	local temp = 0

	for _, data in ipairs(freeArr) do
		local armyId = data.armyId
		local num = data.num

		if num > total then
			temp = total
		else
			temp = num
		end
		TroopsController:call("updateTmpBattleData", armyId, temp, armyId, false)
		
		total = total - temp
		if total == 0 then break end
	end

	local arr = getCanMarchHeroId()
	local tbl = arrayToLuaTable(arr)
	local generalId = ""

	if #tbl > 0 then
		generalId = tbl[1]
	end

	local dict = CCDictionary:create()
    local soldierDict = TroopsController:call("getInstance"):call("saveBattle")
	dict:setObject(soldierDict, "soldier")
	dict:setObject(CCInteger:create(1), "haveOwner")
	dict:setObject(CCInteger:create(atoi(pointId)), "targetIndex")
	WorldMapView:call("instance"):call("afterMarchDeploy", dict, -1, "", WorldCityType.CityTile, false, generalId)

	return true
end

function BattlefieldController:isPointBurning(pointId)
	self.area2bound = self.area2bound or {}

    local radius = (self.v_ancestralMapFieldDiameter - 1) / 2
    local _selfPoint = WorldController:call("getPointByIndex", atoi(pointId))
    
    for i, v in ipairs(self.v_ancestralFireArea or {}) do
        if not self.area2bound[v.area] then
            local _centerStr = self:getMapFieldCenterPoint(v.area)
            if _centerStr then
                local _centerList = string.split( _centerStr, ';' )
                if #_centerList == 2 then
                    local _pointX = atoi(_centerList[1])
                    local _pointY = atoi(_centerList[2])
            
                    self.area2bound[v.area] = 
                    {
                        ["left"] = _pointX - radius,
                        ["right"] = _pointX + radius,
                        ["bottom"] = _pointY - radius,
                        ["top"] = _pointY + radius,
                    }
                end
            end
        end

        if self.area2bound[v.area] then
            if _selfPoint.x >= self.area2bound[v.area].left
                and _selfPoint.x <= self.area2bound[v.area].right
                and _selfPoint.y >= self.area2bound[v.area].bottom
                and _selfPoint.y <= self.area2bound[v.area].top then
                return true
            end
        end
    end

    return false
end

function BattlefieldController:quickAttackMonster(pointId)
	if self:isPointBurning(pointId) then
		LuaController:flyHint("", "", getLang("52098404"))
		return 
	end

	local maxMarchNum = WorldController:call("getInstance"):call("getMaxMarchCount")
    local nowMarchNum = WorldController:call("getInstance"):call("getCurrentMarchCount") 

	if nowMarchNum >= maxMarchNum then
		LuaController:flyHint("", "", getLang("52098358"))
		return
	end

	TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", {})
    TroopsController:call("getInstance"):setProperty("m_tmpBattleInfos", {})
    TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", {})

	local armyList = GlobalData:call("shared"):getProperty("armyList") 
	local freeMap = {}
	for armyId, armyInfo in pairs(armyList) do
        if armyInfo:getProperty("free") > 0 and armyInfo:getProperty("isArmy") then
			freeMap[armyId] = armyInfo:getProperty("free")
		end
	end

	TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", freeMap)
	
	local temp = 0
	local marchNum = 0
	local total = self.v_ancestralMinMonsterArmy

	local freeArr = {}

	for armyId, num in pairs(freeMap) do
		table.insert(freeArr, {["armyId"] = armyId, ["num"] = num})
	end

	local function sort(a1, a2)
		local a1Info = GlobalData:call("getArmyInfoById", a1.armyId)
		local a2Info = GlobalData:call("getArmyInfoById", a2.armyId)

		local s1 = a1Info and a1Info:call("getSpeed") or 0
		local s2 = a2Info and a2Info:call("getSpeed") or 0

		return s2 < s1
	end

	if #freeArr > 1 then table.sort(freeArr, sort) end

	for _, data in ipairs(freeArr) do
		local armyId = data.armyId
		local num = data.num

		if num > total then
			marchNum = marchNum + total
			temp = total
		else
			marchNum = marchNum + num
			temp = num
		end
		TroopsController:call("updateTmpBattleData", armyId, temp, armyId, false)
		
		total = total - temp
		if total == 0 then break end
	end

	if marchNum == 0 then
		LuaController:flyHint("", "", getLang("102151"))
		return
	end

	local dict = CCDictionary:create()
    local soldierDict = TroopsController:call("getInstance"):call("saveBattle")
	dict:setObject(soldierDict, "soldier")
	dict:setObject(CCInteger:create(0), "haveOwner")
	dict:setObject(CCInteger:create(atoi(pointId)), "targetIndex")
	WorldMapView:call("instance"):call("afterMarchDeploy", dict, -1, "", 0, false, "")

end

return BattlefieldController
