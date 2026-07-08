---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 任务 管理类
---------------------------------------------------------------------------------------------
local PveTaskMgr = class("PveTaskMgr")
---------------------------------------------------------------------------------------------
-- getInstance -- 获取单例
---------------------------------------------------------------------------------------------
local _instance = nil 
function PveTaskMgr.getInstance(  )
	if nil == _instance then
		_instance = PveTaskMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end
---------------------------------------------------------------------------------------------
-- ctor -- 初始化
---------------------------------------------------------------------------------------------
function PveTaskMgr:ctor()
    require("game.PVE2023.PveTask.PveTaskEvents")
end
---------------------------------------------------------------------------------------------
-- purge -- 数据回收  
---------------------------------------------------------------------------------------------
function PveTaskMgr:purge()
    self.m_taskModel = nil
end
---------------------------------------------------------------------------------------------
-- getTaskCommod -- 获取任务命令对象          
---------------------------------------------------------------------------------------------
function PveTaskMgr:getTaskCommod()
    return Drequire("game.PVE2023.PveTask.Commond.PveTaskCommond"):create()
end

---------------------------------------------------------------------------------------------
-- getTaskQuery -- 获取任务查询对象          
---------------------------------------------------------------------------------------------
function PveTaskMgr:getTaskQuery()
    return Drequire("game.PVE2023.PveTask.Query.PveTaskQuery"):create()
end
---------------------------------------------------------------------------------------------
-- getTaskListModel -- 获取任务列表模型对象         
---------------------------------------------------------------------------------------------
function PveTaskMgr:getTaskListModel()
    if not self.m_taskModel then
        self.m_taskModel = require("game.PVE2023.PveTask.Model.PveTaskModel"):create()
    end
    return self.m_taskModel
end
---------------------------------------------------------------------------------------------
-- showTaskView -- 展示任务页面
---------------------------------------------------------------------------------------------
function PveTaskMgr:showTaskView()
	local view = Drequire("game.PVE2023.PveTask.View.PveTaskView"):create()
	PopupViewController:addPopupInView(view)
end

function PveTaskMgr:requestAllData()
	local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
    local stageConfig = PVEMapCtl:getPVEConfig():getSettingConfig("pve_season_task")
    if stageConfig and stageConfig.k1 == '1' then
        utils.requestServer( 'pvetask.dataAll', {}, nil, function ( tbl )
            for key, v in pairs(tbl) do
                PveTaskMgr.getInstance():getTaskCommod():parseDataNew(v,tonumber(key))
            end
        end )
    end
    
    PveTaskMgr.getInstance():getTaskCommod():reqPveTaskTypeFinish()
end

return PveTaskMgr