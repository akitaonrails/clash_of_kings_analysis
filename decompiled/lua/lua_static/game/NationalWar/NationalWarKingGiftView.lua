local NationalWarKingGiftView = class("NationalWarKingGiftView",
	function()
		return PopupBaseView:create()
	end
)

local NationalWarKingGiftCell = class("NationalWarKingGiftCell",
	function()
		return cc.Layer:create()
	end
)

------------------------------NationalWarKingGiftView------------------------------

function NationalWarKingGiftView:create(dialogId, kingIsMine, kingData)
	local view = NationalWarKingGiftView.new()
	Drequire("game.NationalWar.NationalWarKingGiftView_ui"):create(view, 0)
	if view:initView(dialogId, kingIsMine, kingData) then
		return view
	end
end

function NationalWarKingGiftView:initView(dialogId, kingIsMine, kingData)
	if self:init(true, 0) == false then
		return false
	end
	self.nwCtl = require("game.NationalWar.NationalWarController")
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	self:setHDPanelFlag(true)

	self.dialogId = dialogId
	self.kingIsMine = kingIsMine

	self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()
	if self.ipadLike then
		self.ui.m_topNode:setScale(2.4)
		self.ui.m_bellowNode:setScale(2.4)
	end

	self.ui.m_listNode:removeAllChildren()

	self.kingData = kingData
	self:setKingInfo()
	
	self.ui.m_listNode:removeAllChildren()
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)

	
	self.ui.m_detailLabel:setString(getLang("9200830"))
	if self.swCtrl:isInSeaWarServerMap() then
		self.ui.m_detailLabel:setString(getLang("80000171"))
	end

	self.m_data = {}
	if self.nwCtl:isNewSeaWar() then
		self.swCtrl:reqKingdomAwardData()
	else
		self.nwCtl:requestGiftData()
	end
	
	self.m_tableView:reloadData()
	return true
end

function NationalWarKingGiftView:setKingInfo()
	self.ui.m_headNode:removeAllChildren()
	if self.kingData.uid ~= "" then
		self.ui.m_lblKingDes:setString(getLang("9200813"))
		if self.swCtrl:isInSeaWarServerMap() then
			self.ui.m_lblKingDes:setString(getLang("80000061"))
		end
		if (self.kingData.pic == "") then
			self.kingData.pic = "g044.png"
		else
			self.kingData.pic = self.kingData.pic .. ".png"
		end

		local icon = CCLoadSprite:call("createSprite", self.kingData.pic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 100, true)
		self.ui.m_headNode:addChild(icon)

		if (CCCommonUtilsForLua:call("isUseCustomPic", self.kingData.picVer)) then
			local headImgNode = HFHeadImgNode:call("create")

			local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", self.kingData.uid, self.kingData.picVer)
			headImgNode:call("initHeadImgUrl2", self.ui.m_headNode, picUrl, 1.0, 100, true)
		end
		self.ui.m_lblKingInfo:setString(self.kingData.name)
	else
		local icon = CCLoadSprite:call("createSprite", "despot_empty.png", CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 95, true)
		self.ui.m_headNode:addChild(icon)
		self.ui.m_lblKingDes:setString(getLang("140257"))
	end
	self:addHeadParticle()
end

function NationalWarKingGiftView:addHeadParticle()
    if self.refreshParticle then
        return
    end
    self.ui.m_headParNode:removeAllChildren()
    self.ui.m_headParNode:setScale(0.88)
    local parTbl = {
        {"dawangguan_1.plist",0,40},
        {"dawangguan_2.plist",0,25},
        {"dawangguan_3.plist",0,10},
        {"dawangguan_4.plist",-45,15},
        {"dawangguan_5.plist",-43,15},
        {"dawangguan_6.plist",0,-10},
        {"dawangguan_7.plist",45,15},
        {"dawangguan_8.plist",43,15},
    }
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    for k, v in pairs(parTbl) do       
		local plistPath = rootPath .. "skinparticle/" .. v[1]
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui.m_headParNode:addChild(particle)
		end
    end 
    self.refreshParticle = true
end

function NationalWarKingGiftView:refreshView(param)
	if param == nil then return end

	local tbl = dictToLuaTable(param)
	dump(tbl, "NationalWarKingGiftView refreshView", 10)
	if tbl.awards then
		self.m_data = tbl.awards
		self.m_tableView:reloadData()
	end
end

function NationalWarKingGiftView:cellSizeForTable(tabView, idx)
	return 640, 130
end

function NationalWarKingGiftView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.m_data) then return end

	-- local rewardId = self.m_data[idx + 1].rewardId
	local cell = tabView:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		node:setData(self.m_data[idx + 1], self.kingIsMine)
	else
		cell = cc.TableViewCell:create()
		local node = NationalWarKingGiftCell:create(self.m_data[idx + 1], self.kingIsMine)
		node:setTag(666)
		cell:addChild(node)
	end
	
	return cell
end

function NationalWarKingGiftView:numberOfCellsInTableView(tabView)
	return sizen(self.m_data)
end

function NationalWarKingGiftView:sendGiftSuccess(pObj)
	self.m_data = {}
	if self.nwCtl:isNewSeaWar() then
		self.swCtrl:reqKingdomAwardData()
	else
		self.nwCtl:requestGiftData()
	end
end

function NationalWarKingGiftView:refreshViewNew(pObj)
	local data = self.swCtrl.kingAwardInfo
	if data.awards then
		self.m_data = data.awards
		self.m_tableView:reloadData()
	end
end

function NationalWarKingGiftView:sendGiftSuccessNew(pObj)
	self.m_data = {}
	self.swCtrl:reqKingdomAwardData()
end

function NationalWarKingGiftView:onEnter( ... )
	self:setTitleName(getLang(self.dialogId))

	local function callback1(param) self:refreshView(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "NationalWarRewardMsg")

	local function callback2(pObj) self:sendGiftSuccess(pObj) end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "NationalWarRewardGiveMsg")

	registerScriptObserver(self, self.refreshViewNew, "MsgUpdateSWKingdomAwardData")
	registerScriptObserver(self, self.sendGiftSuccessNew, "MsgUpdateSWKingdomGiveAward")
end

function NationalWarKingGiftView:onExit( ... )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarRewardMsg")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NationalWarRewardGiveMsg")

	unregisterScriptObserver(self, "MsgUpdateSWKingdomAwardData")
	unregisterScriptObserver(self, "MsgUpdateSWKingdomGiveAward")
end

------------------------------NationalWarKingGiftView------------------------------

function NationalWarKingGiftCell:create(rewardData, kingIsMine)
	local view = NationalWarKingGiftCell.new()
	Drequire("game.NationalWar.NationalWarKingGiftCell_ui"):create(view, 1)
	if view:initView(rewardData, kingIsMine) then
		return view
	end
end

function NationalWarKingGiftCell:initView(rewardData, kingIsMine)
	self:setData(rewardData, kingIsMine)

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

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_nameButton, getLang("138453"))

	return true
end

function NationalWarKingGiftCell:setData(rewardData, kingIsMine)
	self.rewardData = rewardData
	self.rewardId = rewardData.reward
	self.kingIsMine = kingIsMine

	self.ui.m_nameLabel:setString(getLang(rewardData.name))
	self.ui.m_desLabel:setString(getLang(rewardData.dec))

	local restNum = atoi(rewardData.max) - atoi(rewardData.give)
	restNum = restNum > 0 and restNum or 0
	self.ui.m_numLabel:setString(getLang("139096", tostring(restNum)))

	--self.ui.m_colorNode:removeAllChildren()
	self.ui.m_iconNode:removeAllChildren()

	local colorpath = "tool_" .. rewardData.colour .. ".png"
	self.ui.m_colorSprite:setSpriteFrame(CCLoadSprite:call("loadResource", colorpath))

	local icon = CCLoadSprite:call("createSprite", rewardData.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
	self.ui.m_iconNode:addChild(icon)
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 94, true)

end

function NationalWarKingGiftCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_touchPoint = ccp(x, y)
		return true
	end
end

function NationalWarKingGiftCell:onTouchEnded(x, y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
		local distance = ccpDistance(self.m_touchPoint, ccp(x, y))
		if distance > 20 then return end
		
		local rewardView = Drequire("game.NationalWar.NationalWarGiftDetailView"):create(self.rewardData)
		PopupViewController:addPopupView(rewardView)
	end
end

function NationalWarKingGiftCell:onNameButtonClick()
	local sendGiftView = Drequire("game.NationalWar.NationalWarSendGiftView"):create(self.rewardData, self.kingIsMine)
	PopupViewController:addPopupView(sendGiftView)
end

return NationalWarKingGiftView