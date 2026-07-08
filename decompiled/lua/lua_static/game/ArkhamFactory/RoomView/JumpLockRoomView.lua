--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                     跳转类型 未解锁 房间视图                                    *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BaseRoomView = Drequire("game.ArkhamFactory.RoomView.BaseRoomView")
local JumpLockRoomView = class("JumpLockRoomView", BaseRoomView)

--[[********************************************************************************************
* create -- 创建视图                                                                            *
*                                                                                             *
*=============================================================================================]]
function JumpLockRoomView:create(config, netData)
    local view = JumpLockRoomView.new()
    Drequire("game.ArkhamFactory.RoomView.RewardRoomView_ui"):create(view, 0)
    if view:initView(config, netData) then
        return view
    end
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
*=============================================================================================]]
function JumpLockRoomView:initView(config, netData)
    self:initViewWithData(config, netData)

    return true
end

--[[********************************************************************************************
 * getLockedDesNode -- 获取未解锁 描述 部分的实际节点图像                                           *
 *                     重写父类方法                                                              *
 *                                                                                             *
 *=============================================================================================]]
function JumpLockRoomView:getLockedDesNode()
    self.lockDesNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.JumpRoomLockedDesNode_ui"):create(self.lockDesNode, 0)
    -- 显示一个多语言文本 解锁可跳转到 xx 区域的 xx 房间
    local room_para = string.split(self.config.room_para,";")
    local areaConfig = ArkhamFactoryController:findAreaConfigById(room_para[1])
    local roomConfig = ArkhamFactoryController:findRoomConfigById(room_para[2])
    if areaConfig ~= nil and roomConfig ~= nil then 
        self.lockDesNode.ui.m_des:setString(getLang("672446", getLang(areaConfig.area_name))) --672446=解锁后，可前往{0}区域
    end
    
    return self.lockDesNode
end

--[[********************************************************************************************
 * getUnLockNode -- 获取解锁后 解锁区域 部分的实际节点图像                                           *
 *                  该图像 来源于 RoomLockModuleFactory 创建的 解锁模块 中创建的图像                  *
 *                                                                                             *
 *                  跳转模块解锁后特殊处理，显示跳转按钮                                             *
 *                                                                                             *
 *=============================================================================================]]
 function JumpLockRoomView:getUnLockNode()
    self.unlockNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.JumpRoomUnLockedNode_ui"):create(self.unlockNode, 0)
    -- CCCommonUtilsForLua:setButtonTitle(self.unlockNode.ui.m_unlockBtn, getLang("52512538")) --"52512538" --前往
    -- self.unlockNode.onLock = function()
    --     local room_para = string.split(self.config.room_para,";")
    --      ArkhamFactoryController:enterRoomMap(room_para[1], room_para[2])
    -- end

    self.unlockNode.ui.m_des:setString(getLang("672475")) --672475 解锁成功，通过房间可前往新区域

    return self.unlockNode
end

return JumpLockRoomView