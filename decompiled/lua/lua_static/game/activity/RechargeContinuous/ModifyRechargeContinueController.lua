-- @Author: tangwen
-- @Date:   2019-07-04 16:09:00
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-08 14:19:46
local ModifyRechargeContinueController = class("ModifyRechargeContinueController")

local _instance = nil
function ModifyRechargeContinueController.getInstance()
    if _instance == nil then
        _instance = ModifyRechargeContinueController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ModifyRechargeContinueController:ctor()
	self.m_actId = "57188"
end

function ModifyRechargeContinueController:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("continue_pay")
    return self.m_openFlag
end

function ModifyRechargeContinueController:purge()
	self.m_activityPage = nil
	self.m_hadLoadedRes = nil
	self.m_openFlag = nil
    _instance = nil
end

function ModifyRechargeContinueController:showView(  )
	local view = nil
	if self:isOpen() then
		view = Drequire("game.activity.RechargeContinuous.RechargeContinuousView_V1"):create()
    	PopupViewController:addPopupInView(view)
	else
		view = Drequire("game.activity.RechargeContinuous.RechargeContinuousView"):create()
    	PopupViewController:addPopupInView(view)
	end
	return view
end

function ModifyRechargeContinueController:getCellConfig(  )
	return self:isOpen() and {"game.activity.RechargeContinuous.RechargeContinuousCell_V1","RechargeContinuousCell"} or
		{"game.activity.RechargeContinuous.RechargeContinuousCell","RechargeContinuousCell"}
end

function ModifyRechargeContinueController:makeResReadyById( id )
	if string.isNilOrEmpty(id) or not self:isOpen() or self.m_hadLoadedRes then
		return
	end
	local res = self.m_activityPage
	if not res then
		res = CCCommonUtilsForLua:getGroupByKey("activity_page")
		self.m_activityPage = res
	end
	local pageInfo = res[id]
	if not pageInfo then
		return
	end

	local actId = pageInfo.call_activity
	if not string.isNilOrEmpty(actId) and actId == self.m_actId then
		-- cclog("do makeResReadyById %s",id)
		self.m_hadLoadedRes = true
		CCLoadSprite:call("loadDynamicResourceByName", "RechargeContinuous_face")
		return true
	end

end

return ModifyRechargeContinueController