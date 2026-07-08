---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报 命令类
---------------------------------------------------------------------------------------------
local PveBattleReportCommond = class("PveBattleReportCommond")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBattleReportCommond:ctor()
    self.pveReportMgr = PveReportMgr.getInstance()
    self.m_query = self.pveReportMgr:getBattleReportQuery()
end
---------------------------------------------------------------------------------------------
--  reqFightReportList -- 邮件列表
--  协议：crosspve.fightReport                                                 
---------------------------------------------------------------------------------------------
--  协议返参： 
--      reports     array
--      名称    |   类型     | 注释 
--      cTime   |   long    | 时间
--      type    |   int     | 类型
--      mailId  |   string  | 邮件ID
--      defUid  |   string  | 攻击方uid
--      atkUid  |   string  | 防守方怪物ID
--      pointId |   int     | 位置
--      win     |   int     | 赢 1攻击方 2防守
--      status  |    int    | 0未读取，未领取，1已读，未领取，2已读，已领取
---------------------------------------------------------------------------------------------                                                  
function PveBattleReportCommond:reqFightReportList()
    local cmd = 'crosspve.fightReport'
    local params = {}
    utils.requestServer( cmd, params, nil, function ( tbl )
        self:parseData(tbl.reports)
        gNotifierCenter:trigger(PveBattleReportEvents.ON_BATTLE_REPORT_DATA_BACK)
    end )
end
---------------------------------------------------------------------------------------------
--  parseData -- 解析邮件列表数据
---------------------------------------------------------------------------------------------
function PveBattleReportCommond:parseData(data)
    table.sort(data, function(a,b)
        return atoi(a.cTime) > atoi(b.cTime)
    end)
    self.pveReportMgr:getReportListModel():setData(data)
end
---------------------------------------------------------------------------------------------
--  reqFightReportDetails -- 邮件详情
--  协议：crosspve.fightDetails
---------------------------------------------------------------------------------------------
--  协议入参： 
--      mailId      string 邮件ID
---------------------------------------------------------------------------------------------
--  协议返参： 
--      reports     array
--      战报格式说明
--      firstAtk        int     谁先出手 1 A（左）  2 B（右）
--      round           int     总共回合数
--      win             int     赢的一方 1 A（左）  2 B（右）
--      startTime       long    开始时间
--      endTime         long    结束时间
--      pointId         int     坐标点
--      exp             init    获得经验
--      item            stirng  获得道具
--      itemNum 	    stirng  获得道具数量
--      fightType       int     战报类型：1为普通，2为集结
--      player1         A信息 SFSObject对象
--                      playerAB    int     所属方1 A（左）  2 B（右）
--                      sumSoldier  long    累计兵量
--                      soldier     long    剩余兵量
--                      fightInfos  战斗对象信息，数组
--                             uid     string  玩家ID或者怪物ID
--                             name    string  名字
--                             col     int     列
--                             row     int     行
--                             id      int     占位ID
--                             soldier long    剩余兵量
--                             maxSoldier  long   初始兵量
--                             hurtSoldier long    伤兵，死转伤出来的
--                             level   int     等级
--                      tags    string  标签 ;分隔，可能会空
--                      leaderId    string  如果是集结，表示队长uid
--                      extProps     扩展信息
--                                 fightAttrs      战斗属性array
--                                                 id int  作用号id
--                                                 v  long     属性值
--                                 equips          装备列表 array
--                                                 uuid    string 唯一id
--                                                 uid     string 玩家id
--                                                 on      int 0 未穿戴 1已穿戴
--                                                 configId    int 配置id
--                                                 extraProperty   string 装备额外属性
--                                                 power           long 战斗力
--      player2         B信息
--                      数据结构同player1

--      rounds          战斗回合数据 数组
--                      round       int 表示当前所属回合
--                      fightActions    战斗日志 数组
--                                 fightActionType     int 动作类型 1普通攻击 2技能攻击，3反弹攻击 4攻击被闪避 5战斗结束
--                                 id                  int 攻击方占位ID
--                                 targets             攻击的目标，数组
--                                                     id          int 被攻击的玩家占位
--                                                     oldVal      long 攻击前的兵量
--                                                     value       long 被打兵量
--                                                     effectType  1普通攻击 2技能攻击
--                                                     hurt        double 打出的伤害
--                                                     skillId     string  技能ID
---------------------------------------------------------------------------------------------   
function PveBattleReportCommond:reqFightReportDetails(mailId)
    self.pveReportMgr:getReportDetailModel():clearData()
    local cmd = 'crosspve.fightDetails'
    local params = {
        {"mailId", CCString:create(mailId)},
    }
    utils.requestServer( cmd, params, nil, function ( tbl )
        local reportData = utils.jsonDecode(tbl.report)
        if tbl.rewardArray then
            local rwdTbl = utils.jsonDecode(tbl.rewardArray)
            local rwdList = {}
            for _,rewardData in ipairs(rwdTbl) do
                for k,v in ipairs(rewardData) do
                    if table.isNilOrEmpty(rwdList) or v.type == 42 then
                        table.insert(rwdList, v)
                    else
                        local info = table.find(rwdList, function(cur)
                            return cur.type == v.type and cur.value.itemId == v.value.itemId
                        end)
                        if info then
                            info.value.rewardAdd = info.value.rewardAdd + v.value.rewardAdd
                        else
                            table.insert(rwdList, v)
                        end
                    end
                end
            end
            reportData.rewardArray = rwdList
        end
        self:setReportListHadRead(mailId)
        self.pveReportMgr:getReportDetailModel():setData(reportData)
        self:convertReportDetailData(reportData)
        gNotifierCenter:trigger(PveBattleReportEvents.ON_BATTLE_REPORT_DETAIL_BACK)
    end )
end
function PveBattleReportCommond:setReportListHadRead(mailId)
    local reportOneListData = self.m_query:getReportListDataWithUid(mailId)
    if reportOneListData and reportOneListData.status == '0' then
        reportOneListData.status = '1'
    end
end
---------------------------------------------------------------------------------------------
-- convertReportDetailData -- 处理详情数据
---------------------------------------------------------------------------------------------
function PveBattleReportCommond:convertReportDetailData(data)
    local enemyPlayerData, myPlayerData = self.m_query:getEnemyAndMyPlayerData(data)
    local xmlData = luaXmlController:getGroupByKey('luaxml_pve_lordDetails')

    local function tryUpdateShowData(showData, config, infoValue)
        showData = showData or {}
        showData.__xmlData = config or {}
        showData.__cacheData = showData.__cacheData or {}
        table.insert(showData.__cacheData, infoValue)
        return showData
    end

    local function sortShowData(showData)
        table.sort(showData, function(a, b)
            return atoi(a.__xmlData.order) < atoi(b.__xmlData.order)
        end)
    end

    if enemyPlayerData.fightInfos then
        local enemyData = {}
        for _,fightInfo in ipairs(enemyPlayerData.fightInfos) do
            local idx = 1
            enemyData[idx] = tryUpdateShowData(enemyData[idx], nil, { monsterId = fightInfo.uid })
            idx = idx + 1
            for k,v in pairs(xmlData) do
                if v.battle_report == '1' and v.battle_report_monster == '1' then
                    local infoValue = self:parseFightInfoData(v.info, fightInfo, true)
                    enemyData[idx] = tryUpdateShowData(enemyData[idx], v, infoValue)
                    idx = idx + 1
                end
            end
        end
        sortShowData(enemyData)
        self.pveReportMgr:getReportDetailModel():setEnemyData(enemyData)
    end

    if myPlayerData.fightInfos then
        local myData = {}
        for _,fightInfo in ipairs(myPlayerData.fightInfos) do
            local idx = 1
            myData[idx] = tryUpdateShowData(myData[idx], nil, {u_info = fightInfo.u_info , uid = fightInfo.uid})
            idx = idx + 1
            for k,v in pairs(xmlData) do
                if v.battle_report == '1' then
                    local infoValue = self:parseFightInfoData(v.info, fightInfo)
                    myData[idx] = tryUpdateShowData(myData[idx], v, infoValue)
                    idx = idx + 1
                end
            end
        end
        sortShowData(myData)
        self.pveReportMgr:getReportDetailModel():setMyData(myData)
    end
end
---------------------------------------------------------------------------------------------
-- parseFightInfoData -- 解析战报详情数据
---------------------------------------------------------------------------------------------
function PveBattleReportCommond:parseFightInfoData(data_type, info, isMonster)
    if data_type == 'name' then
        return isMonster and self.m_query:getMonsterName(info.name) or info.name
    elseif data_type == 'powNum' then
        return CC_CMDITOA(info.power) or 0
    elseif data_type == 'position' then
        return string.join('', info.row + 1, "_", info.col + 1)
    elseif data_type == 'remainingNum' then
        return info.soldier or 0
    elseif data_type == 'deathNum' then
        return info.maxSoldier - info.soldier - atoi(info.hurtSoldier)
    elseif data_type == 'hurtNum' then
        return atoi(info.hurtSoldier)
    elseif data_type == 'attackCount' then
        return info.atkNum or 0
    elseif data_type == 'maxAttack' then
        return string.join('', info.maxAttack or 0, '%') 
    elseif data_type == 'maxDefense' then
        return string.join('', info.maxDefense or 0, '%') 
    elseif data_type == 'maxHp' then
        return string.join('', info.maxHp or 0, '%') 
    elseif data_type == 'soldierId' then
        return info.soldierId or ''
    elseif data_type == 'equip1' then
        return info.extProps and info.extProps.equips and info.extProps.equips[1] or {}
    elseif data_type == 'equip2' then
        return info.extProps and info.extProps.equips and info.extProps.equips[2] or {}
    end
end
---------------------------------------------------------------------------------------------
-- onHandlePushMail -- 处理推送战报
---------------------------------------------------------------------------------------------
function PveBattleReportCommond:onHandlePushMail(data)
    local listModel = self.pveReportMgr:getReportListModel()
    listModel:setTopData(data)
    self:refreshReceiveNewReport(true)
    gNotifierCenter:trigger(PveBattleReportEvents.ON_BATTLE_REPORT_DATA_BACK,data)
end
---------------------------------------------------------------------------------------------
--  reqReadAllFightReport -- 邮件全部已读
--  协议：crosspve.fightReadAll                                           
---------------------------------------------------------------------------------------------
--  协议返参： 
--  succ  bool  true表示设置成功
---------------------------------------------------------------------------------------------                                                  
function PveBattleReportCommond:reqReadAllFightReport()
    local cmd = 'crosspve.fightReadAll'
    local params = {}
    utils.requestServer( cmd, params, nil, function ( tbl )
        if tbl.succ == '1' then
            self.pveReportMgr:getReportListModel():setAllDataRead()
            gNotifierCenter:trigger(PveBattleReportEvents.ON_BATTLE_REPORT_DATA_BACK)
        end
    end )
end
---------------------------------------------------------------------------------------------
-- refreshReceiveNewReport -- 设置是否获得新战报
---------------------------------------------------------------------------------------------
function PveBattleReportCommond:refreshReceiveNewReport(receive_new)
    self.pveReportMgr:getReportListModel():setReceiveNewReport(receive_new)
end
return PveBattleReportCommond
