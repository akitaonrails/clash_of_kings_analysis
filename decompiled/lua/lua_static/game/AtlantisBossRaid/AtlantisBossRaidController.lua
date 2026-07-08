-- 亚特兰蒂斯boss


local AtlantisBossRaidController = class("AtlantisBossRaidController")
local instance

function AtlantisBossRaidController.getInstance()
    if not instance then 
        instance = AtlantisBossRaidController.new() 
    end
    return instance
end

function AtlantisBossRaidController:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "AtlantisBossRaid_face")
    self.cmd = require("game.AtlantisBossRaid.AtlantisBossRaidCmd").new()
    self.curRaidState = RAID_STATE.NOT_OPEN --设置当前副本活动状态
    local raidId =   CCCommonUtilsForLua:getPropByIdGroup("data_config", "BossRaidId", "k1")
    self.raidId = raidId or "53586302" --这里默认的值需要修改为当前副本的
    self.access = RAID_ACCESS.VIEWER
    self.fightR = "0"
end

function AtlantisBossRaidController:getRaidState()
    return self.curRaidState
end

--获取当前玩家自身的权限
function AtlantisBossRaidController:getSelfAccess()
    return self.access
end

function AtlantisBossRaidController:openMainView()
    self.AtlantisBossRaidMainView = Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidMainView"):create()
	PopupViewController:addPopupInView(self.AtlantisBossRaidMainView)

    self.cmd:reqRaidInfo(self.raidId, function(tbl)
        self.startTime = tonumber(tbl.dungeonStartTime) --当前开启的副本开始时间
        self.endTime = tonumber(tbl.dungeonEndTime) --当前副本结束时间（没开0）
        ----dump( "初始信息 结束时间 openMainView")
        ----dump( self.endTime)
        self.dungeonStartTime = tonumber(tbl.startTime) --副本整体开始时间
        self.dungeonEndTime = tonumber(tbl.endTime) --副本整体结束时间
        self.dungeonLevel = tonumber(tbl.dungeonLevel) --当前的关卡数（通过的下一层数）
        self.curRaidState = tonumber(tbl.dungeonStage) --当前副本的阶段 (见枚举介绍)
        self.rewardId = tbl.rewardId --副本首通奖励id
        self.isReceive = tbl.isReceive == "1" --是否领取当前关卡首通奖励
        self.fightR = tbl.fightR --可以开启战斗的r等级

        ----dump(tbl)
        --发送消息，让 AtlantisBossRaidMainView 自己刷新数据
        CCSafeNotificationCenter:postNotification("AtlantisBossRaid_UpdateInfo")
    end)
end

-- function AtlantisBossRaidController:getRankData()
--     self.cmd:reqRank(PlayerInfoController:getAllianceId(), function(tbl)
--         self.rankData = tbl
--         CCSafeNotificationCenter:postNotification("AtlantisBossRaid_UpdateRankData")
--     end)
-- end

function AtlantisBossRaidController:openRankView(config)
    local view = Drequire("game.AtlantisBossRaid.rank.AtlantisBossRaidRankView"):create(config)
	PopupViewController:addPopupInView(view)
end

function AtlantisBossRaidController:openBattleView()
    if self.AtlantisBossRaidMainView ~= nil then 
        self.AtlantisBossRaidMainView:call("closeSelf")
    end

    if self.AtlantisBossRaidApplyView ~= nil then 
        self.AtlantisBossRaidApplyView.gotoBattle = true
        self.AtlantisBossRaidApplyView:call("closeSelf")
    end

    local config = RaidSystem.getInstance():getConfigById(self.raidId)
    local raidConfig = config.RaidDungeonConfig[self.dungeonLevel]
    ----dump(self.dungeonLevel)
    ----dump(raidConfig)
    local view = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidBattleView"):create(raidConfig.tiled_mapname, raidConfig)
	PopupViewController:addPopupView(view)
    RaidSystem.getInstance():startBattle()
    registerScriptObserver(self, self.onOver, "RaidSystem_Over_after")
end

function AtlantisBossRaidController:getRaidDungeonConfig()
    local config = RaidSystem.getInstance():getConfigById(self.raidId)
    local raidConfig = config.RaidDungeonConfig[self.dungeonLevel]
    return raidConfig
end 
function AtlantisBossRaidController:openApplyView()
    -- 打开报名页面
    self.AtlantisBossRaidApplyView = Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidApplyView"):create()
	PopupViewController:addPopupInView(self.AtlantisBossRaidApplyView)
    self:getApplyViewData()
end

function AtlantisBossRaidController:getApplyViewData()
    self.access = RAID_ACCESS.VIEWER
    self.cmd:reqJoinInfo(self.raidId, function(tbl)
        --dump(tbl)
        self.joinData = tbl
        local playerInfo = GlobalData:call("getPlayerInfo")
        local uid = playerInfo:getProperty("uid")
        for _, v in pairs(self.joinData.players) do 
            if v.uid == uid then 
                --dump(v)
                self.access = v.purview
            end
        end

        CCSafeNotificationCenter:postNotification("AtlantisBossRaid_UpdateJoinInfo")
    end)
end

function AtlantisBossRaidController:selfJoinRaid()
    if self.joinData == nil then return false end
    local playerInfo = GlobalData:call("getPlayerInfo")
    local uid = playerInfo:getProperty("uid")
    for _, v in pairs(self.joinData.players) do
        if v.uid == uid then 
            return true
        end
    end
    return false
end

--开启或者进入副本
function AtlantisBossRaidController:tryOpenOrEnterRaid()
    --dump(self.curRaidState)
    if self.curRaidState == RAID_STATE.NOT_OPEN or self.curRaidState == RAID_STATE.ACTIVITY_END or self.curRaidState == RAID_STATE.FIGHT_END then --关闭阶段，此时显示开启副本，发送开启副本消息
        -- if self:getSelfAccess() == 0 then 
        --     LuaController:flyHint("", "", getLang("52585056")) --52585056 =您不符合开启副本条件
        --     return
        -- end
        -- 此处玩家是否有权限开启，由服务器判断
        self:openRaid()
    elseif self.curRaidState == RAID_STATE.SIGNUP_STATE then --报名阶段，此时显示进入副本，发送进入副本消息
        --打开报名界面
        self:openApplyView()
    elseif self.curRaidState == RAID_STATE.FIGHT then --战斗阶段直接进入战场了
        -- self:openBattleView()
        self:openApplyView()
    end
end

--进入副本
function AtlantisBossRaidController:enterRaid(tankNum, playerNum, tl, pl)
    --此处先判断玩家自己是否在报名列表中，如果没报名，则无法进入战场
    if self:selfJoinRaid() == false then 
        LuaController:flyHint("", "", getLang("52585095")) --52585095=尚未报名，无法进入战场
        return
    end

    --如果已经在战斗阶段，则直接进入到战斗界面
    if self.curRaidState == RAID_STATE.FIGHT then
        self:openBattleView()
        return
    end

    --判断 开始战斗的截至时间
    if tonumber(self.joinData.openFightEndTime) / 1000 <= getWorldTime() then 
        LuaController:flyHint("", "", getLang("52585096")) --52585096=超过战斗截止时间,无法开启战斗
        return
    end

    local callback = function()
        self.cmd:reqEnterRaid(self.raidId, function(tbl)
            ----dump(tbl)
            self.curRaidState = tbl.dungeonStage
            --准备进入副本了，跳转到地图页面
            --这里不用直接操作，而是等待服务器发送开战推送再进入
        end)
    end
    local checkView = Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidEnterDialog"):create(
       getLang("52585055"), tankNum.."/"..tl, playerNum.."/"..pl, callback)
    PopupViewController:addPopupView(checkView)
end

--获取最大参战人数
function AtlantisBossRaidController:getMaxMember()
    local config = RaidSystem.getInstance():getConfigById(self.raidId)
    ----dump(config)
    local maxmember = string.split(config.groupConfig.maxmember, "|")
    for _, v in pairs(maxmember) do
        local s = string.split(v, ";")
        if s[1] == "0" then 
            return tonumber(s[2])
        end
    end
    return 0
end

--开启副本
function AtlantisBossRaidController:openRaid()
    self.cmd:reqOpenRaid(self.raidId, function(tbl)
        self.startTime = tonumber(tbl.startTime)
        self.endTime = tonumber(tbl.endTime)
        ----dump( "开启副本 结束时间 openRaid")
        ----dump( self.endTime)
        self.dungeonLevel = tonumber(tbl.dungeonLevel)
        self.curRaidState = RAID_STATE.SIGNUP_STATE

        ----dump(tbl)
        --发送消息，让 AtlantisBossRaidMainView 自己刷新数据
        self:openApplyView()
        -- CCSafeNotificationCenter:postNotification("AtlantisBossRaid_UpdateInfo")
    end)
end

--报名 上阵
function AtlantisBossRaidController:addApply(isTank)
    --判断是否符合上阵条件
    local role = RAID_ROLE.ORDINARY
    if isTank then 
        role = RAID_ROLE.TANK
    end
    self.cmd:reqJoin(self.raidId, role, function(tbl)
        if tbl.isFull == "1" then --人满了
            LuaController:flyHint("", "", getLang("52585097")) --52585097=报名玩家人员已满，无法加入
            return
        end
        self.access = tonumber(tbl.purview)--当前玩家权限
        self:getApplyViewData()
    end)
end

local YesNoDialog2 = Drequire('game.CommonPopup.YesNoDialog2')
--报名 下阵
function AtlantisBossRaidController:rmApplay(uid)
    local selfUid = PlayerInfoController:getUid()
    if selfUid == uid then 
        --自己下阵
        local view = YesNoDialog2.create(getLang("52585171"), getLang("52585172"), function ()
            self.cmd:reqLeave( self.raidId, function(tbl)
                self.access = RAID_ACCESS.VIEWER
                self:getApplyViewData()
                self:startView()
            end)
        end)
        PopupViewController:addPopupView(view)
        return
    end
    --判断 当前玩家的权限， 决定是否将玩家下阵
    -- --dump(self.access)
    if tonumber(self.access) == RAID_ACCESS.LEADER or tonumber(self.access) == RAID_ACCESS.VICE_LEADER then 
        local view = YesNoDialog2.create(getLang("52585171"), getLang("52585054"), function ()
            self.cmd:reqKick( self.raidId, uid, function(tbl)
                self:getApplyViewData()
            end)
        end)
        PopupViewController:addPopupView(view)
    end 
end

function AtlantisBossRaidController:onOverWinTest()
    local view = Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidOverWinView"):create(self.dungeonLevel)
    PopupViewController:addPopupView(view)
end 
--战斗结束
function AtlantisBossRaidController:onOver()
    PopupViewController:call("forceClearAll", true)
    RaidSystem.getInstance():endBattle()
    --dump("结束")
    local data = RaidSystem.getInstance().overData
    --dump(data)
    self.curRaidState = data.dungeonStage
    if data.isWin == "1" then 
        --胜利
        --dump("弹出胜利")
        local view = Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidOverWinView"):create(self.dungeonLevel)
	    PopupViewController:addPopupView(view)
    else
        --失败
        local view = Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidBattleLose"):create(self.dungeonLevel)
	    PopupViewController:addPopupView(view)
    end
    unregisterScriptObserver(self, "RaidSystem_Over_after")
end

--开启观战
function AtlantisBossRaidController:startView()
    self.cmd:reqView(self.raidId)
end

function AtlantisBossRaidController:leaveView()
    self.cmd:reqLeaveView(self.raidId)
    self.access = RAID_ACCESS.VIEWER
end

---------------------- 消息推送 ----------------------

--亚特兰蒂斯boss 开战推送
function AtlantisBossRaidController:pushAtlantisBossRaidBattleStart(tbl)
    if tbl.id ~= self.raidId then return end
    --这里判断下玩家的角色，如果是观察者，不是t或者a，则关闭全部界面
    --dump("进战场")
    --dump(self.access)
    if tonumber(self.access) == RAID_ACCESS.VIEWER then 
        CCSafeNotificationCenter:postNotification("atlantis_close_all_panel")
        return 
    end

	self.startTime = tonumber(tbl.startTime)
    self.endTime = tonumber(tbl.endTime)
    ----dump( "开战推送 结束时间 openRaid")
    ----dump( self.endTime)
    self.curRaidState = RAID_STATE.FIGHT
    --开战，进入到地图界面
    self:openBattleView()
end

	--亚特兰蒂斯boss 加人推送（接收到可以刷新页面）
function AtlantisBossRaidController:pushAtlantisBossRaidJoinPlayer(tbl)
    if tbl.id ~= self.raidId then return end
    -- joinUid	String	加入的玩家uid
    --joinName	String	加入的玩家名称
    --此处直接重新读区加入的玩家列表信息
    self:getApplyViewData()
end

	--亚特兰蒂斯boss 踢出副本
function AtlantisBossRaidController:pushAtlantisBossRaidKick(tbl)
    if tbl.id ~= self.raidId then return end
    ---kickUid	String	踢出的玩家uid
    --此处直接重新读区加入的玩家列表信息
    self:getApplyViewData()
end

	--亚特兰蒂斯boss 退出副本推送
function AtlantisBossRaidController:pushAtlantisBossRaidLeavePlayer(tbl)
    if tbl.id ~= self.raidId then return end
    -- leaveUid	String	玩家uid
    -- leaveName	String	玩家名称
    --此处直接重新读区加入的玩家列表信息
    self:getApplyViewData()
end

return AtlantisBossRaidController