---------------------------------------------------------------------------------------------
-- 模块 : COK - 战力验证 
-- 描述 : 战力验证  管理类
---------------------------------------------------------------------------------------------
local CombatPowerVerificationMgr = class("CombatPowerVerificationMgr")
---------------------------------------------------------------------------------------------
-- getInstance -- 获取单例
---------------------------------------------------------------------------------------------
local _instance = nil 
function CombatPowerVerificationMgr.getInstance(  )
	if nil == _instance then
		_instance = CombatPowerVerificationMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end
---------------------------------------------------------------------------------------------
-- purge -- 数据回收
---------------------------------------------------------------------------------------------
function CombatPowerVerificationMgr:purge()
    self.m_model = nil
	self.m_monsterConfig = nil
end
---------------------------------------------------------------------------------------------
-- fireEvent -- 处理c调用
---------------------------------------------------------------------------------------------
function CombatPowerVerificationMgr:fireEvent(newKey, dict)
    if newKey == "getMonsterInfo" then
        local tbl = dictToLuaTable(dict)
        local allData = luaXmlController:getGroupByKey('luaxml_power_verify')
        local monsterData = allData[tbl.id]
        if monsterData then
            local pic = monsterData.pic
            local name = monsterData.name
            dict:setObject(CCString:create(pic), "pic")
            dict:setObject(CCString:create(name), "name")
        end
    end
end
---------------------------------------------------------------------------------------------
-- getCommand -- 获取命令对象
---------------------------------------------------------------------------------------------
function CombatPowerVerificationMgr:getCommand()
    return Drequire("game.GuideGrow.CombatPowerVerification.Command.CombatPowerVerificationCommand"):create()
end
---------------------------------------------------------------------------------------------
-- getQuery -- 获取查询对象
---------------------------------------------------------------------------------------------
function CombatPowerVerificationMgr:getQuery()
    return Drequire("game.GuideGrow.CombatPowerVerification.Query.CombatPowerVerificationQuery"):create()
end
---------------------------------------------------------------------------------------------
-- getModel -- 获取数据对象
---------------------------------------------------------------------------------------------
function CombatPowerVerificationMgr:getModel()
    if not self.m_model then
        self.m_model = require("game.GuideGrow.CombatPowerVerification.Model.CombatPowerVerificationModel"):create()
    end
    return self.m_model
end
---------------------------------------------------------------------------------------------
-- getMonsterConfig -- 获取数据配置对象
---------------------------------------------------------------------------------------------
function CombatPowerVerificationMgr:getMonsterConfig()
    if not self.m_monsterConfig then
        self.m_monsterConfig = require("game.GuideGrow.CombatPowerVerification.CPVMonsterConfig"):create()
    end
    return self.m_monsterConfig
end
---------------------------------------------------------------------------------------------
-- showView -- 展示页面
---------------------------------------------------------------------------------------------
function CombatPowerVerificationMgr:showView()
	if not self:getQuery():checkOpen() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
		return
	end
	local view = Drequire("game.GuideGrow.CombatPowerVerification.View.CombatPowerVerificationView"):create()
	PopupViewController:addPopupInView(view)
end
return CombatPowerVerificationMgr