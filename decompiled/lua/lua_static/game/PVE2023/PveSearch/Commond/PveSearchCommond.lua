---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE搜索 命令类
---------------------------------------------------------------------------------------------
local PveSearchCommond = class("PveSearchCommond")
local PveUtils = Drequire('game.PVE2023.PveUtils')
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveSearchCommond:ctor()
    self.pveSearchMgr = PveSearchMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- reqTileFind -- 获取获取资源点
-- 协议：           pve.res.tile.find        世界地图查找
---------------------------------------------------------------------------------------------
-- 协议入参： 
--      type             类型
--      level            等级默认1，有需要就传
---------------------------------------------------------------------------------------------
-- 协议返参： 
--      type            类型
--      x               int                     坐标
--      y               int                     坐标
---------------------------------------------------------------------------------------------    
function PveSearchCommond:reqTileFind(type, level, move_open)
    local cmd = 'pve.res.tile.find'
    local params = {
        {"type", CCInteger:create(type)},
        {"level", CCInteger:create(level)},
    }
    utils.requestServer( cmd, params, nil, function ( tbl )
        if move_open then
            PveUtils.gotoTileAndTryOpen(tbl.x, tbl.y, type ~= PveSearchType.FOG)
        end
        gNotifierCenter:trigger(PveSearchEvents.ON_SEARCH_DATA_BACK, tbl)
    end )
end
---------------------------------------------------------------------------------------------
-- loadLocalData -- 初始化本地配置数据
---------------------------------------------------------------------------------------------
function PveSearchCommond:loadLocalData()
    local data = self.pveSearchMgr:getSearchModel():getSearchData()
    if table.isNilOrEmpty(data) then
        local config = luaXmlController:getGroupByKey("luaxml_pve_map_search")
        local listData = {}
        for _,v in pairs(config) do
            table.insert(listData, v)
        end
        table.sort(listData, function(a,b)
            return atoi(a.order) < atoi(b.order)
        end)
        self.pveSearchMgr:getSearchModel():setSearchData(listData)
    end
end
return PveSearchCommond