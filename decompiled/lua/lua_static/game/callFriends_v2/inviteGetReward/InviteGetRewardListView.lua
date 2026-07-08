--@Description: 活跃玩家领取任务奖励界面
--@Author: HanXiaoQiang
--@Date: 2020-04-24 16:56:55
--@LastEditTime: 2020-04-24 16:57:55
--@LastEditors: HanXiaoQiang

local InviteGetRewardListView = class("InviteGetRewardListView",cc.Layer)

function InviteGetRewardListView:create( viewSize )
    local view = InviteGetRewardListView.new()
    Drequire("game.callFriends_v2.inviteGetReward.InviteGetRewardListView_ui"):create(view,0,viewSize)
    if view:initView(viewSize) then
        return view
    end
end

function InviteGetRewardListView:initView(viewSize)
    self.controller = require("game.callFriends_v2.inviteGetReward.InviteGetRewardController"):getInstance()
    local currentHeight = viewSize.height
    local offset_y = currentHeight - 852
    local oldSize = self.ui.m_invitePlayerTV:getViewSize()
    self.ui.m_invitePlayerTV:setViewSize(cc.size(oldSize.width,oldSize.height + offset_y))
    local oldPositionY = self.ui.m_invitePlayerTV:getPositionY()
    self.ui.m_invitePlayerTV:setPositionY(oldPositionY - offset_y)
    self.ui.m_tipsLabel:setString(getLang("45005634"))    
    self.controller:reqViewData()

    return true
end

function InviteGetRewardListView:onEnter( )
    registerScriptObserver(self,self.refreshView,INVITE_GETREWARD_NOTIFI.UPDATE_VIEW)
end

function InviteGetRewardListView:onExit( )
    unregisterScriptObserver(self,INVITE_GETREWARD_NOTIFI.UPDATE_VIEW)
end

function InviteGetRewardListView:refreshView( )
    self._TVData = self.controller:getPlayerListData()
    if #self._TVData == 0 then
        self.ui.m_tipsLabel2:setString(getLang("45005629"))
        self.ui.m_tipsLabel2:setVisible(true)
        self.ui.m_jumpBindBtn:setVisible(true)
        self.ui.m_invitePlayerTV:setVisible(false)
    else
        self.ui.m_tipsLabel2:setVisible(false)
        self.ui.m_jumpBindBtn:setVisible(false)
        self.ui.m_invitePlayerTV:setVisible(true)
        self.ui:setTableViewDataSource("m_invitePlayerTV",self._TVData)
    end
end

function InviteGetRewardListView:onClickJumpBtn( )
    local view = Drequire("game.callFriends_v2.shop.CallFriendsShopView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function InviteGetRewardListView:onClickJumpBindBtn( )
    CCSafeNotificationCenter:postNotification(CALL_FRIENDS_MAIN_NOTIFI.JUMP_BY_TYPE, CCInteger:create(1))
end

return InviteGetRewardListView