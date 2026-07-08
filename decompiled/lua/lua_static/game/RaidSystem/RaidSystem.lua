--[[
    副本系统 dungeon
]]

RaidSystem = class("RaidSystem")
local _instance = nil

function RaidSystem.getInstance()
    if _instance == nil then
        _instance = RaidSystem.new();
        _instance:init()
    end
    return _instance;
end

function RaidSystem:ctor()
    self.inBattle = false
end

function RaidSystem:init()
    self.groupConfig = require("game.RaidSystem.RaidGroupConfig")
    self.RaidDungeonConfig = require("game.RaidSystem.RaidDungeonConfig")
    self.RaidMonsterConfig = require("game.RaidSystem.RaidMonsterConfig")
    self.RaidMonsterSkillConfig = require("game.RaidSystem.RaidMonsterSkillConfig")
end

function RaidSystem:startBattle()
    self.inBattle = true
end

function RaidSystem:endBattle()
    self.inBattle = false
end

function RaidSystem:getConfigById(id)
    local data = {}
    ------dump(id)
    data.groupConfig = self.groupConfig:getConfigById(id)
    local ids = string.split(data.groupConfig.dungeons, ";")
    data.RaidDungeonConfig = {}
    for _, v in pairs(ids) do
        table.insert(data.RaidDungeonConfig, self.RaidDungeonConfig:getConfigById(v))
    end
    
    -- data.RaidMonsterConfig = self.RaidMonsterConfig:getConfigById(id)
    -- data.RaidMonsterSkillConfig = self.RaidMonsterSkillConfig:getConfigById(id)
    return data
end

function RaidSystem:SetRaidData(tbl)
    -- id	String	副本组id
    -- dungeonStartTime	long	副本活动开始时间
    -- dungeonEndTime		副本活动结束时间
    -- dungeonStage	int	当前副本的阶段 (见枚举介绍)
    -- isFight	boolean	玩家是否在战斗副本中
    self.raidData = tbl
end

function RaidSystem:getRaidData(raidId)
    ------dump(self.raidData)
    if self.raidData == nil then return nil end
    for _, v in pairs(self.raidData) do
        if v.id == raidId then 
            return v
        end
    end
    return nil
end

function RaidSystem:isRaidStarted(raidId)
    ------dump(self.raidData)
    if self.raidData == nil then return false end
    for _, v in pairs(self.raidData) do
        if v.id == raidId then 
            local now = LuaController:call("getWorldTime")
            ------dump(now)
            return tonumber(v.dungeonStartTime)/1000<= now and now < tonumber(v.dungeonEndTime)/1000
        end
    end
    return false
end

--玩家移动推送(包括被打进安全区)
function RaidSystem:pushNewDungeonCityMove(tbl)
    --暂存移动数据，发送事件，等着地图来自己取数据
    self.cityMoveData = tbl
    ----dump( "玩家移动推送" )
    ----dump(tbl)
    if not self.inBattle then return end
    CCSafeNotificationCenter:postNotification("RaidSystem_cityMove")
end

--出征队列状态变化推送
function RaidSystem:pushNewDungeonMarch(tbl)
    --暂存数据，发送事件，等着地图来自己取数据
    self.marchData = tbl
    ----dump( "出征队列状态变化推送" )
    ----dump(tbl)
    if not self.inBattle then return end
    CCSafeNotificationCenter:postNotification("RaidSystem_march")
end

--怪物被攻打推送
function RaidSystem:pushNewDungeonAttackMonster(tbl)
    self.attackMonsterData = tbl
    ----dump( "怪物被攻打推送" )
    ----dump(tbl)
    if not self.inBattle then return end
    CCSafeNotificationCenter:postNotification("RaidSystem_attackMonster")
end

function RaidSystem:pushNewDungeonCityMoveFail(tbl)
    LuaController:flyHint("", "", getLang(tbl.error))
end

function RaidSystem:pushNewDungeonPointReflush(tbl)
    self.pointData = tbl
    ----dump( "地图单点推送" )
    ----dump(tbl)
    if not self.inBattle then return end
    CCSafeNotificationCenter:postNotification("RaidSystem_point_reflush")
end

function RaidSystem:pushNewDungeonLeaveFight(tbl)
    self.leaveFightData = tbl
    ----dump( "退出战斗推送" )
    ----dump(tbl)
    if not self.inBattle then return end
    CCSafeNotificationCenter:postNotification("RaidSystem_leave_fight")
end

function RaidSystem:pushNewDungeonOver(tbl)
    self.overData = tbl
    ----dump( "游戏结束推送" )
    ----dump(tbl)
    if not self.inBattle then return end
    CCSafeNotificationCenter:postNotification("RaidSystem_Over")
    CCSafeNotificationCenter:postNotification("RaidSystem_Over_after")
end

function RaidSystem:pushNewDungeonCityHp(tbl)
    self.cityHp = tbl
    ----dump( "回血推送" )
    ----dump(tbl)
    if not self.inBattle then return end
    CCSafeNotificationCenter:postNotification("RaidSystem_city_hp")
end

--亚特兰蒂斯boss 怪物技能推送
function RaidSystem:pushAtlantisBossRaidMonsterSkill(tbl)
    --这里接到服务器推送，先缓存一下数据，然后发消息，让battleview自己来取数据播放
    --防止当前玩家收到了推送，但是不在战斗场景，出现问题
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#f7z8of
    self.skillData = tbl 
    ----dump( "怪物技能推送" )
    ----dump(tbl)
    if not self.inBattle then return end
    CCSafeNotificationCenter:postNotification("AtlantisBossRaid_PlaySkill")
end

--严特兰蒂斯boss 技能攻击预警
function RaidSystem:pushNewDungeonSkillWarning(tbl)
    --这里接到服务器推送，先缓存一下数据，然后发消息，让battleview自己来取数据播放
    --防止当前玩家收到了推送，但是不在战斗场景，出现问题
    --http://10.1.3.209:8181/docs/a/a-1e5ot6i0nt7i7#c95vsu
    self.skillWarningData = tbl
    CCSafeNotificationCenter:postNotification("atlantis_attack_self")
end

function RaidSystem:pushNewDungeonBossReturn(tbl)

    gNotifierCenter:trigger("pushNewDungeonBossReturn", tbl)

end 


return RaidSystem