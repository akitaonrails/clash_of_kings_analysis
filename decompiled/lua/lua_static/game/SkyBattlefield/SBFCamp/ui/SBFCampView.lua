local knightIds = {}
local classOpenVec = {}
local KNIGHT_LIST_VIEW_UP = "knight.list.view.up"
local maxValue = {3,30,300}

local SBFCampView = class("SBFCampView",
	function()
		return PopupBaseView:create() 
	end
)
SBFCampView.__index = SBFCampView

Drequire("game.CommonPopup.Knight.KnightController")

local SBFCampTitleCell = class("SBFCampTitleCell",
	function()
		return cc.Layer:create() 
	end
)
SBFCampTitleCell.__index = SBFCampTitleCell

------------------------- SBFLeaderCell ----------------------
local SBFLeaderCell = class("SBFLeaderCell", function()
    return cc.Layer:create()
end)

local knightView
local showDescFunc
local ItemH = 310
function SBFCampView:create()
	knightView = SBFCampView.new()
	if knightView:initView() then return knightView end
end

function SBFCampView:initView()
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)

		knightIds = {}
		classOpenVec = {}

		self.m_knightId = 0

		local ccbUri = "SBFCampView.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			Dprint("@@ SBFCampView", event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:onCleanup()
 			end
		end
		node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)

		self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width,self.m_infoList:getPositionY()))
		self.oldSize = self.m_infoList:getContentSize()
		self.m_tableView = cc.TableView:create(self.m_infoList:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_infoList:addChild(self.m_tableView)

		self.m_waitInterface = nil
		local data = {}
        self.m_data = {}
        for i = 1, 3, 1 do
            local data = {name = "111"}
            self.m_data[i] = {}
            table.insert(self.m_data[i],data)
        end

		self.m_openNum = 0
		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)
		local function touchHandle( eventType, x, y )
			print("touchHandle", eventType, x, y)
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
   
        self:refreshView()
		return true
	end

	return false
end

function SBFCampView:refreshView()
	self.m_campDetail =  SBFCampCtrl.getInstance().m_campDetail
	local data = self.m_campDetail.arr
	local closeFlag=0
	self.m_data = {}
	for i = 1, 3, 1 do
		self.m_data[i] = {}
	end
	local position = {3,2,1} -- 因为要按照领袖 官员 队员排序 给一个顺序方便排序
	for key, v in pairs(data) do
		local pos = position[tonumber(v.position)+1]
		if table.isNilOrEmpty(self.m_data[pos]) then
			self.m_data[pos] = {}
		end
		table.insert(self.m_data[pos],v)
	end
	maxValue = string.split(self.m_campDetail.maxStr,"_")

	local len = #self.m_data
	for i = 1, #self.m_data do
		classOpenVec[#classOpenVec + 1] = closeFlag
	end
	local angeType = tonumber(self.m_campDetail.angeType) + 1
	local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(angeType))
    if angleInfo == nil then
        return
    end
	if angleInfo.flag then
		self.m_pFlag:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.flag..".png"))
	end
    local spr = CCLoadSprite:call("createSprite", angleInfo.pic..".png")
    local angle = CCLoadSprite:call("createSprite", "angle_camp_"..angeType..".png")
    --angle:setPosition(cc.p(spr:getContentSize().width/2,spr:getContentSize().height/2))
    angle:setTag(111)
    --angle:setScale(idx == self.m_selectIdx and 1 or 0.8)
    self.m_angleNode:addChild(angle)

	self.m_angle:setString(getLang(angleInfo.title))
	self.m_angleName:setString(getLang(angleInfo.name))
	--local campName = self.m_campDetail.campName == "" and getLang("52661034")..self.m_campDetail.campCoding or self.m_campDetail.campName
	local campName = SBFCampCtrl.getInstance():getCampName(self.m_campDetail,self.m_campDetail.angeType)
	
	--campName = self.m_campDetail.campName.."#"..self.m_campDetail.campCoding
	
	self.m_campName:setString(campName)
	self.m_campLab:setString(getLang("52661080",self.m_campDetail.area))
	self.m_tableView:reloadData()
	self.m_campCurrency:setString(self.m_campDetail.campCurrency)
	self.m_changeBtn:setVisible(self:checkBtnShow())
	self.m_recordBtn:setVisible(SBFCampCtrl.getInstance().m_subFSM ~= SkyStageType.SKY_ELECT)
end

function SBFCampView:checkBtnShow()
	-- 选举之后才可修改名字
	if SBFCampCtrl.getInstance().m_subFSM <= SkyStageType.SKY_ELECT then
		return false
	end
	if #self.m_data <= 0 then
		return false
	end
	-- 只有领袖可以修改名字
	local isLeader = false
	if table.isNilOrEmpty(self.m_data[1]) then
		return false
	end
	local selfUid = GlobalData:call("getPlayerInfo"):getProperty("uid") 
	for key, v in pairs(self.m_data[1]) do
		if v.uid == selfUid then
			isLeader = true
			break
		end
	end

	return isLeader
end

function SBFCampView:onRecordClick()
	local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampCurRecord"):create()
    PopupViewController:addPopupView(view)
	
end

function SBFCampView:onEnter()

	Dprint("@@ SBFCampView:onEnter")
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.refreshView, "skyFightHandler.campChangeName")
	local function callback1(pObj) self:updateInfoOnTouch(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, KNIGHT_LIST_VIEW_UP)
	self.m_titleTxt:setString(getLang("52661079"))
	self:setTitleName(getLang("52661079"))
	self.m_tableView:setTouchEnabled(false)
	self.m_tableView:setTouchEnabled(true)

end

function SBFCampView:onExit()
	Dprint("@@ SBFCampView:onExit")
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	unregisterScriptObserver(self, "skyFightHandler.campChangeName")
	CCSafeNotificationCenter:unregisterScriptObserver(self, KNIGHT_LIST_VIEW_UP)
	UIComponent:call("showEquipOrBagBtn", 0)
	self:unscheduleUpdate()

	local key = KnightController.getInstance().m_Knight_Click_NotifyKey
    CCSafeNotificationCenter:unregisterScriptObserver(self, key)

    key = KnightController.getInstance().m_Knight_VisibleChange_NotifyKey
    CCSafeNotificationCenter:unregisterScriptObserver(self, key)

    KnightController.getInstance():saveData()

end

function SBFCampView:onCleanup()
	--self = nil
end

function SBFCampView:updateInfoOnTouch(pObj)
	local miny = self.m_tableView:minContainerOffset().y
	local pos = self.m_tableView:getContentOffset()
	self.m_tableView:reloadData()

	local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.m_tableView:setContentOffset(pos)
end

function SBFCampView:onTouchBegan(x, y)
	-- local visible = self.m_curKTouchNode:isVisible()
	-- local touch = isTouchInside(self.m_curKTouchNode, x, y)
	-- if (visible and touch) then
	-- 	return true
	-- end

	return false
end

function SBFCampView:onTouchEnded(x, y)

end

function SBFCampView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end
	if (classOpenVec[idx + 1] ~= 0) then
		local t = self.m_data[idx + 1]
		local num = math.ceil(#t/3)
		return 640, num * ItemH + 60	
	else
		return 640, 60
	end
end

function SBFCampView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end

	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(self.m_data[idx + 1], classOpenVec[idx + 1], idx + 1) end
	else
		cell = cc.TableViewCell:create()
		local node = SBFCampTitleCell:create(self.m_data[idx + 1], classOpenVec[idx + 1], idx + 1, self.m_infoList)
		node:setTag(666)
		cell:addChild(node)
	end

	return cell
end

function SBFCampView:numberOfCellsInTableView(table)
	return #self.m_data or 0
end

function SBFCampView:onChangeNameClick()
	
	local ToolNumSelectView = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFChangeCampName")-- Drequire("game.SkyBattlefield.SBFCamp.ui.SBFChangeCampName")
    local view = ToolNumSelectView:create()
    PopupViewController:addPopupView(view)
	SBFCampCtrl.getInstance():reqCampName()
end

function SBFCampView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661405"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end

------------------------SBFCampTitleCell-----------------------------

function SBFCampTitleCell:create(itemId, _type, idx, touchNode)
	local node = SBFCampTitleCell.new()
	if (node:initNode(itemId, _type, idx, touchNode)) then
		return node
	end
end

function SBFCampTitleCell:initNode(itemId, _type, idx, touchNode)
	local ccbUri = "SBFCampTitleCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	
	self.m_touchNode = touchNode
	self:setData(itemId, _type, idx)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	return true
end

function SBFCampTitleCell:setData(data, _type, idx)
	self.m_type = _type
	self.m_idx = idx
	self.m_data = data
	self.m_listNode:removeAllChildren()
	local result = {}
	local curY = 0
    local height = 60
	if (self.m_type == 0) then 
		self.m_jiantouSpr:setRotation(0)
	else
		height = math.ceil(#data / 3) * ItemH + 60
		self.m_jiantouSpr:setRotation(90)
		if (CCCommonUtilsForLua:call("isFlip")) then
			self.m_jiantouSpr:setRotation(-90)
		end
		local _data = {}
		for i = 1, 3, 1 do
			_data[i] = {}
		end
		local selfUid = GlobalData:call("getPlayerInfo"):getProperty("uid") 
		for key, v in pairs(data) do
			if v.uid == selfUid then
				table.insert(_data[1],v)
			elseif v.isOnline == "1" then
				table.insert(_data[2],v)
		    else
				table.insert(_data[3],v)
			end
		end
		
		for key, v in pairs(_data) do
			table.sort(v,function(a,b)
				return tonumber(a.power) > tonumber(b.power)	
			end)
			for key, value in pairs(v) do
				table.insert(result,value)
			end
		end
		-- 战力排序
		
		-- 在线排序
		-- table.sort(data,function(a,b)
		-- 	return tonumber(a.isOnline) > tonumber(b.isOnline) 			
		-- end)
		local index = 0
		for i = 1, #result do
			local cell = SBFLeaderCell:create(result[i])
			if cell then
				cell:setScale(1.3)
				cell:refreshCell(result[i],i)
				cell:setTag(i)
                local x = 30 + (index % 3) * 200
				self.m_listNode:addChild(cell)		
                if index ~= 0 and  index % 3 == 0 then
                    curY = curY - ItemH
                end	
				cell:setPosition(x, curY - ItemH)
				index = index + 1
			end
		end
        --height = height + (#data / 3 + 1) * 190
	end

	self.m_mainNode:setPositionY(height)
	
	local official = {"tiankongzhanchang43","tiankongzhanchang44","Activity_MoreMen"}
	local scale = {0.5,0.5,1}

	local onLineCount = 0
	for key, v in pairs(data) do
		if v.isOnline == "1" then
			onLineCount = onLineCount + 1
		end
	end
	local names = {"52661081","110026","115266"}
	local showHelp = {true,true,false}
	--local pos = tonumber(data[1].position+1)
	self.m_official:setSpriteFrame(CCLoadSprite:call("loadResource", official[idx]..".png"))
	self.m_official:setScale(scale[idx])
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	if SkyBattlefieldController:isSkyBattlefield() then
		self.m_countLabel:setString(onLineCount.."/"..#data)
	else
		self.m_countLabel:setString(#data)
	end
	self.m_titleLabel:setString(getLang(names[idx]))
	self.m_helpBtn:setVisible(showHelp[idx])
	
	
end

function SBFCampTitleCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if (not isTouchInside(self.m_touchNode, x, y)) then
		return false
	end

	if (isTouchInside(self.m_myTouchNode, x, y)) then
		return true
	else
		local cellVec = self.m_listNode:getChildren()
		if (#cellVec > 0) then
			for i = 1, #cellVec do
				local cell = cellVec[i]
				if (cell and cell:isTouchInNode(x, y, self.m_touchPoint)) then
					cell:onTouchBegan(x, y)
					return true
				end
			end
		end
	end

	return false
end

function SBFCampTitleCell:onTouchMoved(x, y)
	local cellVec = self.m_listNode:getChildren()
	if (#cellVec > 0) then
		for i = 1, #cellVec do
			local cell = cellVec[i]
			if cell then
				--cell:onTouchMoved(x, y)
			end
		end
	end
end

function SBFCampTitleCell:onTouchEnded(x, y)
	--showDescFunc(false)

	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 20) then return end

	local cellVec = self.m_listNode:getChildren()
	if (#cellVec) then
		for i = 1, #cellVec do
			local cell = cellVec[i]
			if (cell and cell:isTouchInNode(x, y)) then
				cell:onTouchEnded(x, y)
				return
			end
		end
	end

	if (self.m_type == 0) then
		self.m_type = 1
		classOpenVec[self.m_idx] = self.m_type
		self:onClickOpen(90)
		CCSafeNotificationCenter:postNotification(KNIGHT_LIST_VIEW_UP)
	else
		self.m_type = 0
		classOpenVec[self.m_idx] = self.m_type
		self:onClickOpen(0)
		CCSafeNotificationCenter:postNotification(KNIGHT_LIST_VIEW_UP)
	end
end

function SBFCampTitleCell:onClickOpen(ration)
	if (CCCommonUtilsForLua:call("isFlip")) then
		ration = ration * (-1)
	end
	local rotateto = cc.RotateTo:create(0.2, ration)
	self.m_jiantouSpr:runAction(rotateto)
end

function SBFCampTitleCell:onHelpClick(pSender, event)

	local names = {"52661195","52661196",""}
	local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang(names[self.m_idx]),{textColor=cc.c3b(184,172,132)})
    PopupViewController:addPopupView(view)
end

function SBFLeaderCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"SBFLeaderElectionCell.ccbi",0,nil,true,{
        'onVoteClick'
    })
    self.m_ctrl = SBFCampCtrl.getInstance()
   -- self.ui.m_dispatchBtn:setSwallowsTouches(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_vote, getLang("52661062"))
    self.ui.m_vote:setVisible(false)
    self.ui.m_tips:setVisible(false)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			return self:onTouchMoved(x, y)  
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	
end

function SBFLeaderCell:refreshCell(data , idx)
    self.m_data = data
    local info = data.uinfo
    self.m_info = info
    self.ui.m_name:setString(info.name)
    self.ui.m_power:setString(CC_CMDITOA(data.power))
   
    self.ui.m_headIcon:removeAllChildren()
    local path = info.pic .. "_middle.png"
    local head = CCLoadSprite:createSprite(path, CCLoadSpriteType_HEAD_ICON_MIDDLE)
    head:setScale(0.8)
    self.ui.m_headIcon:addChild(head) 
    if data.isOnline == "0" then
		self.ui.m_onLine:setString(getLang("115243"))
		self.ui.m_onLine:setColor(cc.c3b(191,191,191))
	else
		self.ui.m_onLine:setString(getLang("115242"))
		self.ui.m_onLine:setColor(cc.c3b(66,192,60))
	end
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	if not SkyBattlefieldController:isSkyBattlefield() then
		self.ui.m_onLine:setVisible(false)
    end
end
function SBFLeaderCell:isTouchInNode(x, y, touchPoint)
	if touchPoint then 
		self.m_touchPoint = touchPoint 
	end
	-- if (isTouchInside(self.m_bgNode, x, y)) then
	-- 	return true
	
end

function SBFLeaderCell:onTouchBegan(x, y)
	self.m_touchPos = ccp(x, y)
	local touch = isTouchInside(self.ui.m_clickNode2, x, y)
	if ( touch) then
		self.m_isMove = false
	 	return true
	end

	return false
end

function SBFLeaderCell:onTouchMoved( x,y )
	if isTouchInside(self.ui.m_clickNode2, x, y) then
		local dis = math.abs(self.m_touchPos.y - y)
		if dis > 10 then
    		self.m_isMove = true
    	end
    end
end

function SBFLeaderCell:onTouchEnded(x, y)
	if self.m_isMove == false and isTouchInside(self.ui.m_clickNode2, x, y) then
		--ThreeDTouchController:call("getInstance"):call("sendGetUserInfoCommand", self.m_data.uid)
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("GeneralsPopupView"), "name")
		dict:setObject(CCString:create(self.m_data.uid), "uid")
		LuaController:call("openPopViewInLua", dict)
	end
end
return SBFCampView