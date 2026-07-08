-- 瞭望塔军情设置界面
local WatchTowerSettingView = class("WatchTowerSettingView",
	function()
		return PopupBaseView:create()
	end
)

function WatchTowerSettingView:create(params)
	local view = WatchTowerSettingView.new()
	Drequire("game.watchTower.WatchTowerSettingView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function WatchTowerSettingView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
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
	self.chooseLvTbl = {
		{lv=1,name=getLang("173264"),isChoose=0},
		{lv=31,name=getLang("5503100") .. 1,isChoose=0},
		{lv=32,name=getLang("5503100") .. 2,isChoose=0},
		{lv=33,name=getLang("4510129"),isChoose=0},
		{lv=34,name=getLang("4510128"),isChoose=0},
		{lv=35,name=getLang("4510127"),isChoose=0},
		{lv=36,name=getLang("4510126"),isChoose=0},
	}
	self.m_pass = {
		player=atoi(params.player), 
		activity=atoi(params.activity), 
		soldierNum=atoi(params.soldierNum), 
		castleLv=atoi(params.castleLv),
		itemId=atoi(params.itemId),
	}

	self:defaultItemId()

	if self.m_pass.castleLv >= 31 and self.m_pass.castleLv <=36 then
		self.ui.m_lblLvDes:setString(self.chooseLvTbl[self.m_pass.castleLv - 29].name)
		self.chooseLvTbl[self.m_pass.castleLv - 29].isChoose = 1
	else
		self.ui.m_lblLvDes:setString(self.chooseLvTbl[1].name)
		self.chooseLvTbl[1].isChoose = 1
	end

	self:setView()
	self:updateItem()

	return true
end

function WatchTowerSettingView:setView()
	self.ui.m_sprYes1:setVisible(self.m_pass.player == 1)
	self.ui.m_sprYes2:setVisible(self.m_pass.activity == 1)
    
	self.m_editBox1 = self:initSettingEditBox(self.ui.m_editNode1, self.m_pass.soldierNum)
end

function WatchTowerSettingView:defaultItemId()
	if self.m_pass.itemId == 0 then
		local default = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "watchtower_wardefend", "k1")
		self.m_pass.itemId = atoi(default)
	end
end

function WatchTowerSettingView:updateItem()
	FunBuildController:call("getGoodsIdByItemStatusType", 1)

	local typeItems = ToolController:call("getInstance"):getProperty("m_typeItems")
	local itemData = arrayToLuaTable(typeItems[1])
	
	self.itemData = {}
	for _, item in ipairs(itemData) do
		if item.type == "4" then
			table.insert(self.itemData, item)
		end
	end

	local function sort(item1, item2)
		return item1.order_num < item2.order_num
	end

	table.sort(self.itemData, sort)

	local function select(itemId)
		return self.m_pass.itemId == atoi(itemId)
	end
	for _, item in ipairs(self.itemData) do
		item.scb = select
	end

	self.ui:setTableViewDataSource("m_listView", self.itemData)
end

function WatchTowerSettingView:initSettingEditBox(editNode, content) 
	editNode:removeAllChildren()
	--输入框
	local editSize = editNode:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    local editBox = CCEditBox:create(editSize, sprite9)
    local inputLen = 20
    editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
	editBox:setText(content)
	editBox:setMaxLength(inputLen)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	editBox:setFontColor(cc.c3b(255, 255, 255))
	editBox:setFontSize(20)
	editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	editNode:addChild(editBox)

	local function editCB(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- self.m_editOpen = true
		elseif tostring(pSender) == "ended" then
			
		elseif tostring(pSender) == "return" then
			
        elseif tostring(pSender) == "changed" then
            
            -- 输入内容改变时调用
            editBox:setFontColor(cc.c3b(255, 255, 255))
			editBox:setText(editBox:getText())
		end
	end
    editBox:registerScriptEditBoxHandler(editCB) 
    return editBox
end

function WatchTowerSettingView:onClickChooseBtn1()
	self.m_pass.player = 1 - self.m_pass.player
	self.ui.m_sprYes1:setVisible(self.m_pass.player == 1)
end

function WatchTowerSettingView:onClickChooseBtn2()
	self.m_pass.activity = 1 - self.m_pass.activity
	self.ui.m_sprYes2:setVisible(self.m_pass.activity == 1)
end

function WatchTowerSettingView:sendCmdConfirm() 
	local cmd = Drequire("game.watchTower.WatchTowerSettingCmd"):create(self.m_pass)
	cmd:sendAndRelease()
	self:call("closeSelf")
end

function WatchTowerSettingView:onEnter( )
	registerScriptObserver(self, self.setChooseLv, "MsgChooseWatchTowerSettingCasleLvCell")
	registerScriptObserver(self, self.onClickChooseLvBtn, "MsgHideWatchTowerSettingCasleLvNode")
end

function WatchTowerSettingView:onExit( )
	unregisterScriptObserver(self, "MsgChooseWatchTowerSettingCasleLvCell")
	unregisterScriptObserver(self, "MsgHideWatchTowerSettingCasleLvNode")
end

function WatchTowerSettingView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function WatchTowerSettingView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:onClickNext()
end


function WatchTowerSettingView:onClickNext()
	if self.m_editBox1 then
		self.m_pass.soldierNum = atoi(self.m_editBox1:getText())
	end

	self:sendCmdConfirm()
end

function WatchTowerSettingView:setChooseLv(dict)
	local tbl = dictToLuaTable(dict)
	self.m_pass.castleLv = atoi(tbl.lv)
	self.ui.m_lblLvDes:setString(tbl.name or "")
end

function WatchTowerSettingView:onClickChooseLvBtn()
	self.ui.m_nodeLvChoose:setVisible(not self.ui.m_nodeLvChoose:isVisible())
	if self.ui.m_nodeLvChoose:isVisible() == true then
		if self.ui.m_nodeLvChoose:getChildByTag(20200722) == nil then
			local phNode = Drequire("game.watchTower.WatchTowerSettingCasleLvNode"):create(cc.size(200,100), self.chooseLvTbl)
			self.ui.m_nodeLvChoose:addChild(phNode)
			phNode:setTag(20200722)
		end
	end
end

function WatchTowerSettingView:tableCellTouched(tab, cell)
	if cell then
		self.m_pass.itemId = atoi(cell:getItemId())
		CCSafeNotificationCenter:postNotification("msg.watchtower.select")
	end
end

return WatchTowerSettingView