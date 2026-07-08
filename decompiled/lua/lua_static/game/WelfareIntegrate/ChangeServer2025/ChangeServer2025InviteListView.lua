local ChangeServer2025InviteListView = class("ChangeServer2025InviteListView", PopupBaseView)
local ChangeServer2025InviteListCell = class("ChangeServer2025InviteListCell", cc.TableViewCell)

function ChangeServer2025InviteListView:create(type) 
    local view = ChangeServer2025InviteListView.new()
    Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025InviteListView_ui"):create(view, 0)
    if view:initView(type) == false then
        return nil
    end
    return view
end

function ChangeServer2025InviteListView:initView(type)
    -- self.m_listData = {{"uid",1},{"uid",2},{"uid",3},{"uid",4},{"uid",5},{"uid",6},{"uid",7},{"uid",8},{"uid",9},{"uid",10}}
    self.m_listData = {}
    self.type = type or 1
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
    if self.type == 1 then
        self.ctrl:reqInviteList()
    elseif self.type == 2 then
        self.ctrl:reqInvitedList()
    end
    self:initTableView()
    return true
end

function ChangeServer2025InviteListView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_infoList:addChild(self.m_tableView)
    end 
end 

function ChangeServer2025InviteListView:cellSizeForTable(tab, idx)
    return 640,112
end 

function ChangeServer2025InviteListView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_listData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_listData[luaIndex].userInfo
    if self.type == 2 then
        itemData = self.m_listData[luaIndex].kingUserInfo
    end
	local cell = tab:dequeueCell()
	if not cell then
		cell = ChangeServer2025InviteListCell:create()
	end
	cell:refreshCell(luaIndex,itemData,self.type)
	return cell
end 

function ChangeServer2025InviteListView:numberOfCellsInTableView()
    return #self.m_listData
end 

function ChangeServer2025InviteListView:refreshView()
    self.m_listData = self.ctrl.m_inviteList
    self.ui.m_tipTxt:setVisible(#self.m_listData == 0)
    self.m_tableView:reloadData()
end


function ChangeServer2025InviteListView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end


function ChangeServer2025InviteListView:onEnter()
    UIComponent:call("showPopupView", 1)
    self:setTitleName(getLang("108100"))
    registerScriptObserver(self, self.refreshView,'GET_CHANGESERVER2025_INVITE_LIST_BACK')
    registerScriptObserver(self, self.refreshView,'GET_CHANGESERVER2025_INVITED_LIST_BACK')
end

function ChangeServer2025InviteListView:onExit()
    unregisterScriptObserver(self, "GET_CHANGESERVER2025_INVITE_LIST_BACK")
    unregisterScriptObserver(self, "GET_CHANGESERVER2025_INVITED_LIST_BACK")
end

----------------------------------------------------------------
function ChangeServer2025InviteListCell:create()
    local view = ChangeServer2025InviteListCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"ChangeServer2025InviteListCell.ccbi",0,nil,true,{"onClickHead"})
	if view:init() then
		return  view
	end 
	return nil 
end  

function ChangeServer2025InviteListCell:init()
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
	return true 
end 

function ChangeServer2025InviteListCell:refreshCell(idx,info,type)
    self.m_index = idx
    self.m_info = info
    local str = info.name.." #"..info.serverId
    self.ui.m_nameText:setString(str)
    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_headNode:addChild(head)

    if type == 1 then
        self.ui.m_powerNode:setVisible(true)
        self.ui.m_powerText:setString(CC_CMDITOAL(atoi(info.power)))
        self.ui.m_countText:setString("")
    elseif type == 2 then
        self.ui.m_powerNode:setVisible(false)
        self.ui.m_powerText:setString("")
        self.ui.m_countText:setString(getLang("383062",info.remainNum))
    end
end 

function ChangeServer2025InviteListCell:onClickHead()
    if not self.m_info then return end
    -- self.m_info.fromName = "༒ 职业 杀手"
    -- self.m_info.friendUid = "666100125737000930"
    MailController:call("getInstance"):call("openMailDialogViewFirst", self.m_info.name, self.m_info.uid)
end
----------------------------------------------------------------

return ChangeServer2025InviteListView