---------------------------------------------------------------------------------------------
-- 模块 : COK - 装扮
-- 描述 : 附魔功能 管理类
---------------------------------------------------------------------------------------------
local FuMoNewMgr = class("FuMoNewMgr")
---------------------------------------------------------------------------------------------
-- getInstance -- 获取单例
---------------------------------------------------------------------------------------------
local _instance = nil 
function FuMoNewMgr.getInstance(  )
	if nil == _instance then
		_instance = FuMoNewMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end
---------------------------------------------------------------------------------------------
-- purge -- 数据回收  
---------------------------------------------------------------------------------------------
function FuMoNewMgr:purge()
    self.m_entranceModel = nil
end
---------------------------------------------------------------------------------------------
-- getFuMoNewCommod -- 获取附魔命令对象          
---------------------------------------------------------------------------------------------
function FuMoNewMgr:getFuMoNewCommod()
    return Drequire("game.FuMo.FuMoNew.Commond.FuMoNewCommond"):create()
end
---------------------------------------------------------------------------------------------
-- getFuMoNewQuery -- 获取附魔查询对象          
---------------------------------------------------------------------------------------------
function FuMoNewMgr:getFuMoNewQuery()
    return Drequire("game.FuMo.FuMoNew.Query.FuMoNewQuery"):create()
end
---------------------------------------------------------------------------------------------
-- getFuMoNewModel -- 获取附魔列表模型对象         
---------------------------------------------------------------------------------------------
function FuMoNewMgr:getFuMoNewModel()
    if not self.m_entranceModel then
        self.m_entranceModel = require("game.FuMo.FuMoNew.Model.FuMoNewModel"):create()
    end
    return self.m_entranceModel
end
---------------------------------------------------------------------------------------------
-- showView -- 展示页面
---------------------------------------------------------------------------------------------
function FuMoNewMgr:showView()
	if not self:getFuMoNewQuery():checkOpen() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
		return
	end
	local view = Drequire("game.FuMo.FuMoNew.View.FuMoNewView"):create()
	PopupViewController:addPopupInView(view)
end
---------------------------------------------------------------------------------------------
-- showRebornItemView -- 展示自动分解皮肤附魔道具返还页面
---------------------------------------------------------------------------------------------
function FuMoNewMgr:showRebornItemView(returnNum)
	local view = Drequire("game.FuMo.FuMoNew.View.FuMoNewRebornItemView"):create(returnNum)
	PopupViewController:addPopupView(view)
end
return FuMoNewMgr