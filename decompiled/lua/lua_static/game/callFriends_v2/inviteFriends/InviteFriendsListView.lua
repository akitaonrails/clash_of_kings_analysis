--@Description: 邀请好友列表界面
--@Author: HanXiaoQiang
--@Date: 2020-04-23 16:05:01
--@LastEditTime: 2020-04-23 16:05:51
--@LastEditors: HanXiaoQiang

local InviteFriendsListView = class("InviteFriendsListView",PopupBaseView)

function InviteFriendsListView:create()
    local view = InviteFriendsListView.new()
    Drequire("game.callFriends_v2.inviteFriends.InviteFriendsListView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function InviteFriendsListView:initView()
    self.controller = require("game.callFriends_v2.inviteFriends.InviteFriendsController"):getInstance()    
    self.controller:reqInviteListData()
    return true
end

function InviteFriendsListView:onEnter( )
    registerScriptObserver(self,self.refreshView,INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)
end

function InviteFriendsListView:onExit( )
    unregisterScriptObserver(self,INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)
end

function InviteFriendsListView:refreshView()    
    self.ui.m_inviteBtn:setEnabled(true)
    if self.controller:getInviteDayFlag() then
        self.ui.m_tips2Label:setString(getLang("45005633"))
    else
        self.ui.m_tips2Label:setString(getLang("45005632"))
    end    
    self.ui.m_rewardNode:removeAllChildren()
    local rewardId = self.controller:getInviteDayRewardId()
    local listReward = Drequire("game.CommonPopup.RewardTblView"):create(rewardId,4)
    listReward:setCellBGVisible(false)
    local reward = GlobalData:call("getCachedRewardData", rewardId)
    local rewardData = arrayToLuaTable(reward)
    local rewardNum = #rewardData > 0 and #rewardData or 4
    listReward:setPositionX(-94*rewardNum/2)
    listReward:setPositionY(-10)
    self.ui.m_rewardNode:addChild(listReward)

    --盟友列表需要根据rank来划分
    local allyData = self.controller:getInviteAllyList()
    self._allyData = {}
    local tempTbl = {}
    self.hasCalledNum = 0 --今天已发送人数
    self.hasSelectedNum = 0 --当前勾选人数
    for k,v in pairs(allyData or {}) do       
        local rank = v.rank
        if nil == tempTbl[rank] then
            tempTbl[rank] = {}
        end
        v.beSelect = false
        if atoi(v.haveCall) == 1 or atoi(v._state) ~= 0 then
            self.hasCalledNum =  self.hasCalledNum + 1
        end
        v.parent = self
        table.insert( tempTbl[rank], v )
    end    
    for k,v in pairs(tempTbl) do
        table.insert( self._allyData, v)
    end
    table.sort(self._allyData,function (a,b) return tonumber(a[1].rank) > tonumber(b[1].rank) end)
    if self.m_tableView then
        self._ally_offset = self.m_tableView:getContentOffset()
    end
    self:setTVData()
    --设置下列表偏移
    if self._ally_offset then
        self.m_tableView:setContentOffset(self._ally_offset)
    end
end

function InviteFriendsListView:setTVData( )        
    if self.m_tableView == nil then
        local tw = self.ui.m_listNode:getContentSize().width
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setDelegate()
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:registerScriptHandler(handler(self,self.cellSizeForTable),cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(handler(self,self.tableCellAtIndex),cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(handler(self,self.numberOfCell),cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)
    end   
    local tvData = self._allyData
    if #tvData == 0 then
        self.ui.m_tipsLabel:setVisible(true)
        self.ui.m_tipsLabel:setString(getLang("45005627"))
    else
        self.ui.m_tipsLabel:setVisible(false)
    end 
    self.m_tableView:reloadData()
end

function InviteFriendsListView:tableCellAtIndex(tab,index)
    local tvData = self._allyData
    if index >= #tvData then 
        return 
    end
	local cellData = tvData[index+1]
	local cell = tab:dequeueCell()
    if nil == cell then
        local path = "game.callFriends_v2.inviteFriends.InviteFriendsListNode1"       
		cell = Drequire(path):create()
    end
    cell:setType(1)
    cell:refreshCell(cellData,index)
	return cell
end

function InviteFriendsListView:cellSizeForTable(tab,index)
    local cellNum = #self._allyData[index+1]
    return 640, 73 + 90*cellNum
end

function InviteFriendsListView:numberOfCell( )
    local tvData = self._allyData
    return #tvData
end

--点击邀请
function InviteFriendsListView:onClickInviteBtn( )
    local uids = {}
    for k,v in pairs(self._allyData or {}) do
        for index,info in pairs(v or {}) do
            if info.beSelect and atoi(info.haveCall) == 0 then
                table.insert(uids,info.uid)
            end
        end
    end

    if #uids == 0 then
        --至少选择一个
    else
        --需要聊天初始化完成后才能发送私聊
        if not GlobalData:call("chatIsCanOpen") then
            --//132137=正在连接聊天服务器
            LuaController:flyHint("", "", getLang("132137"))
            return            
        end
        self.controller:reqInvitePlayerByUids(uids)
        self.ui.m_inviteBtn:setEnabled(false)
    end
end

return InviteFriendsListView