
-- 世界杯S4 龙鳞币明细view
local S4QuizBetItemDetailView = class("S4QuizBetItemDetailView",
	function()
		return PopupBaseView:create()
	end
)

function S4QuizBetItemDetailView:create(params)
	local view = S4QuizBetItemDetailView.new()
	Drequire("game.dragonWorldCup.S4.QuizBet.S4QuizBetItemDetailView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function S4QuizBetItemDetailView:initView(params)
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

	local sf = utils.getSafeSpriteFrame("item36007954.png")
	self.ui.m_sprCoin:setSpriteFrame(sf)

	utils.requestServer('worldcup.betHistory', 
    nil, nil, function ( tbl )
			-- dump(tbl, "worldcup.betHistory", 10)
			local this = self
            this:refreshView(tbl)
	end )

	return true
end

function S4QuizBetItemDetailView:refreshView(tbl)
    if tbl.history then
		local sourceData = tbl.history
		table.sort( sourceData, function (a, b)
			if atoi(a.type) == (b.type) then
				return tonumber(a.time) > tonumber(b.time)
			else
				return atoi(a.type) > atoi(b.type)
			end
		end )
		self.ui:setTableViewDataSource("m_listTableView", sourceData)
	end
end

function S4QuizBetItemDetailView:onEnter( )
	
end

function S4QuizBetItemDetailView:onExit( )
	
end

function S4QuizBetItemDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function S4QuizBetItemDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function S4QuizBetItemDetailView:onCloseButtonClick()
	self:call("closeSelf")
end

return S4QuizBetItemDetailView