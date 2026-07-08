--@Description: 组队作战基类,共用接口和实现:组队，匹配，战斗，结算逻辑以及一些更新
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-02 14:35:04
local TeamBattleManager = class("TeamBattleManager")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

local KnightBattleCommand = class("KnightBattleCommand",LuaCommandBase)
function KnightBattleCommand:create(commandName,func)
    local cmd = KnightBattleCommand.new()
    cmd:initWithName(commandName)
    cmd.call_back = func
    return cmd
end
function KnightBattleCommand:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.call_back then
        self.call_back(tbl)
    end
    return true
end

--tips:因为lua多继承中基类里self.super是继承的第一个基类,所以这里必须把方法名修改下
function TeamBattleManager:ctor2( )
    CC_SYNTHESIZE(self,"_myLimitCityLv","LimitCityLv",0) --玩家城堡等级限制能否参与作战
    CC_SYNTHESIZE(self,"_myIsMaxKLevel","IsMaxKLevel",false) --玩家是否最大等级
    CC_SYNTHESIZE(self,"_myMaxKLevel","MaxKLevel",0) --玩家主等级限制
    CC_SYNTHESIZE(self,"_myMaxKSubLevel","MaxKSubLevel",0) --玩家子等级限制
    CC_SYNTHESIZE(self,"_myNowPower","NowPower",0) --玩家当前战力
    CC_SYNTHESIZE(self,"_myLimitPower","LimitPower",0) --玩家战力限制能否参与作战
    CC_SYNTHESIZE(self,"_myLimitEffect","LimitEffect",0) --玩家攻防之和限制能否参与作战
    CC_SYNTHESIZE(self,"_myBattleJoinTimes","BattleJoinTimes",0)--参与的次数
    CC_SYNTHESIZE(self,"_myBattleLimitTimes","BattleLimitTimes",0)--最多可以参与的次数
    CC_SYNTHESIZE(self,"_myTeamUuid","BattleTeamUuid","")   --小队的唯一uuid, 4-6的状态都会发，表示当前队伍的uuid
    CC_SYNTHESIZE(self,"_myBattleState","BattleState",-1)   --战斗状态 0未开始 1已经结束 2正在进行 3已组队 4正在匹配 5正在进行战斗 6战斗已经结束
    CC_SYNTHESIZE(self,"_myMatchStartTime","MatchStartTime",0) --匹配开始时间
    CC_SYNTHESIZE(self,"_teamLeaderUid","TeamLeaderUid","") --小队队长uid
    CC_SYNTHESIZE(self,"_myEffectinfo","EffectInfo",{}) --上阵属性
    CC_SYNTHESIZE(self,"_myFightResultId","FightResultId",-1) --战斗结果请求id
    CC_SYNTHESIZE(self,"_myFightUuid","FightUuid","")   --战斗唯一id
    CC_SYNTHESIZE(self,"_myCurRound","BattleCurRound",-1) --当前轮次
    CC_SYNTHESIZE(self,"_myTotalRound","BattleTotalRound",-1) --总轮次
    CC_SYNTHESIZE(self,"_myBattleStartTime","BattleStartTime",-1) --进入战场的开始计时时间
    CC_SYNTHESIZE(self,"_myTotalWinTimes","TotalWinTimes",0) --三轮胜利次数

    self._militarySetting = {} --当前配置的英雄/龙/阵法数据
    self._myInviteTeamData = {}     --个人组队信息
    self._myInvitePlayerList = {}   --组队中可邀请玩家列表
    self._attTeamPlayerList = {} --我方阵营
    self._defTeamPlayerList = {} --敌方阵营
    self._readyPlayerList = {} --已准备好的玩家列表
    self._roundNeedMills = {} --每一轮的开始时间
    self._battleResult = {} --战斗结果
    self._specialIndex  = -1  --特殊矿位置
    self._isSelfAtt = true --我方是否是攻击方

    --dump("hxq TeamBattleManager:ctor2")
end

function TeamBattleManager:purge2( )
    --dump("hxq TeamBattleManager:purge2")
end


--@description: 打开积分面板请求到的活动数据
function TeamBattleManager:parseBattleBaseData(data)
    if not data.panelInfo then
        return
    end
    local t = data.panelInfo
    self:setBattleJoinTimes(atoi(t.joinTime))
    self:setBattleLimitTimes(atoi(t.joinLimit))
    if t.effect then
        self:setEffectInfo(t.effect)
    end
    self._militarySetting = t.setting or {}
    
    if t.fightInfo then
        self:setBattleState(atoi(t.fightInfo.state))
        if not string.isNilOrEmpty(t.fightInfo.uuid) then
            self:setBattleTeamUuid(t.fightInfo.uuid)
        else
            self:setBattleTeamUuid("")
        end
        if t.fightInfo.fightId then
            self:setFightResultId(atoi(t.fightInfo.fightId))
            self:setFightUuid(t.fightInfo.fightUuid)
        end
    end

    --进行匹配作战的限制
    self:setLimitCityLv(atoi(t.minLevel))
    self:setLimitPower(atoi(t.minPower))
    self:setNowPower(atoi(t.power))
    self:setLimitEffect(atoi(t.minAttribute))
    self:setIsMaxKLevel(t.isMaxKLevel == "1")
    self:setMaxKLevel(atoi(t.maxKLevel))
    self:setMaxKSubLevel(atoi(t.maxKSubLevel))
end

--当前有没有资格再参加匹配
function TeamBattleManager:hasBattleTimes( )
    return self:getBattleJoinTimes() < self:getBattleLimitTimes()
end

--是否正在组队
function TeamBattleManager:isGrouping( )
    return self:getBattleState() == KnightActConstData.FightState.FIGHT_STATE_HAS_TEAM
end
--是否正在匹配中
function TeamBattleManager:isMatching( )
    return self:getBattleState() == KnightActConstData.FightState.FIGHT_STATE_MATCHING
end
--是否正在战斗中
function TeamBattleManager:isFighting( )
    return self:getBattleState() == KnightActConstData.FightState.FIGHT_STATE_FIGHTING
end
--是否战斗已结束
function TeamBattleManager:isFightEnd( )
    return self:getBattleState() == KnightActConstData.FightState.FIGHT_STATE_FIGHT_END
end

--@description: 进入匹配队伍（从积分界面进入，没有uuid的情况下服务器会创建一个队伍）
function TeamBattleManager:reqInviteTeamData( )
    if string.isNilOrEmpty(self:getBattleTeamUuid()) then
        utils.requestServer(KnightActConstData.COMMAND.getInviteTeamData,{},nil,function(tbl)
            self:parseTeamData(tbl)            
        end)
    else
        utils.requestServer(KnightActConstData.COMMAND.getInviteTeamData,{{"uuid",CCString:create(self:getBattleTeamUuid())}},nil,function(tbl)
            self:parseTeamData(tbl)            
        end)
    end
end

--解析小队成员，当前状态
function TeamBattleManager:parseTeamData(tbl)
    --dump(tbl,"hxq TeamBattleManager:parseTeamData is ")
    if tbl.uuid then
        self:setBattleTeamUuid(tbl.uuid)
    end
    --0未开始 1已经结束 2正在进行 3已组队 4正在匹配 5正在进行战斗 6战斗已经结束
    if tbl.state then --0 空闲 1 匹配中 2 战斗中 3 解散了
        self:setBattleState(atoi(tbl.state)+3)
    end
    if tbl.startTime then
        self:setMatchStartTime(tonumber(tbl.startTime)/1000)
    end
    --小队成员，顺序的，第一位是队长
    if tbl.members then
        self._myInviteTeamData = tbl.members
        self:setTeamLeaderUid(tbl.members[1].uid)
        self:setPlayerListRankInfo(self._myInviteTeamData)      
    end
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateInviteView)
end

function TeamBattleManager:setPlayerListRankInfo(playerList)
    for k,v in pairs(playerList) do
        local level = atoi(v.level)
        local subLevel = atoi(v.subLevel)
        local prop = self:getPlayerRankInfo(level,subLevel)
        if level > 0 and subLevel > 0 then
            v.title = getLang(prop.name).."+"..subLevel
        else
            v.title = getLang(prop.name)
        end
        v.rankIconName = prop.pic_small..".png"
    end
end

function TeamBattleManager:getPlayerRankInfo(level,subLevel)
    local xml = CCCommonUtilsForLua:getGroupByKey(KnightActConstData.XMLConfig.level)
    for _,v in pairs(xml) do
        if tonumber(v.knight_level) == level and tonumber(v.knight_sub_level) == subLevel then
            return v
        end
    end
    return {}
end

--解析踢出小队和停服无法匹配的推送
function TeamBattleManager:parseTeamKicked(data)
    --Global停服
    if data.reason and data.reason == "shutdown" then        
        PopupViewController:call("removeAllPopupView")
        --682110=与服务器失去连接，暂时不能匹配
        CCCommonUtilsForLua:call("flyHint","","",getLang("682110"))
        self:clearGroupAndBattleData()
        return
    end
    --被踢出小队
    if table.isNilOrEmpty(data.members) then
        CCCommonUtilsForLua:call("flyHint","","",getLang("682052"))--682052=队长取消了与你的组队
        self:clearGroupAndBattleData()
        CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.teamKicked)
        return
    end
    --刷新成员列表
    self:parseTeamData(data)
end

--@description: 加入别人的小队
--@param : 队伍uuid
function TeamBattleManager:reqJoinTeam(teamUuid,func)
    if not string.isNilOrEmpty(teamUuid) then
        local cmd = KnightBattleCommand:create(KnightActConstData.COMMAND.joinTeam,function ( data )
            if func then
                func(true)
            end
            self:setBattleTeamUuid(teamUuid)
            self:openTeamGroupView()
        end)
        cmd.errorCallBack = function (cmd,tbl)
            if func then
                func(false,tbl)
            end
        end
        cmd:putParam("uuid",CCString:create(teamUuid))
        cmd:send()      
    else
        CCCommonUtilsForLua:call("flyHint","","",getLang("132371"))
        if func then
            func(false)
        end
    end
end

--@description:请求退出匹配队伍,队长发送，uid可以是自己也可以是别人， 普通队员发送，uid只能是自己
--uid若为空则表示自己退出小队
function TeamBattleManager:reqQuitTeam(uid)
    if uid == nil then
        uid = PlayerInfoController:getUid()
    end
    local teamUuid = self:getBattleTeamUuid()
    --当前是否没有小队
    if string.isNilOrEmpty(teamUuid) then
        CCCommonUtilsForLua:call("flyHint","","",getLang("132371"))
        return
    end
    --如果是队长退出，解散队伍
    if uid == self:getTeamLeaderUid() then
        utils.requestServer(KnightActConstData.COMMAND.dismissTeam,{{"uuid",CCString:create(teamUuid)}},nil,function(tbl)
            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.closeMatchingView)
            PopupViewController:call("goBackPopupView")
            self:clearGroupAndBattleData()
        end)
        return
    end     

    --队员
    utils.requestServer(KnightActConstData.COMMAND.quitTeam,{{"uid",CCString:create(uid)},{"uuid",CCString:create(teamUuid)}},nil,function(tbl)
        --dump(tbl,"hxq TeamBattleManager:reqQuitTeam tbl is ")
        if uid == PlayerInfoController:getUid() then
            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.closeMatchingView)
            PopupViewController:call("goBackPopupView")
            self:clearGroupAndBattleData()
        elseif tbl.removed == "1" then
            local index = -1
            for k,v in pairs(self._myInviteTeamData) do
                if v.uid == uid then
                    index = k
                    break
                end
            end
            table.remove(self._myInviteTeamData,index)
            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateInviteView)
        end
    end)       
end


--@description: 在退出小队或者被踢出小队后，清空小队信息
function TeamBattleManager:clearGroupAndBattleData()    
    self:setBattleTeamUuid("")
    self:setMatchStartTime(0)
    self:setTeamLeaderUid("")
    self:setFightResultId(-1)
    self:setFightUuid("")
    self:setBattleCurRound(-1)
    self:setBattleTotalRound(-1)
    self:setBattleStartTime(-1)
    self:setTotalWinTimes(0)
    self:setBattleState(KnightActConstData.FightState.FIGHT_STATE_FIGHT_END)
    self._myInviteTeamData = {}     --个人组队信息
    self._myInvitePlayerList = {}   --组队中可邀请玩家列表
    self._attTeamPlayerList = {} --我方阵营
    self._defTeamPlayerList = {} --敌方阵营
    self._readyPlayerList = {}
    self._roundNeedMills = {} --每一轮的开始时间
    self._battleResult = {} --战斗结果
    self._specialIndex = -1 --车兵战场上富矿的位置
    self.hasPreparedBattle = false
    self._isSelfAtt = true --我方是否是攻击方
    self.m_reqExchangeRecordData = nil --记录有效的位置交换请求
end

--@description:获取小队成员信息
function TeamBattleManager:getGroupPlayerData( )    
    return self._myInviteTeamData
end

--@description:请求开始进行匹配
function TeamBattleManager:reqBeginMatching( )
    local cmd = KnightBattleCommand:create(KnightActConstData.COMMAND.startMatch,function (tbl)
        if tbl.success then
            self:openMatchView()
            self:setMatchStartTime(atoi(tbl.addingTime))
        end
    end)
    cmd.errorCallBack = function (cmd,tbl)
        local text = tbl and tbl.errorCode or "E000000"
        CCCommonUtilsForLua:call("flyHint","","",getLang(text))
    end    
    cmd:send()   
end


--@description: 请求取消匹配
function TeamBattleManager:reqCancelMatch( )
    utils.requestServer(KnightActConstData.COMMAND.cancelMatch,{},nil,function(tbl)        
        self:setMatchStartTime(0)
        CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.closeMatchingView)
    end)
end

--@description: 处理取消匹配后的推送
function TeamBattleManager:parseCancelMatch(tbl)
    --dump(tbl,"hxq TeamBattleManager:parseCancelMatch is ")
    local quitName = ""
    if tbl.members then        
        for k,v in pairs(self._myInviteTeamData) do
            local uid = v.uid
            local find = false
            for _, player in pairs(tbl.members) do
                if player.uid == uid then
                    find = true
                end
            end
            if not find then
                quitName = v.name
                break
            end
        end
    end
    self._myInviteTeamData = tbl.members
    self:setPlayerListRankInfo(self._myInviteTeamData)
    if #tbl.members > 0 then        
        self:setTeamLeaderUid(tbl.members[1].uid)
    else
        self:setTeamLeaderUid("")
    end
    if not string.isNilOrEmpty(quitName) then
        CCCommonUtilsForLua:call("flyHint","","",getLang("682044",quitName))--682044={0}退出了匹配        
    end
    self:setMatchStartTime(0)
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.closeMatchingView)
    if tbl.state then --3 空闲 4 匹配中 5 战斗中 6 解散了
        self:setBattleState(atoi(tbl.state)+3)
    end
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateInviteView)
    --closeMatchingView
end

--@description: 打开匹配界面
function TeamBattleManager:openMatchView( )
    local view = Drequire("game.knightActivity.teamBattle.TeamBattleMatchView"):create(self)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--@desc:匹配结果通知
function TeamBattleManager:parseMatchFight(tbl)
    --更新状态为战斗中
    self:setBattleState(KnightActConstData.FightState.FIGHT_STATE_FIGHTING)
    self._readyPlayerList = {} --清空已准备的列表
    self.hasPreparedBattle = false --玩家当前是否已准备
    self:setFightResultId(tonumber(tbl.fightResultId))
    self:setFightUuid(tbl.fightUuid)
    self:reqFightResult()
end

function TeamBattleManager:reqFightResult( )
    local resultId = self:getFightResultId()
    if resultId < 0  then
        return
    end
    utils.requestServer(KnightActConstData.COMMAND.reqFightData,{{"id",CCInteger:create(resultId)}},nil,function(tbl)
        --dump(tbl,"hxq TeamBattleManager:reqFightResult tbl is ")
        self:parseFightData(tbl)
    end)    
end

function TeamBattleManager:parseFightData(data)
    local myUid = PlayerInfoController:getUid()
    local function isMyTeam(tbl)
        for _, uuid in pairs(tbl) do
            if uuid == myUid then
                return true
            end
        end
        return false
    end
    --阵营数据
    if data.userInfos then
        self:setPlayerListRankInfo(data.userInfos)
        local temp = data.userInfos
        self._attTeamPlayerList = {}
        self._defTeamPlayerList = {}
        --我方是否在防守方
        self._isSelfAtt = isMyTeam(data.nowAttUidIndex)        
        --我方阵营数据
        for index,uuid in ipairs (data.nowAttUidIndex) do
            local player = data.userInfos[uuid]
            player.index = index 
            player.isCurMVP = false
            if self._isSelfAtt then           
                table.insert(self._attTeamPlayerList,player)
            else
                table.insert(self._defTeamPlayerList,player)
            end
        end
        --敌方阵营数据
        for index,uuid in ipairs (data.nowDefUidIndex) do
            local player = data.userInfos[uuid]
            player.index = index
            player.isCurMVP = false          
            if self._isSelfAtt then           
                table.insert(self._defTeamPlayerList,player)
            else
                table.insert(self._attTeamPlayerList,player)                
            end
        end
    end
    --轮次信息
    if data.nowRound then
        self:setBattleCurRound(tonumber(data.nowRound))
    end
    if data.totalRound then
        self:setBattleTotalRound(tonumber(data.totalRound))
    end
    --进入战场开始计时时间
    if data.startTime then
        self:setBattleStartTime(tonumber(data.startTime)/1000)
    end
    --每一轮的战斗结果推送时间
    if data.roundNeedMills then
        self._roundNeedMills = {}
        local st = self:getBattleStartTime()
        local addTime = 0 --累加
        for roundIndex,time in ipairs(data.roundNeedMills) do
            addTime = addTime + tonumber(time)/1000
            local t = st + addTime
            table.insert(self._roundNeedMills,t)
        end
    end
    --处理战斗结果
    if data.roundInfos then
        self._battleResult = data.roundInfos
        local winTimes = 0 --当前三轮轮数胜负次数
        for k,v in pairs(data.roundInfos) do
            if self._isSelfAtt then
                if tonumber(v.attWin) > tonumber(v.defWin) then
                    winTimes  = winTimes + 1
                end
            else
                if tonumber(v.attWin) < tonumber(v.defWin) then
                    winTimes  = winTimes + 1
                end
            end
        end
        self:setTotalWinTimes(winTimes)
    end
    --车兵战场上特殊资源点
    if data.specialIndex then
        self._specialIndex = tonumber(data.specialIndex) --车兵战场上富矿的位置
    end    
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.matchResult)
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.battleViewUpdate)
end

--获取获胜方输出伤害最高，不能交换位置的人
function TeamBattleManager:getWinMVPIndex(roundIndex)
    if self._battleResult and self._battleResult[roundIndex] then
        local rowInfo = self._battleResult[roundIndex]
        return tonumber(rowInfo.maxIndex) + 1
    end
    return -1
end

--@desc:退出战场后重进，请求最新数据再创建战场
function TeamBattleManager:reqAndOpenBattleView()
    local resultId = self:getFightResultId()
    if resultId < 0  then
        return
    end
    utils.requestServer(KnightActConstData.COMMAND.reqFightData,{{"id",CCInteger:create(resultId)}},nil,function(tbl)        
        self:parseFightData(tbl)
        self:clearAndOpenBattleView()
    end) 
end


--@region 准备，交换位置请求，应答，位置同步

--@desc:战斗前准备
function TeamBattleManager:doReadyForFight( )
    utils.requestServer(KnightActConstData.COMMAND.doReadyForFight,{},nil,
        function(tbl)
            -- dump(tbl,"hxq TeamBattleManager:doReadyForFight tbl is ")
            if tbl.success then
                self.hasPreparedBattle = true
            end
        end)
end

--@desc:同步玩家准备状态
function TeamBattleManager:syncPlayerReadyState(data)
    -- dump(data,"hxq TeamBattleManager:syncPlayerReadyState data is ")
    self._readyPlayerList = data.readyUids or {}
    self.hasPreparedBattle = false
    local myUid = PlayerInfoController:getUid()
    for k,v in pairs(self._readyPlayerList or {}) do
        if v == myUid then
            self.hasPreparedBattle = true
            break
        end
    end
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.battlePlayerUpdate)
end
--@desc:判断当前玩家是否已准备
function TeamBattleManager:getPlayerReadyState(uid)
    for k,v in pairs(self._readyPlayerList or {}) do
        if v == uid then
            return true
        end
    end
    return false
end

--@desc:获取玩家当前站位
function TeamBattleManager:getPlayerIndexByUid(uid)
    local _index = -1
    for k, v in pairs(self._attTeamPlayerList or {}) do
        if v.uid == uid then
            _index = v.index
            break
        end
    end
    return _index
end

--@desc:申请交换位置,index服务器从0开始
--@toUid:和谁换
--@index:本人位置
--@toIndex:换到什么位置
function TeamBattleManager:reqExchangePos( toUid,index,toIndex, func)
    if not self.hasPreparedBattle then
        utils.requestServer(KnightActConstData.COMMAND.reqExchangePos,{
            {"toUid",CCString:create(toUid)},
            {"index",CCInteger:create(index-1)},        
            {"toIndex",CCInteger:create(toIndex-1)}
            },
            nil,
            function(tbl)               
                --682057=已发送申请
                CCCommonUtilsForLua:call("flyHint","","",getLang("682057"))
                if func then
                    func()
                end
            end)
    end
end

--@desc:应答交换申请，index服务器从0开始
--@uid:发起人
--@toUid:目标人
--@index:发起位置
--@toIndex:目标位置
function TeamBattleManager:doExchangePos(uid,toUid,index,toIndex,isReject)
    if not self.hasPreparedBattle then
        local reject = isReject and isReject or false
        utils.requestServer(KnightActConstData.COMMAND.doExchangePos,{
            {"uid",CCString:create(uid)},
            {"toUid",CCString:create(toUid)},
            {"index",CCInteger:create(index-1)},        
            {"toIndex",CCInteger:create(toIndex-1)},
            {"isReject",CCBool:create(reject)}
            },
            nil,
            function(tbl)
                --dump(tbl,"hxq TeamBattleManager:doExchangePos tbl is ")
                --TODO
            end)
    end
end

--@desc:收到交换位置的请求
function TeamBattleManager:getReqExchangePos(data)
    if self.hasPreparedBattle then
        return
    end
    --客户端维护当前接收到的请求数据
    local function checkAndUpdateRecord(newData)
        --clearGroupAndBattleData中统一清扫
        if self.m_reqExchangeRecordData == nil then
            self.m_reqExchangeRecordData = {}
        end
        local now = getTimeStamp()
        --删除过期元素
        for index = #self.m_reqExchangeRecordData, 1, -1 do
            --去掉过期
            if now - self.m_reqExchangeRecordData[index].reqTime > 10 then
                table.remove(self.m_reqExchangeRecordData,index)     
            
            --去重，低版本的未做cd限制
            elseif self.m_reqExchangeRecordData[index].fromUid == newData.fromUid 
            and self.m_reqExchangeRecordData[index].toUid == newData.toUid then
                table.remove(self.m_reqExchangeRecordData,index)                
            end            
        end        
        table.insert(self.m_reqExchangeRecordData,newData)
    end
    --fromUid,fromIndex,toUid,toIndex
    local t = {fromUid = data.fromUid, fromIndex = tonumber(data.fromIndex)+1,
    toUid = data.toUid, toIndex = tonumber(data.toIndex)+1, reqTime = getTimeStamp()}
    checkAndUpdateRecord(t)

    -- self:openReqExchangeView(t)
    --不在战斗页面直接同意
    if require("game.knightActivity.teamBattle.TeamBattleView").isBattleShow() then
        CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.showExchangeLayer)
    else
        self:doExchangePos(data.fromUid, data.toUid, atoi(data.fromIndex) + 1, atoi(data.toIndex) + 1)
    end
end
--@desc:同步玩家位置信息--攻击和防守的uid数组，关闭正显示的交换申请
function TeamBattleManager:syncPlayerPos(data)
    --dump(data,"hxq TeamBattleManager:syncPlayerPos data is")
    if not self._isSelfAtt then
        local t = clone(data.nowAttUidIndex)
        data.nowAttUidIndex = data.nowDefUidIndex
        data.nowDefUidIndex = t
    end
    local function reSortById( a,b )
        local index_a,index_b = 0,0
        for index, uid in ipairs(data.nowAttUidIndex or {}) do
            if uid == a.uid then
                index_a = index
                a.index = index
            end
            if uid == b.uid then
                index_b = index
                b.index = index
            end
        end
        return index_a < index_b
    end
    --只调整我方，敌方在下一轮会重新获取
    table.sort(self._attTeamPlayerList,reSortById)
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.battlePlayerUpdate)
end

--@desc:收到拒绝交换位置的推送
function TeamBattleManager:rejectExchangePos(data)
    local pInfo
    local attList = self._attTeamPlayerList or {}
    for k, v in pairs(attList) do
        if v.uid == data.toUid then
            pInfo = v
            break
        end
    end
    if pInfo then        
        --682006={0}拒绝了换位申请
        local text = getLang("682006",pInfo.name)
        CCCommonUtilsForLua:call("flyHint","","",text)
    end
end

function TeamBattleManager:getMilitaryEffectData()
    local res = {}
    local baseEffect = self:getEffectInfo()
    if table.isNilOrEmpty(baseEffect) then
        return res
    end
    for id,value in pairs(baseEffect or {}) do
        local _val = atoi(value)
        for _,info in pairs(self._militarySetting or {}) do
            if res[id] == nil then
                res[id] = {militaryAdd = 0, total = _val}
            end
            local addValue = atoi(info[id]) 
            res[id].militaryAdd = res[id].militaryAdd + addValue           
            res[id].total = res[id].total + addValue
        end
    end
    return res
end

function TeamBattleManager:reqChangeMilitaryProp(type, id)    
    utils.requestServer(KnightActConstData.COMMAND.changeMilitaryProp,{
        {"type",CCInteger:create(type)},
        {"id",CCString:create(id)}},
        nil,
        function(tbl)
            self._militarySetting = {}
            self._militarySetting.aormation = tbl.aormation or {}
            self._militarySetting.dragonObj = tbl.dragonObj or {}
            self._militarySetting.general = tbl.general or {}
            self._militarySetting.battleBook = tbl.battleBook or {}
            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateMilitaryView)                
        end)
end

--@endregion

--@region 打开界面
--打开组队界面
function TeamBattleManager:openTeamGroupView( )
    local view = Drequire("game.knightActivity.teamBattle.TeamInviteView"):create(self)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--@description:打开组队邀请列表 
function TeamBattleManager:openInvitePlayerListView( )
    local view = Drequire("game.knightActivity.teamBattle.TeamInvitePlayerListView"):create(self)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function TeamBattleManager:clearAndOpenBattleView( )
    PopupViewController:call("removeAllPopupView")
    self:openBattleView()
end

--@description: 打开战斗界面
function TeamBattleManager:openBattleView( )
    local view = Drequire("game.knightActivity.teamBattle.TeamBattleView"):create(self)
    if view then
        PopupViewController:addPopupInView(view)
    end
end
--@desc:请求位置交换界面
function TeamBattleManager:openReqExchangeView(data)
    local view = Drequire("game.knightActivity.teamBattle.KnightTeamExchangePosView").new(self,data)
    if view then
        PopupViewController:addPopupView(view)
    end
end

--@desc: 打开结算界面
function TeamBattleManager:openResultView(isTotal)
    local view = Drequire("game.knightActivity.teamBattle.TeamBattleResultView").new(self,isTotal)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--@desc:打开战报界面
function TeamBattleManager:openBattleMailView()
    local view = Drequire("game.knightActivity.teamBattle.TeamBattleHistoryView").new(self)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--打开配置英雄龙界面
function TeamBattleManager:openMilitaryInfoView()
    local view = Drequire("game.knightActivity.teamBattle.KnightActMilitaryInfoView").new(self)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--@endregion

--根据id获取knight_activity_soldier表中的配置
function TeamBattleManager:getSoldierPositionById(id)
    local xml = KnightActConstData.XMLConfig.soldier
    local data = CCCommonUtilsForLua:getPropDictByIdGroup(xml,id)
    data.scale = tonumber(data.scale)
    data.initPos = tonumber(data.initPos)
    data.startPos = tonumber(data.startPos)
    data.endPos = tonumber(data.endPos)
    data.type = tonumber(data.type)
    return data
end

--将邀请信息发送到聊天,activityId活动id, channelParam:channelType,channelId
function TeamBattleManager:sendInviteMessageToChat(activityId,channelParam)
    if channelParam.channelType == ChannelMsgType.CHANNEL_TYPE_ALLIANCE then
        local playerInfo = GlobalData:call("getPlayerInfo")
        if not playerInfo:call("isInAlliance") then
            LuaController:flyHint("", "", getLang("682067"))
            LuaController:call("openJoinAllianceView")
            return
        end
    end

    local channel_type = channelParam.channelType --0国家 1联盟 2私聊
    local channel_id = channelParam.channelId  --type==0 serverId, type==1 联盟id type==2 目标玩家uid
    local key = KnightActConstData.inviteMessageKey
    local post_type = 43 --需要验证有效性的类型
    local mineUid = PlayerInfoController:getUid()
    local dialogId = "682035" --682035=我正在参与{0}，点击与我组队。
    local title = "682034" --682034=组队邀请
    local nameId = CCCommonUtilsForLua:getPropByIdGroup("knight_activity_sub",activityId,"name")
    local param = 
    {
        key = key,
        uid = mineUid,
        activityId = activityId,
        teamUuid = self:getBattleTeamUuid()
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)

    local tData = {
        channelType = channel_type,
        channelId = channel_id,
        content = dialogId,
        post = post_type,
        extra = 
        {
            sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 0,
            recordClickStatu = 0,
            bubbleImageName = "https://cok-chat-asset.elex-tech.net/100001/image/bubble/godgift/chat_bubble_god_gift_{isSelfMessage}_normal_v1.9.png",
            titleInfo = 
            {
                content = title,
                contentType = "2",
            },
            contentInfo = 
            {
                contentType = 2,
                textColor = "#b5602d",               
                clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                }, 
                replaceWords =
                {
                    {
                      content = nameId,
                      contentType = 2,
                      color =  "#0000ff"
                    },
                }               
            }
        }
    }
    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
end
--处理聊天消息点击逻辑
function TeamBattleManager:handlerMessageClick(keyTbl)
    --dump(keyTbl,"hxq TeamBattleManager:handlerMessageClick")
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(keyTbl)
    local uuid = keyTbl.teamUuid
    if string.isNilOrEmpty(uuid) then
        --无效的 messageKey,closeChat,alertText
        --682118=该邀请已经失效
        CCCommonUtilsForLua:notifChatClicMessageResult(paramStr,false,getLang("682118"))
    elseif self:getBattleTeamUuid() == uuid then
        --是自己的队伍
        self:openTeamGroupView()
        CCCommonUtilsForLua:notifChatClicMessageResult(paramStr,true,"")
    else
        local function callback( result, tbl )
            if not result then
                local text = tbl and tbl.errorCode or "10200068"
                CCCommonUtilsForLua:notifChatClicMessageResult(paramStr,false,getLang(text))
            else
                CCCommonUtilsForLua:notifChatClicMessageResult(paramStr,true,"")
            end
        end
        --尝试加入小队
        self:reqJoinTeam(uuid,callback)
    end
end

function TeamBattleManager:pushDataHandler(data)
    
end

return TeamBattleManager