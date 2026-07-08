-- 建筑重装界面
local LordsTerritoryBuildUpView = class("LordsTerritoryBuildUpView",
	function()
        return PopupBaseView:create()
    end
)
LordsTerritoryBuildUpView.__index = LordsTerritoryBuildUpView

local LordsTerritoryBuildUpCell = class("LordsTerritoryBuildUpCell",
	function() 
		return cc.Layer:create() 
	end
)
LordsTerritoryBuildUpCell.__index = LordsTerritoryBuildUpCell

function LordsTerritoryBuildUpView:create()
    local view = LordsTerritoryBuildUpView.new()
    Drequire("game.alliance.LordsTerritory.LordsTerritoryBuildUpView_ui"):create(view, 0)
    if view:initView() then
        return view
    else
    	return nil
    end
end

function LordsTerritoryBuildUpView:initView()
	CCLoadSprite:call("doResourceByCommonIndex", 10, true)
	CCLoadSprite:call("loadDynamicResourceByName", "LordsTerritory_face")
	self.ltCtrl = require("game.alliance.LordsTerritory.LordsTerritoryController").getInstance()
	self:sendCmdGetData()
    return true
end

function LordsTerritoryBuildUpView:onTouchBegan(x, y)
	
end

function LordsTerritoryBuildUpView:onTouchMoved(x, y)

end

function LordsTerritoryBuildUpView:onTouchEnded(x, y)

end

function LordsTerritoryBuildUpView:createTableView()
	self.ui.m_listNode:removeAllChildren()
	local listSize = self.ui.m_listNode:getContentSize()
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_listNode:addChild(self.m_tableView)
end

function LordsTerritoryBuildUpView:reloadData(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "LordsTerritoryBuildUpView.reloadData", 10)
	self:createTableView()
	self.ltCtrl:setBuildInfo(tbl.infos)
	self.m_data = self.ltCtrl.m_buildInfo
	if self.m_tableView ~= nil then
		self.m_tableView:setTouchEnabled(true)
		self.m_tableView:reloadData()
	end
end

function LordsTerritoryBuildUpView:onEnter()
	UIComponent:call("showPopupView", 1)
	local function callback1(params) self:reloadData(params) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MsgLordsTerritoryBuildingInfoCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgLordsTerritoryRefreshBuildView")
end

function LordsTerritoryBuildUpView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgLordsTerritoryBuildingInfoCommand")
	unregisterScriptObserver(self, "MsgLordsTerritoryRefreshBuildView")
end

function LordsTerritoryBuildUpView:sendCmdGetData() 
	self.ltCtrl:requestBuildingInfo()
end

function LordsTerritoryBuildUpView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function LordsTerritoryBuildUpView:onTipBtnClick()
    -- LuaController:call("showFAQ","45300")
end

function LordsTerritoryBuildUpView:gridAtIndex(tab, idx)
	if (idx >= #self.m_data) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_data[idx + 1]

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(idx, data) end
	else
	 	local node = LordsTerritoryBuildUpCell:create(idx, data)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		node.newParentNode = self.ui.m_listNode
		cell:addChild(node)
	end

	return cell
end

function LordsTerritoryBuildUpView:numberOfCellsInTableView(tab)
	local cellNum = #self.m_data
	return math.floor(cellNum /2 + (cellNum % 2 == 0 and 0 or 1))
end

function LordsTerritoryBuildUpView:numberOfGridsInCell(tab)
	return 2
end

function LordsTerritoryBuildUpView:gridSizeForTable(tab)
	return 320, 360
end

--LordsTerritoryBuildUpCell 
function LordsTerritoryBuildUpCell:create(idx, data)
	local node = LordsTerritoryBuildUpCell.new()
	if node:initNode(idx, data) then
		return node
	end
end

function LordsTerritoryBuildUpCell:initNode(idx, data)
	local ccbUri = "LordsTerritoryBuildUpCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self.ltCtrl = require("game.alliance.LordsTerritory.LordsTerritoryController").getInstance()
	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(idx, data)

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

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	return true
end

function LordsTerritoryBuildUpCell:setData(idx, data)
	-- dump(data, "LordsTerritoryBuildUpCell:setData", 10)
	self.index = idx
	self.m_cellData = data
	self.m_endTime = 0
	self.m_isUp = false
	self.m_normalNode:setVisible(true)
	self.m_lockNode:setVisible(false)
	self.m_lblDes:setString(getLang(data.des))
	CCCommonUtilsForLua:call("setSpriteGray", self.m_titleSpr2, true)
	local sfbg = CCLoadSprite:call("getSF", data.bg_pic .. ".png")
	if sfbg then
		self.m_sprBg:setSpriteFrame(sfbg)
		self.m_sprBg:setPreferredSize(cc.size(277, 339))
	end

	local sficon = CCLoadSprite:call("getSF", data.icon .. ".png")
	if sficon then
		self.m_sprIcon:setSpriteFrame(sficon)
	end
		
	local now = WorldController:call("getInstance"):call("getTime")
	if data.completeTime and tonumber(data.completeTime) > now and data.isUpgrading == "1" then
		self.m_isUp = true
		self.m_endTime = tonumber(data.completeTime)
		self:update(0)
	end
	self.m_nodeNoUp:setVisible(not self.m_isUp)
	self.m_nodeUp:setVisible(self.m_isUp)

	local titleString = string.format("%sLv%s", getLang(data.name), data.level)
	self.m_lblTitle1:setString(titleString)
	self.m_lblTitle2:setString(titleString)

	local nowEffectNum = self.ltCtrl:getEffectNumByLevel(data.lvpropadd, tonumber(data.level))
    local nextEffectNum = self.ltCtrl:getEffectNumByLevel(data.lvpropadd, tonumber(data.next_level))
	
	local nowSkillStr = "<s 18><c b8ac84ff>" .. getLang("624544") .. getLang(data.des_text) .. "<c 00ff00ff>" .. nowEffectNum
	if data.show == "0" then
		nowSkillStr = nowSkillStr .. "%"
	end
	local nextSkillStr = "<s 18><c b8ac84ff>" .. getLang("624543")
	if data.next_level ~= "-1" then -- 未达到最高等级
		nextSkillStr = "<s 18><c b8ac84ff>" .. getLang("624545") .. getLang(data.des_text) .. "<c 00ff00ff>" .. nextEffectNum
		if data.show == "0" then
			nextSkillStr = nextSkillStr .. "%"
		end
	end
	self:setSkillTxt(nowSkillStr, self.m_lblNowSkill)
	self:setSkillTxt(nextSkillStr, self.m_lblNextSkill)
end

function LordsTerritoryBuildUpCell:setSkillTxt(str, lbl)
    local text = IFHyperlinkText:call("create",str,cc.size(220,0),false,false)
	text:setAnchorPoint(cc.p(0, 1))
	text:setPosition(lbl:getPosition())
	self.m_nodeNoUp:addChild(text)
end
	
function LordsTerritoryBuildUpCell:getParentNode()
	if self.newParentNode then 
		return self.newParentNode
	end
	return nil
end

function LordsTerritoryBuildUpCell:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function LordsTerritoryBuildUpCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function LordsTerritoryBuildUpCell:update(dt)
	if self.m_endTime and self.m_endTime >0 then
		local now = WorldController:call("getInstance"):call("getTime")
		local leftTime = self.m_endTime - now 
		if leftTime <= -2000 then
			CCSafeNotificationCenter:postNotification("MsgLordsTerritoryRefreshBuildView")
			DataController.LuaEffectController:pullEffectSystems()
		else
			leftTime = math.max(0, leftTime)
			self.m_speedText:setString(CC_SECTOA(leftTime/1000))
		end
	end
end

function LordsTerritoryBuildUpCell:onTouchBegan(x, y)
	local node = self:getParentNode()
	if (not node) then return false end

	if (isTouchInside(node, x, y) and isTouchInside(self.m_sprBg, x, y)) then
		self.m_touchPoint = ccp(x, y)
		self:setScale(0.95)
		return true
	end
	return false
end

function LordsTerritoryBuildUpCell:onTouchEnded(x, y)
	local node = self:getParentNode()
	if (not node) then return end
	self:setScale(1.0)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if (not isTouchInside(node, x, y)) then return end
	if (isTouchInside(self.m_sprBg, x, y)) then
		if self.m_isUp == false and self.m_cellData.next_level ~= "-1" then
			local view = Drequire("game.alliance.LordsTerritory.LordsTerritoryBuildUpDetailView"):create(self.m_cellData)
			PopupViewController:call("addPopupView", view)
		else 
			local view = Drequire("game.alliance.LordsTerritory.LordsTerritoryBuildUpSpeedView"):create(self.m_cellData)
			PopupViewController:call("addPopupView", view)
		end
	end
end

function LordsTerritoryBuildUpCell:onClickUpBtn()
	
end

return LordsTerritoryBuildUpView