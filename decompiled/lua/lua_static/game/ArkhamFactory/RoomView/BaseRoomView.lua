--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        房间视图 基类                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BaseRoomView = class("BaseRoomView",
function()
    return PopupBaseView:create()
end
)

--[[********************************************************************************************
 * ctor -- 构造函数                                                                             *
 *         moduleSpace 是页面中 不同模块之间的间距                                                 *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:ctor()
    self.moduleSpace = 15
end

--[[********************************************************************************************
 * initViewWithData -- 根据配置文件初始化 房间 界面基本ui                                           *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config : 房间配置信息                                                                   *
 *       data   : 房间网络数据                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:initViewWithData(config, netData)
    -- --dump(netData, "创建基类时，网络数据")
    self.config = config
    self.netData = netData
    self.isUnLock = self.netData.room.unlocked == "1"
    self.locker = Drequire("game.ArkhamFactory.RoomLockModule.RoomLockModuleFactory").new():createLockModuleWithConfig(self.config)
    self:setTitle()
    self:refreshView()
end

--[[********************************************************************************************
 * onCloseClick -- 关闭按钮事件                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:onCloseClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 如果有解锁动画未播完直接移除
    ArkhamFactoryController:removeUnlockAnim()
    self:call("closeSelf")
end

--[[********************************************************************************************
 * setTitle -- 设置标题                                                                          *
 *             标题是一个名为 m_title 的 label 组件                                                *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:setTitle()
    if self.ui.m_title ~= nil then 
        self.ui.m_title:setString(getLang(self.config.room_name))
    end
end

--[[********************************************************************************************
 * refreshView -- 刷新基本视图                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:refreshView()
    self:refreshViewBefore()
    self:refreshBaseInfo()
    self:refreshUnlock()
    self:refreshLock()
    self:layout()
end

--[[********************************************************************************************
 * refreshViewBefore -- 刷新视图前先调用此函数 可在子类中重写                                        *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:refreshViewBefore()

end

--[[********************************************************************************************
* refreshBaseInfo -- 刷新基础信息视图                                                            *
*                                                                                             *
*=============================================================================================]]
function BaseRoomView:refreshBaseInfo()
    if self.ui.m_baseInfo ~= nil then 
        self.ui.m_baseInfo:removeAllChildren()
        self.ui.m_baseInfo:addChild(self:getBaseInfoNode())
    end
end

--[[********************************************************************************************
* getBaseInfoNode -- 获取基础信息视图 节点                                                        *
*                                                                                             *
*=============================================================================================]]
function BaseRoomView:getBaseInfoNode()
    self.baseInfoNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.RoomBaseInfoNode_ui"):create(self.baseInfoNode, 0)
    if self.baseInfoNode.ui.m_baseInfoBanner ~= nil then 
        self.baseInfoNode.ui.m_baseInfoBanner:setSpriteFrame(CCLoadSprite:call("loadResource", self.config.room_banner .. ".png"))
    end
    if self.baseInfoNode.ui.m_baseInfoDes ~= nil then 
        self.baseInfoNode.ui.m_baseInfoDes:setString(getLang(self.config.room_desc))
    end
    
    return self.baseInfoNode
end

--[[********************************************************************************************
 * refreshUnlock -- 刷新 已解锁 节点下的视图，当处于 已解锁状态时生效                                  *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:refreshUnlock()
    if self.isUnLock then 
        --已解锁
        if self.ui.m_unLockDes ~= nil then 
            self.ui.m_unLockDes:removeAllChildren()
            self.ui.m_unLockDes:setVisible(true)
            self.ui.m_unLockDes:addChild( self:getUnLockDesNode() )
        end
        if self.ui.m_unLock ~= nil then 
            self.ui.m_unLock:removeAllChildren()
            self.ui.m_unLock:setVisible(true)
            self.ui.m_unLock:addChild( self:getUnLockNode() )
        end

        if self.ui.m_lockDes ~= nil then 
            self.ui.m_lockDes:setVisible(false)
        end
        if self.ui.m_lock ~= nil then 
            self.ui.m_lock:setVisible(false)
        end
    end
end

--[[********************************************************************************************
 * refreshLock -- 刷新未解锁 节点下的视图，当处于未解锁状态时生效                                      *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:refreshLock()
    if not self.isUnLock then 
        --未解锁
        if self.ui.m_lockDes ~= nil then 
            self.ui.m_lockDes:removeAllChildren()
            self.ui.m_lockDes:setVisible(true)
            self.ui.m_lockDes:addChild( self:getLockedDesNode() )
        end
        if self.ui.m_lock ~= nil then 
            self.ui.m_lock:removeAllChildren()
            self.ui.m_lock:setVisible(true)
            self.ui.m_lock:addChild( self:getLockedNode() )
        end

        if self.ui.m_unLockDes ~= nil then 
            self.ui.m_unLockDes:setVisible(false)
        end
        if self.ui.m_unLock ~= nil then 
            self.ui.m_unLock:setVisible(false)
        end
    end
end

--[[********************************************************************************************
 * layout -- 刷新视图后，执行布局操作                                                              *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:layout()
    if self.isUnLock then 
        local y = self.ui.m_baseInfo:getPositionY() - self.moduleSpace - self.ui.m_unLockDes:getChildByIndex(0):getContentSize().height
        self.ui.m_unLockDes:setPositionY( y )
        -- y = y - self.moduleSpace - self.ui.m_unLock:getChildByIndex(0):getContentSize().height
        -- self.ui.m_unLock:setPositionY( y )
    else
        local y = self.ui.m_baseInfo:getPositionY() - self.moduleSpace - self.ui.m_lockDes:getChildByIndex(0):getContentSize().height
        self.ui.m_lockDes:setPositionY( y )
        -- y = y - self.moduleSpace - self.ui.m_lock:getChildByIndex(0):getContentSize().height
        -- self.ui.m_lock:setPositionY( y )
    end
end

--[[********************************************************************************************
 * getUnLockDesNode -- 获取解锁后 描述 部分的实际节点图像                                           *
 *                     通常情况下，此图像 与 未解锁 时的图像相同，如不同需在子类中重写                   *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:getUnLockDesNode()
    return self:getLockedDesNode()
end

--[[********************************************************************************************
 * getLockedDesNode -- 获取未解锁 描述 部分的实际节点图像                                           *
 *                     子类应该根据自己的类型重写这个函数，以返回不同样式的图像                         *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:getLockedDesNode()
    --参考代码
    --return utils.loadCCB(self.ui.m_lockDes, "ccbi/xxxx.ccbi")
    return cc.Node:create()
end

--[[********************************************************************************************
 * getUnLockNode -- 获取解锁后 解锁区域 部分的实际节点图像                                           *
 *                  该图像 来源于 RoomLockModuleFactory 创建的 解锁模块 中创建的图像                  *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:getUnLockNode()
    return self.locker:getUnLockNode()
end

--[[********************************************************************************************
 * getLockedNode -- 获取未解锁 解锁区域 部分的实际节点图像                                           *
 *                  该图像 来源于 RoomLockModuleFactory 创建的 解锁模块 中创建的图像                  *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:getLockedNode()
    return self.locker:getLockNode()
end

--[[********************************************************************************************
 * onRoomUnLock -- 当房间解锁消息 OnRoomUnLock 发送时，触发此函数                                   *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:onRoomUnLock(roomData)
    --dump(self.netData, "自身的网络数据")
    --dump(roomData, "解锁传过来的数据")
    if roomData.roomId == self.netData.room.roomId then 
        self.netData.room = roomData
        self.isUnLock = self.netData.room.unlocked == "1"
        self:refreshView()
    end
end

--[[********************************************************************************************
 * onFacilityUnLock -- 当房间设施解锁消息 OnFacilityUnlock 发送时，触发此函数                        *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:onFacilityUnLock(facilityData)
    if facilityData.roomId == self.netData.room.roomId then 
        for _, v in pairs(facilityData.facilityArr) do
            table.insert(self.netData.facilityArr, v)
        end
        self:refreshView()
    end
end

--[[********************************************************************************************
 * OnRoomUpgrade -- 当房间升级消息 OnRoomUpgrade 发送时，触发此函数                                  *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:OnRoomUpgrade(netData)
    self.netData.room = netData.room
    for _, v in pairs(netData.facilityArr) do
        table.insert(self.netData.facilityArr, v)
    end
    -- self:refreshView()
    self:showPowerAni()
end

function BaseRoomView:showPowerAni()
end

--[[********************************************************************************************
 * OnEnterRoomMapBefore -- 当要进入到房间地图之前，收到此消息，关闭当前面板                            *
 *                                                                                             *
 *=============================================================================================]]
function BaseRoomView:OnEnterRoomMapBefore()
    self:call("closeSelf")
end

-- 解锁完成，关闭界面
function BaseRoomView:OnUnlockRoomMapAfter(roomId)
    if not self.close and roomId == self.config.id then
        self.close = true
        self:call("closeSelf")
    end
end

--[[********************************************************************************************
* onEnter -- onEnter生命周期                                                                    *
*                                                                                             *
*=============================================================================================]]
function BaseRoomView:onEnter()
    if self.netData == nil then 
        return
    end
    
    gNotifierCenter:listen(Events.OnRoomUnLock,         self.onRoomUnLock,         self)
    gNotifierCenter:listen(Events.OnRoomUpgrade,        self.OnRoomUpgrade,        self)
    gNotifierCenter:listen(Events.OnFacilityUnlock,     self.onFacilityUnLock,     self)
    gNotifierCenter:listen(Events.OnEnterRoomMapBefore, self.OnEnterRoomMapBefore, self)
    gNotifierCenter:listen(Events.OnUnlockRoomMapAfter, self.OnUnlockRoomMapAfter, self)
end

--[[********************************************************************************************
* onExit -- onExit生命周期                                                                      *
*                                                                                             *
*=============================================================================================]]
function BaseRoomView:onExit()
    gNotifierCenter:ignore(Events.OnRoomUnLock,         self.onRoomUnLock,         self)
    gNotifierCenter:ignore(Events.OnRoomUpgrade,        self.OnRoomUpgrade,        self)
    gNotifierCenter:ignore(Events.OnFacilityUnlock,     self.onFacilityUnLock,     self)
    gNotifierCenter:ignore(Events.OnEnterRoomMapBefore, self.OnEnterRoomMapBefore, self)
    gNotifierCenter:ignore(Events.OnUnlockRoomMapAfter, self.OnUnlockRoomMapAfter, self)
    gNotifierCenter:trigger(Events.OnReDrawRoomMap)
end


return BaseRoomView