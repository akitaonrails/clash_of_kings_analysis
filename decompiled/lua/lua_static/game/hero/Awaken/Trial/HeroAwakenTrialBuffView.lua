-- 英雄觉醒试炼buff展示

local HeroAwakenTrialBuffView = class("HeroAwakenTrialBuffView",
	function()
		return PopupBaseView:create()
	end
)

function HeroAwakenTrialBuffView:create(params)
	local view = HeroAwakenTrialBuffView.new()
	Drequire("game.hero.Awaken.Trial.HeroAwakenTrialBuffView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function HeroAwakenTrialBuffView:initView(params)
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
	self.hatCtrl = require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance()
	
	self.trialChallengeBuffConfig = self.hatCtrl:getTrialChallengeBuffConfig()
	self.originMonsterType = params.monsterType
	self.difficulty = params.difficulty
	self:addBuffContent(params.monsterType)

	return true
end

function HeroAwakenTrialBuffView:addBuffContent(monsterType)
	if self.monsterType ~= monsterType then
		self.monsterType = monsterType
		self.armyList = self.hatCtrl:getTrialArmyTypeConfig()
		local armyList = {}
		for k, v in ipairs(self.armyList or {}) do
			local tmp = clone(v)
			tmp.canTouch = true
			tmp.canChoose = true
			tmp.isChoose = self.monsterType == k and 1 or 0
			tmp.showBuff = true
			table.insert(armyList, tmp)
		end
		self.ui:setTableViewDataSource("m_listTableView", armyList)

		local data = self.trialChallengeBuffConfig[tostring(monsterType)]
		self.ui.m_infoList:removeAllChildren()
		if data then
			table.sort(data, function (a, b)
				return atoi(a.difficulty) < atoi(b.difficulty)
			end)
			local scrollView = cc.ScrollView:create()
			local viewSize = self.ui.m_infoList:getContentSize()
			viewSize = CCSize(viewSize.width, viewSize.height)
			scrollView:setViewSize(viewSize)
			scrollView:setPosition(CCPoint(0,0))
			scrollView:setScale(1.0)
			scrollView:ignoreAnchorPointForPosition(true)
			scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
			scrollView:setClippingToBounds(true)
			scrollView:setBounceable(true)
			self.ui.m_infoList:addChild(scrollView)
	
			local height = 0
			local greenHeight = 0
			for k=#data, 1, -1 do
				local v = data[k]
				v.showGreen = self.originMonsterType == self.monsterType and self.difficulty == k
				local cell = Drequire("game.hero.Awaken.Trial.HeroAwakenTrialBuffCell"):create()
				cell:refreshCell(v, k)
				height = height + cell:getCellHeight()
				if v.showGreen then
					greenHeight = height
				end
				cell:setPositionY(height)
				scrollView:addChild(cell)
			end
		
			scrollView:setContentSize(CCSize(viewSize.width, height))
			if greenHeight > 0 then
				scrollView:setContentOffset(cc.p(0, viewSize.height - greenHeight))
			else
				scrollView:setContentOffset(cc.p(0, viewSize.height - height))
			end
			
		end
	end
end

function HeroAwakenTrialBuffView:updateSelectView( dict )
	local tbl = dictToLuaTable(dict)
	local idx = atoi(tbl.idx)
	if tbl.type == "monster" then
		local monsterType = self.armyList[idx].index
		self:addBuffContent(monsterType)
	end
end

function HeroAwakenTrialBuffView:onEnter( )
	registerScriptObserver(self, self.updateSelectView, "MsgHeroAwakenTrialBuffSelected")
end

function HeroAwakenTrialBuffView:onExit( )
	unregisterScriptObserver(self, "MsgHeroAwakenTrialBuffSelected")
end

function HeroAwakenTrialBuffView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function HeroAwakenTrialBuffView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function HeroAwakenTrialBuffView:onCloseButtonClick()
	self:call("closeSelf")
end

return HeroAwakenTrialBuffView