local DragonBattleDataComparisonView = class("DragonBattleDataComparisonView",
	function()
		return PopupBaseView:create()
	end
)

local reqInterval = 60

function DragonBattleDataComparisonView:create( )
	local view = DragonBattleDataComparisonView.new()
	if view.newOBOpen then
		Drequire("game.dragonBattle.DragonBattleDataComparisonView_OB_ui"):create(view, 1)
	else
		Drequire("game.dragonBattle.DragonBattleDataComparisonView_ui"):create(view, 1)
	end
	if view:initView() then return view end
end

function DragonBattleDataComparisonView:ctor()
    self.ctl = require("game.dragonBattle.DragonBattleOBController").getInstance()
    self.newOBOpen = self.ctl:isNewOBOpen()
end

function DragonBattleDataComparisonView:initView( )
	if self:init(true, 0) == false then return false end

	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end
	
	self:initConfig()
	self.scrollSize = self.ui.m_listNode:getContentSize()
	self.scrollView = cc.ScrollView:create()
	self.scrollView:setViewSize(self.scrollSize)
	self.scrollView:setDirection(1)
	self.scrollView:setClippingToBounds(true)
	self.scrollView:setBounceable(true)
	--self.scrollView:setTouchEnabled(false)
	self.ui.m_listNode:removeAllChildren(true)
    self.ui.m_listNode:addChild(self.scrollView)

	self.openTimeS = GlobalData:call("getTimeStamp")
	--self:getTestData()
	self:addComparison()

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	return true
end

function DragonBattleDataComparisonView:initConfig()
	local tempT = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "wa_data"))
	
	self.config = {}
	for k, v in ipairs4ScatteredT(tempT) do
		self.config[#self.config + 1] = v
	end

	local function sort(pre, next)
		if atoi(pre.sort) < atoi(next.sort) then
			return true
		end
		return false
	end
	table.sort(self.config, sort)
	dump(self.config, "self.config")
end

function DragonBattleDataComparisonView:getTestData()
	self.m_data = {
		{
			campType = "0",
			name = "AU",
			abbr = "thx",
			country = "AU",
			kingdom = "520",
			comparison = {
				{
					t = "7301001",
					v = "9999",
				},
				{
					t = "7301002",
					v = "9999",
				},
				{
					t = "7301003",
					v = "0.65",
				},
				{
					t = "7301004",
					v = "0.65",
				},
				{
					t = "7301005",
					v = "50",
				},
				{
					t = "7301006",
					v = "8999999999",
				},
				{
					t = "7301007",
					v = "0.051",
				},
			},
		},
		{
			campType = "1",
			name = "UA",
			abbr = "asap",
			country = "UA",
			kingdom = "1314",
			comparison = {
				{
					t = "7301001",
					v = "6500",
				},
				{
					t = "7301002",
					v = "6500",
				},
				{
					t = "7301003",
					v = "0.35",
				},
				{
					t = "7301004",
					v = "0.35",
				},
				{
					t = "7301005",
					v = "50",
				},
				{
					t = "7301006",
					v = "5999999999",
				},
				{
					t = "7301007",
					v = "0.061",
				},
			},
		},
	}
end

function DragonBattleDataComparisonView:refreshView(params)
	local tbl = dictToLuaTable(params)

	if not tbl.vs then return end 

	self.m_data = tbl.vs

	self.m_vs = {}
	self.comparison = {}

	for _, value in ipairs(self.m_data) do
		self.m_vs[atoi(value.campType) + 1] = value
		self.comparison[atoi(value.campType) + 1] = value.comparison
	end

	if #self.m_vs ~= 2 and #self.comparison ~= 2 then
		dump("error data from server")
		return
	end

	for i = 1, 2 do
		local abbr = self.m_vs[i].abbr or "no data"
		local kingdom = self.m_vs[i].kingdom or "no data"
		local teamName = abbr .. "(#" .. kingdom .. ")"
		if self.ui["m_camp" .. i] then
			self.ui["m_camp" .. i]:setString(teamName)
		end
	end

	CCSafeNotificationCenter:postNotification("dragon.battle.comparison.refresh")
end

function DragonBattleDataComparisonView:addComparison()
	local num = #self.config
	local offsetY = 0
	for i = num, 1, -1 do
		local node = Drequire("game.dragonBattle.DragonBattleDataComparisonCell"):create(i, self)
		node:setPositionY(offsetY)
		self.scrollView:addChild(node)
		offsetY = offsetY + node:getContentSize().height
	end

	self.scrollView:setContentSize(CCSize(self.scrollSize.width, offsetY))        
    self.scrollView:setContentOffset(CCPoint(0, self.scrollSize.height - offsetY))
end

function DragonBattleDataComparisonView:onEnterFrame(dt)
	local now = GlobalData:call("getTimeStamp")
	if (now - self.openTimeS) % reqInterval == 0 then
		self:reqData()
	end
end

function DragonBattleDataComparisonView:reqData()
	require("game.dragonWorldCup.DragonWorldCupManager").reqComparisonData()
end

function DragonBattleDataComparisonView:onEnter( )
	local function update (dt) self:onEnterFrame(dt) end
	self.m_entryId = self:getScheduler():scheduleScriptFunc(update, 1.0, false)

	local function callback1(param) self:refreshView(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "dragon.battle.comparison.data")

	local function callback2() self:reqData() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "db.score.change")

	self:reqData()
end

function DragonBattleDataComparisonView:onExit( )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragon.battle.comparison.data")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "db.score.change")
end

function DragonBattleDataComparisonView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_touchTimeS = GlobalData:call("getTimeStamp")
		self.m_touchPoint = ccp(x, y)
		return true
	end

	return false
end

function DragonBattleDataComparisonView:onTouchEnded(x, y)
	local pass = GlobalData:call("getTimeStamp") - self.m_touchTimeS
	--if pass > 1 then return end

	local dis = ccpDistance(self.m_touchPoint, ccp(x, y))
	if pass < 1 and dis < 10 then
		PopupViewController:call("removePopupView", self)
	end
end

return DragonBattleDataComparisonView