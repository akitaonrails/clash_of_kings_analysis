-- 天空之境选择奖励界面

local TheHeavensChooseRewardView = class("TheHeavensChooseRewardView",
	function()
		return PopupBaseView:create()
	end
)

function TheHeavensChooseRewardView:create(params)
	local view = TheHeavensChooseRewardView.new()
	Drequire("game.TheHeavens.TheHeavensChooseRewardView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function TheHeavensChooseRewardView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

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
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	local titleStr = self.thCtrl:isUIV2NewOpen() and getLang('52691138') or getLang('52027159')
	self.ui.m_lbTitle:setString(titleStr)
	self.m_rewardData = self.thCtrl:getRewardPoolByLv(params.nowLv)
	for k, v in ipairs (self.m_rewardData) do
		v.chooseIdx = params.chooseIdx
	end
	self.ui.m_infoList:removeAllChildren()
	local listSize = self.ui.m_infoList:getContentSize()

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_rewardTableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_rewardTableView:setDelegate(delegate)
	self.m_rewardTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_rewardTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_rewardTableView:setPositionX(10)
	self.ui.m_infoList:addChild(self.m_rewardTableView)

	self.m_rewardTableView:reloadData()

	return true
end

function TheHeavensChooseRewardView:gridAtIndex(tab, idx)
	if (idx >= #self.m_rewardData) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_rewardData[idx + 1]

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(data, idx) end
	else
	 	local node = Drequire("game.TheHeavens.TheHeavensChooseRewardCell"):create(data, idx)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	return cell
end

function TheHeavensChooseRewardView:numberOfCellsInTableView(tab)
	local cellNum = #self.m_rewardData
	return math.floor(cellNum /5 + (cellNum % 5 == 0 and 0 or 1))
end

function TheHeavensChooseRewardView:numberOfGridsInCell(tab)
	return 5
end

function TheHeavensChooseRewardView:gridSizeForTable(tab)
	return 105, 105
end

function TheHeavensChooseRewardView:onEnter( )
	registerScriptObserver(self, self.closeView, "MsgTheHeavensChooseRewardCell")
end

function TheHeavensChooseRewardView:onExit( )
	unregisterScriptObserver(self, "MsgTheHeavensChooseRewardCell")
end

function TheHeavensChooseRewardView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensChooseRewardView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensChooseRewardView:closeView( )
	self:call("closeSelf")
end

-- 获取引导结点
function TheHeavensChooseRewardView:getGuideNode( key )
	if self.thCtrl:isUIV2NewOpen() then return end
	if key == 'LUA_THCR_cell' then
		return nil
	end
end

function TheHeavensChooseRewardView:isShowBuff()
	return false
end

function TheHeavensChooseRewardView:onCloseButtonClick()
	self:call("closeSelf")
end

return TheHeavensChooseRewardView