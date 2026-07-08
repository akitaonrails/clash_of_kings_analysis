--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       战斗类型 上锁模块                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BaseLockModule = Drequire("game.ArkhamFactory.RoomLockModule.BaseLockModule")
local BattleLockModule = class("BattleLockModule", BaseLockModule)

--[[********************************************************************************************
 * initData -- 初始化 自身模块数据，重写父类方法                                                    *
 *                                                                                             *
 *=============================================================================================]]
function BattleLockModule:initData()
    self._unLockBtnLang = "52630202"
end

--[[********************************************************************************************
 * getLockNode -- 获取 未解锁 状态时 视图节点                                                      *
 *                                                                                             *
 *=============================================================================================]]
function BattleLockModule:getLockNode()
    if self.lockNode ~= nil then 
        return self.lockNode
    end

    self.lockNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomLockModule.BattleLockModuleLockNode_ui"):create(self.lockNode, 0)
    local lock_para = string.split(self.config.lock_para, ";")
    self.needBattlePower = lock_para[1]
    self.lockNode.ui.m_des:setString(getLang(lock_para[2], CC_CMDITOA(tonumber(self.needBattlePower))))
    CCCommonUtilsForLua:setButtonTitle(self.lockNode.ui.m_unlockBtn, self:unLockBtnLang())

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local power = playerInfo:call("getTotalPower")
    power = tonumber(power)
    self.lockNode.ui.m_unlockBtn:setEnabled( power >= tonumber(self.needBattlePower) )

    if power >= tonumber(self.needBattlePower) then 
        self.lockNode.ui.m_des:setColor(cc.c3b(63, 190, 81))
    end

    self.lockNode.onLock = function()
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        --dump(self.config)
        self:unLock()
    end
    return self.lockNode
end

--[[********************************************************************************************
* OnUnLockFailed -- 当解锁房间失败时，调用此函数                                                   *
*                   重写父类函数                                                                *
*                                                                                             *
* PARMA:                                                                                      *
*       netData : 当解锁房间失败时回传的网络数据                                                   *
*                                                                                             *
*=============================================================================================]]
function BattleLockModule:OnUnLockFailed(netData)
    if netData.errorCode == nil then return end
    --类似战力不足的提示
    if netData.errorCode == "672471" then 
        --672471	清扫房间内的变异生物。\n推荐基础战斗力:{0}
        LuaController:flyHint("", "", getLang(netData.errorCode, CC_CMDITOA(tonumber(self.needBattlePower))))
        return
    end
    LuaController:flyHint("", "", getLang(netData.errorCode))
end

return BattleLockModule