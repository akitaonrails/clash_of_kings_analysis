local ReportCheatingView = class("ReportCheatingView", function (  )
	return PopupBaseView:call("create")
end)
local ReportCheatingCell = class("ReportCheatingCell", function (  )
	return cc.TableViewCell:create()
end)
local ReportCheatingCmd = class("ReportCheatingCmd", LuaCommandBase)

function ReportCheatingCmd.create( uid, name, t )
	MyPrint("ReportCheatingCmd.create ", uid, name, t)
	local ret = ReportCheatingCmd.new()
	ret:initWithName("user.report.target")
	ret:putParam("targetUid", CCString:create(uid))
	ret:putParam("name", CCString:create(name))
	ret:putParam("type", CCInteger:create(t))
	return ret
end

function ReportCheatingCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "user.report.target" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	MyPrint("ReportCheatingCmd:handleReceive")
	CCSafeNotificationCenter:call("postNotification", "msg_ReportCheatingCmd_back", params)
	return true
end

function ReportCheatingView.create( name, uid )
	MyPrint("ReportCheatingView.create ", name, uid)
	local ret = ReportCheatingView.new(uid)
	if ret:initSelf(name) ~= true then
		ret = nil
	end
	return ret
end

function ReportCheatingView:ctor( uid )
	self.uid = uid or ""
	self.curIdx = 1
end

function ReportCheatingView:initSelf( name )
	MyPrint("ReportCheatingView:initSelf")

	self:init(true, 0)
	self:setHDPanelFlag(true)

	CCLoadSprite:call("doResourceByCommonIndex", 513, true)

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ReportCheatingView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    self:setContentSize(cc.Director:getInstance():getIFWinSize())
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	self.m_mainNode:setScale(2)
    end

    name = name or ""

	local img = CCLoadSprite:call("createScale9Sprite", "Common513_inputBg.png")
    img:setAnchorPoint(cc.p(0.5, 0.5))
	self.editBox = ccui.EditBox:create(self.m_nameNode:getContentSize(), img)
    self.editBox:setPosition(cc.p(0, 0))
	self.editBox:setAnchorPoint(cc.p(0,0))
	self.editBox:setFontSize(24)
	self.editBox:setFontColor(cc.BLACK)
	self.editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) --输入键盘返回类型，done，send，go等
	-- self.editBox:setPlaceHolder(self.name)
	self.editBox:setText(name)
	self.m_nameNode:addChild(self.editBox)
	self.editBox:setMaxLength(90)

	self.m_titleLabel:setString(getLang("173010"))
	self.m_label1:setString(getLang("173004"))
	self.m_label2:setString(getLang("173005"))

	CCCommonUtilsForLua:call("setButtonTitle", self.m_okBtn, getLang("confirm"))

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.m_tableView1 = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView1:setDelegate()
	self.m_tableView1:setAnchorPoint(cc.p(0, 0))
	self.m_listNode:addChild(self.m_tableView1)

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableView1:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView1:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView1:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView1:reloadData()
	self.m_tableView1:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - self.m_tableView1:getContentSize().height))
	return true
end

function ReportCheatingView:cellSizeForTable( view, idx )
	return 450.0, 60
end

function ReportCheatingView:tableCellAtIndex( view, idx )
	idx = idx+1
    if idx > #require("game.setting.ReportCheatingData") then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(idx, idx == self.curIdx)
    else
        cell = ReportCheatingCell.new(idx, idx == self.curIdx)
    end
    cell.boundNode = self.m_listNode
    return cell
end

function ReportCheatingView:numberOfCellsInTableView( view )
	return #require("game.setting.ReportCheatingData")
end

function ReportCheatingView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x, y) == false then
		return true
	end
	return false
end

function ReportCheatingView:onTouchEnded( x, y )
	if isTouchInside(self.m_touchNode, x, y) then
		return
	end
	self:call("closeSelf")
end

function ReportCheatingView:onEnter(  )
	local function onGetCmdBack( ref )
		if nil == ref then
			return
		end
		self.m_okBtn:setEnabled(true)
		if ref:objectForKey("errorCode") then
			local err = ref:valueForKey("errorCode"):getCString()
			self.m_errorLabel:setString(getLang(err))
		else
			-- 173010 举报成功
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("173010"))
			self:call("closeSelf")
		end
	end
	local handler = self:registerHandler(onGetCmdBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler, "msg_ReportCheatingCmd_back")

	local function onGetCellTouch( ref )
		local idx = ref:getValue()
		self.curIdx = idx
	end
	local handler = self:registerHandler(onGetCellTouch)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler, "msg_ReportCheatingCell_touched")

end

function ReportCheatingView:onExit(  )
	-- body
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_ReportCheatingCmd_back")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_ReportCheatingCell_touched")

end

function ReportCheatingView:onOkClick(  )
	local txt = self.editBox:getText()
	MyPrint("ReportCheatingView:onOkClick txt:", txt, " self.curIdx:", self.curIdx)

	if txt == "" then
		self.m_errorLabel:setString(getLang("173001")) --请输入要举报的玩家名称
		return
	end
	local cmd = ReportCheatingCmd.create(self.uid, txt, self.curIdx)
	cmd:send()
	self.m_okBtn:setEnabled(false)
end

function ReportCheatingView:onCloseBtnClick(  )
	self:call("closeSelf")
end

function ReportCheatingCell:ctor( idx, selected )
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ReportCheatingCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    self.startTouchPt = cc.p(0, 0)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

    self:setData(idx, selected)
end

function ReportCheatingCell:setData( idx, selected )
	self.idx = idx
	self.selected = selected

	if selected == true then
		self.m_spr:setVisible(true)
	else
		self.m_spr:setVisible(false)
	end

	local dialog = require("game.setting.ReportCheatingData")[idx]
	self.m_infoLabel:setString(getLang(dialog))
end

function ReportCheatingCell:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x, y) and isTouchInside(self.boundNode, x, y) then
		return true
	end
	return false
end

function ReportCheatingCell:onTouchEnded( x, y )
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
		return 
	end

	CCSafeNotificationCenter:call("postNotification", "msg_ReportCheatingCell_touched", CCInteger:create(self.idx))
end

function ReportCheatingCell:onEnter(  )
	local function onGetCellTouch( ref )
		MyPrint("onGetCellTouch", ref)
		local idx = ref:getValue()
		MyPrint("idx ", idx)
		if idx == self.idx then
			MyPrint("ismeeee")
			self.selected = not self.selected
		else
			self.selected = false
		end
		if self.selected == true then
			self.m_spr:setVisible(true)
		else
			self.m_spr:setVisible(false)
		end
	end 
	local handler = self:registerHandler(onGetCellTouch)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler, "msg_ReportCheatingCell_touched")
end

function ReportCheatingCell:onExit(  )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_ReportCheatingCell_touched")
end

return ReportCheatingView