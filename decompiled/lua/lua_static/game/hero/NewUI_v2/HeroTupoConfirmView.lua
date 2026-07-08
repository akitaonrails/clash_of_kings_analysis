local HeroTupoConfirmView = class("HeroTupoConfirmView", function (  )
	return PopupBaseView:call("create")
end)

function HeroTupoConfirmView:ctor( heroId )
	-- body
	self.heroId = heroId
end

function HeroTupoConfirmView.create( heroId )
	-- body
	local ret = HeroTupoConfirmView.new(heroId)
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function HeroTupoConfirmView:initSelf(  )
	-- body
    MyPrint("HeroTupoConfirmView:initSelf")
	self:init(true, 0)
    self:setHDPanelFlag(true)

    local heroInfo = HeroManager.getHeroInfoById(self.heroId)
    if nil == heroInfo or heroInfo.obtain ~= true then
    	return false
    end

    local itemId, needNum = heroInfo:getNextBreachCostIdAndNum()
    MyPrint("itemId, needNum", itemId, needNum)
    local tinfo = ToolController:call("getToolInfoForLua", itemId)
    if nil == tinfo then
        MyPrint("tinfo nil !!!!")
    	return false
    end

    local size = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(size)
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HeroTupoConfirmView"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("nil == node")
        return false
    end
    self:addChild(node)

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	self.m_mainNode:setScale(2)
    end

    -- 169831    突破可以解锁更高的等级上限，是否突破？
    self.m_label:setString(getLang("169831"))

    -- 169832    拥有：
    self.m_ownLabel:setString(getLang("169832"))

    local frame = CCLoadSprite:call("loadResource", CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon") .. ".png")
    self.m_btnIcon:setDisplayFrame(frame)
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_btnIcon, 35, true)
    self.m_nowNum:setString(CC_CMDITOA(tinfo:call("getCNT")))
    -- 169830    突破
    self.m_btnText:setString(getLang("169830"))
    self.m_icon:setDisplayFrame(frame)
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_icon, 50, true)
    self.m_costNum:setString(CC_CMDITOA(needNum))

    self.m_addBtn:setPositionX(31 + self.m_nowNum:getPositionX() + self.m_nowNum:getContentSize().width)
    self.m_addSpr:setPositionX(self.m_addBtn:getPositionX())

    local layer = cc.Layer:create()
    node:addChild(layer, -1)
    self.startTouchPt = cc.p(0, 0)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    layer:registerScriptTouchHandler(touchHandle)
    layer:setTouchEnabled(true)
    layer:setSwallowsTouches(false)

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

function HeroTupoConfirmView:onEnter(  )
	-- body
end

function HeroTupoConfirmView:onExit(  )
	-- body
end

function HeroTupoConfirmView:onTouchBegan( x, y )
	-- body
	if isTouchInside(self.m_touchNode, x, y) then
		return false
	end
	return true
end

function HeroTupoConfirmView:onTouchEnded( x, y )
	-- body
	if isTouchInside(self.m_touchNode, x, y)  then
		return
	end
	self:call("closeSelf")
end

function HeroTupoConfirmView:onOkClick(  )
	-- body
	local heroInfo = HeroManager.getHeroInfoById(self.heroId)
    if nil == heroInfo or heroInfo.obtain ~= true then
    	return 
    end

    local itemId, needNum = heroInfo:getNextBreachCostIdAndNum()
    local tinfo = ToolController:call("getToolInfoForLua", itemId)
    if nil == tinfo then
    	return 
    end
    if tinfo:call("getCNT") < needNum then
    	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        local heroId = self.heroId
        self:call("closeSelf")
	  	PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId, heroId))
    else
    	HeroManager.startTupo(self.heroId)
    	self:call("closeSelf")
    end
end

function HeroTupoConfirmView:onAddClick( )
	-- body
    MyPrint("HeroTupoConfirmView:onAddClick")
	local heroInfo = HeroManager.getHeroInfoById(self.heroId)
    if nil == heroInfo or heroInfo.obtain ~= true then
    	return 
    end

    local itemId, needNum = heroInfo:getNextBreachCostIdAndNum()
    local tinfo = ToolController:call("getToolInfoForLua", itemId)
    if nil == tinfo then
    	return 
    end
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local heroId = self.heroId
    self:call("closeSelf")
  	PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId, heroId))
end

return HeroTupoConfirmView