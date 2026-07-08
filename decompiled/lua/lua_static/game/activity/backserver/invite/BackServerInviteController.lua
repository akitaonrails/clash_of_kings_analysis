--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          回归服 控制器                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerInviteController = class("BackServerInviteController")

local LOCAL_POP_BACKSERVER_INVITE_VIEW = "LOCAL_POP_BACKSERVER_INVITE_VIEW"
 --[[********************************************************************************************
 * getInstance                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
local _BackServerInviteCtl_ = _BackServerInviteCtl_ or nil
function BackServerInviteController.getInstance()
    if  _BackServerInviteCtl_ == nil then
        _BackServerInviteCtl_ = BackServerInviteController.new()
    end
    return _BackServerInviteCtl_
end

 --[[********************************************************************************************
 * checkIcon -- 确认创建icon                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteController:checkIcon()
    if not self:checkOpen() then
        return
    end
    
    self:tryCreateIcon()
    
    local key = LOCAL_POP_BACKSERVER_INVITE_VIEW..PlayerInfoController:getUid()
    local value = cc.UserDefault:getInstance():getBoolForKey(key, false)
    if not value then
        self:openPanel(true)
        cc.UserDefault:getInstance():setBoolForKey(key, true)  
     end
end

 --[[********************************************************************************************
 * checkOpen -- 确认活动开启状态                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("regression_server") then 
        return false
    end

    if GlobalDataCtr.checkIsRegressionServer() then 
        return false
    end
    
    local obj = ActivityController:call("getInstance"):call("getActObj", "57703")

	local m_startTime = nil
	if obj and obj:getProperty("startTime") then
		m_startTime = tonumber(obj:getProperty("startTime"))
	end
	if m_startTime==nil or m_startTime == 0 or getTimeStamp() < m_startTime then
		return false
	end

	local m_endTime = nil
	if obj and obj:getProperty("endTime") then
		m_endTime = tonumber(obj:getProperty("endTime"))
	end
	if m_startTime==nil or m_endTime == 0 or getTimeStamp() > m_endTime then
		return false
	end
    return true
end

 --[[********************************************************************************************
 * openPanel -- 打开回归邀请弹窗                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteController:openPanel(isLoginPop)
    local view = Drequire("game.activity.backserver.invite.BackServerInviteView"):create(isLoginPop)
	PopupViewController:addPopupView(view)
end
 --[[********************************************************************************************
 * getIconConfig -- icon配置                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteController:getIconConfig()
    return {iconName = "game.activity.backserver.invite.BackServerInviteIcon", iconType = 2, order = 2.04, alone = 1} -- 回归服活动，左下角
end

 --[[********************************************************************************************
 * tryCreateIcon -- 尝试创建icon                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

return BackServerInviteController