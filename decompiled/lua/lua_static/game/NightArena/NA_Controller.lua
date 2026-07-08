--[[ 
    决战暗影岛
    @author: Awen
 ]]
local NA_Controller = class("NA_Controller")
local instance = instance or nil

function NA_Controller.getInstance()
    if not instance then 
        instance = NA_Controller.new() 
        guiCommonGlobal.controllerAutoPurge(instance)
    end
    return instance
end

function NA_Controller:purge(  )
	self.m_topPlayerInfo = nil
    self.PlayerInfo = nil
end

-- 处理C++调用
function NA_Controller:fireEventRef( key, dict )
    if key == "getCastleUI" then
        local uid = dict:valueForKey('uid'):getCString()
        if string.isNilOrEmpty(uid) == false then
            local ui = Drequire("game.NightArena.NA_CastleUI").new(uid)
            dict:setObject(ui, "UI")
            dict:setObject(ui.batchNode, "batchNode")
            dict:setObject(ui.unBatchNode, "unBatchNode")
        end
    elseif key == "bagData" then
        self:reqBagShow()
    elseif key == "isTopPlayer" then
        local uid = dict:valueForKey('uid'):getCString()
        if string.isNilOrEmpty(uid) == false and self:isAdoreOpen() then
            local oneInfo = self.PlayerInfo[uid]
            dict:setObject(CCInteger:create(atoi(oneInfo.topPlayer)), "topPlayer")
        end
    elseif key == "openAdoreView" then
        self:openAdoreView(true)
    elseif key == "getAdoreName" then
        local uid = dict:valueForKey('uid'):getCString()
        if string.isNilOrEmpty(uid) == false and self:isAdoreOpen() then
            local adoreName = self:getAdoreName(uid)
            dict:setObject(CCString:create(adoreName), "adoreName")
        end
    end
end

-- 是否在战场服
function NA_Controller:isInNightServer()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    return serverType == ServerType.SERVER_NIGHT_ARENA or serverType == ServerType.SERVER_NIGHT_ARENA_TEST
end

function NA_Controller:createUIIcon()
    if self:isInNightServer() then
        -- [左下]退出图标
        UiCompoentControoller.getIconEvent():emit({icon_cfg = {iconName = "game.NightArena.NA_ExitIcon", iconType = 5}, eventType = "create"})

        -- [左下]增益图标
        UiCompoentControoller.getIconEvent():emit({icon_cfg = {iconName = "game.NightArena.NA_BuffIcon", iconType = 5}, eventType = "create"})
        
        -- [右上]排行榜图标
        UiCompoentControoller.getIconEvent():emit({icon_cfg = {iconName = "game.NightArena.NA_RankIcon", iconType = 6, order = 2}, eventType = "create"})
        
        -- [右上]蓄力图标
        UiCompoentControoller.getIconEvent():emit({icon_cfg = {iconName = "game.NightArena.NA_VSIcon", iconType = 6, order = 1}, eventType = "create"})
        
        -- [中上]蓄力进度
        UiCompoentControoller.getIconEvent():emit({icon_cfg = {iconName = "game.NightArena.NA_VSProcess", iconType = 4}, eventType = "create"})

        -- [右上]崇拜功能入口
        if self:isAdoreOpen() then
            UiCompoentControoller.getIconEvent():emit({icon_cfg = {iconName = "game.NightArena.NA_AdoreIcon", iconType = 6, order = 3}, eventType = "create"})
        end
    end
end

function NA_Controller:isAdoreOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('nfight_worship')
end

--- 解锁条件检查：未配置或为空时不约束，配置存在时按散落条件判定
function NA_Controller:isUnlockConditionMet()
    local UnlockConditionSettingStore = require("unlock_system.UnlockConditionSettingStore")
    local scatter = UnlockConditionSettingStore.getScatterByName("n_fight_unlock_condition")
    if scatter == "" then
        return true
    end
    local UnlockController = require("unlock_system.UnlockController")
    return UnlockController.getInstance():checkWithDetail({
        feature_key = "n_fight_unlock_condition",
        scatter_spec_detail = scatter,
    }) == true
end

function NA_Controller:openHallView()
    if isFunOpenByKey("n_fight") then
        if not self:isUnlockConditionMet() then
            return
        end
        local view = Drequire('game.NightArena.NA_HallView').create()
        PopupViewController:addPopupInView(view)
    else
        YesNoDialog:show(getLang("E100329"))--E100329=该活动尚未开启，敬请期待
    end
end

function NA_Controller:openMatchingView(data)
    local view = Drequire('game.NightArena.NA_MatchingView').create(data)
    PopupViewController:addPopupView(view)
end

function NA_Controller:openRankView(isExit)
    local view = Drequire('game.NightArena.NA_RankView').create(isExit)
    PopupViewController:addPopupView(view)
end

function NA_Controller:openVSView(isResult)
    local view = Drequire('game.NightArena.NA_VSView').create(isResult)
    PopupViewController:addPopupView(view)
end

function NA_Controller:openQuitView()
    local view = Drequire('game.NightArena.NA_QuitView').create()
    PopupViewController:addPopupView(view)
end

function NA_Controller:openAdoreView(fromTile)
    local view = Drequire('game.NightArena.NA_AdoreView'):create(fromTile)
    PopupViewController:addPopupView(view)
end

--[[ 打开活动面板获取活动数据
    nfight.data

	actInfos	array
			type	活动id
			cost	消耗金币0表示不消耗
			nameId	活动名字多语言
            levelWithStar   等级限制
	actId		本期活动id
	startTime	开始时间
	signEndTime	报名结束时间
	fightEndTime	战斗结束时间
    restTime    商店兑换倒计时
 ]]
function NA_Controller:reqData()
    self.hasReqEnterBattle = false
    utils.requestServer("nfight.data",nil,nil,function ( tbl )
        self.ActInfos = tbl.actInfos
        self.ActId = tbl.actId                      --本期活动id
        self.StartTime = atoi(tbl.startTime) / 1000         --开始时间
        self.SignEndTime = atoi(tbl.signEndTime) / 1000     --报名结束时间
        self.FightEndTime = atoi(tbl.fightEndTime) / 1000   --战斗结束时间
        self.NextSignTime = atoi(tbl.nextSignTime) / 1000   --下一场报名时间
        self.RestTime = atoi(tbl.restTime) / 1000           --商店兑换截止时间
        self.ShopScore = atoi(tbl.shopScore)                --商店积分
        self.Status = atoi(tbl.status)                      --0匹配中，1准备中 2游戏中 -1无匹配
        self.sumScore = atoi(tbl.sumScore)                --已经获得的累计积分
        self.maxScore = atoi(tbl.maxScore)                --策划配置的积分上限
        CCSafeNotificationCenter:postNotification("NA_HallView:refreshView")

        if self.Status == 2 and atoi(tbl.crossleave) == 0 then--游戏中
            self:reqEnterBattle()
        end
    end)
end

--[[ 加入活动
    nfight.joinGame	加入活动
	请求参数
	    matchType	参加那个比赛

	放回参数
	    succ		true表示加入成功，如果成功服务器会有推送消息
 ]]
function NA_Controller:reqJoinGame(type)
    local info = self.ActInfos[type]
    if info then
        local level = atoi(info.levelWithStar)
        local cityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
        if level > cityLv then
            LuaController:flyHint("", "", getLang("52376283"))  --52376283=等级不足，无法匹配！
            return
        end

        local treatList = GlobalData:call("shared"):getProperty("treatList")
        for _,v in pairs(treatList or {}) do
            if v:getProperty("dead") > 0 then
                LuaController:flyHint("", "", getLang("52376282"))  --52376282=匹配失败！请先治疗伤兵
                return
            end
        end

        local current = WorldController:call("getCurrentMarchCount")
        local max = WorldController:call("getMaxMarchCount")
        if current >= max then
            LuaController:flyHint("", "", getLang("9200954"))   --9200954=您有部队未返回城内，无法进行跨服操作
            return
        end

        local cost = atoi(info.cost)
        if cost > 0 and cost > GlobalData:call("getPlayerInfo"):getProperty("gold") then
            LuaController:flyHint("", "", getLang("E100001"))  --E100001=金币不足
            YesNoDialog:call("gotoPayTips")
            return
        end

        utils.requestServer("nfight.joinGame", { {"matchType",CCInteger:create(info.type)} }, nil,function ( tbl )
            self:openMatchingView(tbl)
        end)
    end
end

--[[ 退出活动，如果已经开始会退出失败
    nfight.exitGame	
	succ	true表示退出成功
 ]]
function NA_Controller:reqExitGame()
    utils.requestServer("nfight.exitGame",nil,nil,function ( tbl )
        self.Status = -1
        CCSafeNotificationCenter:postNotification("NA_HallView:refreshView")
    end)
end

-- 进入跨服
function NA_Controller:reqEnterBattle()
    if self.hasReqEnterBattle then
        return
    end
    self.Status = 2
    CCSafeNotificationCenter:postNotification("NA_MatchingView:startLoading")
	GameController:call("showWaitInterface")
    utils.requestServer("nfight.enter",nil,nil,function ( tbl )
        self.hasReqEnterBattle = true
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

        local serverInfo = tbl.serverInfo
        local ip = serverInfo.ip
        local zone = serverInfo.zone
        local port = tonumber(serverInfo.port) or 8088
        local gameUid = tbl.uid

        CCUserDefault:sharedUserDefault():setStringForKey("account_ip", ip)
        CCUserDefault:sharedUserDefault():setStringForKey("account_zone", zone)
        CCUserDefault:sharedUserDefault():setIntegerForKey("account_port", port)
        CCUserDefault:sharedUserDefault():setStringForKey("game_uid", gameUid)

        if (CCCommonUtilsForLua:call("getIsUseDES")) then
            DESUserDefault:call("setValueForKey", "game_uid", gameUid)
        end
        
        SceneController:call("setChangeSceneType", BattleChangeType.Night_Arena)
        CCUserDefault:sharedUserDefault():flush()
        GameController:call("ResetGame")	
    end)
end

-- 退出跨服
function NA_Controller:reqExitBattle()
	GameController:call("showWaitInterface")
    utils.requestServer("nfight.exit",nil,nil,function ( tbl )
        if tbl == nil then return end
        if tbl.serverInfo == nil then return end
        GameController:call("removeWaitInterface")
    
        CCSafeNotificationCenter:postNotification("removeAllHint")
        SceneController:call("clearShowBG")
    
        local instance = WorldMapView:call("instance")
        if instance then
            instance:call("removeCover")
        end

        local serverInfo = tbl.serverInfo
        local ip = serverInfo.ip
        local zone = serverInfo.zone
        local port = tonumber(serverInfo.port) or 8088
        local gameUid = tbl.uid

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
    end)
end

-- 
function NA_Controller:reqBagShow()
    if string.isNilOrEmpty(self.bagShowItems) == false then
        CCSafeNotificationCenter:postNotification("StoreBagView::setNightArenaBagShow", CCString:create(self.bagShowItems))
        return
    end

    utils.requestServer("nfight.bagShow",nil,nil,function ( tbl )
        self.bagShowItems = tbl.bagShowItems
        CCSafeNotificationCenter:postNotification("StoreBagView::setNightArenaBagShow", CCString:create(self.bagShowItems))
    end)
end

--[[ 获取战场信息
    nfight.playerInfo		
	curHp       玩家血量
	maxHp       最大血量
	aHp         a方剩余血量
	bHp         b方剩余血量
	aSumHp      a方总共血量
	bSumHp      b方总共血量
	endTime     活动结束时间，毫秒
	players     array
				uid	玩家id
				name	玩家名字
				curHp	当前血量
				maxHp	最大血量
				campAB	1 A 2 B
				pointId	坐标id
 ]]
function NA_Controller:reqPlayerInfo()
    utils.requestServer("nfight.playerInfo",nil,nil,function ( tbl )
        self.EndTime = atoi(tbl.endTime) / 1000  --活动结束时间，毫秒

        self.aHp = atoi(tbl.aHp)    --a方剩余血量
        self.bHp = atoi(tbl.bHp)    --b方剩余血量
        self.aSumHp = math.max(atoi(tbl.aSumHp), 1) --a方总共血量
        self.bSumHp = math.max(atoi(tbl.bSumHp), 1) --b方总共血量

        -- 城堡血量信息
        self.PlayerInfo = {}
        for i,v in ipairs(tbl.players or {}) do
            if v.uid then
                self.PlayerInfo[v.uid] = v
            end
        end

        self:checkAdoreName()

        CCSafeNotificationCenter:postNotification("NA_CastleUI:refresh")
        CCSafeNotificationCenter:postNotification("NA_VSProcess:refreshView")
     end)
end

function NA_Controller:getPlayerInfo(uid)
    if self.PlayerInfo then
        return self.PlayerInfo[uid]
    end
end

--[[ 获取本方排行榜
    nfight.rank
    rankReward  格式 1-1;1000|2-2;500|3-3;300|4-10;100
	rank		array
			uid	玩家id
			kingdom	所属国家
			name	玩家名字
			curHp	当前血量
			maxHp	最大血量
            score   积分
 ]]
function NA_Controller:reqRank()
    utils.requestServer("nfight.rank",nil,nil,function ( tbl )
        self.RankData = tbl.rank

        if string.isNilOrEmpty(tbl.rankReward) == false then
            for _,v in ipairs(string.splitNSep(tbl.rankReward, "|") or {}) do
                local var = string.splitNSep(v, ";")
                if #var == 2 then
                    local index = string.splitNSep(var[1], "-")
                    local start = atoi(index[1])
                    local stop = start
                    if #index >= 2 then
                        stop = atoi(index[2])
                    end
                    for i = start, stop, 1 do
                        if self.RankData[i] then
                            self.RankData[i].reward = var[2]
                        end
                    end
                end
            end
        end
        CCSafeNotificationCenter:postNotification("NA_RankView:refreshView")
    end)
end

--[[ 战场buff
    nfight.buff
        para1	属性key ;分割	
        para2	属性val ;分割
 ]]
function NA_Controller:reqBuff()
    utils.requestServer("nfight.buff",nil,nil,function ( tbl )
        self.BuffKey = tbl.para1
        self.BuffValue = tbl.para2
        CCSafeNotificationCenter:postNotification("NA_BuffView:refresh")
    end)
 end

-- ======================
--[[ 更新血量
    push.nfight.refresh.all.hp	推送信息
			aHp	剩余血量
			bHp	剩余血量
			loseUid	被扣血的玩家id
			curHp	此玩家剩余血量
 ]]
function NA_Controller:pushRefreshAllHp(dict)
    local data = dictToLuaTable(dict)
    if data then
        self.aHp = atoi(data.aHp)    --a方剩余血量
        self.bHp = atoi(data.bHp)    --b方剩余血量
        CCSafeNotificationCenter:postNotification("NA_VSProcess:refreshView")

        if string.isNilOrEmpty(data.loseUid) == false and self.PlayerInfo and self.PlayerInfo[data.loseUid] then
            self.PlayerInfo[data.loseUid].curHp = data.curHp
            CCSafeNotificationCenter:postNotification("NA_CastleUI:refresh", CCString:create(data.loseUid))
        end
    end
end

--[[ 结算
    push.nfight.battle.end
	winCampAB	1 a方赢 2 b方赢
	aHp         a方剩余血量
	bHp         b方剩余血量
	aSumHp		a方总共血量
	bSumHp		b方总共血量
	players		array
        uid     玩家id
        name	玩家名字
        curHp	当前血量
        maxHp	最大血量
        campAB	1 A 2 B
        pointId	坐标id
 ]]
function NA_Controller:pushBattleEnd(dict)
    local tbl = dictToLuaTable(dict)
    if tbl then
        self.aHp = atoi(tbl.aHp)    --a方剩余血量
        self.bHp = atoi(tbl.bHp)    --b方剩余血量
        self.aSumHp = math.max(atoi(tbl.aSumHp), 1) --a方总共血量
        self.bSumHp = math.max(atoi(tbl.bSumHp), 1) --b方总共血量

        -- 城堡血量信息
        self.PlayerInfo = {}
        for i,v in ipairs(tbl.players or {}) do
            if v.uid then
                self.PlayerInfo[v.uid] = v
            end
        end

        self.IsWin = self.PlayerInfo[PlayerInfoController:getUid()].campAB == tbl.winCampAB

        self:openVSView(true)
    end
end

--[[ 刷新玩家信息
    push.nfight.refresh.player
        uid	玩家id
        name	玩家名字
        curHp	当前血量
        maxHp	最大血量
        campAB	1 A 2 B
        pointId	坐标id
 ]]
function NA_Controller:pushRefreshPlayer(dict)
    local tbl = dictToLuaTable(dict)
    if tbl then
        if string.isNilOrEmpty(tbl.uid) == false then
            self.PlayerInfo = self.PlayerInfo or {}
            self.PlayerInfo[tbl.uid] = tbl
            CCSafeNotificationCenter:postNotification("NA_CastleUI:refresh", CCString:create(tbl.uid))
        end
    end
end

--[[ 刷新玩家信息
    push.nfight.refresh.player.worship
    worship	崇拜者id
]]
function NA_Controller:pushRefreshPlayerWorship(dict)
    local tbl = dictToLuaTable(dict)
    if tbl and not table.isNilOrEmpty(self.PlayerInfo) then
        if string.isNilOrEmpty(tbl.worship) == false then
            local info = self.PlayerInfo[tbl.worship]
            info.worship = '1'
            WorldController:call("updateTileByIdx", atoi(info.pointId))
        end
    end
end

--[[ 崇拜属性第一玩家
    nfight.worship
]]
function NA_Controller:reqPlayerAdore()
    utils.requestServer("nfight.worship",nil,nil,function ( tbl )
        if tbl.succ == '1' and not table.isNilOrEmpty(self.PlayerInfo)  then
            self.PlayerInfo[PlayerInfoController:getUid()].worship = '1'
        end
    end)
end

function NA_Controller:getTopPlayInfo()
    if table.isNilOrEmpty(self.PlayerInfo) then
        return
    end
    if self.m_topPlayerInfo then
        return self.m_topPlayerInfo
    end
    local myInfo = self.PlayerInfo[PlayerInfoController:getUid()]
    for _,info in pairs(self.PlayerInfo) do
        if info.topPlayer == '1' and info.campAB == myInfo.campAB then
            self.m_topPlayerInfo = info
            return info
        end
    end
end

function NA_Controller:getAdoreName( uid )
    if table.isNilOrEmpty(self.PlayerInfo) or not uid or uid == '' then
        return ""
    end
    local oneInfo = self.PlayerInfo[uid]
    if not oneInfo or oneInfo.worship ~= '1' then
        return ""
    end
    for _,info in pairs(self.PlayerInfo) do
        if info.topPlayer == '1' and info.campAB == oneInfo.campAB then
            return getLang('52045655', info.name)
        end
    end
    return ""
end

function NA_Controller:checkCanAdore()
    if table.isNilOrEmpty(self.PlayerInfo) then
        return false
    end
    local myUid = PlayerInfoController:getUid()
    local myInfo = self.PlayerInfo[myUid]
    if myInfo.curHp ~= '0' or myInfo.worship == '1' then
        return false
    end
    local topPlayerInfo = self:getTopPlayInfo()
    if topPlayerInfo.uid == myUid then
        return false
    end
    return true
end

function NA_Controller:checkAdoreName()
    if table.isNilOrEmpty(self.PlayerInfo) then
        return
    end
    for _,info in pairs(self.PlayerInfo) do
        if info.worship == '1' then
            WorldController:call("updateTileByIdx", atoi(info.pointId))
        end
    end
end

return NA_Controller