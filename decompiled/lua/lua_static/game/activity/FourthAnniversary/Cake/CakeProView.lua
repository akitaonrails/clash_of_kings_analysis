
local CakeProView = class("CakeProView", function (  )
	return cc.Node:create()
end)

local CakeProNode = class("CakeProNode", function (  )
	return cc.Node:create()
end)

function CakeProView:ctor( data )
	self.data = data
end

function CakeProView.create( data )
	local ret = CakeProView.new(data)
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function CakeProView:initSelf(  )
	if nil == self.data then
		return false
	end

	if #self.data == 0 then
		return false
	end

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "CakeProView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("CakeProView node == nil !!!!!")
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

function CakeProView:scrollViewDidScroll( view )
	MyPrint("scrollViewDidScroll")
    local dx = self.scrollView:getContentOffset().x
    MyPrint(dx, "dx")
    if (dx > 0) then
        self.scrollView:setContentOffset(cc.p(0, 0))
    end
end

local proLen = 100
function CakeProView:refreshPro(  )
	self.m_mountNode:removeAllChildren()
	local mark = 0
	for i=1,#self.data do
		local tdata = self.data[i]
		-- dump(tdata,"tdata+++")
		local node = CakeProNode.new(tdata)
		node:setPositionX((i - 1) * proLen)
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

	local totalW = #self.data * proLen
	totalW = totalW + self.m_mountNode:getPositionX() + 100

	self.scrollView:setContentSize(cc.size(totalW, self.m_listNode:getContentSize().height))
	self.scrollView:setContentOffset(cc.p(-proLen * (mark - 1), 0))
end




-----------------------------------------------------------------------------------------------
function CakeProNode:ctor( data )
	self.data = data
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "CakeProNode"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("CakeProNode node == nil !!!!!")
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

function CakeProNode:getType(  )
	return tonumber(self.data.type)
end

function CakeProNode:onEnter(  )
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

function CakeProNode:onExit()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MSG_GET_REWARD_DETAIL_BACK")
end

function CakeProNode:addParticle( )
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
function CakeProNode:refreshView()
	local data = self.data --data.state: 0,不可领，灰色；1,已领取；2,可领取，金色
	local now = self.data.curPro
	
	if not now then
		return 
	end
	now = tonumber(now)
	local bottom = tonumber(data.bottom)
	local top = tonumber(data.target)

	-- MyPrint("top+++++", top, data.maxPro)
	local strTop = tostring(top)
	if top >= 1000 then --1,234,567
		local strTmp = ""
		local strLen = string.len(strTop)
		local fromPos = strLen-2
		local toPos = strLen
		while fromPos > 0 and fromPos <= toPos do
			if strTmp ~= "" then
				strTmp = ","..strTmp
			end
			strTmp = string.sub(strTop, fromPos, toPos)..strTmp
			toPos = fromPos - 1
			fromPos = toPos - 2
			if fromPos <= 1 then  --10,000
				strTmp = string.sub(strTop, 1, toPos)..','..strTmp
				break
			end
		end 
		strTop = strTmp
	end
	self.m_topLabel:setString(strTop)
	if bottom == 0 then
		self.m_bottomLabel:setString("0")
	end

	local overBottom = now - bottom
	overBottom = math.max(0, overBottom)
	local pro = overBottom / (top - bottom)
	pro = math.min(1, pro)
	pro = math.max(0, pro)
	-- MyPrint("pro ", pro)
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
	self.m_boxClose:setVisible(false)
	self.m_boxOpen:setVisible(false)

	if data.state == GRAY then
		self.m_boxClose:setVisible(true)
		CCCommonUtilsForLua:call("setSpriteGray", self.m_boxClose, true)
	elseif data.state == OPEN then
		self.m_boxOpen:setVisible(true)
	elseif data.state == PURPLE then
		self.m_boxClose:setVisible(true)
		self:addParticle()
		CCCommonUtilsForLua:call("setSpriteGray", self.m_boxClose, false)
	end
end

function CakeProNode:setIsSpecial( isSpecial )
	-- if isSpecial then
	-- 	self.m_box:setScale(1.1)
	-- else
	-- 	self.m_box:setScale(0.9)
	-- end
end

function CakeProNode:shouldBeShow(  )
	return false
end

function CakeProNode:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)

	if isTouchInside(self.m_touchNode, x, y)
		and self:getParent():isVisible()
		then
		return true
	end

	return false
end

function CakeProNode:onTouchEnded( x, y )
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
		local data = self.data
		GlobalData:call("checkAndRequestRewardData", data.reward)
		local rwdData = GlobalData:call("getCachedRewardData", data.reward)
		if nil == rwdData then
			self.isRequesting = true
			return
		end
		-- dump(rwdData, "rwdData+++")
		self:showRwdGetView()
	elseif data.state == OPEN then              			
		-- LuaController:flyHint("", "", getLang("9200241")) 	
	elseif data.state == PURPLE then 
		if not data.cakeController.hasDonated then 
			CCCommonUtilsForLua:call("flyText", getLang("110214")) --110214=您必须捐献一次奶油，才能领取奖励。。
		else
			data.cakeController:getDonateReward(data.rewardIndex) --领奖
			data.state = OPEN
			self.m_boxParNode:removeAllChildren()
			self.m_boxParNode2:removeAllChildren()
			self.m_boxClose:setVisible(false)
			self.m_boxOpen:setVisible(true)
		end						
	end
end

function CakeProNode:showRwdGetView(  )
	MyPrint("CakeProNode:showRwdGetView+++")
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

return CakeProView

