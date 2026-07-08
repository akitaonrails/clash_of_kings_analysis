local ChangeServer2025InviteView = class("ChangeServer2025InviteView", PopupBaseView)
local ChangeServer2025InviteCell = class("ChangeServer2025InviteCell", cc.TableViewCell)

function ChangeServer2025InviteView:create() 
    local view = ChangeServer2025InviteView.new()
    Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025InviteView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function ChangeServer2025InviteView:initView()
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
    self.inviteList = {}
    self:initSearchIdNode()
    self:initSearchNameNode()
    self:createTableView()
    -- self.ui.m_tipTxt:setString(getLang("132012"))
    return true
end

-- 初始化服务器id搜索框
function ChangeServer2025InviteView:initSearchIdNode()
    local editSize = self.ui.m_searchIdNode:getContentSize()
	local editpic = CCLoadSprite:call("createScale9Sprite", "BG_shuzikuang.png")
	self.m_idEditBox = CCEditBox:create(editSize, editpic)
    self.m_idEditBox:setMaxLength(20)
    self.m_idEditBox:setFontSize(24)
	self.m_idEditBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	self.m_idEditBox:setFontColor(cc.c3b(0, 0, 0))
	self.m_idEditBox:setAnchorPoint(cc.p(0, 0))
	self.m_idEditBox:setPosition(ccp(0, 0))
    self.m_idEditBox:setPlaceHolder(getLang("383055"))
    self.ui.m_searchIdNode:addChild(self.m_idEditBox)
end

-- 初始化姓名搜索框
function ChangeServer2025InviteView:initSearchNameNode()
    local editSize = self.ui.m_searchNameNode:getContentSize()
	local editpic = CCLoadSprite:call("createScale9Sprite", "BG_shuzikuang.png")
	self.m_nameEditBox = CCEditBox:create(editSize, editpic)
    self.m_nameEditBox:setMaxLength(20)
    self.m_nameEditBox:setFontSize(24)
	self.m_nameEditBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	self.m_nameEditBox:setFontColor(cc.c3b(0, 0, 0))
	self.m_nameEditBox:setAnchorPoint(cc.p(0, 0))
	self.m_nameEditBox:setPosition(ccp(0, 0))
    self.m_nameEditBox:setPlaceHolder(getLang("383056"))
    self.ui.m_searchNameNode:addChild(self.m_nameEditBox)
end

-- 创建tableview
function ChangeServer2025InviteView:createTableView()
	self.ui.m_infoList:removeAllChildren()
	local listSize = self.ui.m_infoList:getContentSize()
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	if not self.m_tableView then
        self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
        self.m_tableView:setDelegate(delegate)
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.ui.m_infoList:addChild(self.m_tableView)
    end
end

function ChangeServer2025InviteView:gridAtIndex(tab, idx)

    if idx >= #self.inviteList then return end
    local luaIndex  = idx +1 
	local itemData =  self.inviteList[luaIndex]
	local cell = tab:dequeueGrid()
	if not cell then
		cell = ChangeServer2025InviteCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
    return cell
end

function ChangeServer2025InviteView:numberOfCellsInTableView(tab)
	local cellNum = #self.inviteList
    if cellNum == 0 then
        return 0
    end
    cellNum = math.floor(cellNum/3 + (cellNum%3 == 0 and 0 or 1)) + 1
	return cellNum
end

function ChangeServer2025InviteView:numberOfGridsInCell(tab)
	return 3
end

function ChangeServer2025InviteView:gridSizeForTable(tab)
	return 185, 300
end

function ChangeServer2025InviteView:refreshView()
    -- self.ui.m_searchBtn:setEnabled(true)
    self.inviteList = self.ctrl.m_searchList
    if #self.inviteList <= 0 then return end
    self.ui.m_tipTxt:setString("")
    self.m_tableView:reloadData()
end

function ChangeServer2025InviteView:onSearchClick()	

   if self.m_idEditBox:getText() == "" then
		LuaController:flyHint("","",getLang("623511"))
	    return
   end
   if self.m_nameEditBox:getText() == "" then
		LuaController:flyHint("","",getLang("623516"))
	    return
   end
   local idText = self.m_idEditBox:getText()
   local nameText = self.m_nameEditBox:getText()
   
   self.ctrl:reqSearchInvitePlayer(idText, nameText)
   -- self.ui.m_searchBtn:setEnabled(false)
end

function ChangeServer2025InviteView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function ChangeServer2025InviteView:onEnter()
    UIComponent:call("showPopupView", 1)
    self:setTitleName(getLang("383053"))
    registerScriptObserver(self, self.refreshView,'GET_CHANGESERVER2025_INVITE_SEARCH_BACK')
end

function ChangeServer2025InviteView:onExit()
    unregisterScriptObserver(self,"GET_CHANGESERVER2025_INVITE_SEARCH_BACK")
end

----------------------------------------------------------------
function ChangeServer2025InviteCell:create()
    local view = ChangeServer2025InviteCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"ChangeServer2025InviteCell.ccbi",0,nil,true,{"onClickInvite"})
	if view:init() then
		return  view
	end 
	return nil 
end  

function ChangeServer2025InviteCell:init()
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
	return true 
end 

function ChangeServer2025InviteCell:refreshCell(idx,info)
    self.m_info = info
    self.m_idx = idx

    self.ui.m_nameTxt:setString(info.name)
    self.ui.m_powerValue:setString(CC_CMDITOA(info.power))

    self.ui.m_headIcon:removeAllChildren()
    local path = info.pic .. "_middle.png"
    local head = CCLoadSprite:createSprite(path, CCLoadSpriteType_HEAD_ICON_MIDDLE)
    head:setScale(0.8)
    self.ui.m_headIcon:addChild(head) 
end 

function ChangeServer2025InviteCell:onClickInvite()
    if not self.m_info then return end
    local confirm = function() 
        self.ctrl:reqInvitePlayer(self.m_info.uid)
    end
    local tips = getLang("383058")
    local view = YesNoDialog:show(tips, confirm)
    YesNoDialog:showCancelButton(view)
end
----------------------------------------------------------------

return ChangeServer2025InviteView