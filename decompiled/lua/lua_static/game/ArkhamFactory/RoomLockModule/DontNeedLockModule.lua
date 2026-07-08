--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       无需解锁 上锁模块                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BaseLockModule = Drequire("game.ArkhamFactory.RoomLockModule.BaseLockModule")
local DontNeedLockModule = class("DontNeedLockModule", BaseLockModule)

--[[********************************************************************************************
 * initData -- 初始化 自身模块数据，重写父类方法                                                    *
 *                                                                                             *
 *=============================================================================================]]
 function DontNeedLockModule:initData()
    self._needLock = true
    self._unLockBtnLang = "52236991" --52236991=解锁
end

--[[********************************************************************************************
 * unLock -- 解锁房间                                                                           *
 *                                                                                             *
 *  ！！！需求修改，无须解锁类型 不自动解锁，通过玩家手动解锁                                            *
 *                                                                                             *
 *=============================================================================================]]
-- function DontNeedLockModule:unLock()
    --当前类型不可能调用解锁功能，重写此方法，不做任何操作，防止意外调用
-- end

--[[********************************************************************************************
 * getLockNode -- 获取 未解锁 状态时 视图节点                                                      *
 *                                                                                             *
 *=============================================================================================]]
 function DontNeedLockModule:getLockNode()
    if self.lockNode ~= nil then 
        return self.lockNode
    end

    self.lockNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomLockModule.DontNeedLockModuleLockNode_ui"):create(self.lockNode, 0)

    CCCommonUtilsForLua:setButtonTitle(self.lockNode.ui.m_unlockBtn, self:unLockBtnLang())
    self.lockNode.onLock = function()
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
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
function DontNeedLockModule:OnUnLockFailed(netData)
    if netData.errorCode == nil then return end
    --当前类型无解锁，能到这里，一定是服务器有些逻辑问题
    LuaController:flyHint("", "", getLang(netData.errorCode))
end

return DontNeedLockModule