local NationalWarKingListView = class("NationalWarKingListView",
	function()
		return PopupBaseView:create()
	end
)

local NationalWarKingListCell = class("NationalWarKingListCell",
	function()
		return cc.Layer:create()
	end
)

function NationalWarKingListView:create(dialogId, kingData)
	local view = NationalWarKingListView.new()
	Drequire("game.NationalWar.NationalWarKingListView_ui"):create(view, 0)
	if view:initView(dialogId, kingData) then
		return view
	end
end    

function NationalWarKingListView:initView(dialogId, kingData)
	if self:init(true, 0) == false then
		return false
	end

	self:setHDPanelFlag(true)
	self.dialogId = dialogId

	self.ui.m_listNode:removeAllChildren()
	self.kingData = kingData
	self:setKingInfo()

	self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()
	if self.ipadLike then
		self.ui.m_topNode:setScale(2.4)
		self.ui.m_bellowNode:setScale(2.4)
	end

	self.nwCtl = require("game.NationalWar.NationalWarController")
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	
	self.ui.m_nameLabel:setString(getLang("9200831"))
	
	self.nwCtl:requestKingListData()
	self.m_data = {}

	self.ui.m_lblPlayerName:setString(getLang("170009"))
	self.ui.m_lblOccupyTime:setString(getLang("138338"))
	self.ui.m_lblAccedeTime:setString(getLang("138369"))

	self.ui.m_listNode:removeAllChildren()
	local listSize = self.ui.m_listNode:getContentSize()
	self.m_tableView = cc.TableView:create(listSize)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)

	self:addLoadingAni()

	return true
end

function NationalWarKingListView:setKingInfo()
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
	else
		local icon = CCLoadSprite:call("createSprite", "despot_empty.png", CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 95, true)
		self.ui.m_headNode:addChild(icon)
		self.ui.m_lblKingDes:setString(getLang("140257"))
	end
	self.ui.m_lblKingInfo:setString(self.kingData.name)
	self:addHeadParticle()
end

function NationalWarKingListView:addHeadParticle()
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

function NationalWarKingListView:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))

	local cSize = self.ui.m_listNode:getContentSize()
	self.m_loadingIcon:setPosition(ccp(cSize.width / 2, cSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self.ui.m_listNode:addChild(self.m_loadingIcon, 1000000)
end

function NationalWarKingListView:removeLoadingAni()
	if (self.m_loadingIcon) then
		self.ui.m_listNode:removeChild(self.m_loadingIcon)
		self.m_loadingIcon = nil
	end
end

function NationalWarKingListView:refreshView(param)
	if param then
		self:removeLoadingAni()
		
		local tbl = dictToLuaTable(param)
		dump(tbl, "NationalWarKingListView refreshView")
		if tbl.kinglist then
			self.m_data = tbl.kinglist
			self.m_tableView:reloadData()
		end	
	end
end

function NationalWarKingListView:onEnter()
	self:setTitleName(getLang(self.dialogId))

	local function callback1(param) self:refreshView(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "NationalWarKingListMsg")
end

function NationalWarKingListView:onExit()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "NationalWarKingListMsg")
end

function NationalWarKingListView:cellSizeForTable(tabView, idx)
	return 640, 45
end

function NationalWarKingListView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.m_data) then return end

	local rewardId = self.m_data[idx + 1].rewardId
	local cell = tabView:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		node:setData(self.m_data[idx + 1])
	else
		cell = cc.TableViewCell:create()
		local node = NationalWarKingListCell:create(self.m_data[idx + 1])
		node:setTag(666)
		cell:addChild(node)
	end
	
	return cell
end

function NationalWarKingListView:numberOfCellsInTableView(tabView)
	return #self.m_data 
end

------------------------------NationalWarKingListView------------------------------

function NationalWarKingListCell:create(listData)
	local view = NationalWarKingListCell.new(listData)
	Drequire("game.NationalWar.NationalWarKingListCell_ui"):create(view, 1)
	if view:initView(listData) then
		return view
	end
end

function NationalWarKingListCell:initView(listData)
	self:setData(listData)

	return true
end

function NationalWarKingListCell:setData(listData)
	self.listData = listData

	local nameStr = ""
	if listData.serverId and listData.serverId ~= "" then
		nameStr = nameStr .. "#" .. listData.serverId
	end

	if listData.allianceAbbr and listData.allianceAbbr ~= "" then
		nameStr = nameStr .. "(" .. listData.allianceAbbr .. ")"
	end

	nameStr = nameStr .. listData.name

	self.ui.m_serverName:setString(nameStr)
	if listData.occupyTime then
		self.ui.m_serverTime:setString(format_time(tonumber(listData.occupyTime) / 1000))
	end

	if listData.accedeTime then
		self.ui.m_lblAccedeTime:setString(CCCommonUtilsForLua:call("timeStampToYMD", tonumber(listData.accedeTime) / 1000))
	end
end

return NationalWarKingListView