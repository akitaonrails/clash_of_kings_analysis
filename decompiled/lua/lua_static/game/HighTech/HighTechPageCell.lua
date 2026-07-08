local HighTechPageCell = class("HighTechPageCell", function (  )
	return cc.Layer:create()
end)

---------------------------------[HighTechPageCell]------------------------------------
function HighTechPageCell.create( page )
	local ret = HighTechPageCell.new(page)
	return ret
end

function HighTechPageCell:ctor( page )
	self.page = page
	self.bact = false

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HighTechPageCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

	self:refreshView()

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

end

function HighTechPageCell:setBeActive( bact )
	self.bact = bact
	self:refreshView()
end

function HighTechPageCell:onEnter(  )
	local function onGetMsgPageBtnTouched( ref )
		if nil == ref then
			return
		end

		local page = ref:getValue()
		self.bact = (self.page == page)
		self:refreshView()
	end
	local handler1 = self:registerHandler(onGetMsgPageBtnTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_hightech_page_touched")

	self:setTouchEnabled(true)
end


function HighTechPageCell:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_page_touched")

	self:setTouchEnabled(false)
end

function HighTechPageCell:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x, y) == false then
		return false
	end

	return true
end

function HighTechPageCell:onTouchEnded( x, y )
	if isTouchInside(self.m_touchNode, x, y) == false then
		return 
	end

	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
		dis = 20
	end
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
		return
	end

	CCSafeNotificationCenter:call("postNotification", "msg_hightech_page_touched", CCInteger:create(self.page))
end

function HighTechPageCell:refreshView(  )
	if self.bact == true then
		self.m_bg:setVisible(true)
	else
		self.m_bg:setVisible(false)
	end

	self.m_pageLabel:setString(tostring(self.page))

end

return HighTechPageCell