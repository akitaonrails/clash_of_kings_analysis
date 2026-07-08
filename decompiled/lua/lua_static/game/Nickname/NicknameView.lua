local NicknameView = class("NicknameView", 
	function() 
		return PopupBaseView:create() 
	end
)

-------------------------------------------------------------------------
local NicknameCell = class("NicknameCell", function()
    return  cc.TableViewCell:create()
end)

function NicknameCell:create(data)
	local view = NicknameCell.new()
	if view:init(data) == false then 
		view = nil
	end
	return view  
end

function NicknameCell:init( data)
	local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "NEW_BattleReportMailNicknameCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("NicknameCell loadccb error")
        return false
    end
    dump(data,"NicknameCell:init")
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)
    local nick_name = _lang(data.dialog_id)--tostring(data)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

     function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end

    self.ccbNode = nodeccb
    self.ccbNode:registerScriptHandler(onNodeEvent)
    self.m_nameLabel:setString(nick_name)
    self.m_yesSprite:setVisible(false)
    self.m_type = data.id
	return true
end

function NicknameCell:onTouchBegan(x, y) 
	if touchInside(self, x, y) == true  then 
		return true
	end
	return false
end

function NicknameCell:onTouchMoved(x, y)  

end

function NicknameCell:onTouchEnded(x, y) 
	self:onSelectButtonClick()
end

function NicknameCell:onSelectButtonClick( pSender,event )
	MyPrint("NicknameCell:onSelectButtonClick began")
	CCSafeNotificationCenter:postNotification("MSG_REMOVE_FOCUS",CCInteger:create(self.m_type))
	self.m_yesSprite:setVisible(true)
end
function NicknameCell:onEnter()
	local function removeFocus()
		self.m_yesSprite:setVisible(false)
		MyPrint("NicknameCell:removeFocus")
	end
	local handler = self:registerHandler(removeFocus)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_REMOVE_FOCUS")
end

function NicknameCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_REMOVE_FOCUS")
end
-------------------------------------------------------------------------
function NicknameView:create(uid,time,name)

	local view = NicknameView.new()
	Drequire("game.Nickname.NicknameView_ui"):create(view,1)
	if view:initView(uid,time,name) == false then 
		view = nil 
	end
	return view
end

function NicknameView:initView( uid,time,name)
	self.m_give_uid = uid
	self.m_tittle_time = time
	self.m_enemy_name  = name
	MyPrint("self.m_give_uid",self.m_give_uid,"self.m_tittle_time",self.m_tittle_time)
	self.ui.m_titleLabel:setString(_lang("165603"))
	self.ui.m_okButton:setTitleForState(_lang("165601"), cc.CONTROL_STATE_NORMAL)
	self.ui.m_desLabel1:setString(_lang("165604"))
	local delegate = {}

	local bestow_title= CCCommonUtilsForLua:getGroupByKey("bestow_title")
    dump(bestow_title,"self.m_data")
    local index = 0
	if self.m_data == nil then
		 self.m_data = {}
    	for k,v in pairs(bestow_title)  do 
    		table.insert(self.m_data,index,v)
    		index = index+ 1
    	end   
    end
    MyPrint("#self.m_data ",#self.m_data)
	-- self.m_data = {"blaine","nick","nick2","nick3","nick4"}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    local list_size = self.ui.m_listNode:getContentSize()
   	self.m_tabView = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabView:setDelegate(delegate)
	self.m_tabView:setDirection(kCCScrollViewDirectionVertical)
	self.m_tabView:setVerticalFillOrder(kCCTableViewFillTopDown)
	self.ui.m_listNode:addChild(self.m_tabView)

	self.m_tabView:reloadData()
	return true
end

function  NicknameView:gridAtIndex(tab, idx)
	MyPrint("NicknameView:gridAtIndex",idx)
	local data = self.m_data[idx]
	local cell = NicknameCell:create(data)
	if cell == nil then 
		MyPrint("NicknameView:cell error")
	end
	return cell
end

function NicknameView:numberOfCellsInTableView(tab) 
	return #self.m_data
end

function NicknameView:numberOfGridsInCell(tab)
	return 1
end

function NicknameView:gridSizeForTable(tab, idx) 
	return 480,54
end

function NicknameView:onEnter()
	function setNickType( ref )
		local integer = tolua.cast(ref, "CCInteger")
    	self.m_type = integer:getValue()
    	MyPrint("setNickType =",self.m_type)
	end
	local handler = self:registerHandler(setNickType)
	 CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_REMOVE_FOCUS")
end

function NicknameView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_REMOVE_FOCUS")
end

function NicknameView:doGiveNickName(  )
	MyPrint("self.m_type",self.m_type,"time =",self.m_tittle_time,"enemy_name =",self.m_enemy_name)
	local cmd = require("game.Nickname.NicknameCmd"):create(tostring(self.m_type),self.m_give_uid,self.m_tittle_time,self.m_enemy_name)
	cmd:send()
end
function NicknameView:onOkButtonClick( pSender,event )
	self:doGiveNickName()
	PopupViewController:call("removePopupView",self)
end

function NicknameView:onCloseButtonClick(pSender,event)
	PopupViewController:call("removePopupView",self)
end
return NicknameView

