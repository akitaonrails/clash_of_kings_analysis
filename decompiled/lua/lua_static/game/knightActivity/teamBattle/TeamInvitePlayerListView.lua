--@Description: 
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-02 17:43:55

local TeamInvitePlayerListView = class("TeamInvitePlayerListView",PopupBaseView)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local contactType = {
    CONTACT_TYPE_FRIEND = 1,--好友
    CONTACT_TYPE_ALLIANCE = 2,--联盟成员
    CONTACT_TYPE_RECENT = 3--最近联系人
}
local Type2Title = {
    [1] = "681386",--=好友
    [2] = "681387",--=盟友
    [3] = "681388",--=最近联系人
}

function TeamInvitePlayerListView:create(controller)
    local view = TeamInvitePlayerListView.new()
    Drequire("game.knightActivity.teamBattle.TeamInvitePlayerListView_ui"):create(view)
    if view:initView(controller) then
        return view
    end
end

function TeamInvitePlayerListView:initView(controller )
    self.controller = controller
    self:initData()
    return true
end

function TeamInvitePlayerListView:initData()
    self.contactsPlayer = {}
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    --联盟数据
    if playerInfo:call("isInAlliance")  then
        local allianceId = playerInfo:call("getAllianceId")
        utils.requestServer("knightArena.getOnlineUser",{{"type",CCInteger:create(1)}},nil,
        function(tbl)
            self:createContactsData(contactType.CONTACT_TYPE_ALLIANCE,tbl.onlineUsers)
        end)
    else
        self:createContactsData(contactType.CONTACT_TYPE_ALLIANCE,{})
    end
    --最近联系人数据
    local recentContactStr  =  GlobalData:call("shared"):call("getRecentContactListData",30)
    local selfServerId = playerInfo:getProperty("selfServerId")
    if recentContactStr and recentContactStr ~= "" then
        local json = require("CommonLib.dkjson")
        local data =  json.decode(recentContactStr) 
        if data and #data > 0 then
            local arr = CCArray:create()		    
            for i,v in ipairs(data) do
                arr:addObject(CCString:create(v.userId))
            end
            utils.requestServer("knightArena.getOnlineUser",{{"uids",arr},{"type",CCInteger:create(2)}},nil,
            function(tbl)
                self:createContactsData(contactType.CONTACT_TYPE_RECENT,tbl.onlineUsers)
            end)
        end
    else
        self:createContactsData(contactType.CONTACT_TYPE_RECENT,{})
    end
end

function TeamInvitePlayerListView:onEnter( )
    registerScriptObserver(self,self.onClickClose,"msg.TeamInvitePlayerListView.closeView")
    registerScriptObserver(self,self.refreshView,KnightActConstData.NOTIFI.updateInviteListView)
end

function TeamInvitePlayerListView:onExit( )
    unregisterScriptObserver(self,"msg.TeamInvitePlayerListView.closeView")
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updateInviteListView)
end

function TeamInvitePlayerListView:createContactsData(type,data)
    local playerList = {}
    self.contactsPlayer[type] = {type = type,title = getLang(Type2Title[type]),data=playerList,select = true, parent = self}
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo == nil and "" or  playerInfo:getProperty("uid")
    local count = 1
    if data and #data > 0 then
        for i,v in ipairs(data) do
            if v.uid ~= "" and myUid ~= v.uid then
                local pInfo = {}              
                pInfo.uid = v.uid
                pInfo.pic = v.pic
                pInfo.picVer = v.picVer
                pInfo.name = v.name
                pInfo.controller = self.controller
                table.insert(playerList,pInfo)
            end            
        end
    end
    self:refreshView()
  end

function TeamInvitePlayerListView:refreshView()
    self.m_data = {}
    for k,v in pairs(self.contactsPlayer) do
        self.m_data[#self.m_data+1] = v
    end
    table.sort(self.m_data,function(a,b) return a.type < b.type end)
    self.ui:setTableViewDataSource("m_tableView",self.m_data)
end

local playerHeight = 95
function TeamInvitePlayerListView:cellSizeForTable(tbl,idx)
    local _data = self.m_data[idx+1]
    if _data.select then
        return 580,55 + #_data.data * playerHeight
    else
        return 580,55
    end
end

function TeamInvitePlayerListView:onClickFlod(index)
    local old_offset = self.ui.m_tableView:getContentOffset()
    self.m_data[index].select = not self.m_data[index].select
    local add = self.m_data[index].select and -1 or 1
    self.ui.m_tableView:reloadData()
    local height = #self.m_data[index].data * playerHeight * add
    old_offset.y = old_offset.y + height
    self.ui.m_tableView:setContentOffset(old_offset)
end

function TeamInvitePlayerListView:onClickClose()
	self:call("closeSelf")
end

return TeamInvitePlayerListView
