--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       限制类型 上锁模块                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BaseLockModule = Drequire("game.ArkhamFactory.RoomLockModule.BaseLockModule")
local LimitLockModule = class("LimitLockModule", BaseLockModule)

--[[********************************************************************************************
 * initData -- 初始化 自身模块数据，重写父类方法                                                    *
 *                                                                                             *
 *=============================================================================================]]
 function LimitLockModule:initData()
    self._unLockBtnLang = "52512538" --前往
end

--[[********************************************************************************************
 * getLockNode -- 获取 未解锁 状态时 视图节点                                                      *
 *                                                                                             *
 *=============================================================================================]]
function LimitLockModule:getLockNode()
    if self.lockNode ~= nil then 
        return self.lockNode
    end

    self.lockNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomLockModule.LimitLockModuleLockNode_ui"):create(self.lockNode, 0)
    local lock_para = string.split(self.config.lock_para, ";")
    self.needAreaId = lock_para[1]
    local areaConfig = ArkhamFactoryController:findAreaConfigById(self.needAreaId)
    local des = ""
    if areaConfig ~= nil then 
        self.lockNode.ui.m_des:setString(getLang("672452", getLang(areaConfig.area_name), lock_para[2])) --672452=需要{0}区域的房间总等级达到{1}
        local curAreaLevel = tonumber(ArkhamFactoryController:getAreaLevelById(areaConfig.id))
        local targetLevel = tonumber(lock_para[2])
        if curAreaLevel < targetLevel then 
            self.needGotoArea = true
            CCCommonUtilsForLua:setButtonTitle(self.lockNode.ui.m_unlockBtn, self:unLockBtnLang())
        else
            self.needGotoArea = false
            CCCommonUtilsForLua:setButtonTitle(self.lockNode.ui.m_unlockBtn, getLang("52236991")) --"52236991" --解锁
        end
        
    end

    self.lockNode.onLock = function()
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        self:unLock()
    end
    return self.lockNode
end

--[[********************************************************************************************
 * unLock -- 解锁房间                                                                           *
 *                                                                                             *
 *=============================================================================================]]
 function LimitLockModule:unLock()
    if self.needGotoArea then 
        ArkhamFactoryController:enterRoomMapWithAreaId(self.needAreaId)
        return
    end
    local function failedCallback(netData)
        self:OnUnLockFailed(netData)
    end
    ArkhamFactoryController:reqRoomUnLock(self.config.id, nil, failedCallback)
end

--[[********************************************************************************************
* OnUnLockFailed -- 当解锁房间失败时，调用此函数                                                   *
*                   重写父类函数                                                                *
*                                                                                             *
* PARMA:                                                                                      *
*       netData : 当解锁房间失败时回传的网络数据                                                   *
*                                                                                             *
*=============================================================================================]]
function LimitLockModule:OnUnLockFailed(netData)
    if netData.errorCode ==nil then return end
    --类似区域等级不足的提示
    LuaController:flyHint("", "", getLang(netData.errorCode))
end

return LimitLockModule