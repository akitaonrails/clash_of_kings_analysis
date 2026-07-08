---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE装备背包数据模型类
---------------------------------------------------------------------------------------------
-- 成员 : 
--      equipData   -- 装备背包内所有的pve装备数据
--      inEquipData -- 装备中的pve装备数据
---------------------------------------------------------------------------------------------

local PveEquipmentModel = class("PveEquipmentModel")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEquipmentModel:ctor()
    self.m_equipData = {}
    self.m_wearEquipData = {}
    self.m_limitNum = -1
    CC_SYNTHESIZE(self, "curSelectDelColor", "CurSelectDelColor", 0)
end
---------------------------------------------------------------------------------------------
-- setData -- 设置背包装备数据
---------------------------------------------------------------------------------------------
function PveEquipmentModel:setData(data)
    self.m_equipData = data
end
---------------------------------------------------------------------------------------------
-- getBagData -- 获取背包装备数据
---------------------------------------------------------------------------------------------
function PveEquipmentModel:getBagData()
    return self.m_equipData
end
---------------------------------------------------------------------------------------------
-- setWearEquipmentData -- 设置装备中的装备数据
---------------------------------------------------------------------------------------------
function PveEquipmentModel:setWearEquipmentData(equipArr)
    self.m_wearEquipData = equipArr
end
---------------------------------------------------------------------------------------------
-- getWearEquipmentData -- 获取背包装备数据
---------------------------------------------------------------------------------------------
function PveEquipmentModel:getWearEquipmentData()
    return self.m_wearEquipData
end
---------------------------------------------------------------------------------------------
-- setLimitNum -- 设置背包最大值
---------------------------------------------------------------------------------------------
function PveEquipmentModel:setLimitNum(data)
    self.m_limitNum = data
end
---------------------------------------------------------------------------------------------
-- getLimitNum -- 获取背包最大值
---------------------------------------------------------------------------------------------
function PveEquipmentModel:getLimitNum()
    return self.m_limitNum
end
function PveEquipmentModel:setLockLimitNum(data)
    self.m_lockLimitNum = data
end
function PveEquipmentModel:getLockLimitNum(data)
    return self.m_lockLimitNum 
end
return PveEquipmentModel