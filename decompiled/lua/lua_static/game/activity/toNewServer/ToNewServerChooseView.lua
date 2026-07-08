
--派生
local ToNewServerChooseView = class("ToNewServerChooseView", function ()
	return PopupBaseView:create()
	end)

function ToNewServerChooseView.create ()
	local view = ToNewServerChooseView.new()
    Drequire("game.activity.toNewServer.ToNewServerChooseView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
  	return nil
end

--构造
function ToNewServerChooseView:ctor ()
	self.ctl = ToNewServerController.getInstance()
end

--初始化
function ToNewServerChooseView:initView ()
	-- self:init(true, 0)
	 
	local winsize = cc.Director:getInstance():getIFWinSize()

	CCLoadSprite:call("loadDynamicResourceByName", "activity_ad_2")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityIcon")
	CCLoadSprite:call("loadDynamicResourceByName", "ItemIcon")

	-- self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	-- local  proxy = cc.CCBProxy:create()
	-- local ccbiURL = ""
	-- ccbiURL = "ccbi/ToNewServerChooseView.ccbi"
 --  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	-- if nodeccb == nil then
	-- 	print("TimeRewardView loadccb error")
	-- 	return false
	-- end
	-- local realSize = cc.Director:getInstance():getIFWinSize()
	-- self:setContentSize(realSize)
	-- local ccbSize = nodeccb:getContentSize()
 --  	self:addChild(nodeccb)

	-- nodeccb:setPosition(cc.p(0, (realSize.height -ccbSize.height)*0.5))
 --  	if self.m_bIsPad then
 --  		-- nodeccb:setScale(2.4)
 --  		nodeccb:setPosition(cc.p(0, (-ccbSize.height)*0.5))
 --  	else
 --  	end
  	
	self.ui.m_labelTitle:setString(_lang('176182'))
	self.ui.m_labelGreet:setString(_lang('176183'))
	self.ui.m_labelFreeze:setString(_lang('176186'))
	self.ui.m_labelDesc:setString(_lang('176187'))

	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_nodeDesc:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(scrollView)
    self.m_scrollView = scrollView
    self.ui.m_labelDesc:removeFromParent()
	self.m_scrollView:addChild(self.ui.m_labelDesc)

	local labelSize = self.ui.m_labelDesc:getContentSize()
	local contentSize = self.ui.m_nodeDesc:getContentSize()
    self.m_scrollView:setContentSize(cc.size(contentSize.width, labelSize.height))
    local viewSize = self.m_scrollView:getViewSize()
    if labelSize.height < contentSize.height then
        self.m_scrollView:setTouchEnabled(true)
    else
        self.m_scrollView:setTouchEnabled(true)
    end
    self.m_scrollView:setContentOffset(CCPoint(0, viewSize.height - labelSize.height))

  	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNew, getLang('176184'))
  	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOld, getLang('176185'))
	
	local tlayer = cc.Layer:create()
	self:addChild(tlayer)
	self.touchlayer = tlayer
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(false)
	tlayer:registerScriptTouchHandler(touchHandle)

	-- self:setIsHDPanel(true)
	-- if CCCommonUtilsForLua:call("isIosAndroidPad") then
	--  	local winsize = cc.Director:getInstance():getIFWinSize()
	--  	self:setScale(winsize.width/640)
	-- end
	return true
end

function ToNewServerChooseView:onTouchBegan (x, y)
	MyPrint('ToNewServerChooseView:onTouchBegan')
	self.touchType = 0
	if touchInside(self.ui.m_touchNode, x, y)==false then
		self.touchType = 1
		return true
	end
	return false
end

--show_lucky_return_guide：引导到活动中心，仅引导一次
--show_lucky_return_entrance：记录是否显示icon
function ToNewServerChooseView:onTouchEnded (x, y)
	MyPrint("ToNewServerChooseView:onTouchEnded")
	if self.touchType == 1 and not touchInside(self.ui.m_touchNode, x, y) then
		local isGuide = cc.UserDefault:getInstance():getBoolForKey("show_lucky_return_guide", true)
		if isGuide then -- 未做选择就关闭活动页时，显示入口
			cc.UserDefault:getInstance():setBoolForKey("show_lucky_return_entrance", true)
			cc.UserDefault:getInstance():setIntegerForKey("last_lucky_return_guide_time", LuaController:call("getTimeStamp"))
			cc.UserDefault:getInstance():flush()
		end
		local currentSceneId = SceneController:call("getCurrentSceneId")
		local scene = ImperialScene:call("getInstance")
		if isGuide and currentSceneId == SCENE_ID_MAIN and scene then
			scene:call("onMoveToSpeBuildAndPlay", 9990002)
			PopupViewController:call("removeAllPopupView")
		else
			self:onClickClose()
		end
	end
end

function ToNewServerChooseView:onClickClose()
	PopupViewController:comFunc("removeLastPopupView", 0)
end

function ToNewServerChooseView:onEnter ()
	MyPrint('ToNewServerChooseView:onEnter')

	local function onChooseRet ()
		self:call('closeSelf')
	end
	local handler = self:registerHandler(onChooseRet)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, 'ToNewServerChooseView:onChooseRet')

	self:scheduleLogic()
	self.scheduleEntry = self:getScheduler():scheduleScriptFunc(function ()
        self:scheduleLogic()
    end, 1.0, false)
    MyPrint('ToNewServerChooseView:onEnter self.scheduleEntry', self.scheduleEntry)
end

function ToNewServerChooseView:onExit ()
	MyPrint('ToNewServerChooseView:onExit')

	cc.UserDefault:getInstance():setBoolForKey("show_lucky_return_guide", false)
	cc.UserDefault:getInstance():flush()

	CCSafeNotificationCenter:unregisterScriptObserver(self, 'ToNewServerChooseView:onChooseRet')

	self:getScheduler():unscheduleScriptEntry(self.scheduleEntry)
end

function ToNewServerChooseView:scheduleLogic ()
	MyPrint('ToNewServerChooseView:scheduleLogic')
end

function ToNewServerChooseView:onOldBtnClick ()
	MyPrint('ToNewServerChooseView:onOldBtnClick')
	self.ctl:choose(1)
end

function ToNewServerChooseView:onNewBtnClick ()
	MyPrint('ToNewServerChooseView:onNewBtnClick')
	self.ctl:choose(2)
end

function ToNewServerChooseView:onClickHelp ()
    local view = TipsView:call("create", getLang("176073"), 0)
    PopupViewController:addPopupView(view)
end

return ToNewServerChooseView

