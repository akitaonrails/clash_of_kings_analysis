---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报 查询类  
---------------------------------------------------------------------------------------------
local PveBattleReportQuery = class("PveBattleReportQuery")
local PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:ctor()
    self.pveReportMgr = PveReportMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- getReportListData -- 获取当前缓存中战报详情数据
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getReportListData()
    return self.pveReportMgr:getReportListModel():getData()
end
---------------------------------------------------------------------------------------------
-- getReportListDataWithUid -- 获取当前缓存中战报详情数据
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getReportListDataWithUid(mailId)
    local mapData = self.pveReportMgr:getReportListModel():getMapData()
    return mapData[mailId]
end
---------------------------------------------------------------------------------------------
-- getLastReportListOneData -- 获取最新一封邮件列表数据
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getLastReportListOneData()
    local data = self:getReportListData()
    return data and data[1]
end
---------------------------------------------------------------------------------------------
-- getLastReportLog -- 获取最新主UI战报展示
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getLastReportLog()
    local data = self:getLastReportListOneData()
    if table.isNilOrEmpty(data) then
        return getLang("138130")
    else
        local resultTxt = data.win == '1' and getLang("52630090") or getLang("52630091")
        local changeTime = GlobalData:call("changeTime", atoi(data.cTime) / 1000)
        return string.join('', utils.foramtInstantTime(changeTime), ' ', resultTxt), data.cTime
    end
end
---------------------------------------------------------------------------------------------
-- getTeamNameWithData -- 获取队伍名称
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getTeamNameWithData(data)
    local teamStr = data.monster_team
    local config = PVEMapCtl:getPVEConfig():getBaseMonsterConfig(teamStr)
    if table.isNilOrEmpty(config) then
        config = self:getMonsterConfig(data.id)
    end
    if table.isNilOrEmpty(config) then
        config = self:getMonsterConfig(data.leaderId)
    end
    return getLang(config.name)
end
---------------------------------------------------------------------------------------------
-- getTeamProcessWithData -- 获取队伍兵力进度
-- 返回：剩余兵力process，受伤兵力process
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getTeamProcessWithData(data)
    local leftNum = 0
    local hurtNum = 0
    local allNum = 0
    for _,v in ipairs(data.fightInfos) do
        leftNum = leftNum + v.soldier
        hurtNum = hurtNum + atoi(v.hurtSoldier)
        allNum = allNum + v.maxSoldier
    end
    return leftNum, allNum, leftNum / allNum, 0
end
---------------------------------------------------------------------------------------------
-- getMyLocation -- 获取我方位置信息，统一下获取方式
-- 后端备注：playerAB    int     所属方1 A（左）  2 B（右）
-- 我方位于下方，对应服务端下发的 2 B（右）
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getMyLocation()
    return 2
end
---------------------------------------------------------------------------------------------
-- getEnemyAndMyPlayerData -- 获取详情数据中敌人和自己的数据
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getEnemyAndMyPlayerData(data)
    local player1IsEnemy = data.player1.playerAB == self:getMyLocation()
    if player1IsEnemy then
        return data.player1, data.player2
    else
        return data.player2, data.player1
    end
end
---------------------------------------------------------------------------------------------
-- getCurReportDetailData -- 获取当前缓存中战报详情数据
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getCurReportDetailData()
    return self.pveReportMgr:getReportDetailModel():getData()
end
---------------------------------------------------------------------------------------------
-- getSelectDetailData -- 获取缓存中要选中显示的数据
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getSelectDetailData(isEnemy)
    local detailModel = self.pveReportMgr:getReportDetailModel()
    return isEnemy and detailModel:getEnemyData() or detailModel:getMyData()
end
---------------------------------------------------------------------------------------------
-- getRolePositionTxt -- 获取缓存中要选中显示的数据
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getRolePositionTxt(data)
    return data and string.join('', data.row + 1, "_", data.col + 1) or ""
end
---------------------------------------------------------------------------------------------
-- getMonsterName -- 查询怪物名称
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getMonsterName(monsterId)
    local baseConfig = PVEMapCtl:getPVEConfig():getBaseMonsterConfig(monsterId)
    return baseConfig and getLang(baseConfig.name) or ""
end
---------------------------------------------------------------------------------------------
-- getMonsterIcon -- 查询怪物头像
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getMonsterIcon(monsterId)
    local monsterIds = string.split(monsterId,';')
    local baseConfig = PVEMapCtl:getPVEConfig():getBaseMonsterConfig(monsterIds[1])
    return baseConfig and baseConfig.icon and baseConfig.icon .. ".png"
end
---------------------------------------------------------------------------------------------
-- getMonsterPic -- 查询怪物立绘
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getMonsterPic(monsterId)
    local monsterIds = string.split(monsterId,';')
    local baseConfig = PVEMapCtl:getPVEConfig():getBaseMonsterConfig(monsterIds[1])
    return baseConfig and baseConfig.pic and baseConfig.pic .. ".png"
end
---------------------------------------------------------------------------------------------
-- getMonsterConfig -- 获取怪物配置
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getMonsterConfig(id)
    local baseConfig = PVEMapCtl:getPVEConfig():getMonsterConfig(id)
    return baseConfig
end
---------------------------------------------------------------------------------------------
-- checkUnReadBattleReport -- 查询是否有未读邮件
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:checkUnReadBattleReport()
    local data = self:getReportListData()
    local info = table.find(data, function(cur)
        return cur.status == '0'
    end)
    return not not info
end
---------------------------------------------------------------------------------------------
-- getSkillName -- 获取技能名称
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:getSkillName(skillId)
    return getLang('52630126')
end
---------------------------------------------------------------------------------------------
-- checkEndWithMaxRound -- 查询是否到达最大轮次失利
---------------------------------------------------------------------------------------------
--  入参： 
--      data      string        玩家战报数据
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:checkEndWithMaxRound(data)
    local fightInfo = data.fightInfos
    -- 还存在拥有剩余兵力的玩家，说明达到最大轮次了
    local info = table.find(fightInfo, function(cur)
        return atoi(cur.soldier) > 0
    end)
    return not not info
end
---------------------------------------------------------------------------------------------
-- checkReceiveNewReport -- 检查是否获得新战报
---------------------------------------------------------------------------------------------
function PveBattleReportQuery:checkReceiveNewReport()
    return self.pveReportMgr:getReportListModel():getReceiveNewReport()
end
return PveBattleReportQuery