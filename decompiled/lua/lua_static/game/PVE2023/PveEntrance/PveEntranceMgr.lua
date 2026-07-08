---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 入口 管理类
---------------------------------------------------------------------------------------------
local PveEntranceMgr = class("PveEntranceMgr")
---------------------------------------------------------------------------------------------
-- getInstance -- 获取单例
---------------------------------------------------------------------------------------------
local _instance = nil 
function PveEntranceMgr.getInstance(  )
	if nil == _instance then
		_instance = PveEntranceMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end
---------------------------------------------------------------------------------------------
-- ctor -- 初始化
---------------------------------------------------------------------------------------------
function PveEntranceMgr:ctor()
    require("game.PVE2023.PveEntrance.PveEntranceEvents")
end
---------------------------------------------------------------------------------------------
-- purge -- 数据回收  
---------------------------------------------------------------------------------------------
function PveEntranceMgr:purge()
    self.m_entranceModel = nil
	local refreshTimerKey = self:getEntranceQuery():getRefreshTimerKey()
	DataController.TimeEventController:removeTimeListener(refreshTimerKey)
end
---------------------------------------------------------------------------------------------
-- getEntranceCommod -- 获取入口命令对象          
---------------------------------------------------------------------------------------------
function PveEntranceMgr:getEntranceCommod()
    return Drequire("game.PVE2023.PveEntrance.Commond.PveEntranceCommond"):create()
end
---------------------------------------------------------------------------------------------
-- getEntranceQuery -- 获取入口查询对象          
---------------------------------------------------------------------------------------------
function PveEntranceMgr:getEntranceQuery()
    return Drequire("game.PVE2023.PveEntrance.Query.PveEntranceQuery"):create()
end
---------------------------------------------------------------------------------------------
-- getEntranceModel -- 获取入口列表模型对象         
---------------------------------------------------------------------------------------------
function PveEntranceMgr:getEntranceModel()
    if not self.m_entranceModel then
        self.m_entranceModel = require("game.PVE2023.PveEntrance.Model.PveEntranceModel"):create()
    end
    return self.m_entranceModel
end
---------------------------------------------------------------------------------------------
-- showView -- 展示页面
---------------------------------------------------------------------------------------------
function PveEntranceMgr:showView()
	if CCLoadSprite:call("loadDynamicResourceByName", string.format("PVE2023_face"))  == false then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("684123"))
		return
	end
	if not self:getEntranceQuery():checkOpen() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
		return
	end
	local view = Drequire("game.PVE2023.PveEntrance.View.PveEntranceView"):create()
	PopupViewController:addPopupInView(view)
end
---------------------------------------------------------------------------------------------
-- showRankView -- 展示报名排行页面
---------------------------------------------------------------------------------------------
function PveEntranceMgr:showRankView()
	local view = Drequire("game.PVE2023.PveEntrance.View.PveEntranceRank"):create()
	PopupViewController:addPopupInView(view)
end
---------------------------------------------------------------------------------------------
-- showSelectView -- 展示选择页面
---------------------------------------------------------------------------------------------
function PveEntranceMgr:showSelectView()
	local view = Drequire("game.PVE2023.PveEntrance.View.PveEntranceSelectView"):create()
	PopupViewController:addPopupView(view)
end
---------------------------------------------------------------------------------------------
-- showRewardView -- 展示等级奖励页面
---------------------------------------------------------------------------------------------
function PveEntranceMgr:showRewardView()
	--local view = Drequire("game.PVE2023.PveEntrance.View.PveEntranceReward"):create()
	--PopupViewController:addPopupView(view)
	local PveTaskMgrIns = PveTaskMgr.getInstance()
	PveTaskMgrIns:showTaskView()
end
---------------------------------------------------------------------------------------------
-- tryAddRefreshTimer -- 尝试添加刷新定时器
---------------------------------------------------------------------------------------------
function PveEntranceMgr:tryAddRefreshTimer(tbl)
    local endTime = tonumber(tbl.endTime or 0) / 1000
	if endTime > 0 and self.m_refreshTime ~= endTime then
		local function refreshEntranceData()
			self:getEntranceCommod():reqData()
		end
		-- 到时间+3秒后，重新刷新一下数据，仅请求一次。
		DataController.TimeEventController:addTimeListener({
			key = self:getEntranceQuery():getRefreshTimerKey(),
			time = endTime + 3,
			_callBack = refreshEntranceData,
		})
		self.m_refreshTime = endTime
	end
end
return PveEntranceMgr