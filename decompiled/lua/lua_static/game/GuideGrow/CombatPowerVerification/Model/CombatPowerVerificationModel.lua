---------------------------------------------------------------------------------------------
-- 模块 : COK - 战力验证 
-- 描述 : 战力验证 数据详情模型类
---------------------------------------------------------------------------------------------
-- 成员 : 
--      m_data                          页面数据
---------------------------------------------------------------------------------------------
local CombatPowerVerificationModel = class("CombatPowerVerificationModel")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function CombatPowerVerificationModel:ctor()
    CC_SYNTHESIZE(self, "data", "Data", {}) 
    CC_SYNTHESIZE(self, "selectLevel", "SelectLevel", 0) 
    CC_SYNTHESIZE(self, "selectType", "SelectType", 0) 
    CC_SYNTHESIZE(self, "curLevel", "CurLevel", 0) 
    CC_SYNTHESIZE(self, "curType", "CurType", 0) 
    CC_SYNTHESIZE(self, "battleResult", "BattleResult", false) 
    CC_SYNTHESIZE(self, "armyScope", "ArmyScope", 0) 
    CC_SYNTHESIZE(self, "playerPower", "PlayerPower", 0) 
end
return CombatPowerVerificationModel