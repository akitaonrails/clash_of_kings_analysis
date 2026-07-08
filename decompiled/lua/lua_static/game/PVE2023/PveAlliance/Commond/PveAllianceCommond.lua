---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE联盟 命令类
---------------------------------------------------------------------------------------------
local PveAllianceCommond = class("PveAllianceCommond")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveAllianceCommond:ctor()
    self.m_mgrIns = PveAllianceMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- reqPveAllianceData -- 获取联盟列表
-- 协议：           pveali.data        联盟在线信息
---------------------------------------------------------------------------------------------
-- 协议返参： 
--          uid                 string      玩家ID
--          name                string      名字
--          lastOnlineTime      long        最后在线时间
--          level               int         等级
--          power               long        战斗力
--          online              bool        true表示在线
--          u_info              sfsobj      头像信息
--             pic              string
--             picfraId         string
--             picVer           int
---------------------------------------------------------------------------------------------                                                  
function PveAllianceCommond:reqPveAllianceData()
    local cmd = 'pveali.data'
    local params = {}
    utils.requestServer( cmd, params, nil, function ( tbl )
        self:parseData(tbl.users)
        gNotifierCenter:trigger(PveAllianceEvents.ON_ALLIANCE_DATA_BACK, tbl)
    end )
end
---------------------------------------------------------------------------------------------
--  parseData -- 解析联盟数据
---------------------------------------------------------------------------------------------
function PveAllianceCommond:parseData(data)
    table.sort(data, function(a,b)
        if a.online ~= b.online then
            return a.online == '1'
        elseif a.lastOnlineTime ~= b.lastOnlineTime then
            return atoi(a.lastOnlineTime) > atoi(b.lastOnlineTime)
        else
            return atoi(a.power) > atoi(b.power)
        end
    end)
    self.m_mgrIns:getAllianceModel():setData(data)
end
return PveAllianceCommond