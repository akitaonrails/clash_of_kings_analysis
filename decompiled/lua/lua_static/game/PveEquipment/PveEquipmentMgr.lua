---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE装备系统管理类
---------------------------------------------------------------------------------------------
local PveEquipmentMgr = class("PveEquipmentMgr")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
local _instance = nil 
function PveEquipmentMgr.getInstance(  )
	if nil == _instance then
		_instance = PveEquipmentMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end
---------------------------------------------------------------------------------------------
-- ctor -- 初始化
---------------------------------------------------------------------------------------------
function PveEquipmentMgr:ctor()
    require("game.PveEquipment.PveEquipmentEvents")
end
---------------------------------------------------------------------------------------------
-- purge -- 数据回收  
---------------------------------------------------------------------------------------------
function PveEquipmentMgr:purge()
    self.equipModel = nil
end
---------------------------------------------------------------------------------------------
-- getEquipCommod -- 获取背包命令对象          
---------------------------------------------------------------------------------------------
function PveEquipmentMgr:getEquipCommod()
    return Drequire("game.PveEquipment.Commond.PveEquipmentCommond"):create()
end
---------------------------------------------------------------------------------------------
-- getEquipModel -- 获取背包模型对象         
---------------------------------------------------------------------------------------------
function PveEquipmentMgr:getEquipModel()
    if not self.equipModel then
        self.equipModel = require("game.PveEquipment.Model.PveEquipmentModel"):create()
    end
    return self.equipModel
end
---------------------------------------------------------------------------------------------
-- getEquipQuery -- 获取背包模型对象         
---------------------------------------------------------------------------------------------
function PveEquipmentMgr:getEquipQuery()
    return Drequire("game.PveEquipment.Query.PveEquipmentQuery"):create()
end
---------------------------------------------------------------------------------------------
-- getEquipUtils -- 获取pve装备通用工具
---------------------------------------------------------------------------------------------
function PveEquipmentMgr:getEquipUtils()
    return Drequire("game.PveEquipment.PveEquipmentUtils"):create()
end
---------------------------------------------------------------------------------------------
-- showBagView -- 展示装备背包视图
---------------------------------------------------------------------------------------------
function PveEquipmentMgr:showBagView()
    if not self:getEquipQuery():checkPveEquipOpen() then
        return
    end
	local view = Drequire("game.PveEquipment.View.PveEquipmentBaseView"):create()
	PopupViewController:addPopupInView(view)
end
return PveEquipmentMgr