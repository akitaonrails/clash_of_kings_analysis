---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE搜索 管理类
---------------------------------------------------------------------------------------------
local PveSearchMgr = class("PveSearchMgr")
---------------------------------------------------------------------------------------------
-- getInstance -- 获取单例
---------------------------------------------------------------------------------------------
local _instance = nil 
function PveSearchMgr.getInstance(  )
	if nil == _instance then
		_instance = PveSearchMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end
---------------------------------------------------------------------------------------------
-- ctor -- 初始化
---------------------------------------------------------------------------------------------
function PveSearchMgr:ctor()
    require("game.PVE2023.PveSearch.PveSearchEvents")
end
---------------------------------------------------------------------------------------------
-- purge -- 数据回收  
---------------------------------------------------------------------------------------------
function PveSearchMgr:purge()
	self.m_searchModel = nil
end
---------------------------------------------------------------------------------------------
-- getSearchCommond -- 获取搜索命令对象          
---------------------------------------------------------------------------------------------
function PveSearchMgr:getSearchCommond()
    return Drequire("game.PVE2023.PveSearch.Commond.PveSearchCommond"):create()
end
---------------------------------------------------------------------------------------------
-- getSearchQuery -- 获取查询对象          
---------------------------------------------------------------------------------------------
function PveSearchMgr:getSearchQuery()
    return Drequire("game.PVE2023.PveSearch.Query.PveSearchQuery"):create()
end
---------------------------------------------------------------------------------------------
-- getSearchModel -- 获取搜索模型对象         
---------------------------------------------------------------------------------------------
function PveSearchMgr:getSearchModel()
    if not self.m_searchModel then
        self.m_searchModel = require("game.PVE2023.PveSearch.Model.PveSearchModel"):create()
    end
    return self.m_searchModel
end
return PveSearchMgr