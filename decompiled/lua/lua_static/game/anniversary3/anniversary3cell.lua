
-- 4个周年cell

local helpApi = myRequire("game.anniversary3.anniversary3help")
 
local Anniversary3cell = class("Anniversary3cell", function (  )
	return cc.TableViewCell:create()
	end)


--state expire=已过期 、active=当前周（激活）  、 no=尚未开启三个状态
function Anniversary3cell:setState( state )
	-- body
	 
	local xmlNameId = helpApi.findXmlItem( helpApi.idxToXmlID(self.idx1_4) , "name")
	local strState = ""
	if state == "expire" then
		strState="\n"..getLang("108805") --已过期
	elseif state == "no" then
		strState="\n"..getLang("115359") --暂未开启
	end

	self.m_nameLabel:setString( getLang( xmlNameId ) .. strState )
end

function Anniversary3cell:ctor( idx1_4, father ,state )
	
	self.idx1_4 = idx1_4
	self.father = father


	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "ActivityThreeYearButtonCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)

 
	local tlayer = cc.Layer:create()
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

	self:addChild(tlayer)
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(false)
	tlayer:registerScriptTouchHandler(touchHandle)

	self:addChild(node)

	self:setContentSize(node:getContentSize())
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
			elseif event == "exit" then
				self:onExit()
			end
	end
	
	self:registerScriptHandler(onNodeEvent)
	--self:setData(idx1_4)
	self:setState(state)
end

function Anniversary3cell:reset( )

	self.m_selectSprite:setVisible(self.father.curSel == self.idx1_4)

end

 
function Anniversary3cell:onEnter(  )

	local function onIconCellTouched( ref )
		self:reset( )
	end
	local handler = self:registerHandler(onIconCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "Anniversary3cell_change")

	self.touchlayer:setSwallowsTouches(false)
end

function Anniversary3cell:onExit(  )

	CCSafeNotificationCenter:unregisterScriptObserver(self, "Anniversary3cell_change")

end

function Anniversary3cell:onTouchBegan( x, y )

	--MyPrint("AllianceBossRankView_TopCell:onTouchBegan")
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x ,y) then
		return true
	end

	return false
end

function Anniversary3cell:onTouchEnded( x, y )

	 
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
	if self.father.curSel == self.idx1_4 then
		return
	end

	--网络数据还没到
 	if self.father.cmdData == nil then
 		return
 	end

 	MyPrint("XYLUA:TAB")

	--选择尚未开启的，提示下就可以了
	if self.idx1_4 > #self.father.cmdData.weekDataArray4 then
		--164560=功能暂未开启
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("164560"))
		return
	end

	--切换周数据
	self.father:refreshUI(self.idx1_4)
	 
	--CCSafeNotificationCenter:call("postNotification", "Anniversary3cell_change")
	 
	
end
--tabview_cell
return Anniversary3cell
