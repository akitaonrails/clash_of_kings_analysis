
local RechareLegendProView = class("RechareLegendProView", function (  )
	return cc.Node:create()
end)

local RechargeLegendProNode = class("RechargeLegendProNode", function (  )
	return cc.Node:create()
end)

function RechareLegendProView:ctor( data,viewType )
	self.data = data
	self.viewType = viewType
end

function RechareLegendProView.create( data, viewType )
	local ret = RechareLegendProView.new(data,viewType)
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function RechareLegendProView:initSelf(  )
	if nil == self.data then
		return false
	end

	if #self.data == 0 then
		return false
	end

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressProView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("node == nil !!!!!")
        return false
    end
    self:addChild(node)


	-- 基本信息描述滑动
    local scrollView = cc.ScrollView:create()
    local viewSize = self.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_listNode:addChild(scrollView)
    self.scrollView = scrollView
    local function scrollViewDidScroll( view )
        return self:scrollViewDidScroll(view)
    end
    scrollView:setDelegate()
    scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)

    self.m_mountNode:removeFromParent()
    self.scrollView:addChild(self.m_mountNode)
    self.m_mountNode:setPositionX(5)

    self:refreshPro()
	return true
end

function RechareLegendProView:scrollViewDidScroll( view )
	MyPrint("scrollViewDidScroll")
    local dx = self.scrollView:getContentOffset().x
    MyPrint(dx, "dx")
    if (dx > 0) then
        self.scrollView:setContentOffset(cc.p(0, 0))
    end
end

function RechareLegendProView:refreshPro(  )
	self.m_mountNode:removeAllChildren()
	local mark = 0
	for i=1,#self.data do
		local tdata = self.data[i]
		-- dump(tdata,"tdata+++")
		local node = RechargeLegendProNode.new(tdata, self.viewType)
		node:setPositionX((i - 1) * 166)
		self.m_mountNode:addChild(node)
		if mark == 0 and node:shouldBeShow() then
			if i >= #self.data - 2 and #self.data > 2 then
				mark = #self.data - 2
			else
				mark = i
			end
		end
	end

	if mark == 0 then
		mark = 1
	end

	local totalW = #self.data * 166
	totalW = totalW + self.m_mountNode:getPositionX() + 100

	self.scrollView:setContentSize(cc.size(totalW, self.m_listNode:getContentSize().height))
	self.scrollView:setContentOffset(cc.p(-166 * (mark - 1), 0))
end


-----------------------------------------------------------------------------------------------
function RechargeLegendProNode:ctor( data, viewType)
	self.data = data
	self.viewType = viewType

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressProNode"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("node == nil !!!!!")
        return false
    end
    self:addChild(node)

    self:refreshView()

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	self.touchLayer = cc.Layer:create()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    self:addChild(self.touchLayer)
end

function RechargeLegendProNode:getType(  )
	return tonumber(self.data.type)
end

function RechargeLegendProNode:onEnter(  )
	local function onGetRwdDataBack( ref )
		if self.isRequesting ~= true then
			return
		end
		if nil == ref then
			return
		end
		local reward = ref:getCString()
		if reward ~= self.data.reward then
			return
		end
		self.isRequesting = false
		self:showRwdGetView()
	end
	
	local handler1 = self:registerHandler(onGetRwdDataBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function RechargeLegendProNode:onExit()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MSG_GET_REWARD_DETAIL_BACK")
end

function RechargeLegendProNode:addParticle( )
	-- 显示可领取特效
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		self.m_boxParNode:addChild(particle)
	end
	local particle2 = ParticleController:call("createParticle", "Feedback_1")
	particle2:setContentSize(cc.size(1000, 1000))
	particle2:setPositionType(1)
	self.m_boxParNode2:addChild(particle2)
end

local GRAY="0"
local OPEN="1"
local PURPLE="2"
function RechargeLegendProNode:refreshView()
	local data = self.data --data.state: 0,灰色；1,打开；2,紫色
	local now = nil
	if self.viewType == Recharge_Legend_Total_Recharge then 
		now = RechargeLegendController:getTotalRecharge()
	elseif self.viewType == Recharge_Legend_Total_People then
		now = RechargeLegendController:getTotalPeople()
	end
	if not now then
		dump("error: now is nil+++") 
		return 
	end
	now = tonumber(now)
	local bottom = tonumber(data.bottom)
	local top = tonumber(data.target)

	self.m_topLabel:setString(CC_ITOA_K(top))
	if bottom == 0 then
		self.m_bottomLabel:setString("0")
	end

	local overBottom = now - bottom
	overBottom = math.max(0, overBottom)
	local pro = overBottom / (top - bottom)
	pro = math.min(1, pro)
	pro = math.max(0, pro)
	MyPrint("pro ", pro)
	self.m_bar:setScaleX(pro)
	self.m_parNode:setPositionY(self.m_bar:getPositionY())
	self.m_parNode:setPositionX(self.m_bar:getPositionX() + self.m_bar:getContentSize().width * pro)
	self.m_parNode:removeAllChildren()
	if pro >= 1 or now < bottom then
		self.m_parNode:setVisible(false)
	else
		self.m_parNode:setVisible(true)
		local beginColor = cc.c4b(0, 0, 0, 0)
		local endColor = cc.c4b(0, 0, 0, 0)
		for i = 1, 3 do
			local path = string.format("Loading_%d", i)
			local particle = ParticleController:call("createParticle", path)
			if (i == 1) then
				beginColor = cc.c4b(255 / 255, 200 / 255, 100 / 255, 100 / 255)
			elseif (i == 2) then
				beginColor = cc.c4b(255 / 255, 200 / 255, 0 / 255, 100 / 255)
			else
				beginColor = cc.c4b(255 / 255, 255 / 255, 255 / 255, 100 / 255)
			end

			particle:setStartColor(beginColor)
			particle:setEndColor(endColor)
			particle:setContentSize(cc.size(1000, 1000))
			self.m_parNode:addChild(particle)
		end
	end
	
	self.m_boxParNode:removeAllChildren()
	self.m_boxParNode2:removeAllChildren()
	self.m_boxParNode2:setScale(0.8)
	self.m_box:setScale(0.8)
	self.m_box:setDisplayFrame(CCLoadSprite:call("loadResource", "ActivityBox_1.png")) --关闭状态
	if data.state == GRAY then
		CCCommonUtilsForLua:call("setSpriteGray", self.m_box, true)
	elseif data.state == OPEN then
		self.m_box:setDisplayFrame(CCLoadSprite:call("loadResource", "ActivityBox_3.png"))
	elseif data.state == PURPLE then
		self.m_box:setDisplayFrame(CCLoadSprite:call("loadResource", "ActivityBox_1.png"))	
		self:addParticle()
	end
end

function RechargeLegendProNode:setIsSpecial( isSpecial )
	if isSpecial then
		self.m_box:setScale(1.1)
	else
		self.m_box:setScale(0.9)
	end
end

function RechargeLegendProNode:shouldBeShow(  )
	return false
end

function RechargeLegendProNode:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)

	if isTouchInside(self.m_touchNode, x, y)
		and self:getParent():isVisible()
		then
		return true
	end

	return false
end

function RechargeLegendProNode:onTouchEnded( x, y )
	dump("touch end+++")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end

	if isTouchInside(self.m_touchNode, x, y) == false then
		return
	end

	-- dump(data, "data+++")
	local data = self.data
	if data.state == GRAY then --显示奖励
		dump("check cached reward data+++")
		local data = self.data
		GlobalData:call("checkAndRequestRewardData", data.reward)
		local rwdData = GlobalData:call("getCachedRewardData", data.reward)
		if nil == rwdData then
			dump("no cached reward data+++")
			self.isRequesting = true
			return
		end
		-- dump(rwdData, "rwdData+++")
		self:showRwdGetView()
	elseif data.state == OPEN then              			--奖励已发放，请前往邮件查看
		LuaController:flyHint("", "", getLang("9200241")) 	
	elseif data.state == PURPLE then 						--激活状态，但领取条件不符合
		CCCommonUtilsForLua:call("flyText", getLang("9200240"))
	end
end

function RechargeLegendProNode:showRwdGetView(  )
	MyPrint("RechargeLegendProNode:showRwdGetView+++")
	local data = self.data
	local rwdData = GlobalData:call("getCachedRewardData", data.reward)
	rwdData = arrayToLuaTable(rwdData)

    Drequire("game.CommonPopup.RewardShowAndGetView")
	local view = RewardShowAndGetView.create(rwdData, getLang("102139"))
	if not view then 
		return 
	end
	PopupViewController:call("addPopupView", view)
end

return RechareLegendProView

