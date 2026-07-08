--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    回归服 回归礼物控制器                                       *
 *                                            单例模式                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerGiftController = class("BackServerGiftController")

local _ncBackServerGiftControllerInst = nil
function BackServerGiftController.getInstance()
    if not _ncBackServerGiftControllerInst then
        _ncBackServerGiftControllerInst = BackServerGiftController.new()
    end
    return _ncBackServerGiftControllerInst
end

 --[[********************************************************************************************
 * checkIcon -- 确认创建icon                                                                    *
 *                                                                                             *
 *=============================================================================================]]
 function BackServerGiftController:checkIcon()
    if not self:checkOpen() then
        return
    end
    
    self:tryCreateIcon()
end

 --[[********************************************************************************************
 * checkOpen -- 确认活动开启状态                                                                  *
 *                                                                                             *
 *=============================================================================================]]
 function BackServerGiftController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("regression_server_activity") then 
        return false
    end

    if not GlobalDataCtr.checkIsRegressionServer() then 
        return false
    end

    if self.actId == nil then 
        return false
    end

    local obj = ActivityController:call("getInstance"):call("getActObj", "57704")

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
 * getIconConfig -- icon配置                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftController:getIconConfig()
    return {iconName = "game.activity.backserver.gift.BackServerGiftIcon", iconType = 6, order = 2.13} --回归服， 回归礼物
end

 --[[********************************************************************************************
 * tryCreateIcon -- 尝试创建icon                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

 --[[********************************************************************************************
 * setData -- 设置数据                                                                          *
 *                                                                                             *
 * PARAM:                                                                                      *
 *      actId:    活动id                                                                        *
 *      rewardId: 活动奖励id                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftController:setData(actId, rewardId)
    self.actId    = actId
    self.rewardId = rewardId
end

return BackServerGiftController