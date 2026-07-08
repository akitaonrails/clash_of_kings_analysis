-- @Author:fenghaibin 
-- @Date: 2020-04-02
-- @Description: 新订阅功能主页面

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local NewSubscribeView = class("NewSubscribeView", PopupBaseView)

local tab_index_property_ori = 1
local tab_index_dressing_package = 2
local tab_index_property_type1 = 3
local tab_index_count = 3

local StartPos = -150
local EndPos = 150
local TabInterval = 150
local SelectPos = 0
local CommScale = 0.73
local SelectScale = 1
local TimeNum = 0.4

function NewSubscribeView:create(dict)
	local view = NewSubscribeView.new()
    local viewSize = nil
	utils.getExtendClass( "Template_ui" ):create(view,"NewSubscribeView.ccbi",0,viewSize,true
		,{"onTipBtnClick","onBtnDressPackageClick","onBtnPropertyPackageClick","onBtnDressType1Click"
		,"onRestoreClick","onConfirmClick","onBtnClose","onBtnToRight", "onBtnToLeft"})

	view.ctl = require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance()
	if view:initView(dict) then 
    	return view 
    end
end

function NewSubscribeView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function NewSubscribeView:initView(dict)
	self.ui.m_txtPropertyPackage:setString(getLang("9200629"))
	self.ui.m_txtDressPackage:setString(getLang("9200630"))
	self.ui.m_txtPropertyType1:setString(getLang("176966"))	-- 176966=皇家特权
	self.ui.m_gotTitle:setString(getLang("9400579"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_restoreBtn, getLang("9400628"))
	self.ui.m_subScribeTitle:setString(getLang("9400581"))
	self.msgTbl = {"9400643" , "9200628", "176965"}

	self:initTableView()
	self:registerTouchFuncs()
	self:initBottom()

	self.tabIndex = tab_index_property_type1
	self:refreshView()
	self:initClickTime()

	--打开界面打点

	return true
end

function NewSubscribeView:initClickTime( )
	local tomorrowtime = GlobalDataCtr.getTomorrowTime()
    cc.UserDefault:getInstance():setIntegerForKey( self.ctl:getLocalMarkKey(), tomorrowtime)
end

function NewSubscribeView:refreshView()
	self.exchangeItem = nil
	self:setMsg(getLang(self.msgTbl[self.tabIndex]))
	local isDressTab = self.tabIndex == tab_index_dressing_package
	self.ui.m_dressPackageListContent:setVisible(isDressTab)
	self.ui.m_contentTable:setVisible(not isDressTab)
	self.ui.m_restoreBtn:setEnabled(true)

	local exchangeItem = self.ctl:getExchangeItemData(self.tabIndex)
	local xmlData = self.ctl:getLocalXmlData(self.tabIndex)
	self.exchangeItem = exchangeItem
	-- utils.dump(xmlData, "refreshView~~~")
	if isDressTab then
		self:initDressLiBaoData(xmlData)
		self:setTableViewDataSource("m_dressPackageListContent", self.tblDataDressPkgItems)
	else
		if self.tabIndex == tab_index_property_ori then
			self.tblData = 
			{ 	{ dialogTxt = getLang("9400574"), icon = "dragon_common_skill7.png"}
				,{ dialogTxt = getLang("9400575"), icon = "dragon_common_skill3.png"}
				,{ dialogTxt = getLang("9400576"), icon = "dragon_common_skill14.png"}
				,{ dialogTxt = getLang("9400577"), icon = "dragon_common_skill18.png"}
			}
		else
			local dialogTbl = string.split(xmlData.dialog,"|")
			local iconTbl = string.split(xmlData.icon,"|")
			local effectTbl = string.split(xmlData.effect,"|")
			local effectTypeTbl = string.split(xmlData.effect_type,"|")
			self.tblData = {}
			for k,v in ipairs(dialogTbl) do
				local icon = iconTbl and iconTbl[k] and iconTbl[k] .. ".png" or "dragon_common_skill7.png"
				local effect = effectTbl and effectTbl[k] or ""
				local effectType = effectTypeTbl and effectTypeTbl[k] or ""
				local effecttxt = effectType == "1" and effect .. "%" or effect
				local txt = getLang(v, effecttxt)
				table.insert(self.tblData,{
					dialogTxt = txt,
					icon = icon
				})
			end
		end
		self:setTableViewDataSource("m_contentTable", self.tblData)
	end

	local mBuy = self.ctl:getMonthCardBuy(xmlData.exchange_id)
	if mBuy then
		self.ui.m_confirmBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("169108"))
		self.ui.m_priceLbl:setString(getLang("169108")) -- 169108=已购买
	elseif exchangeItem then
		self.ui.m_confirmBtn:setEnabled(true)
		local label = LuaController:call("getDollarString", exchangeItem.dollar, exchangeItem.product_id)
		self.ui.m_priceLbl:setString(getLang("9400580", label)) -- 9400580=订阅1个月 {0}
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, label .. getLang( '9400581' ))
	else
		self.ui.m_confirmBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("9450197"))
		self.ui.m_priceLbl:setString(getLang("9450197")) -- 9450197=立即订阅
	end
end

function NewSubscribeView:initDressLiBaoData(data)
	if not self.isDressLiBaoDataInit and data then 
		self.tblDataDressPkgItems = {}
		self.isDressLiBaoDataInit = true
		local statusIds = data.state
		local tblStatusIds = statusIds and string.split(statusIds, ";") or nil
		local cellData = {}
		for k,id in pairs(tblStatusIds) do
			local tmp = {}
			tmp.statusId = id
			tmp.itemId = CCCommonUtilsForLua:call("getPropById", id, "itemId")
			cellData[#cellData+1] = tmp
			if #cellData == 4 then 
				self.tblDataDressPkgItems[#self.tblDataDressPkgItems+1] = cellData
				cellData = {}
			end
		end
		if #cellData > 0 then 
			self.tblDataDressPkgItems[#self.tblDataDressPkgItems+1] = cellData
		end
	end
end

function NewSubscribeView:initBottom()
	if isAndroid() then
	-- if 1 then
		self.ui.m_confirmBtn:setPositionX(0)
		self.ui.m_restoreBtn:setVisible(false)
		self.ui.m_urlNode:setVisible(false)
		self.ui.m_msglabel:setVisible(false)
		local node2 = self.ui.m_sprBG:getChildByTag(2)
		if node2 then
			node2:setVisible(false)
		end
		self.ui.m_rootNode:setPositionY(-500)
	else
		-- 设置跳转连接
		self.iosTipUrlTbl = {
			"https://www.apple.com/legal/internet-services/terms/site.html",
			"https://www.apple.com/legal/internet-services/itunes/dev/stdeula/",
			"https://cok.elex-tech.com/privacy.html",
		}
		local titleTxtTbl = { "102105", "9900738", "107114" }
		for i = 1, 3 do
			local titleTxtName = "m_urlTipLbl" .. tostring(i)
			self.ui[titleTxtName]:setString(getLang(titleTxtTbl[i]))
			local urlLblName = "m_urlLbl" .. tostring(i)
			local urlLblSecName = "m_urlLblSec" .. tostring(i) 
			self.ui[urlLblName]:setString(self.iosTipUrlTbl[i])
			local urlNodeName = "m_urlNode" .. tostring(i) 
			self:setUrlTxt(self.iosTipUrlTbl[i], self.ui[urlLblName], self.ui[urlLblSecName], self.ui[urlNodeName])
		end
	end
end

function NewSubscribeView:setUrlTxt( iosTipUrl, urlTxt1, urlTxt2, baseNode )
	local strLen = #iosTipUrl
	local copyLen = 45
	if strLen < copyLen then
		copyLen = strLen
	else
		local str2 = string.sub(iosTipUrl, copyLen, strLen)
		urlTxt2:setString(str2)
		local line2 = cc.LayerColor:create(cc.c4b(96, 189, 255, 255))
		local urlSize = urlTxt2:getContentSize()
		line2:setContentSize(cc.size(urlSize.width+4, 1))
		line2:setAnchorPoint(cc.p(0, 1))
		local posx, posy = urlTxt2:getPosition()
		line2:setPosition(cc.p(posx - 2, posy - 21))
		baseNode:addChild(line2)
	end
	local str1 = string.sub(iosTipUrl, 1, copyLen)
	urlTxt1:setString(str1)
	local line = cc.LayerColor:create(cc.c4b(96, 189, 255, 255))
	local urlSize = urlTxt1:getContentSize()
	line:setContentSize(cc.size(urlSize.width+4, 1))
	line:setAnchorPoint(cc.p(0, 1))
	local posx, posy = urlTxt1:getPosition()
	line:setPosition(cc.p(posx - 2, posy-21))
	baseNode:addChild(line)	
end

function NewSubscribeView:onBtnPropertyPackageClick(pSender)
	if self.tabIndex == tab_index_property_ori or self.isRuningAction then
		return
	end
	local touchBtnPosX = self.ui.m_node1:getPositionX()
	self:spinNodes(touchBtnPosX < SelectPos)
	self.tabIndex = tab_index_property_ori
	self:refreshView()
end

function NewSubscribeView:onBtnDressPackageClick(pSender)
	if self.tabIndex == tab_index_dressing_package or self.isRuningAction then
		return
	end
	local touchBtnPosX = self.ui.m_node2:getPositionX()
	self:spinNodes(touchBtnPosX < SelectPos)
	self.tabIndex = tab_index_dressing_package
	self:refreshView()
end

function NewSubscribeView:onBtnDressType1Click(pSender)
	if self.tabIndex == tab_index_property_type1 or self.isRuningAction then
		return
	end
	local touchBtnPosX = self.ui.m_node3:getPositionX()
	self:spinNodes(touchBtnPosX < SelectPos)
	self.tabIndex = tab_index_property_type1
	self:refreshView()
end

function NewSubscribeView:spinNodes( isToRight )
	self.isRuningAction = true
	local nodeTbl = {
		self.ui.m_node1,
		self.ui.m_node2,
		self.ui.m_node3
	}
	for _,v in ipairs(nodeTbl) do
		local v_x = v:getPositionX()
		local afterX = 0
		if isToRight then
			if v_x == EndPos then
				v:setLocalZOrder(999)
				afterX = v_x - (EndPos - StartPos)
			else
				v:setLocalZOrder(1000)
				afterX = v_x + TabInterval
			end
		else
			if v_x == StartPos then
				v:setLocalZOrder(999)
				afterX = v_x + (EndPos - StartPos)
			else
				v:setLocalZOrder(1000)
				afterX = v_x - TabInterval
			end
		end
		local afterScale = afterX == SelectPos and SelectScale or CommScale
		local moveto = cc.MoveTo:create(TimeNum, cc.p(afterX, 0))
		local scaleto = cc.ScaleTo:create(TimeNum, afterScale)
		local function callback()
			self.isRuningAction = false
		end
		local func = cc.CallFunc:create(callback)
		local spa = cc.Spawn:create(moveto, scaleto)
		local seq1 = cc.Sequence:create(spa, func)
		v:runAction(seq1)
	end
end

function NewSubscribeView:onEnter()
	registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
end

function NewSubscribeView:onExit()
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function NewSubscribeView:onTouchBegan(x, y)
	self.touchType = 0
	if not touchInside(self.ui.m_bg, x, y) then
		self.touchType = 1
		return true
	elseif self.ui.m_urlNode:isVisible() and touchInside(self.ui.m_urlTouchNode1, x, y) then
		self.touchType = 2
		return true
	elseif self.ui.m_urlNode:isVisible() and touchInside(self.ui.m_urlTouchNode2, x, y) then
		self.touchType = 3
		return true
	elseif self.ui.m_urlNode:isVisible() and touchInside(self.ui.m_urlTouchNode3, x, y) then
		self.touchType = 4
		return true
	end
	return false
end

function NewSubscribeView:onTouchMoved(x, y)
end

function NewSubscribeView:onTouchEnded(x, y)
	if self.touchType == 1 and not touchInside(self.ui.m_bg, x, y) then
		self:closeSelf()
	elseif self.touchType == 2 then
		if self.ui.m_urlNode:isVisible() and touchInside(self.ui.m_urlTouchNode1, x, y) then
			local url = self.iosTipUrlTbl[1]
			GameController:call("goTurntoUrl", url)
		end
	elseif self.touchType == 3 then
		if self.ui.m_urlNode:isVisible() and touchInside(self.ui.m_urlTouchNode2, x, y) then
			local url = self.iosTipUrlTbl[2]
			GameController:call("goTurntoUrl", url)
		end
	elseif self.touchType == 4 then
		if self.ui.m_urlNode:isVisible() and touchInside(self.ui.m_urlTouchNode3, x, y) then
			local url = self.iosTipUrlTbl[3]
			GameController:call("goTurntoUrl", url)
		end
	end
end

function NewSubscribeView:initTableView(isProperty)
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.LiBao.NewSubscribe.NewSubscribeCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		4, "NewSubscribeCell")
	TableViewSmoker:createView(self.ui, 
		"m_dressPackageListContent", 
		"game.LiBao.NewSubscribe.NewSubscribeDressCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		4, "Lua_subscribeDressPkgCell")
end

function NewSubscribeView:setTableViewDataSource(tvName, data)
	-- utils.dump(data,"setTableViewDataSource")
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function NewSubscribeView:setMsg( msg )
	if not isAndroid() then
		self.ui.m_msglabel:setVisible(false)
		self.ui.m_msglabel:setString("")
		local t_lb = self.ui.m_msglabel1
		if not t_lb then
			t_lb = utils.getExtendClass("adaptLabelTTF").create(msg,
				cc.size(470,50),{cc.c3b(147,147,147),16})
			self.ui.m_msglabel1 = t_lb
			local tt = self.ui.m_msglabel

			local tx,ty = tt:getPosition()
			local pa = tt:getParent()
			pa:addChild(t_lb)
			t_lb:setPosition(cc.p(tx + 470 /2,ty))
		else
			t_lb:setString(msg)
		end
	end
end

function NewSubscribeView:onTipBtnClick()
	local msgId = self.msgTbl[self.tabIndex]
	utils.showHelp(getLang(msgId),getLang("115885"))
end

function NewSubscribeView:onRestoreClick(pSender)
	if utils.delayClickBtn( pSender, 0.5, true ) then
		return
	end
	-- cclog("onRestoreClick~~~ %s", self.exchangeItem.id)
	PayController:call("getInstance"):call("restoreIOSCompletedTransactions")
end

function NewSubscribeView:onConfirmClick()
	-- cclog("onConfirmClick~~~ %s", self.exchangeItem.id)
	self.ui.m_confirmBtn:setEnabled(false)
	local pkgId = self.exchangeItem.id
	LuaController:call("callPayment", pkgId)
end

function NewSubscribeView:onBtnClose()
	self:closeSelf()
end

function NewSubscribeView:onBtnToRight(pSender)
	if self.isRuningAction then
		return
	end
	if self.tabIndex == tab_index_count then
		self.tabIndex = tab_index_property_ori
	else
		self.tabIndex = self.tabIndex + 1
	end
	self:spinNodes(true)
	self:refreshView()
end

function NewSubscribeView:onBtnToLeft(pSender)
	if self.isRuningAction then
		return
	end
	if self.tabIndex == tab_index_property_ori then
		self.tabIndex = tab_index_count
	else
		self.tabIndex = self.tabIndex - 1
	end
	self:spinNodes(false)
	self:refreshView()
end

return NewSubscribeView