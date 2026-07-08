--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        奖励类型房间视图                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BaseRoomView = Drequire("game.ArkhamFactory.RoomView.BaseRoomView")
local RewardRoomView = class("RewardRoomView", BaseRoomView)

--[[********************************************************************************************
* create -- 创建视图                                                                            *
*                                                                                             *
*=============================================================================================]]
function RewardRoomView:create(config, netData)
    local view = RewardRoomView.new()
    Drequire("game.ArkhamFactory.RoomView.RewardRoomView_ui"):create(view, 0)
    if view:initView(config, netData) then
        return view
    end
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
*=============================================================================================]]
function RewardRoomView:initView(config, netData)
    -- self.moduleSpace = 50
    self:initViewWithData(config, netData)
    return true
end

--[[********************************************************************************************
 * getLockedDesNode -- 获取未解锁 描述 部分的实际节点图像                                           *
 *                     重写父类方法                                                              *
 *                                                                                             *
 *=============================================================================================]]
function RewardRoomView:getLockedDesNode()
    self.lockDesNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.RewardRoomLockDesView_ui"):create(self.lockDesNode, 0)
    self.lockDesNode.ui.m_des:setString(getLang("2000354")) --2000354=奖励物品
    local reward = GlobalData:call("getCachedRewardData", tostring(self.config.room_para))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        self.lockDesNode.ui.m_rewardList:setTouchEnabled(true)
        self.lockDesNode.ui:setTableViewDataSource("m_rewardList", rewardData)
    else
        self.m_requestedRewardId = self.config.room_para
        
        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
                local rewardData = arrayToLuaTable(reward)
		        if not table.isNilOrEmpty(rewardData) then
                    self.lockDesNode.ui.m_rewardList:setTouchEnabled(true)
                    self.lockDesNode.ui:setTableViewDataSource("m_rewardList", rewardData)
                end
            end
        end

        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
        GlobalData:call("requestRewardData", self.config.room_para)
    end

    return self.lockDesNode
end

--[[********************************************************************************************
* getUnLockNode -- 获取解锁后 解锁区域 部分的实际节点图像                                           *
*                  该图像 来源于 RoomLockModuleFactory 创建的 解锁模块 中创建的图像                  *
*                                                                                             *
*                  奖励类型比较特殊，解锁后 该节点 由 rewardView 自己创建                            *
*                                                                                             *
*=============================================================================================]]
function RewardRoomView:getUnLockNode()
    self.unlockRewardNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.RewardRoomUnLockNode_ui"):create(self.unlockRewardNode, 0)
    CCCommonUtilsForLua:setButtonTitle(self.unlockRewardNode.ui.m_unlockBtn, getLang("350071")) --350071=已解锁
    self.unlockRewardNode.ui.m_unlockBtn:setEnabled(false)
    return self.unlockRewardNode
end

function RewardRoomView:onCleanup()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return RewardRoomView