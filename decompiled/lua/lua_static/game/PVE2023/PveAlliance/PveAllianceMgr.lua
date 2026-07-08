---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟 管理类
---------------------------------------------------------------------------------------------
local PveAllianceMgr = class("PveAllianceMgr")
---------------------------------------------------------------------------------------------
-- getInstance -- 获取单例
---------------------------------------------------------------------------------------------
local _instance = nil 
function PveAllianceMgr.getInstance(  )
	if nil == _instance then
		_instance = PveAllianceMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end
---------------------------------------------------------------------------------------------
-- ctor -- 初始化
---------------------------------------------------------------------------------------------
function PveAllianceMgr:ctor()
    require("game.PVE2023.PveAlliance.PveAllianceEvents")
end
---------------------------------------------------------------------------------------------
-- purge -- 数据回收  
---------------------------------------------------------------------------------------------
function PveAllianceMgr:purge()
    self.m_allianceModel = nil
end
---------------------------------------------------------------------------------------------
-- getAllianceCommod -- 获取联盟命令对象          
---------------------------------------------------------------------------------------------
function PveAllianceMgr:getAllianceCommod()
    return Drequire("game.PVE2023.PveAlliance.Commond.PveAllianceCommond"):create()
end

---------------------------------------------------------------------------------------------
-- getAllianceQuery -- 获取联盟查询对象          
---------------------------------------------------------------------------------------------
function PveAllianceMgr:getAllianceQuery()
    return Drequire("game.PVE2023.PveAlliance.Query.PveAllianceQuery"):create()
end
---------------------------------------------------------------------------------------------
-- getAllianceModel -- 获取联盟列表模型对象         
---------------------------------------------------------------------------------------------
function PveAllianceMgr:getAllianceModel()
    if not self.m_allianceModel then
        self.m_allianceModel = require("game.PVE2023.PveAlliance.Model.PveAllianceModel"):create()
    end
    return self.m_allianceModel
end
return PveAllianceMgr