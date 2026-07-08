---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE日志 分类型处理类
---------------------------------------------------------------------------------------------
local PveDailyRecordHandler = {}
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

local c_color = "<s 18><c DEDEDEFF>"
local red_color = "<s 18><c DE0000FF>"
local blue_color = "<s 18><c 3DA4C6FF>"
local green_color = "<s 18><c 0b9700FF>"
local white_color = "<s 18><c FFFFFFFF>"

PveDailyRecordHandler[ PveDailyRecordType.BIRTH ] = function( data )
    -- 52630067={0}加入，出生点{1}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local pos_link = string.join('', "<h ", data.params[2], "@", data.params[2], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630067', userName, posTxt), c_color)
    return richText, getLang('52630067', data.params[1], data.params[2]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.ATK ] = function( data )
    -- 52630068={0}向敌人进攻，{1}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local pos_link = string.join('', "<h ", data.params[2], "@", data.params[2], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630068', userName, posTxt), c_color)
    return richText, getLang('52630068', data.params[1], data.params[2]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.EXPLORE_MONSTERS ] = function( data )
    -- 52630069={0}探索到敌人，{1}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local pos_link = string.join('', "<h ", data.params[2], "@", data.params[2], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630069', userName, posTxt), c_color)
    return richText, getLang('52630069', data.params[1], data.params[2]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.FIGHT_SUCC ] = function( data )
    -- 52630070={0}战斗成功，{1}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local pos_link = string.join('', "<h ", data.params[2], "@", data.params[2], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630070', userName, posTxt), c_color)
    return richText, getLang('52630070', data.params[1], data.params[2]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.FIGHT_FAIL ] = function( data )
    -- 52630071={0}战斗失败，{1}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local pos_link = string.join('', "<h ", data.params[2], "@", data.params[2], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630071', userName, posTxt), c_color)
    return richText, getLang('52630071', data.params[1], data.params[2]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.FIND_BUILD ] = function( data )
    -- 52630072={0}发现{1}，{2}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local buildConfig = PVEMapCtl:getPVEConfig():getCarrierConfig(data.params[2])
    local buildName = string.join('',white_color, getLang(buildConfig.name), c_color)
    local pos_link = string.join('', "<h ", data.params[3], "@", data.params[3], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630072', userName, buildName, posTxt), c_color)
    return richText, getLang('52630072', data.params[1], getLang(buildConfig.name), data.params[3]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.START_BUILD ] = function( data )
    -- 52630073={0}出发修建{1}
    -- local buildConfig = PVEMapCtl:getPVEConfig():getCarrierConfig(data.params[1])
    -- local buildName = string.join('',white_color, getLang(buildConfig.name), c_color)
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local pos_link = string.join('', "<h ", data.params[2], "@", data.params[2], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630073', userName, posTxt), c_color)
    return richText, getLang('52630073', data.params[1], data.params[2]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.BUILD_FINSH ] = function( data )
    -- 52630074={0}修建完成！{1}
    local buildConfig = PVEMapCtl:getPVEConfig():getCarrierConfig(data.params[1])
    local buildName = string.join('',white_color, getLang(buildConfig.name), c_color)
    local pos_link = string.join('', "<h ", data.params[2], "@", data.params[2], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630074', buildName, posTxt), c_color)
    return richText, getLang('52630074', getLang(buildConfig.name), data.params[2])
end

PveDailyRecordHandler[ PveDailyRecordType.HEAL ] = function( data )
    -- 52630075={0}治疗了{1}士兵，{2}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local soldierNum = string.join('',white_color, data.params[2], c_color)
    local pos_link = string.join('', "<h ", data.params[3], "@", data.params[3], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630075', userName, soldierNum, posTxt), c_color)
    return richText, getLang('52630075', data.params[1], data.params[2], data.params[3]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.RECRUIT ] = function( data )
    -- 52630076={0}招募了{1}士兵，{2}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local soldierNum = string.join('',white_color, data.params[2], c_color)
    local pos_link = string.join('', "<h ", data.params[3], "@", data.params[3], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630076', userName, soldierNum, posTxt), c_color)
    return richText, getLang('52630076', data.params[1], data.params[2], data.params[3]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.DYING ] = function( data )
    -- 52630077={0}没有士兵了，濒危状态。快去救他{1}。
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local pos_link = string.join('', "<h ", data.params[2], "@", data.params[2], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630077', userName, posTxt), c_color)
    return richText, getLang('52630077', data.params[1], data.params[2]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.ASSIST ] = function( data )
    -- 52630078={0}援助了{1}
    local user1Name = string.join('',white_color, data.params[1], c_color)
    local user2Name = string.join('',green_color, data.params[2], c_color)
    local richText = string.join('', c_color, getLang('52630078', user1Name, user2Name), c_color)
    return richText, getLang('52630078', data.params[1], data.params[2])
end

PveDailyRecordHandler[ PveDailyRecordType.ASSEMBLE ] = function( data )
    -- 52630079={0}开启了集结，{1}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local pos_link = string.join('', "<h ", data.params[2], "@", data.params[2], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630079', userName, posTxt), c_color)
    return richText, getLang('52630079', data.params[1], data.params[2]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.KICKED_ASSEMBLY ] = function( data )
    -- 52630080={0}被踢出集结队伍。
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local richText = string.join('', c_color, getLang('52630080', userName), c_color)
    return richText, getLang('52630080', data.params[1]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.FALL_EXPECTED_POSITION ] = function( data )
    -- 52630081=由于目标点数据变化等原因，{0}落在了{1}
    local pos1Txt = string.join('',green_color, data.params[1], c_color)
    local pos2Txt = string.join('',green_color, data.params[2], c_color)
    local richText = string.join('', c_color, getLang('52630081', pos1Txt, pos2Txt), c_color)
    return richText, getLang('52630081', data.params[1], data.params[2])
end

PveDailyRecordHandler[ PveDailyRecordType.BOSS_FIGHT ] = function( data )
    -- 52630082={0}报名了BOSS战，快去参加。
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local richText = string.join('', c_color, getLang('52630082', userName), c_color)
    return richText, getLang('52630082', data.params[1]), escMap
end

PveDailyRecordHandler[ PveDailyRecordType.BOSS_FIGHT_SUCC ] = function( data )
    -- 52630083=BOSS挑战成功，{0}人参加，耗时{1}，{2}
    local userNum = string.join('',white_color, data.params[1], c_color)
    local timeTxt = string.join('',red_color, format_time(atoi(data.params[2])), c_color)
    local pos_link = string.join('', "<h ", data.params[3], "@", data.params[3], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630083', userNum, timeTxt, posTxt), c_color)
    return richText, getLang('52630083', data.params[1], format_time(atoi(data.params[2])), data.params[3])
end

PveDailyRecordHandler[ PveDailyRecordType.BOSS_FIGHT_FAIL ] = function( data )
    -- 52630084=BOSS挑战失败，{0}人参加，耗时{1}，{2}
    local userNum = string.join('',white_color, data.params[1], c_color)
    local timeTxt = string.join('',red_color, format_time(atoi(data.params[2])), c_color)
    local pos_link = string.join('', "<h ", data.params[3], "@", data.params[3], ">")
    local posTxt = string.join('', green_color, pos_link, c_color)
    local richText = string.join('', c_color, getLang('52630084', userNum, timeTxt, posTxt), c_color)
    return richText, getLang('52630083', data.params[1], format_time(atoi(data.params[2])), data.params[3])
end

PveDailyRecordHandler[ PveDailyRecordType.BOSS_FIGHT_SUCC_REWARD ] = function( data )
    -- 52630085=击败了{0}，全员获得奖励！
    local query = PveReportMgr.getInstance():getBattleReportQuery()
    local monsterData = query:getMonsterConfig(data.params[2])
    local monsterIds = string.split(monsterData.monster_team,';')
    local monsterName = query:getMonsterName(monsterIds[1])
    local bossName = string.join('', white_color, monsterName, c_color)
    local richText = string.join('', c_color, getLang('52630085', bossName), c_color)
    return richText, getLang('52630085', bossName)
end

PveDailyRecordHandler[ PveDailyRecordType.EXPLORE_FORT ] = function( data )
    -- 52631505={0}探索了要塞，击杀了{1}个怪物，获得了{2}份奖励，{3}
    local escMap = {}
    escMap.userName = data.params[1]
    local userName = string.join('',white_color, '<$ userName>', c_color)
    local monsterNum = string.join('',white_color, data.params[2], c_color)
    local rewardNum = string.join('',white_color, data.params[3], c_color)
    local posTxt = ""
    if data.params[4] then
        local pos_link = string.join('', "<h ", data.params[4], "@", data.params[4], ">")
        posTxt = string.join('', green_color, pos_link, c_color)
    end
    local richText = string.join('', c_color, getLang('52631505', userName, monsterNum, rewardNum, posTxt), c_color)
    return richText, getLang('52631505', data.params[1], data.params[2], data.params[3], data.params[4] or ""), escMap
end

return PveDailyRecordHandler