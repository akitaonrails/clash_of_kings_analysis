local NationalWarSendGiftView = class("NationalWarSendGiftView",
	function()
		return PopupBaseView:create()		
	end
)

local NationalWarSendGiftCell = class("NationalWarSendGiftCell",
	function()
		return cc.Layer:create()
	end
)

local MAX_CHAR_LEN = 50

function NationalWarSendGiftView:create(rewardData, kingIsMine)
	local view = NationalWarSendGiftView.new()
	Drequire("game.crossThrone.KingOfAllServerGiftBagSetView_ui"):create(view, 1)
	if view:initView(rewardData, kingIsMine) then
		return view
	end
end

function NationalWarSendGiftView:initView(rewardData, kingIsMine)
	if self:init(true, 0) == false then
		return false
	end

	self:setHDPanelFlag(true)
	self.ipadLike = CCCommonUtilsForLua:call("isIosAndroidPad")
	--self:call("setModelLayerDisplay", false)

	if self.ipadLike then
		self:setScale(2)
	end
	
	self.rewardData = rewardData
	self.rewardId = atoi(self.rewardData.awardId)
	self.kingIsMine = kingIsMine
	dump(self.rewardData, "NationalWarSendGiftView")
	self.m_data = self.rewardData.player or {}

	self.nwCtl = require("game.NationalWar.NationalWarController")
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()

	self.ui.m_listNode:removeAllChildren()
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
	self.m_tableView:reloadData()

	self.ui.m_titleLabel:setString(getLang(rewardData.name))
	self.ui.m_desLabel1:setString(getLang(rewardData.dec))
	self.ui.m_desLabel2:setString(getLang("138363"))

	self.ui.m_kingdomLabel:setString(getLang("138027"))
	self.ui.m_nameLabel:setString(getLang("170009")) 

 	-- 服务器输入框
    local editSize = self.ui.m_inputNode1:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite","01_24.png")
    editpic:setContentSize(editSize)
    editpic:setInsetBottom(10)
    editpic:setInsetTop(10)
    editpic:setInsetRight(10)
    editpic:setInsetLeft(10)
    self.m_serverEditBox = CCEditBox:create(editSize,editpic)
    self.m_serverEditBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_serverEditBox:setText(getLang(""))
    self.m_serverEditBox:setMaxLength(5)
    self.m_serverEditBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_serverEditBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.m_serverEditBox:setFontColor(cc.c3b(34, 23, 7))
    self.m_serverEditBox:setFontSize(20)
	self.ui.m_inputNode1:addChild(self.m_serverEditBox)
	
	self.ui.m_nodeKingdom:setVisible(false)

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            --self:editBoxReturn(self.m_serverEditBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged(self.m_serverEditBox:getText())     
        end
    end
    self.m_serverEditBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

	local editSize2 = self.ui.m_inputNode2:getContentSize()
	local editpic2 = CCLoadSprite:call("createScale9Sprite","01_24.png");
    editpic2:setContentSize(editSize);
    editpic2:setInsetBottom(10);
    editpic2:setInsetTop(10);
    editpic2:setInsetRight(10);
    editpic2:setInsetLeft(10);
    self.m_editNameBox = CCEditBox:create(editSize2,editpic2);
    self.m_editNameBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY);
    self.m_editNameBox:setText(getLang(""));
    self.m_editNameBox:setMaxLength(MAX_CHAR_LEN);
	self.m_editNameBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE);
	self.m_editNameBox:setFontColor(cc.c3b(34, 23, 7))
	self.m_editNameBox:setFontSize(20)
    self.m_editNameBox:setPosition(ccp(editSize2.width/2, editSize2.height/2));
	self.ui.m_inputNode2:addChild(self.m_editNameBox);

	local function editCB2 (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            -- self:editBoxReturn(self.m_editNameBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged2(self.m_editNameBox:getText())     
        end
    end
    self.m_editNameBox:registerScriptEditBoxHandler(editCB2) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

	local restNum = atoi(rewardData.max) - atoi(rewardData.give)
	self.ui.m_okBtn:setEnabled(self.kingIsMine and restNum > 0)

	if self.kingIsMine == false then
		self.ui.m_middleNode:setVisible(false)
		self.ui.m_bottomNode:setPositionY(-182)
		self.ui.m_playerNode:setVisible(false)
		self.ui.m_okBtn:setVisible(false)

		local size = self.ui.m_touchNode:getContentSize()
		self.ui.m_touchNode:setContentSize(cc.size(size.width, size.height - 182))
	end

	if sizen(self.m_data) == 0 then
		self.ui.m_nobodyLabel:setString(getLang("138470"))
	end

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("confirm"))

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	return true
end

function NationalWarSendGiftView:editBoxTextChanged(text)
	self.m_serverEditBox:setFontColor(cc.c3b(34, 23, 7))
    local temp = ""
    for s in string.gmatch(text, "%d") do
        temp = temp .. s
    end
    self.m_serverEditBox:setText(temp)
end

function NationalWarSendGiftView:editBoxTextChanged2(text)
	self.m_editNameBox:setFontColor(cc.c3b(34, 23, 7))
    local temp = ""
	temp = text
    self.m_editNameBox:setText(temp)
end

function NationalWarSendGiftView:onInputFieldCloseEvent(param)
	
end

function NationalWarSendGiftView:sendGiftSuccess(pObj)
	if pObj then
		PopupViewController:call("removePopupView", self)
	end
end

function NationalWarSendGiftView:removeWaitInterface()
	if self.waitInterface then
		self.waitInterface:call("remove")
		self.waitInterface = nil
	end
end

function NationalWarSendGiftView:onEnter( ... )
	local function callback1(pObj) self:onInputFieldCloseEvent(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, INPUTFIELD_CLOSE_EVENT)

	local function callback2(pObj) self:sendGiftSuccess(pObj) end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "NationalWarRewardGiveMsg")

	local function callback3() self:removeWaitInterface() end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler3, "NationalWarRemoveWait")
end

function NationalWarSendGiftView:onExit( ... )
	CCSafeNotificationCenter:unregisterScriptObserver(self, INPUTFIELD_CLOSE_EVENT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarRewardGiveMsg")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarRemoveWait")
end

function NationalWarSendGiftView:cellSizeForTable(tabView, idx)
	return 480, 24
end

function NationalWarSendGiftView:tableCellAtIndex( tabView, idx )
	if (idx >= #self.m_data) then return end

	local cell = tabView:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		node:setData(self.m_data[idx + 1])
	else
		cell = cc.TableViewCell:create()
		local node = NationalWarSendGiftCell:create(self.m_data[idx + 1])
		node:setTag(666)
		cell:addChild(node)
	end
	
	return cell
end

function NationalWarSendGiftView:numberOfCellsInTableView(tabView)
	return #self.m_data
end

function NationalWarSendGiftView:onOkBtnClick()
	local serverId = tonumber(self.m_serverEditBox:getText()) or 0
	serverId = PlayerInfoController:getCurrentServerId()
	local name = self.m_editNameBox:getText()
	if serverId == 0 or name == "" then
		--CCCommonUtilsForLua:call("flyHint", "", "", getLang(""))
	else
		local function confirm( ... )
			self.waitInterface = GameController:call("showWaitInterface1", self.ui.m_okBtn)
			if self.nwCtl:isNewSeaWar() then
				self.swCtrl:reqKingdomGiveAward(atoi(self.rewardId), serverId, name)
			else
				self.nwCtl:giveGift2Someone(atoi(self.rewardId), serverId, name)
			end
		end
		
		Dprint("self.rewardId, serverId, name", atoi(self.rewardId), serverId, name)
		YesNoDialog:show(getLang("138366", tostring(serverId), name, getLang(self.rewardData.name)), confirm)
	end
end

function NationalWarSendGiftView:onTouchBegan(x, y)
	self.touchPoint = ccp(x, y)
	return true
end

function NationalWarSendGiftView:onTouchEnded(x, y)
	if ccpDistance(self.touchPoint, ccp(x, y)) > 20 then
		return
	end

	if not isTouchInside(self.ui.m_touchNode, x, y) then
		PopupViewController:call("removePopupView", self)
	end
end

----------------------NationalWarSendGiftCell----------------------

function NationalWarSendGiftCell:create(playerData)
	local view = NationalWarSendGiftCell.new()
	Drequire("game.crossThrone.KingOfAllServerAwardSetCell_ui"):create(view, 1)
	if view:initView(playerData) then
		return view
	end
end

function NationalWarSendGiftCell:initView(playerData)
	self:setData(playerData)

	return true
end

function NationalWarSendGiftCell:setData(playerData)
	self.playerData = playerData

	local nameStr = ""
	if playerData.kingdom and playerData.kingdom ~= "" then
		nameStr = nameStr .. "#" .. playerData.kingdom
	end

	if playerData.abbr and playerData.abbr ~= "" then
		nameStr = nameStr .. "(" .. playerData.abbr .. ")"
	end

	nameStr = nameStr .. playerData.name

	self.ui.m_nameLabel:setString(nameStr)

end
----------------------NationalWarSendGiftCell----------------------

return NationalWarSendGiftView